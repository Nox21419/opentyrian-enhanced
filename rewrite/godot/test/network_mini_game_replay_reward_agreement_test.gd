## Queued and actual ENet reward agreement with controlled independent local sources.
extends "res://test/network_mini_game_replay_reward_test.gd"

const ReplayRewardFlow := preload("res://scripts/network_mini_game_replay_reward_agreement.gd")
const ReplayRewardWire := preload("res://scripts/network_mini_game_replay_reward_protocol.gd")
const PreviousRewardWire := preload("res://scripts/network_mini_game_reward_protocol.gd")


class RewardSource:
	extends RefCounted
	var value := {}

	func current() -> Dictionary:
		return value.duplicate(true)


class RewardPackets:
	extends Node
	var packets: Array[PackedByteArray] = []
	var fail_send := false

	func send_packet(packet: PackedByteArray) -> int:
		if fail_send:
			return ERR_CONNECTION_ERROR
		packets.append(packet)
		return OK


class RewardPeer:
	extends CreditsPeer
	var supplied_reward := {}
	var reward_available := true
	var reward_draws := 0
	var bad_entropy := false

	func replay_reward_context() -> Dictionary:
		return supplied_reward.duplicate(true) if running() and reward_available else {}

	func _replay_reward_entropy() -> PackedByteArray:
		reward_draws += 1
		return PackedByteArray([255]) if bad_entropy else PackedByteArray([0])

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_replay_reward()


func _new_replay_profile_peer() -> Node:
	return RewardPeer.new()


func _role_reward_source(source: Dictionary, role: int) -> Dictionary:
	var inputs: Dictionary = source.inputs.duplicate(true)
	inputs.publication.receipt.player = role
	if role == 2:
		inputs.publication.receipt.profile.profile = "cd".repeat(32)
	_reseal_score(inputs.publication)
	return ReplayReward.context(source.application, inputs, _pure_completion(inputs), source.credits)


func _reward_context(source: Dictionary, role: int) -> Dictionary:
	var ending: Dictionary = source.original.ending
	return {"player": role, "session": ending.session, "epoch": ending.epoch, "tick": ending.tick, "decision": 1}


func _reward_models(wrap := true) -> Array:
	var source: Dictionary = _replay_reward_parts(wrap)[0]
	var pair := []
	for role in [1, 2]:
		var provider := RewardSource.new()
		provider.value = _role_reward_source(source, role)
		var model := ReplayRewardFlow.new()
		assert_bool(model.begin_replay(_reward_context(provider.value, role), provider.current)).is_true()
		var packets: Node = auto_free(RewardPackets.new())
		pair.append([model, provider, packets])
	return pair


func _transfer_reward(sender: Array, receiver: Array) -> void:
	assert_bool(sender[0].settle(sender[2])).is_true()
	for packet in sender[2].packets:
		assert_bool(receiver[0].receive(packet)).is_true()
	sender[2].packets.clear()


func test_replay_reward_send_boundaries_retain_common_choice_with_independent_local_receipts() -> void:
	var pair := _reward_models()
	assert_bool(pair[0][1].value.digest != pair[1][1].value.digest).is_true()
	assert_bool(pair[0][0].propose(0)).is_true()
	assert_dict(pair[0][0].result()).is_empty()
	_transfer_reward(pair[0], pair[1])
	assert_dict(pair[1][0].result()).is_empty()
	_transfer_reward(pair[1], pair[0])
	assert_dict(pair[0][0].result()).is_empty()
	_transfer_reward(pair[0], pair[1])
	assert_dict(pair[0][0].result()).is_equal(pair[1][0].result())
	assert_bool(pair[0][0].result().won).is_true()
	assert_bool(pair[0][0].propose(0)).is_true()
	for side in pair:
		var checkpoint: Dictionary = side[0].checkpoint()
		assert_bool(checkpoint.held).is_true()
		checkpoint.context.clear()
		assert_dict(side[0].checkpoint().context).is_not_empty()
	pair[0][1].value.clear()
	assert_dict(pair[0][0].result()).is_empty()
	assert_dict(pair[0][0].checkpoint()).is_empty()
	assert_bool(pair[0][0].settle(pair[0][2])).is_false()


func test_replay_reward_wrong_domain_context_role_and_premature_ack_or_send_failure_cannot_commit() -> void:
	var pair := _reward_models()
	assert_bool(pair[1][0].propose(0)).is_false()
	assert_bool(pair[0][0].propose(0)).is_true()
	var message: Dictionary = pair[0][0].get("_outbox")[0]
	var packet := ReplayRewardWire.encode(message)
	assert_dict(PreviousRewardWire.decode(packet, 1)).is_empty()
	assert_dict(ReplayRewardWire.decode(packet, 2)).is_empty()
	assert_dict(ReplayRewardWire.decode(packet.slice(0, 95), 1)).is_empty()
	var bad := _reward_context(pair[1][1].value, 1)
	assert_bool(ReplayRewardFlow.new().begin_replay(bad, pair[1][1].current)).is_false()
	message = message.duplicate(true)
	message.kind = "ack"
	message.player = 2
	assert_bool(pair[0][0].receive(ReplayRewardWire.encode(message))).is_false()
	assert_str(pair[0][0].error).is_equal("reward_ack_before_offer_send")
	assert_dict(pair[0][0].result()).is_empty()
	pair = _reward_models()
	assert_bool(pair[0][0].propose(1)).is_true()
	pair[0][2].fail_send = true
	assert_bool(pair[0][0].settle(pair[0][2])).is_false()
	assert_dict(pair[0][0].result()).is_empty()


func _reward_connections(wrap := true) -> Array:
	var peers := await _replay_profile_peers()
	var source: Dictionary = _replay_reward_parts(wrap)[0]
	for i in 2:
		peers[i].supplied_reward = _role_reward_source(source, i + 1)
	return peers


func test_enet_slow_guest_reward_offer_requires_explicit_prepare_and_retains_one_host_roll() -> void:
	var peers := await _reward_connections()
	var before := [Game.level_name, Game.last_level_name, Game.ach_pending.duplicate()]
	seed(47912)
	var expected := randi()
	seed(47912)
	assert_bool(peers[0].prepare_replay_episode_reward()).is_true()
	assert_int(randi()).is_equal(expected)
	await _profile_wait(func(): return not peers[1].get("_replay_reward_early").is_empty())
	assert_object(peers[1].get("_replay_reward")).is_null()
	assert_int(peers[1].reward_draws).is_equal(0)
	var packet: PackedByteArray = peers[1].get("_replay_reward_early").duplicate()
	var deadline: int = peers[1].get("_replay_reward_deadline")
	peers[1]._receive_replay_reward(packet)
	assert_int(peers[1].get("_replay_reward_deadline")).is_equal(deadline)
	assert_bool(peers[0].prepare_replay_episode_reward()).is_true()
	assert_int(peers[0].reward_draws).is_equal(1)
	assert_bool(peers[1].prepare_replay_episode_reward()).is_true()
	await _profile_wait(
		func():
			return (
				not peers[0].replay_episode_reward_result().is_empty()
				and not peers[1].replay_episode_reward_result().is_empty()
			)
	)
	assert_dict(peers[0].replay_episode_reward_result()).is_equal(peers[1].replay_episode_reward_result())
	for peer in peers:
		assert_bool(peer.prepare_replay_episode_reward()).is_true()
		assert_bool(peer.replay_episode_reward_result().won).is_true()
		assert_dict(peer.replay_episode_reward_checkpoint()).is_not_empty()
		assert_dict(peer.get("_mini_campaign_state")).is_empty()
	assert_int(peers[0].reward_draws).is_equal(1)
	assert_int(peers[1].reward_draws).is_equal(0)
	assert_array([Game.level_name, Game.last_level_name, Game.ach_pending]).is_equal(before)
	peers[0].reward_available = false
	assert_dict(peers[0].replay_episode_reward_result()).is_empty()
	assert_dict(peers[0].replay_episode_reward_checkpoint()).is_empty()
	for peer in peers:
		peer.stop()


func test_enet_nowrap_draws_nothing_and_bad_entropy_or_early_timeout_cannot_export_reward() -> void:
	var peers := await _reward_connections(false)
	for peer in peers:
		assert_bool(peer.prepare_replay_episode_reward()).is_true()
	await _profile_wait(
		func():
			return (
				not peers[0].replay_episode_reward_result().is_empty()
				and not peers[1].replay_episode_reward_result().is_empty()
			)
	)
	for peer in peers:
		assert_int(peer.reward_draws).is_equal(0)
		assert_int(peer.replay_episode_reward_result().roll).is_equal(-1)
		peer.stop()
	peers = await _reward_connections()
	peers[0].bad_entropy = true
	assert_bool(peers[0].prepare_replay_episode_reward()).is_false()
	assert_str(peers[0].error).is_equal("replay_reward_entropy_failed")
	assert_int(peers[0].reward_draws).is_equal(1)
	assert_dict(peers[0].replay_episode_reward_result()).is_empty()
	for peer in peers:
		peer.stop()
	peers = await _reward_connections()
	assert_bool(peers[0].prepare_replay_episode_reward()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_reward_early").is_empty())
	peers[1].set("_replay_reward_deadline", 0)
	peers[1]._poll_replay_reward()
	assert_str(peers[1].error).is_equal("replay_reward_early_timeout")
	assert_dict(peers[1].replay_episode_reward_result()).is_empty()
	assert_int(peers[1].reward_draws).is_equal(0)
	for peer in peers:
		peer.stop()


func test_replay_reward_backend_ignores_foreign_and_stale_offer_but_rejects_future_epoch() -> void:
	var peers := await _reward_connections()
	assert_bool(peers[0].prepare_replay_episode_reward()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_reward_early").is_empty())
	var packet: PackedByteArray = peers[1].get("_replay_reward_early").duplicate()
	var deadline: int = peers[1].get("_replay_reward_deadline")
	var message := ReplayRewardWire.decode(packet, 1)
	message.session = "00".repeat(16)
	peers[1]._receive_replay_reward(ReplayRewardWire.encode(message))
	assert_str(peers[1].error).is_empty()
	message = ReplayRewardWire.decode(packet, 1)
	message.epoch -= 1
	peers[1]._receive_replay_reward(ReplayRewardWire.encode(message))
	assert_str(peers[1].error).is_empty()
	assert_int(peers[1].get("_replay_reward_deadline")).is_equal(deadline)
	assert_bool(peers[1].get("_replay_reward_early") == packet).is_true()
	message = ReplayRewardWire.decode(packet, 1)
	message.epoch += 1
	peers[1]._receive_replay_reward(ReplayRewardWire.encode(message))
	assert_str(peers[1].error).is_equal("replay_reward_prerequisite_missing")
	assert_dict(peers[1].replay_episode_reward_result()).is_empty()
	assert_object(peers[1].get("_replay_reward")).is_null()
	assert_int(peers[1].reward_draws).is_equal(0)
	for peer in peers:
		peer.stop()

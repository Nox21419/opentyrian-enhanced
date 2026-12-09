## Replay announcement controls over native-derived plans and real ENet; provenance controlled.
extends "res://test/network_mini_game_replay_next_episode_agreement_test.gd"

const ReplayAnnFlow := preload("res://scripts/network_mini_game_replay_announcement_connection.gd")
const ReplayAnnWire := preload("res://scripts/network_mini_game_replay_announcement_protocol.gd")


class AnnPeer:
	extends SeedPeer

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_replay_announcement()


func _new_replay_profile_peer() -> Node:
	return AnnPeer.new()


func _announcement_models() -> Array:
	var seeds := _seed_models()
	assert_bool(seeds[0][0].propose(PLAN_SEED)).is_true()
	_transfer_reward(seeds[0], seeds[1])
	_transfer_reward(seeds[1], seeds[0])
	_transfer_reward(seeds[0], seeds[1])
	var pair := []
	for i in 2:
		var provider := RewardSource.new()
		provider.value = {
			"prerequisite": seeds[i][1].value, "plan": seeds[i][0].result(), "agreement": seeds[i][0].checkpoint()
		}
		var flow := ReplayAnnFlow.new()
		assert_bool(flow.begin_replay(provider.current)).is_true()
		pair.append([flow, provider, auto_free(RewardPackets.new())])
	return pair


func test_replay_announcement_both_ready_host_advance_and_both_finish_receipts() -> void:
	var pair := _announcement_models()
	var descriptor: Dictionary = pair[0][0].descriptor()
	assert_dict(descriptor).is_equal(pair[1][0].descriptor())
	var digest := ReplayAnnFlow.Data.page_digest(descriptor, 1)
	assert_bool(pair[0][0].ready(1, digest)).is_true()
	assert_bool(pair[0][0].advance(1, digest)).is_true()
	assert_int(pair[0][0].pages.committed_page()).is_equal(0)
	_transfer_reward(pair[0], pair[1])
	assert_bool(pair[1][0].ready(1, digest)).is_true()
	assert_bool(pair[1][0].advance(1, digest)).is_false()
	_transfer_reward(pair[1], pair[0])
	_transfer_reward(pair[0], pair[1])
	for side in pair:
		assert_int(side[0].pages.committed_page()).is_equal(1)
		assert_bool(side[0].complete()).is_false()
	var context := ReplayAnnFlow.Data.final_context(descriptor.script, descriptor.context)
	assert_bool(pair[0][0].finish(context)).is_true()
	_transfer_reward(pair[0], pair[1])
	assert_dict(pair[0][0].receipt()).is_empty()
	assert_bool(pair[1][0].finish(context)).is_true()
	_transfer_reward(pair[1], pair[0])
	assert_bool(pair[0][0].settle(pair[0][2])).is_true()
	assert_dict(pair[0][0].receipt()).is_equal(pair[1][0].receipt())
	assert_dict(pair[0][0].receipt()).is_not_empty()
	var receipt: Dictionary = pair[0][0].receipt()
	receipt.clear()
	assert_dict(pair[0][0].receipt()).is_not_empty()
	pair[0][1].value.clear()
	assert_dict(pair[0][0].receipt()).is_empty()
	assert_dict(pair[0][0].descriptor()).is_empty()
	assert_bool(pair[0][0].settle(pair[0][2])).is_false()


func test_replay_announcement_receipt_domain_role_size_context_and_send_guards() -> void:
	var pair := _announcement_models()
	var invalid: Dictionary = pair[0][1].value.duplicate(true)
	invalid.agreement.plan = "00".repeat(32)
	invalid.agreement.erase("digest")
	invalid.agreement.digest = ReplayAnnFlow.Data.digest(invalid.agreement)
	assert_bool(ReplayAnnFlow.source_valid(invalid)).is_false()
	var descriptor: Dictionary = pair[0][0].descriptor()
	assert_bool(pair[0][0].ready(1, ReplayAnnFlow.Data.page_digest(descriptor, 1))).is_true()
	var message: Dictionary = pair[0][0].pages.get("_outbox")[0].duplicate(true)
	var packet := ReplayAnnWire.encode(message)
	assert_dict(ReplayAnnWire.decode(packet, 2)).is_empty()
	assert_dict(ReplayAnnWire.decode(packet.slice(0, 71), 1)).is_empty()
	assert_dict(preload("res://scripts/network_mini_game_announcement_protocol.gd").decode(packet, 1)).is_empty()
	message.epoch += 1
	assert_bool(pair[1][0].receive(ReplayAnnWire.encode(message))).is_false()
	pair[0][2].fail_send = true
	assert_bool(pair[0][0].settle(pair[0][2])).is_false()


func _announcement_connections() -> Array:
	var peers := await _seed_connections()
	for peer in peers:
		assert_bool(peer.prepare_replay_announcement()).is_false()
		assert_bool(peer.prepare_replay_next_episode()).is_true()
	await _profile_wait(
		func():
			return (
				not peers[0].replay_next_episode_result().is_empty()
				and not peers[1].replay_next_episode_result().is_empty()
			)
	)
	return peers


func test_enet_announcement_slow_guest_explicit_prepare_and_both_finish() -> void:
	var peers := await _announcement_connections()
	assert_bool(peers[0].prepare_replay_announcement()).is_true()
	var descriptor: Dictionary = peers[0].replay_announcement_for_view()
	var digest := ReplayAnnFlow.Data.page_digest(descriptor, 1)
	assert_bool(peers[0].replay_announcement_action("ready", 1, digest)).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_announcement_early").is_empty())
	assert_object(peers[1].get("_replay_announcement")).is_null()
	var packet: PackedByteArray = peers[1].get("_replay_announcement_early").duplicate()
	var deadline: int = peers[1].get("_replay_announcement_deadline")
	peers[1]._receive_replay_announcement(packet)
	assert_int(peers[1].get("_replay_announcement_deadline")).is_equal(deadline)
	assert_bool(peers[1].prepare_replay_announcement()).is_true()
	assert_bool(peers[1].replay_announcement_action("ready", 1, digest)).is_true()
	assert_bool(peers[1].replay_announcement_action("advance", 1, digest)).is_false()
	assert_bool(peers[0].replay_announcement_action("advance", 1, digest)).is_true()
	await _profile_wait(
		func():
			return (
				peers[0].replay_announcement_committed_page() == 1
				and peers[1].replay_announcement_committed_page() == 1
			)
	)
	var context := ReplayAnnFlow.Data.final_context(descriptor.script, descriptor.context)
	assert_bool(peers[0].replay_announcement_action("finish", 1, "", context)).is_true()
	assert_dict(peers[0].replay_announcement_receipt()).is_empty()
	assert_bool(peers[1].replay_announcement_action("finish", 1, "", context)).is_true()
	await _profile_wait(
		func(): return peers[0].replay_announcement_complete() and peers[1].replay_announcement_complete()
	)
	assert_dict(peers[0].replay_announcement_receipt()).is_equal(peers[1].replay_announcement_receipt())
	for peer in peers:
		assert_int(peer.seed_draws).is_equal(1 if peer == peers[0] else 0)
		assert_dict(peer.get("_mini_campaign_state")).is_empty()
	peers[0].reward_available = false
	assert_dict(peers[0].replay_announcement_receipt()).is_empty()
	for peer in peers:
		peer.stop()
		assert_object(peer.get("_replay_announcement")).is_null()


func test_enet_announcement_early_timeout_foreign_stale_and_future_context() -> void:
	var peers := await _announcement_connections()
	assert_bool(peers[0].prepare_replay_announcement()).is_true()
	var descriptor: Dictionary = peers[0].replay_announcement_for_view()
	(
		assert_bool(peers[0].replay_announcement_action("ready", 1, ReplayAnnFlow.Data.page_digest(descriptor, 1)))
		. is_true()
	)
	await _profile_wait(func(): return not peers[1].get("_replay_announcement_early").is_empty())
	var packet: PackedByteArray = peers[1].get("_replay_announcement_early").duplicate()
	var message := ReplayAnnWire.decode(packet, 1)
	message.session = "00".repeat(16)
	peers[1]._receive_replay_announcement(ReplayAnnWire.encode(message))
	message = ReplayAnnWire.decode(packet, 1)
	message.epoch -= 1
	peers[1]._receive_replay_announcement(ReplayAnnWire.encode(message))
	assert_str(peers[1].error).is_empty()
	peers[1].set("_replay_announcement_deadline", 0)
	peers[1]._poll_replay_announcement()
	assert_str(peers[1].error).is_equal("replay_announcement_early_timeout")
	for peer in peers:
		peer.stop()

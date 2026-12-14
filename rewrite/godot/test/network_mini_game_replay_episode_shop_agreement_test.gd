## Shared native candidate agreement over queued/real ENet; prior entry authority controlled.
extends "res://test/network_mini_game_replay_episode_shop_test.gd"

const ReplayStartFlow := preload("res://scripts/network_mini_game_replay_episode_shop_agreement.gd")
const ReplayStartWire := preload("res://scripts/network_mini_game_replay_episode_shop_protocol.gd")


class StartPeer:
	extends ShopPreviewPeer

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_replay_episode_shop()


func _start_models() -> Array:
	var contracts := _shop_contracts()
	var pair := []
	for parts in contracts:
		var source := RewardSource.new()
		source.value = {"source": parts[0], "announcement": parts[1], "route": parts[2]}
		var flow := ReplayStartFlow.new()
		assert_bool(flow.begin_replay(parts[0].agreement.context, source.current, parts[4])).is_true()
		pair.append([flow, source, auto_free(RewardPackets.new()), parts[3]])
	return pair


func test_start_requires_actual_send_boundaries_and_copies_held_result_and_local_receipt() -> void:
	var pair := _start_models()
	assert_bool(pair[1][0].propose()).is_false()
	var calls: int = pair[0][3].calls.size()
	assert_bool(pair[0][0].poll()).is_true()
	assert_int(pair[0][3].calls.size()).is_equal(calls)
	assert_bool(pair[0][0].propose()).is_true()
	assert_dict(pair[0][0].result()).is_empty()
	_transfer_reward(pair[0], pair[1])
	assert_dict(pair[1][0].result()).is_empty()
	_transfer_reward(pair[1], pair[0])
	assert_dict(pair[0][0].result()).is_empty()
	_transfer_reward(pair[0], pair[1])
	assert_dict(pair[0][0].result()).is_equal(pair[1][0].result())
	for side in pair:
		var receipt: Dictionary = side[0].checkpoint()
		var proof: Dictionary = side[0].current_start()
		assert_dict(proof.agreement).is_equal(receipt)
		assert_dict(proof.choice).is_equal(side[0].result())
		proof.source.clear()
		proof.choice.clear()
		proof.menu.clear()
		proof.agreement.clear()
		var fresh: Dictionary = side[0].current_start()
		assert_dict(fresh.menu).is_not_empty()
		assert_dict(fresh.agreement).is_equal(receipt)
		assert_bool(receipt.held).is_true()
		assert_str(receipt.candidate).is_equal(side[0].result().digest)
		receipt.context.clear()
		assert_dict(side[0].checkpoint().context).is_not_empty()
	assert_str(pair[0][0].checkpoint().entry).is_not_equal(pair[1][0].checkpoint().entry)
	pair[0][3].forced = {"stop": "title"}
	assert_dict(pair[0][0].current_start()).is_empty()
	assert_dict(pair[0][0].result()).is_empty()
	pair[1][1].value.clear()
	assert_dict(pair[1][0].checkpoint()).is_empty()


func test_start_rejects_role_domain_size_premature_ack_commit_send_failure_and_timeout() -> void:
	var pair := _start_models()
	var bad: Dictionary = pair[0][1].value.source.agreement.context.duplicate(true)
	bad.player = 2
	assert_bool(ReplayStartFlow.new().begin_replay(bad, pair[0][1].current, ReplayShopModel.new(pair[0][3]))).is_false()
	assert_bool(pair[0][0].propose()).is_true()
	var message: Dictionary = pair[0][0].get("_outbox")[0].duplicate(true)
	var packet := ReplayStartWire.encode(message)
	assert_dict(ReplayStartWire.decode(packet, 2)).is_empty()
	assert_dict(ReplayStartWire.decode(packet.slice(0, 95), 1)).is_empty()
	assert_dict(preload("res://scripts/network_mini_game_episode_shop_protocol.gd").decode(packet, 1)).is_empty()
	var ack := message.duplicate(true)
	ack.kind = "ack"
	ack.player = 2
	assert_bool(pair[0][0].receive(ReplayStartWire.encode(ack))).is_false()
	assert_str(pair[0][0].error).is_equal("episode_shop_ack_before_offer_send")
	assert_bool(pair[1][0].receive(packet)).is_true()
	message.kind = "commit"
	assert_bool(pair[1][0].receive(ReplayStartWire.encode(message))).is_false()
	assert_str(pair[1][0].error).is_equal("episode_shop_commit_before_ack_send")
	pair = _start_models()
	assert_bool(pair[0][0].propose()).is_true()
	pair[0][2].fail_send = true
	assert_bool(pair[0][0].settle(pair[0][2])).is_false()
	assert_dict(pair[0][0].result()).is_empty()
	pair[1][0].set("_deadline", 0)
	assert_bool(pair[1][0].poll()).is_false()


func _start_connections(contracts: Array = []) -> Array:
	var parts := _shop_contracts() if contracts.is_empty() else contracts
	var peers := []
	for i in 2:
		var peer: Node = auto_free(StartPeer.new())
		peer.role = i + 1
		peer.owned_source = parts[i][0].duplicate(true)
		peer.owned_announcement = parts[i][1].duplicate(true)
		peer.supplied_route = parts[i][2].duplicate(true)
		peer.oracle = parts[i][3]
		add_child(peer)
		peers.append(peer)
	assert_int(peers[0].get("_connection").transport.host(27848)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27848)).is_equal(OK)
	await _profile_wait(func(): return peers[0].running() and peers[1].running())
	return peers


func test_enet_start_slow_guest_waits_for_explicit_prepare_and_retains_candidate() -> void:
	var peers := await _start_connections()
	assert_bool(peers[1].propose_replay_episode_shop_start()).is_false()
	peers[0].route_available = false
	assert_bool(peers[0].prepare_replay_episode_shop_start()).is_false()
	peers[0].route_available = true
	assert_bool(peers[0].propose_replay_episode_shop_start()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_episode_shop_early").is_empty())
	assert_object(peers[1].get("_replay_episode_shop")).is_null()
	var early: Dictionary = peers[1].get("_replay_episode_shop_early").duplicate(true)
	peers[1]._receive_replay_episode_shop(early.packet)
	assert_int(peers[1].get("_replay_episode_shop_early").deadline).is_equal(early.deadline)
	assert_bool(peers[0].propose_replay_episode_shop_start()).is_true()
	assert_bool(peers[1].prepare_replay_episode_shop_start()).is_true()
	await _profile_wait(
		func():
			return (
				not peers[0].replay_episode_shop_start_result().is_empty()
				and not peers[1].replay_episode_shop_start_result().is_empty()
			)
	)
	assert_dict(peers[0].replay_episode_shop_start_result()).is_equal(peers[1].replay_episode_shop_start_result())
	for peer in peers:
		assert_bool(peer.prepare_replay_episode_shop_start()).is_true()
		assert_dict(peer.replay_episode_shop_start_checkpoint()).is_not_empty()
		var result: Dictionary = peer.replay_episode_shop_start_result()
		result.settings.clear()
		assert_dict(peer.replay_episode_shop_start_result().settings).is_not_empty()
		assert_dict(peer.get("_mini_campaign_state")).is_empty()
		assert_int(peer.seed_draws).is_equal(0)
	peers[0].source_available = false
	assert_dict(peers[0].replay_episode_shop_start_result()).is_empty()
	for peer in peers:
		peer.stop()
		assert_object(peer.get("_replay_episode_shop")).is_null()
		assert_dict(peer.get("_replay_episode_shop_early")).is_empty()


func test_enet_early_start_source_timeout_future_and_premature_controls_fail_closed() -> void:
	var contracts := _shop_contracts()
	for violation in ["timeout", "native", "future", "premature", "digest"]:
		var peers := await _start_connections(contracts)
		assert_bool(peers[0].propose_replay_episode_shop_start()).is_true()
		await _profile_wait(func(): return not peers[1].get("_replay_episode_shop_early").is_empty())
		var early: Dictionary = peers[1].get("_replay_episode_shop_early").duplicate(true)
		var message := ReplayStartWire.decode(early.packet, 1)
		message.session = "00".repeat(16)
		peers[1]._receive_replay_episode_shop(ReplayStartWire.encode(message))
		message = ReplayStartWire.decode(early.packet, 1)
		message.epoch -= 1
		peers[1]._receive_replay_episode_shop(ReplayStartWire.encode(message))
		assert_str(peers[1].error).is_empty()
		assert_int(peers[1].get("_replay_episode_shop_early").deadline).is_equal(early.deadline)
		message = ReplayStartWire.decode(early.packet, 1)
		match violation:
			"timeout":
				peers[1].get("_replay_episode_shop_early").deadline = 0
				peers[1]._poll_replay_episode_shop()
				assert_str(peers[1].error).is_equal("replay_shop_early_timeout")
			"native":
				peers[1].oracle.forced = {"stop": "title"}
				assert_bool(peers[1].prepare_replay_episode_shop_start()).is_false()
				assert_str(peers[1].error).is_equal("replay_shop_early_source_changed")
				peers[1].oracle.forced.clear()
			"future":
				message.epoch += 1
				peers[1]._receive_replay_episode_shop(ReplayStartWire.encode(message))
				assert_str(peers[1].error).is_equal("replay_shop_prerequisite_missing")
			"premature":
				message.kind = "commit"
				peers[1]._receive_replay_episode_shop(ReplayStartWire.encode(message))
				assert_str(peers[1].error).is_equal("replay_shop_before_preparation")
			"digest":
				message.digest = "00".repeat(32)
				peers[1]._receive_replay_episode_shop(ReplayStartWire.encode(message))
				assert_str(peers[1].error).is_equal("replay_shop_early_choice_mismatch")
		assert_dict(peers[1].replay_episode_shop_start_result()).is_empty()
		for peer in peers:
			peer.stop()

## Real adopted native/ENet terminal exchange; prior campaign/clock are fixtures.
extends "res://test/network_mini_game_replay_adoption_test.gd"

const LiveTerminalControl := preload("res://scripts/network_mini_game_replay_terminal_protocol.gd")


func _ended_replay_pair() -> Array:
	var pair := await _replay_adoption_pair()
	if pair.is_empty():
		return []
	var peers: Array = pair[0]
	for peer in peers:
		assert_bool(peer.adopt_restored_replay()).is_true()
		assert_bool(peer.mark_view_ready()).is_true()
	await _until_replay(func(): return peers[0].views_ready() and peers[1].views_ready(), peers)
	for peer in peers:
		var native: Node = peer.simulation_for_view()
		for _tick in 30000:
			if native.level_ended():
				break
			native.set_new_key(true)
			native.step(0, 0)
		assert_bool(native.level_ended()).is_true()
		peer.get("_runner").set("ticks_executed", native.tick())  # Controlled final presentation boundary.
	return pair


func test_enet_replay_terminal_waits_for_guest_presentation_then_agrees_complete_held_return() -> void:
	var pair := await _ended_replay_pair()
	if pair.is_empty():
		return
	var peers: Array = pair[0]
	var tick: int = peers[0].simulation_for_view().tick()
	assert_dict(peers[0].restored_replay_terminal_checkpoint()).is_empty()
	assert_bool(peers[0].note_mini_game_terminal(tick, 125)).is_true()
	await _until_replay(func(): return not peers[1].get("_replay_terminal_early").is_empty(), peers)
	var duplicate: PackedByteArray = peers[1].get("_replay_terminal_early").duplicate()
	assert_object(peers[1].get("_replay_local_return")).is_null()
	assert_object(peers[1].get("_replay_terminal_flow")).is_null()
	assert_dict(peers[0].restored_replay_terminal_checkpoint()).is_empty()
	assert_bool(peers[0].advance()).is_false()
	assert_bool(peers[1].note_mini_game_terminal(tick)).is_true()
	await _until_replay(
		func():
			return (
				peers[0].get("_replay_terminal_flow").get("_exchange").complete()
				and peers[1].get("_replay_terminal_flow").get("_exchange").complete()
			),
		peers
	)
	var checkpoint: Dictionary = peers[0].restored_replay_terminal_checkpoint()
	assert_dict(checkpoint).is_not_empty()
	assert_dict(checkpoint).is_equal(peers[1].restored_replay_terminal_checkpoint())
	assert_bool(checkpoint.held).is_true()
	assert_bool(checkpoint.agreement.has("next_epoch")).is_false()
	assert_dict(checkpoint.flight).is_equal(peers[0].restored_replay_flight_identity())
	peers[1]._receive_input(duplicate)
	assert_str(peers[1].error).is_empty()
	assert_bool(peers[0].note_mini_game_terminal(tick, 125)).is_true()
	checkpoint.route.campaign.cash.clear()
	assert_array(peers[0].restored_replay_terminal_checkpoint().route.campaign.cash).is_equal(
		["ffffffffffffffff", "8000000000000000"]
	)
	for peer in peers:
		assert_bool(peer.advance()).is_false()
		assert_bool(peer.needs_local_input()).is_false()
		assert_bool(peer.apply_mini_game_campaign()).is_false()
		assert_int(peer._gameplay_context().epoch).is_equal(4)
	var native: Node = peers[1].simulation_for_view()
	peers[1].get("_active_replay_flight").clear()  # Deliberate loss of the current native owner.
	assert_dict(peers[1].restored_replay_terminal_checkpoint()).is_empty()
	peers[1]._poll_replay_terminal()
	assert_str(peers[1].error).is_equal("replay_terminal_owner_changed")
	assert_bool(is_instance_valid(native)).is_false()
	_clear_screen_pair(pair)


func test_terminal_early_timeout_old_contexts_and_malformed_controls_fail_closed() -> void:
	var pair := await _ended_replay_pair()
	if pair.is_empty():
		return
	var peers: Array = pair[0]
	assert_bool(peers[0].note_mini_game_terminal(peers[0].simulation_for_view().tick())).is_true()
	await _until_replay(func(): return not peers[1].get("_replay_terminal_early").is_empty(), peers)
	var original: PackedByteArray = peers[1].get("_replay_terminal_early").duplicate()
	var message := LiveTerminalControl.decode(original, 1)
	message.session = "ff".repeat(16)
	peers[1]._receive_input(LiveTerminalControl.encode(message))
	message.session = peers[0]._gameplay_context().session
	message.epoch -= 1
	peers[1]._receive_input(LiveTerminalControl.encode(message))
	assert_str(peers[1].error).is_empty()
	assert_bool(peers[1].get("_replay_terminal_early") == original).is_true()
	var guest_native: Node = peers[1].simulation_for_view()
	peers[1].set("_replay_terminal_deadline", 0)
	peers[1]._poll_replay_terminal()
	assert_str(peers[1].error).is_equal("replay_terminal_early_timeout")
	assert_bool(peers[1].get("_replay_terminal_early").is_empty()).is_true()
	assert_bool(is_instance_valid(guest_native)).is_false()
	var host_native: Node = peers[0].simulation_for_view()
	peers[0]._receive_input(LiveTerminalControl.MAGIC.to_utf8_buffer())
	assert_str(peers[0].error).is_equal("invalid_replay_terminal_packet")
	assert_bool(is_instance_valid(host_native)).is_false()
	_clear_screen_pair(pair)

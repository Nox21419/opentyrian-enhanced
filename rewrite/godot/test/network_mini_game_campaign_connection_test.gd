## Native final state with controlled source route/clock boundary over real ENet.
extends "res://test/network_mini_game_screen_test.gd"

const ReturnInputWire := preload("res://scripts/network_protocol.gd")
const ReturnScreenWire := preload("res://scripts/network_mini_game_screen_protocol.gd")


func test_atomic_campaign_apply_releases_native_and_preserves_saved_source_observer_and_late_controls() -> void:
	var pair := await _screen_pair(false, true)
	var peers: Array = pair[0]
	var drivers: Array = pair[2]
	await _until_mini(
		func():
			return (
				not drivers[0].mini_game_return_checkpoint().is_empty()
				and not drivers[1].mini_game_return_checkpoint().is_empty()
			)
	)
	var native_nodes := []
	var source_nodes := []
	var source_hashes := []
	var observers := []
	for peer in peers:
		native_nodes.append(peer.simulation_for_view())
		var source: Node = peer.get("_preparation").get("_preview")
		source_nodes.append(source)
		source_hashes.append(source.network_diagnostic_digest())
		observers.append(peer.get("_episode_observer"))
	var borrow: Node = auto_free(Node.new())
	assert_bool(peers[0].register_view_borrow(borrow)).is_true()
	assert_bool(drivers[0].apply_mini_game_campaign()).is_false()
	assert_bool(is_instance_valid(native_nodes[0])).is_true()
	assert_dict(peers[0].mini_game_campaign_state()).is_empty()
	peers[0].release_view_borrow(borrow)
	var states := []
	for i in 2:
		var checkpoint: Dictionary = drivers[i].mini_game_return_checkpoint()
		assert_bool(drivers[i].apply_mini_game_campaign()).is_true()
		var state: Dictionary = peers[i].mini_game_campaign_state()
		states.append(state)
		assert_bool(drivers[i].apply_mini_game_campaign()).is_true()
		assert_bool(drivers[i].continue_mini_game_player(pair[3][i])).is_true()
		assert_bool(is_instance_valid(native_nodes[i])).is_false()
		assert_object(peers[i].simulation_for_view()).is_null()
		assert_str(peers[i].diagnostic_digest()).is_empty()
		assert_bool(peers[i].needs_local_input()).is_false()
		assert_bool(peers[i].capture_local({})).is_false()
		assert_bool(peers[i].advance()).is_false()
		assert_bool(peers[i].request_pause()).is_false()
		assert_bool(peers[i].mark_view_ready()).is_false()
		assert_str(source_nodes[i].network_diagnostic_digest()).is_equal(source_hashes[i])
		assert_bool(peers[i].get("_episode_observer") == observers[i]).is_true()
		assert_dict(peers[i].episode_history()).is_equal(state.history)
		assert_array(state.cash).is_equal(checkpoint.route.restore.cash)
		assert_array(Array(state.loadout2)).is_equal(Array(checkpoint.route.restore.loadout2))
		assert_array(Array(state.carry)).is_equal(Array(checkpoint.route.restore.carry))
		assert_str(state.script.stop).is_equal("shop")
		assert_bool(drivers[i].mini_game_return_checkpoint().applied).is_true()
	assert_dict(states[0]).is_equal(states[1])
	var copy: Dictionary = peers[0].mini_game_campaign_state()
	copy.settings.loadout1[0] = 99
	copy.cash[0] = "0000000000000000"
	assert_dict(peers[0].mini_game_campaign_state()).is_equal(states[1])
	# A duplicate final mini-game control is still accepted without touching source.
	var duplicate := {
		"kind": ReturnInputWire.Kind.LEVEL_ADVANCE,
		"session": peers[0]._gameplay_context().session,
		"epoch": 3,
		"player": 1,
		"tick": peers[0].get("_mini_terminal").record().tick,
		"sequence": 3,
		"digest": peers[0].get("_mini_screen_route")
	}
	var received := [false, false]
	peers[1].get("_connection").gameplay_packet_received.connect(
		func(packet: PackedByteArray):
			if packet.slice(0, 4) == ReturnScreenWire.MAGIC.to_utf8_buffer():
				received[0] = true
			elif packet.slice(0, 4) == "OT2N".to_utf8_buffer():
				received[1] = true
	)
	assert_int(peers[0].get("_connection").transport.send_packet(ReturnScreenWire.encode(duplicate))).is_equal(OK)
	var retired_input := {
		"kind": ReturnInputWire.Kind.INPUT,
		"session": duplicate.session,
		"epoch": 3,
		"player": 1,
		"tick": 5,
		"sequence": 0,
		"frame": ReturnInputWire.neutral_frame()
	}
	assert_int(peers[0].get("_connection").transport.send_packet(ReturnInputWire.encode(retired_input))).is_equal(OK)
	await _until_mini(func(): return received[0] and received[1])
	assert_str(peers[1].error).is_empty()
	assert_dict(peers[1].mini_game_campaign_state()).is_equal(states[0])
	assert_str(source_nodes[1].network_diagnostic_digest()).is_equal(source_hashes[1])
	pair[3][0].notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _until_mini(func(): return not is_instance_valid(drivers[0].backend))
	assert_dict(drivers[0].mini_game_return_checkpoint()).is_empty()
	_clear_screen_pair(pair)

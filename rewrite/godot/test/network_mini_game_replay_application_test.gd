## Actual ENet/native application; prior campaign/presentation clocks are fixtures.
extends "res://test/network_mini_game_replay_screens_connection_test.gd"

const AppliedInputWire := preload("res://scripts/network_protocol.gd")
const AppliedScreenWire := preload("res://scripts/network_mini_game_replay_screen_protocol.gd")


func _replay_application_pair() -> Dictionary:
	var pair := await _ended_replay_pair()
	if pair.is_empty():
		return {}
	var peers: Array = pair[0]
	assert_bool(peers[0].prepare_restored_replay_route()).is_false()
	assert_bool(peers[0].apply_restored_replay_campaign()).is_false()
	assert_bool(peers[0].note_mini_game_terminal(peers[0].simulation_for_view().tick(), 125)).is_true()
	await _until_replay(func(): return not peers[1].get("_replay_terminal_early").is_empty(), peers)
	var duplicate: PackedByteArray = peers[1].get("_replay_terminal_early").duplicate()
	assert_bool(peers[1].note_mini_game_terminal(peers[1].simulation_for_view().tick())).is_true()
	await _until_replay(
		func():
			return (
				peers[0].get("_replay_terminal_flow").get("_exchange").complete()
				and peers[1].get("_replay_terminal_flow").get("_exchange").complete()
			),
		peers
	)
	assert_bool(peers[0].propose_restored_replay_screens()).is_true()
	await _until_replay(func(): return peers[0].replay_screens_agreed() and peers[1].replay_screens_agreed(), peers)
	for stage in [1, 2]:
		for peer in peers:
			assert_bool(peer.mark_replay_screen_ready(stage)).is_true()
		assert_bool(peers[0].request_replay_screen_advance(stage)).is_true()
		await _until_replay(
			func(): return peers[0].replay_screen_phase() == stage and peers[1].replay_screen_phase() == stage, peers
		)
	assert_bool(peers[0].mark_replay_screen_ready(3)).is_true()
	assert_bool(peers[0].request_replay_screen_advance(3)).is_true()
	assert_bool(peers[0].apply_restored_replay_campaign()).is_false()
	assert_object(peers[0].simulation_for_view()).is_not_null()
	assert_bool(peers[1].mark_replay_screen_ready(3)).is_true()
	await _until_replay(
		func(): return peers[0].replay_screen_phase() == 3 and peers[1].replay_screen_phase() == 3, peers
	)
	return {"pair": pair, "duplicate": duplicate}


func test_replay_apply_releases_only_target_and_retains_exact_campaign_and_final_controls() -> void:
	var result := await _replay_application_pair()
	if result.is_empty():
		return
	var pair: Array = result.pair
	var peers: Array = pair[0]
	var originals := []
	for peer in peers:
		originals.append(
			[
				peer.get("_preparation"),
				peer.get("_episode_observer"),
				peer.episode_history(),
				peer.get("_preparation").get("_preview").network_diagnostic_digest(),
				peer.simulation_for_view(),
				peer.get("_active_replay_flight").checkpoint()
			]
		)
	var screens: Dictionary = peers[0].restored_replay_screens_checkpoint()
	var borrow: Node = auto_free(Node.new())
	assert_bool(peers[0].register_view_borrow(borrow)).is_true()
	assert_bool(peers[0].apply_restored_replay_campaign()).is_false()
	assert_bool(is_instance_valid(originals[0][4])).is_true()
	peers[0].release_view_borrow(borrow)
	for i in 2:
		assert_bool(peers[i].apply_restored_replay_campaign()).is_true()
		assert_bool(peers[i].apply_restored_replay_campaign()).is_true()
		assert_bool(peers[i].prepare_restored_replay_route()).is_true()
		var destination: Dictionary = peers[i].restored_replay_route()
		assert_str(destination.kind).is_equal("shop")
		assert_bool(destination.held).is_true()
		assert_bool(destination.has("agreement")).is_false()
		assert_dict(destination.state).is_equal(peers[i].mini_game_campaign_state())
		var record: Dictionary = peers[i].restored_replay_campaign_application()
		assert_dict(record).is_not_empty()
		if record.is_empty():
			return
		for field in ["settings", "loadout", "loadout2", "cash", "carry", "history", "source_level_file"]:
			assert_that(record.state[field]).is_equal(originals[i][5].campaign[field])
		assert_bool(is_instance_valid(originals[i][4])).is_false()
		assert_object(peers[i].get("_preparation")).is_same(originals[i][0])
		assert_object(peers[i].get("_episode_observer")).is_same(originals[i][1])
		assert_dict(peers[i].episode_history()).is_equal(originals[i][2])
		assert_str(originals[i][0].get("_preview").network_diagnostic_digest()).is_equal(originals[i][3])
		assert_object(peers[i].simulation_for_view()).is_null()
		assert_bool(peers[i].inputs_quiesced()).is_true()
		assert_bool(peers[i].views_ready()).is_false()
		assert_bool(peers[i].advance()).is_false()
		assert_bool(peers[i].capture_local(AppliedInputWire.neutral_frame())).is_false()
		assert_bool(peers[i].apply_mini_game_campaign()).is_false()
		assert_bool(peers[i].prepare_restored_shop()).is_false()
		assert_dict(peers[i].restored_replay_screens_checkpoint()).is_equal(screens)
		assert_bool(record.state.route_pending).is_true()
		record.state.cash.clear()
		assert_array(peers[i].mini_game_campaign_state().cash).is_equal(["ffffffffffffffff", "8000000000000000"])
	assert_dict(peers[0].restored_replay_campaign_application()).is_equal(
		peers[1].restored_replay_campaign_application()
	)
	peers[1]._receive_input(result.duplicate)
	var ready := {
		"kind": AppliedInputWire.Kind.READY,
		"session": peers[0]._gameplay_context().session,
		"epoch": 4,
		"player": 1,
		"tick": 0,
		"sequence": 1,
		"digest": screens.terminal.flight.handoff
	}
	peers[1]._receive_input(AppliedInputWire.encode(ready))
	var final_ready := {
		"kind": AppliedInputWire.Kind.LEVEL_READY,
		"session": ready.session,
		"epoch": 4,
		"player": 1,
		"tick": screens.terminal.route.terminal.tick,
		"sequence": 3,
		"digest": screens.terminal.digest
	}
	peers[1]._receive_input(AppliedScreenWire.encode(final_ready))
	assert_str(peers[1].error).is_empty()
	assert_bool(peers[1].views_ready()).is_false()
	assert_bool(peers[1].apply_restored_replay_campaign()).is_true()
	var source: Node = originals[0][0].get("_preview")
	source.step(0, 0)  # Deliberate retained source corruption after application.
	assert_bool(peers[0].apply_restored_replay_campaign()).is_false()
	assert_str(peers[0].error).is_equal("replay_application_source_changed")
	assert_dict(peers[0].restored_replay_campaign_application()).is_empty()
	assert_dict(peers[0].restored_replay_route()).is_empty()
	_clear_screen_pair(pair)

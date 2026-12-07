## Real ENet/native terminal; no-view death stages explicitly model final fades.
extends "res://test/network_mini_game_replay_terminal_connection_test.gd"


func test_enet_replay_screen_clock_host_advance_and_both_finish_checkpoint_stay_held() -> void:
	var pair := await _ended_replay_pair()
	if pair.is_empty():
		return
	var peers: Array = pair[0]
	assert_bool(peers[0].prepare_restored_replay_screens()).is_false()
	assert_dict(peers[0].restored_replay_screens_checkpoint()).is_empty()
	for peer in peers:
		(
			assert_bool(
				peer.note_mini_game_terminal(
					peer.simulation_for_view().tick(), 125 if peer.player_for_view() == 1 else 0
				)
			)
			. is_true()
		)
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
	for peer in peers:
		assert_int(peer.replay_elapsed_seconds()).is_equal(125)
		assert_object(peer.replay_statistics_owner()).is_null()  # Death has no Statistics.
		assert_int(peer.replay_screen_phase()).is_equal(0)
	assert_bool(peers[0].mark_replay_screen_ready(1)).is_true()
	assert_bool(peers[0].request_replay_screen_advance(1)).is_true()
	assert_int(peers[0].replay_screen_phase()).is_equal(0)
	assert_bool(peers[1].request_replay_screen_advance(1)).is_false()
	assert_bool(peers[1].mark_replay_screen_ready(1)).is_true()
	await _until_replay(
		func(): return peers[0].replay_screen_phase() == 1 and peers[1].replay_screen_phase() == 1, peers
	)
	for peer in peers:
		assert_bool(peer.mark_replay_screen_ready(2)).is_true()
	assert_bool(peers[0].request_replay_screen_advance(2)).is_true()
	await _until_replay(
		func(): return peers[0].replay_screen_phase() == 2 and peers[1].replay_screen_phase() == 2, peers
	)
	assert_bool(peers[0].mark_replay_screen_ready(3)).is_true()
	assert_bool(peers[0].request_replay_screen_advance(3)).is_true()
	assert_dict(peers[0].restored_replay_screens_checkpoint()).is_empty()
	assert_int(peers[0].replay_screen_phase()).is_equal(2)
	assert_bool(peers[1].mark_replay_screen_ready(3)).is_true()
	await _until_replay(
		func(): return peers[0].replay_screen_phase() == 3 and peers[1].replay_screen_phase() == 3, peers
	)
	var checkpoint: Dictionary = peers[0].restored_replay_screens_checkpoint()
	assert_dict(checkpoint).is_not_empty()
	assert_dict(checkpoint).is_equal(peers[1].restored_replay_screens_checkpoint())
	assert_int(checkpoint.elapsed_seconds).is_equal(125)
	assert_bool(checkpoint.held).is_true()
	for peer in peers:
		assert_object(peer.simulation_for_view()).is_not_null()
		assert_bool(peer.apply_mini_game_campaign()).is_false()
		assert_bool(peer.advance()).is_false()
		assert_bool(peer.mark_replay_screen_ready(3)).is_true()
	peers[1].get("_active_replay_flight").clear()
	assert_dict(peers[1].restored_replay_screens_checkpoint()).is_empty()
	peers[1]._poll_replay_terminal()
	assert_str(peers[1].error).is_equal("replay_terminal_owner_changed")
	_clear_screen_pair(pair)

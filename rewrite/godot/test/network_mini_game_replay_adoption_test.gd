## Live ENet/backend and original level views; prior return authority is a fixture.
extends "res://test/network_mini_game_replay_load_connection_test.gd"


func _until_replay(condition: Callable, peers: Array) -> bool:
	var deadline := Time.get_ticks_msec() + 60000
	while Time.get_ticks_msec() < deadline:
		for peer in peers:
			assert_bool(is_instance_valid(peer)).is_true()
			if not is_instance_valid(peer):
				return false
			assert_str(peer.error).is_empty()
			if not peer.error.is_empty():
				return false
		if condition.call():
			return true
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()
	return false


func _replay_adoption_pair() -> Array:
	var pair := await _agreed_replay_backends()
	for driver in pair[2]:
		driver.set_process(false)  # Backend test owns the next handoff, not old session UI.
		if driver.backend.changed.is_connected(driver._backend_changed):
			driver.backend.changed.disconnect(driver._backend_changed)
	var peers: Array = pair[0]
	assert_bool(peers[0].propose_restored_replay_load("0000000000000049")).is_true()
	assert_bool(peers[1].prepare_restored_replay_level("0000000000000049")).is_true()
	await _until_replay(
		func():
			return (
				peers[0].get("_replay_load").get("_exchange").complete()
				and peers[1].get("_replay_load").get("_exchange").complete()
			),
		peers
	)
	assert_bool(peers[0].propose_restored_replay_handoff()).is_true()
	await _until_replay(func(): return not peers[1].get("_replay_handoff_early").is_empty(), peers)
	assert_bool(peers[1].adopt_restored_replay()).is_false()
	assert_bool(peers[1].prepare_restored_replay_handoff()).is_true()
	await _until_replay(
		func():
			return (
				peers[0].get("_replay_handoff").get("_exchange").complete()
				and peers[1].get("_replay_handoff").get("_exchange").complete()
			),
		peers
	)
	return (
		pair
		if peers.all(func(peer): return is_instance_valid(peer) and peer.running() and peer.error.is_empty())
		else []
	)


func test_enet_replay_adoption_releases_views_stages_ready_and_preserves_campaign_through_ticks() -> void:
	var pair := await _replay_adoption_pair()
	if pair.is_empty():
		return
	var peers: Array = pair[0]
	var originals := []
	for peer in peers:
		originals.append(
			[
				peer.get("_preparation"),
				peer.get("_episode_observer"),
				peer.episode_history(),
				peer.get("_preparation").get("_preview").network_diagnostic_digest()
			]
		)
	var borrow: Node = auto_free(Node.new())
	# Held return has no view to borrow; inject a retained stale view contract.
	peers[0].get("_view_borrows")[borrow.get_instance_id()] = weakref(borrow)
	assert_bool(peers[0].adopt_restored_replay()).is_false()
	peers[0].release_view_borrow(borrow)
	var pending: Node = peers[0].get("_replay_prepared").get("_preview")
	assert_bool(peers[0].adopt_restored_replay()).is_true()
	assert_object(peers[0].simulation_for_view()).is_same(pending)
	assert_bool(peers[0].adopt_restored_replay()).is_false()
	assert_bool(peers[0].capture_local(MiniInput.neutral_frame(1, peers[0].mini_game_input_profile()))).is_false()
	var host := _flight_view(peers[0])
	await _until_replay(func(): return not host.entry_pending(), peers)
	assert_bool(peers[0].mark_view_ready()).is_true()
	await _until_replay(func(): return peers[1].get("_replay_view_ready"), peers)
	assert_bool(peers[0].advance()).is_false()
	assert_bool(peers[1].adopt_restored_replay()).is_true()
	var guest := _flight_view(peers[1])
	assert_bool(peers[1].advance()).is_false()
	await _until_replay(func(): return not guest.entry_pending(), peers)
	assert_bool(peers[1].mark_view_ready()).is_true()
	await _until_replay(func(): return peers[0].views_ready() and peers[1].views_ready(), peers)
	for _tick in 10:
		for peer in peers:
			(
				assert_bool(
					peer.capture_local(MiniInput.neutral_frame(peer.player_for_view(), peer.mini_game_input_profile()))
				)
				. is_true()
			)
		await _until_replay(
			func():
				return peers[0].get("_runner").get("_buffer").ready() and peers[1].get("_runner").get("_buffer").ready(),
			peers
		)
		for i in 2:
			assert_bool(peers[i].advance()).is_true()
			assert_bool([host, guest][i].present_network_tick()).is_true()
		assert_str(peers[0].diagnostic_digest()).is_equal(peers[1].diagnostic_digest())
	for i in 2:
		assert_int(peers[i]._gameplay_context().epoch).is_equal(4)
		assert_object(peers[i].get("_preparation")).is_same(originals[i][0])
		assert_object(peers[i].get("_episode_observer")).is_same(originals[i][1])
		assert_dict(peers[i].episode_history()).is_equal(originals[i][2])
		assert_str(originals[i][0].get("_preview").network_diagnostic_digest()).is_equal(originals[i][3])
		assert_bool(peers[i].mini_game_campaign_applied()).is_false()
	host._detach()
	guest._detach()
	_clear_screen_pair(pair)
	assert_bool(is_instance_valid(pending)).is_false()


func test_replay_terminal_stays_owned_and_ordinary_restore_cannot_consume_it() -> void:
	var pair := await _replay_adoption_pair()
	if pair.is_empty():
		return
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
		peer.get("_runner").set("ticks_executed", native.tick())  # Controlled presentation boundary.
		assert_bool(peer.note_mini_game_terminal(native.tick())).is_true()
		assert_dict(peer.restored_replay_local_return()).is_not_empty()
		assert_bool(peer.advance()).is_false()
		assert_bool(peer.needs_local_input()).is_false()
		assert_bool(peer.prepare_mini_game_restore()).is_false()
		assert_bool(peer.apply_mini_game_campaign()).is_false()
	_clear_screen_pair(pair)

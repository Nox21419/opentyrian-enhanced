## Session-created original replay ending over actual ENet; prior campaign boundaries are fixtures.
extends "res://test/network_mini_game_replay_shop_scene_test.gd"

const SessionReplayEnding := preload("res://scripts/network_mini_game_replay_ending_owner.gd")


class FastSessionReplayEnding:
	extends "res://scripts/network_mini_game_replay_ending_owner.gd"
	var hold_entry := false
	var hold_final := false
	var final_fade_entered := false

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame

	func _wait_with_warning(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame

	func fade_black(steps: int, surf := VGA_SCREEN) -> void:
		if _entry_active:
			while hold_entry and _live():
				await get_tree().process_frame
		elif _page == _script.screens.size():
			final_fade_entered = true
			while hold_final and _live():
				await get_tree().process_frame
		await super.fade_black(steps, surf)


func _change_replay_scene(driver: Node, path: String, initialize: Callable) -> Node:
	if path != driver.REPLAY_ENDING_SCENE:
		return super._change_replay_scene(driver, path, initialize)
	var scene: Node = auto_free(load(path).instantiate())
	assert_object(scene.get_script()).is_same(SessionReplayEnding)
	scene.set_script(FastSessionReplayEnding)
	scene.hold_entry = driver.backend.player_for_view() == 2
	scene.hold_final = scene.hold_entry
	if initialize.is_valid() and not initialize.call(scene):
		scene.free()
		return null
	if is_instance_valid(driver.test_current) and driver.test_current.is_inside_tree():
		remove_child(driver.test_current)
	driver.test_current = scene
	add_child(scene)
	return scene


func test_agreed_replay_shop_automatically_enters_original_ending_and_session_holds_both_finish() -> void:
	var result := await _replay_application_pair()
	if result.is_empty():
		return
	var pair: Array = result.pair
	var peers: Array = pair[0]
	var drivers := []
	for i in 2:
		pair[2][i].backend = null
		var driver: Node = auto_free(ReplayShopSession.new())
		add_child(driver)
		driver.set_process(false)
		driver.backend = peers[i]
		driver.set("_compared", true)
		driver.hold_replay_ending = false
		driver.platform_name = func(): return "Android"
		driver.current_scene = func(): return driver.test_current
		driver.scene_change = func(path: String, init: Callable): return _change_replay_scene(driver, path, init)
		driver.lobby.hosting = i == 0
		drivers.append(driver)
	pair[2] = drivers
	assert_bool(peers[0].apply_restored_replay_campaign()).is_true()
	peers[0].changed.connect(drivers[0]._backend_changed)
	assert_bool(drivers[0].begin_restored_replay_shop()).is_true()
	drivers[0].set_process(true)
	if not await _until_replay(func(): return drivers[0].test_current.idle, peers):
		return
	drivers[0].test_current._arcade_function()  # Existing original Start action, including lobby transition.
	if not await _until_replay(func(): return not peers[1].get("_replay_shop_early").is_empty(), peers):
		return
	assert_bool(peers[1].apply_restored_replay_campaign()).is_true()
	peers[1].changed.connect(drivers[1]._backend_changed)
	assert_bool(drivers[1].begin_restored_replay_shop()).is_true()
	drivers[1].set_process(true)
	if not await _until_replay(
		func():
			return (
				is_instance_valid(drivers[0].get("_replay_ending_scene"))
				and is_instance_valid(drivers[1].get("_replay_ending_scene"))
			),
		peers
	):
		return
	var owners := [drivers[0].test_current, drivers[1].test_current]
	assert_bool(drivers[0].begin_restored_replay_ending()).is_true()
	if not await _until_replay(func(): return not peers[1].get("_replay_ending_early").is_empty(), peers):
		return
	assert_dict(drivers[0].restored_replay_session_ending_checkpoint()).is_empty()
	owners[1].hold_entry = false
	var deadline := Time.get_ticks_msec() + 90000
	while Time.get_ticks_msec() < deadline:
		var final_page: int = owners[0].get("_script").screens.size()
		if (
			final_page > 0
			and owners[0].get("_page") == final_page
			and owners[0].get("_page_ready")
			and owners[1].get("_page") == final_page
			and owners[1].get("_page_ready")
		):
			break
		if owners[0].get("_page_ready") and owners[0].get("_page") < final_page:
			owners[0]._input(TyrianControls.key_event(KEY_ENTER))
		await get_tree().process_frame
	owners[0]._input(TyrianControls.key_event(KEY_ENTER))
	if not await _until_replay(func(): return owners[0].get("_local_finished") and owners[1].final_fade_entered, peers):
		return
	assert_dict(drivers[0].restored_replay_session_ending_checkpoint()).is_empty()
	assert_dict(drivers[1].restored_replay_session_ending_checkpoint()).is_empty()
	owners[1].hold_final = false
	if not await _until_replay(
		func():
			return (
				drivers[0].last_player_exit == "replay_ending_agreed"
				and drivers[1].last_player_exit == "replay_ending_agreed"
			),
		peers
	):
		return
	var checkpoint: Dictionary = drivers[0].restored_replay_session_ending_checkpoint()
	assert_dict(checkpoint).is_equal(drivers[1].restored_replay_session_ending_checkpoint())
	assert_bool(checkpoint.ending.effects.applied).is_false()
	# Native source prefix is intentionally unobserved in this fixture; completed views grant no effect authority.
	for peer in peers:
		assert_dict(peer.restored_replay_episode_run_context()).is_empty()
		assert_dict(peer.restored_replay_episode_effect_descriptor()).is_empty()
		assert_bool(peer.prepare_replay_episode_effect_comparison()).is_false()
		assert_dict(peer.replay_episode_effect_comparison_receipt()).is_empty()
		assert_bool(peer.prepare_replay_episode_profile()).is_false()
		assert_dict(peer.replay_episode_profile_receipt()).is_empty()
		assert_bool(peer.publish_replay_episode_profile("00".repeat(32))).is_false()
		assert_dict(peer.replay_episode_publication_checkpoint()).is_empty()
	checkpoint.ending.cash.clear()
	assert_int(drivers[0].restored_replay_session_ending_checkpoint().ending.cash.size()).is_equal(2)
	for i in 2:
		assert_bool(drivers[i].publish_replay_completion_metadata()).is_false()
		assert_dict(drivers[i].restored_replay_completion_checkpoint()).is_empty()
		assert_dict(drivers[i].restored_episode_ending_checkpoint()).is_empty()
		assert_object(peers[i].simulation_for_view()).is_null()
		assert_bool(drivers[i].can_ready()).is_false()
		assert_bool(peers[i].advance()).is_false()
	var generation: int = drivers[0].get("_progress_generation")
	drivers[0]._replay_ending_finished(owners[0].get_instance_id(), generation - 1)
	drivers[0]._end_replay_ending("stale_failure", owners[0].get_instance_id(), generation - 1)
	assert_str(drivers[0].last_player_exit).is_equal("replay_ending_agreed")
	owners[1]._input(TyrianControls.key_event(KEY_ESCAPE))
	var close_deadline := Time.get_ticks_msec() + 5000
	while is_instance_valid(drivers[1].backend) and Time.get_ticks_msec() < close_deadline:
		await get_tree().process_frame
	assert_object(drivers[1].backend).is_null()
	assert_dict(drivers[1].restored_replay_session_ending_checkpoint()).is_empty()
	assert_bool(owners[1].get("_released")).is_true()
	for driver in drivers:
		if is_instance_valid(driver.test_current) and driver.test_current.is_inside_tree():
			remove_child(driver.test_current)
	_clear_screen_pair(pair)

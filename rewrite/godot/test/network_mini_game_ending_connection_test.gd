## Real restored owner/session over ENet; source/clock boundary remains a fixture.
extends "res://test/network_mini_game_shop_connection_test.gd"

const ActualEndingOwner := preload("res://scripts/network_mini_game_ending_owner.gd")
const EndingData := preload("res://scripts/network_story_script.gd")
var _exercise_ending := false


class FastRestoredEnding:
	extends "res://scripts/network_mini_game_ending_owner.gd"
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


func before_test() -> void:
	super.before_test()
	_exercise_ending = false


func _new_return_session() -> Node:
	var driver := super._new_return_session()
	if _exercise_ending:
		driver.hold_ending_checkpoint = false
	return driver


func _change_owned_scene(driver: Node, path: String, initialize: Callable) -> Node:
	if path != driver.RESTORED_ENDING_SCENE:
		return super._change_owned_scene(driver, path, initialize)
	var scene: Node = auto_free(load(path).instantiate())
	assert_object(scene.get_script()).is_same(ActualEndingOwner)
	scene.set_script(FastRestoredEnding)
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


func test_restored_original_ending_agrees_saved_scores_waits_for_guest_entry_and_final_fade_without_profile_effects(
) -> void:
	_auto_shop_sessions = true
	_exercise_ending = true
	var pair := await _screen_pair(false, true)
	var peers: Array = pair[0]
	var drivers: Array = pair[2]
	await _until_mini(
		func():
			return drivers[0].test_current.scene_file_path == drivers[0].ARCADE_SCENE and drivers[0].test_current.idle
	)
	assert_bool(drivers[0].start_continuation_from_arcade()).is_true()
	await _until_mini(func(): return not peers[1].get("_restored_shop_early").is_empty())
	drivers[1].release_route()
	await _until_mini(
		func():
			return (
				drivers[0].test_current.scene_file_path == drivers[0].RESTORED_ENDING_SCENE
				and drivers[1].test_current.scene_file_path == drivers[1].RESTORED_ENDING_SCENE
			)
	)
	var owners := [drivers[0].test_current, drivers[1].test_current]
	await _until_mini(func(): return not peers[1].get("_restored_ending_early").is_empty())
	assert_int(peers[0].restored_ending_committed_page()).is_equal(0)
	assert_dict(peers[0].restored_episode_effect_descriptor()).is_empty()
	assert_dict(drivers[0].restored_episode_ending_checkpoint()).is_empty()
	owners[1].hold_entry = false
	var deadline := Time.get_ticks_msec() + 90000
	while Time.get_ticks_msec() < deadline:
		var final_page: int = owners[0].get("_script").screens.size()
		if (
			owners[0].get("_page") == final_page
			and owners[0].get("_page_ready")
			and owners[1].get("_page") == final_page
			and owners[1].get("_page_ready")
		):
			break
		if owners[0].get("_page_ready") and owners[0].get("_page") < final_page:
			owners[0]._input(TyrianControls.key_event(KEY_ENTER))
		await get_tree().process_frame
	assert_str(peers[0].error).is_empty()
	assert_str(peers[1].error).is_empty()
	assert_bool(owners[0].get("_page_ready")).is_true()
	assert_bool(owners[1].get("_page_ready")).is_true()
	var final_page: int = owners[0].get("_script").screens.size()
	assert_int(owners[0].get("_page")).is_equal(final_page)
	var descriptor: Dictionary = peers[0].restored_episode_ending_for_view()
	assert_array(descriptor.script.episode_score.cash).is_equal(peers[0].mini_game_campaign_state().cash)
	assert_int(owners[0].vga.image(0).save_png("res://../../build/restored-episode-score-hint.png")).is_equal(OK)
	assert_bool(peers[1].request_restored_ending_advance(final_page, owners[1].page_digest(final_page))).is_false()
	assert_int(peers[0].restored_ending_committed_page()).is_equal(final_page - 1)
	owners[0]._input(TyrianControls.key_event(KEY_ENTER))
	await _until_mini(func(): return owners[0].get("_local_finished") and owners[1].final_fade_entered)
	assert_dict(drivers[0].restored_episode_ending_checkpoint()).is_empty()
	assert_dict(drivers[1].restored_episode_ending_checkpoint()).is_empty()
	owners[1].hold_final = false
	await _until_mini(
		func():
			return (
				not drivers[0].restored_episode_ending_checkpoint().is_empty()
				and not drivers[1].restored_episode_ending_checkpoint().is_empty()
			)
	)
	var checkpoint: Dictionary = drivers[0].restored_episode_ending_checkpoint()
	assert_dict(checkpoint).is_equal(drivers[1].restored_episode_ending_checkpoint())
	assert_bool(checkpoint.effects_applied).is_false()
	assert_bool(checkpoint.plan.effects.applied).is_false()
	assert_bool(EndingData.valid_receipt(checkpoint.receipt, descriptor.script, checkpoint.plan.digest)).is_true()
	for i in 2:
		assert_bool(peers[i].prepare_restored_episode_ending(descriptor.background)).is_true()
		assert_dict(peers[i].restored_episode_ending_receipt()).is_equal(checkpoint.receipt)
		assert_bool(drivers[i].ending_checkpoint()).is_false()
		assert_str(drivers[i].last_player_exit).is_equal("restored_episode_ending_agreed")
		assert_object(peers[i].simulation_for_view()).is_null()
		assert_bool(peers[i].advance()).is_false()
		# The fixture changes the source terminal without observing its prefix.
		# Finishing screens must never turn that fixture into achievement evidence.
		assert_dict(peers[i].restored_episode_run_context()).is_empty()
		assert_dict(peers[i].restored_episode_effect_descriptor()).is_empty()
		assert_bool(peers[i].prepare_restored_episode_effect_comparison()).is_false()
		assert_dict(peers[i].restored_episode_effect_comparison_receipt()).is_empty()
		assert_bool(peers[i].prepare_restored_episode_effects()).is_false()
		assert_dict(peers[i].restored_episode_effect_receipt()).is_empty()
	# Copy isolation and original guest Back cleanup at the held finish.
	checkpoint.plan.cash[0] = "0000000000000000"
	assert_dict(drivers[0].restored_episode_ending_checkpoint()).is_equal(
		drivers[1].restored_episode_ending_checkpoint()
	)
	owners[1]._input(TyrianControls.key_event(KEY_ESCAPE))
	await _until_mini(func(): return not is_instance_valid(drivers[1].backend))
	assert_dict(drivers[1].restored_episode_ending_checkpoint()).is_empty()
	for driver in drivers:
		if is_instance_valid(driver.test_current) and driver.test_current.is_inside_tree():
			remove_child(driver.test_current)
	_clear_screen_pair(pair)

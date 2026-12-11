## Actual original post-shop scene/ORT1 and earned ORK1; prior session/campaign contracts supplied.
extends "res://test/network_mini_game_replay_after_shop_story_test.gd"

const AfterSceneSession := preload("res://scripts/network_session.gd")
const AfterReference := preload("res://test/network_story_view_test.gd")
var _after_drivers: Array[Node] = []


class AfterPrior:
	extends Node2D
	var _handoff := false


class AfterDriver:
	extends "res://scripts/network_session.gd"
	var test_current: Node
	var supplied_shop := {}
	var entries := 0
	var fail_scene := false

	func replay_session_episode_shop_checkpoint() -> Dictionary:
		return supplied_shop.duplicate(true) if test_current is AfterPrior and not test_current._handoff else {}


class HeldReplayAfter:
	extends "res://scripts/network_mini_game_replay_after_shop_story_owner.gd"
	var hold_final := false
	var fading := false

	func fade_black(steps: int, surf := VGA_SCREEN) -> void:
		if not _entry_active:
			fading = true
			while hold_final and _live():
				await get_tree().process_frame
		await super.fade_black(steps, surf)


func _profile_wait(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 60000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func after_test() -> void:
	for driver in _after_drivers:
		if is_instance_valid(driver):
			driver.stop()
	_after_drivers.clear()
	await get_tree().process_frame
	await super.after_test()


func _change_after_scene(path: String, initialize: Callable, driver: Node) -> Node:
	if path == AfterSceneSession.REPLAY_AFTER_SHOP_STORY_SCENE and driver.fail_scene:
		return null
	var scene: Node = (
		load(path).instantiate() if path == AfterSceneSession.REPLAY_AFTER_SHOP_STORY_SCENE else Node2D.new()
	)
	if path == AfterSceneSession.REPLAY_AFTER_SHOP_STORY_SCENE and driver.backend.player_for_view() == 2:
		scene.set_script(HeldReplayAfter)
		scene.hold_final = true
	auto_free(scene)
	if initialize.is_valid() and not initialize.call(scene):
		scene.free()
		return null
	if is_instance_valid(driver.test_current) and driver.test_current.is_inside_tree():
		remove_child(driver.test_current)
	driver.test_current = scene
	if path == AfterSceneSession.REPLAY_AFTER_SHOP_STORY_SCENE:
		driver.entries += 1
	add_child(scene)
	return scene


func _after_session(peer: Node) -> Node:
	var driver: Node = auto_free(AfterDriver.new())
	add_child(driver)
	driver.set_process(false)
	_after_drivers.append(driver)
	driver.backend = peer
	driver.continuing = true
	driver.platform_name = func(): return "Android"
	driver.current_scene = func(): return driver.test_current
	driver.scene_change = _change_after_scene.bind(driver)
	var source: Dictionary = peer.replay_episode_shop_agreement_source()
	var value := {
		"domain": "replay_session_episode_shop",
		"binding": {"source": AfterSceneSession.replay_episode_shop_source_identity(source)},
		"menu": peer.replay_episode_shop_menu(),
		"choice": peer.replay_episode_shop_start_result(),
		"receipt": peer.replay_episode_shop_start_checkpoint(),
		"held": true
	}
	value["digest"] = AfterFlow.Data.digest(value)
	assert_bool(AfterSceneSession.session_checkpoint_sealed(value)).is_true()
	driver.supplied_shop = value.duplicate(true)
	driver.set(
		"_replay_episode_shop_binding",
		{
			"backend": peer.get_instance_id(),
			"generation": driver.get("_progress_generation"),
			"source": source.duplicate(true)
		}
	)
	driver.set("_replay_episode_shop_menu", value.menu.duplicate(true))
	driver.set("_replay_episode_shop_checkpoint", value.duplicate(true))
	var prior: Node = auto_free(AfterPrior.new())
	driver.test_current = prior
	prior.scene_file_path = AfterSceneSession.LOBBY_SCENE
	add_child(prior)
	peer.changed.connect(driver._backend_changed)
	return driver


func test_original_post_shop_view_pixels_background_host_input_and_both_actual_fades() -> void:
	var peers := await _after_story_connections(true)
	var old_red: bool = AfterReference.Story.warning_red
	var old_bank: bool = AfterReference.Story.use_last_bank
	var reference := AfterReference.Reference.new()
	auto_free(reference)
	add_child(reference)
	reference.vga.clear(0, 0)
	reference.vga.load_palette(0)
	reference.vga.set_palette(0, 255)
	await reference._screen("]W  10[", PackedStringArray(["AFTER SHOP"]))
	var pixels: PackedByteArray = reference.vga.indices(0)
	var rgba: PackedByteArray = reference.vga.image(0).get_data()
	AfterReference.Story.warning_red = old_red
	AfterReference.Story.use_last_bank = old_bank
	var drivers := [_after_session(peers[0]), _after_session(peers[1])]
	var prior := [drivers[0].test_current, drivers[1].test_current]
	# VGA is shared in-process; compare original host pixels before guest prompt rendering.
	assert_bool(drivers[0].begin_replay_after_shop_story()).is_true()
	assert_bool(prior[0]._handoff).is_true()
	var host: Node = drivers[0].test_current
	await _profile_wait(func(): return host.get("_page_ready"))
	assert_object(host.get_script()).is_same(AfterSceneSession.ReplayAfterShopStoryOwner)
	assert_bool(host.vga.indices(0) == pixels).is_true()
	assert_bool(host.vga.image(0).get_data() == rgba).is_true()
	assert_bool(drivers[1].begin_replay_after_shop_story()).is_true()
	assert_bool(prior[1]._handoff).is_true()
	var guest: Node = drivers[1].test_current
	await _profile_wait(func(): return guest.get("_page_ready"))
	var descriptor: Dictionary = peers[0].replay_after_shop_story_for_view()
	assert_dict(descriptor).is_equal(peers[1].replay_after_shop_story_for_view())
	assert_str(descriptor.background).is_not_equal(STORY_BACKGROUND)
	guest._input(TyrianControls.key_event(KEY_SPACE))
	await get_tree().process_frame
	assert_bool(guest.get("_requested")).is_false()
	host._input(TyrianControls.key_event(KEY_SPACE))
	await _profile_wait(func(): return guest.fading and host.get("_page") == 2)
	for driver in drivers:
		assert_dict(driver.replay_session_after_shop_story_checkpoint()).is_empty()
	guest.hold_final = false
	await _profile_wait(
		func():
			return (
				not drivers[0].get("_replay_after_shop_story_checkpoint").is_empty()
				and not drivers[1].get("_replay_after_shop_story_checkpoint").is_empty()
			)
	)
	for i in 2:
		var held: Dictionary = drivers[i].replay_session_after_shop_story_checkpoint()
		assert_dict(held).is_not_empty()
		assert_bool(AfterSceneSession.session_checkpoint_sealed(held)).is_true()
		if held.is_empty():
			return
		assert_str(held.route.stage).is_equal("level")
		assert_dict(held.route.request).is_empty()
		assert_dict(held.receipt).is_equal(peers[i].replay_after_shop_story_receipt())
		assert_bool(held.receipt.context.warning_red).is_true()
		held.route.settings.clear()
		assert_dict(drivers[i].replay_session_after_shop_story_checkpoint().route.settings).is_not_empty()
		assert_bool(drivers[i].begin_replay_after_shop_story()).is_true()
		assert_int(drivers[i].entries).is_equal(1)
		assert_int(peers[i].seed_draws).is_equal(0)
		assert_object(peers[i].simulation_for_view()).is_null()
	var generation: int = drivers[0].get("_progress_generation")
	drivers[0].set("_progress_generation", generation + 1)
	assert_dict(drivers[0].replay_session_after_shop_story_checkpoint()).is_empty()
	drivers[0].set("_progress_generation", generation)
	drivers[0].test_current = auto_free(Node2D.new())
	assert_dict(drivers[0].replay_session_after_shop_story_checkpoint()).is_empty()
	drivers[0].test_current = host
	peers[0].set("_story_context", {"warning_red": true, "use_last_bank": false})
	assert_dict(drivers[0].replay_session_after_shop_story_checkpoint()).is_not_empty()


func test_post_shop_story_stale_callbacks_and_source_replacement_release_owner() -> void:
	var peers := await _after_story_connections(true)
	var driver := _after_session(peers[0])
	assert_bool(driver.begin_replay_after_shop_story()).is_true()
	var owner: Node = driver.test_current
	var generation: int = driver.get("_progress_generation")
	driver._replay_after_shop_story_finished(owner.get_instance_id(), generation - 1)
	driver._end_replay_after_shop_story("stale", owner.get_instance_id() + 1, generation, peers[0].get_instance_id())
	driver._end_replay_after_shop_story("stale", owner.get_instance_id(), generation - 1, peers[0].get_instance_id())
	driver._end_replay_after_shop_story("stale", owner.get_instance_id(), generation, peers[0].get_instance_id() + 1)
	assert_object(driver.test_current).is_same(owner)
	assert_dict(driver.replay_session_after_shop_story_checkpoint()).is_empty()
	peers[0].source_available = false
	peers[0].changed.emit()
	await _profile_wait(func(): return driver.backend == null)
	assert_bool(owner.get("_released")).is_true()
	assert_dict(driver.get("_replay_after_shop_story_binding")).is_empty()
	driver._replay_after_shop_story_finished(owner.get_instance_id(), generation)
	assert_dict(driver.replay_session_after_shop_story_checkpoint()).is_empty()


func test_missing_or_mismatched_shop_checkpoint_and_factory_failure_do_not_load() -> void:
	var peers := await _after_story_connections()
	var driver := _after_session(peers[0])
	var prior: Node = driver.test_current
	var backup: Dictionary = driver.supplied_shop.duplicate(true)
	driver.supplied_shop.clear()
	assert_bool(driver.begin_replay_after_shop_story()).is_false()
	assert_bool(prior._handoff).is_false()
	driver.supplied_shop = backup.duplicate(true)
	driver.supplied_shop.receipt.clear()
	assert_bool(driver.begin_replay_after_shop_story()).is_false()
	assert_bool(prior._handoff).is_false()
	driver.supplied_shop = backup.duplicate(true)
	driver.selecting_options = true
	assert_bool(driver.begin_replay_after_shop_story()).is_false()
	driver.selecting_options = false
	driver.platform_name = func(): return "Windows"
	assert_bool(driver.begin_replay_after_shop_story()).is_false()
	driver.platform_name = func(): return "Android"
	driver.fail_scene = true
	assert_bool(driver.begin_replay_after_shop_story()).is_false()
	assert_str(driver.last_player_exit).is_equal("replay_after_shop_story_scene_failed")
	assert_object(driver.get("_replay_after_shop_story_scene")).is_null()
	assert_dict(driver.get("_replay_after_shop_story_binding")).is_empty()


func test_focus_during_final_fade_and_guest_back_clear_both_sessions() -> void:
	for focus in [true, false]:
		var peers := await _after_story_connections()
		var drivers := [_after_session(peers[0]), _after_session(peers[1])]
		for driver in drivers:
			assert_bool(driver.begin_replay_after_shop_story()).is_true()
			driver.set_process(true)
		var host: Node = drivers[0].test_current
		var guest: Node = drivers[1].test_current
		await _profile_wait(func(): return host.get("_page_ready") and guest.get("_page_ready"))
		if focus:
			host._input(TyrianControls.key_event(KEY_SPACE))
			await _profile_wait(func(): return guest.fading)
			drivers[1]._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		else:
			guest._input(TyrianControls.key_event(KEY_ESCAPE))
		await _profile_wait(func(): return drivers[1].backend == null and drivers[0].backend == null)
		assert_bool(guest.get("_released")).is_true()
		for driver in drivers:
			assert_dict(driver.get("_replay_after_shop_story_binding")).is_empty()
			assert_dict(driver.get("_replay_after_shop_story_checkpoint")).is_empty()

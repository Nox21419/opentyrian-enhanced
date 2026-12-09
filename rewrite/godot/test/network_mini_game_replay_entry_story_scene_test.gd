## Actual original entry scene/ORI1; prior announcement/session and native script contracts controlled.
extends "res://test/network_mini_game_replay_entry_story_test.gd"

const EntrySceneSession := preload("res://scripts/network_session.gd")
const EntryReference := preload("res://test/network_story_view_test.gd")
var _entry_drivers: Array[Node] = []


class EntryPrior:
	extends Node2D
	var released := false

	func release() -> void:
		released = true


class EntryDriver:
	extends "res://scripts/network_session.gd"
	var test_current: Node
	var supplied_announcement := {}
	var entries := 0
	var fail_scene := false

	func replay_session_announcement_checkpoint() -> Dictionary:
		return supplied_announcement.duplicate(true) if test_current is EntryPrior and not test_current.released else {}


class HeldReplayEntry:
	extends "res://scripts/network_mini_game_replay_entry_story_owner.gd"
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
	for driver in _entry_drivers:
		if is_instance_valid(driver):
			driver.stop()
	_entry_drivers.clear()
	await get_tree().process_frame
	await super.after_test()


func _change_entry_scene(path: String, initialize: Callable, driver: Node) -> Node:
	if path == EntrySceneSession.REPLAY_ENTRY_STORY_SCENE and driver.fail_scene:
		return null
	var scene: Node = load(path).instantiate() if path == EntrySceneSession.REPLAY_ENTRY_STORY_SCENE else Node2D.new()
	if path == EntrySceneSession.REPLAY_ENTRY_STORY_SCENE and driver.backend.player_for_view() == 2:
		scene.set_script(HeldReplayEntry)
		scene.hold_final = true
	auto_free(scene)
	if initialize.is_valid() and not initialize.call(scene):
		scene.free()
		return null
	if is_instance_valid(driver.test_current) and driver.test_current.is_inside_tree():
		remove_child(driver.test_current)
	driver.test_current = scene
	if path == EntrySceneSession.REPLAY_ENTRY_STORY_SCENE:
		driver.entries += 1
	add_child(scene)
	return scene


func _entry_session(peer: Node) -> Node:
	var driver: Node = auto_free(EntryDriver.new())
	add_child(driver)
	driver.set_process(false)
	_entry_drivers.append(driver)
	driver.backend = peer
	driver.continuing = true
	driver.platform_name = func(): return "Android"
	driver.current_scene = func(): return driver.test_current
	driver.scene_change = _change_entry_scene.bind(driver)
	var value := {
		"domain": "replay_session_announcement",
		"plan": peer.owned_source.plan.duplicate(true),
		"receipt": peer.owned_announcement.duplicate(true),
		"held": true
	}
	value["digest"] = ReplayStoryFlow.Data.digest(value)
	driver.supplied_announcement = value
	var prior: Node = auto_free(EntryPrior.new())
	driver.test_current = prior
	driver.set("_replay_announcement_scene", prior)
	add_child(prior)
	peer.changed.connect(driver._backend_changed)
	return driver


func test_original_entry_view_pixels_background_host_input_and_both_actual_fades() -> void:
	var peers := await _story_connections()
	var old_red: bool = EntryReference.Story.warning_red
	var old_bank: bool = EntryReference.Story.use_last_bank
	var reference := EntryReference.Reference.new()
	auto_free(reference)
	add_child(reference)
	reference.vga.clear(0, 0)
	reference.vga.load_palette(0)
	reference.vga.set_palette(0, 255)
	await reference._screen("]W  10[", PackedStringArray(["ENTRY"]))
	var pixels: PackedByteArray = reference.vga.indices(0)
	var rgba: PackedByteArray = reference.vga.image(0).get_data()
	EntryReference.Story.warning_red = old_red
	EntryReference.Story.use_last_bank = old_bank
	var drivers := [_entry_session(peers[0]), _entry_session(peers[1])]
	var prior := [drivers[0].test_current, drivers[1].test_current]
	# VGA is shared in-process; compare original host pixels before guest prompt rendering.
	assert_bool(drivers[0].begin_replay_entry_story()).is_true()
	assert_bool(prior[0].released).is_true()
	var host: Node = drivers[0].test_current
	await _profile_wait(func(): return host.get("_page_ready"))
	assert_object(host.get_script()).is_same(EntrySceneSession.ReplayEntryStoryOwner)
	assert_bool(host.vga.indices(0) == pixels).is_true()
	assert_bool(host.vga.image(0).get_data() == rgba).is_true()
	assert_bool(drivers[1].begin_replay_entry_story()).is_true()
	assert_bool(prior[1].released).is_true()
	var guest: Node = drivers[1].test_current
	await _profile_wait(func(): return guest.get("_page_ready"))
	var descriptor: Dictionary = peers[0].replay_entry_story_for_view()
	assert_dict(descriptor).is_equal(peers[1].replay_entry_story_for_view())
	assert_str(descriptor.background).is_not_equal(STORY_BACKGROUND)
	guest._input(TyrianControls.key_event(KEY_SPACE))
	await get_tree().process_frame
	assert_bool(guest.get("_requested")).is_false()
	host._input(TyrianControls.key_event(KEY_SPACE))
	await _profile_wait(func(): return guest.fading and host.get("_page") == 2)
	for driver in drivers:
		assert_dict(driver.replay_session_entry_story_checkpoint()).is_empty()
	guest.hold_final = false
	await _profile_wait(
		func():
			return (
				not drivers[0].get("_replay_entry_story_checkpoint").is_empty()
				and not drivers[1].get("_replay_entry_story_checkpoint").is_empty()
			)
	)
	for i in 2:
		var held: Dictionary = drivers[i].replay_session_entry_story_checkpoint()
		assert_dict(held).is_not_empty()
		if held.is_empty():
			return
		assert_str(held.route.stage).is_equal("shop")
		assert_dict(held.route.request).is_empty()
		assert_dict(held.receipt).is_equal(peers[i].replay_entry_story_receipt())
		assert_bool(held.receipt.context.warning_red).is_true()
		held.route.settings.clear()
		assert_dict(drivers[i].replay_session_entry_story_checkpoint().route.settings).is_not_empty()
		assert_bool(drivers[i].begin_replay_entry_story()).is_true()
		assert_int(drivers[i].entries).is_equal(1)
		assert_int(peers[i].seed_draws).is_equal(0)
		assert_dict(peers[i].get("_mini_campaign_state")).is_empty()
	var generation: int = drivers[0].get("_progress_generation")
	drivers[0].set("_progress_generation", generation + 1)
	assert_dict(drivers[0].replay_session_entry_story_checkpoint()).is_empty()
	drivers[0].set("_progress_generation", generation)
	drivers[0].test_current = auto_free(Node2D.new())
	assert_dict(drivers[0].replay_session_entry_story_checkpoint()).is_empty()
	drivers[0].test_current = host
	peers[0].set("_story_context", {"warning_red": true, "use_last_bank": false})
	assert_dict(drivers[0].replay_session_entry_story_checkpoint()).is_empty()


func test_entry_story_stale_callbacks_and_source_replacement_release_owner() -> void:
	var peers := await _story_connections()
	var driver := _entry_session(peers[0])
	assert_bool(driver.begin_replay_entry_story()).is_true()
	var owner: Node = driver.test_current
	var generation: int = driver.get("_progress_generation")
	driver._replay_entry_story_finished(owner.get_instance_id(), generation - 1)
	driver._end_replay_entry_story("stale", owner.get_instance_id() + 1, generation, peers[0].get_instance_id())
	driver._end_replay_entry_story("stale", owner.get_instance_id(), generation - 1, peers[0].get_instance_id())
	driver._end_replay_entry_story("stale", owner.get_instance_id(), generation, peers[0].get_instance_id() + 1)
	assert_object(driver.test_current).is_same(owner)
	assert_dict(driver.replay_session_entry_story_checkpoint()).is_empty()
	peers[0].source_available = false
	peers[0].changed.emit()
	await _profile_wait(func(): return driver.backend == null)
	assert_bool(owner.get("_released")).is_true()
	assert_dict(driver.get("_replay_entry_story_binding")).is_empty()
	driver._replay_entry_story_finished(owner.get_instance_id(), generation)
	assert_dict(driver.replay_session_entry_story_checkpoint()).is_empty()


func test_no_story_blocked_missing_prerequisite_and_factory_failure_do_not_load() -> void:
	var peers := await _story_connections()
	var driver := _entry_session(peers[0])
	var prior: Node = driver.test_current
	var checkpoint: Dictionary = driver.supplied_announcement.duplicate(true)
	driver.supplied_announcement.clear()
	assert_bool(driver.begin_replay_entry_story()).is_false()
	assert_bool(prior.released).is_false()
	driver.supplied_announcement = checkpoint.duplicate(true)
	var source: Dictionary = peers[0].owned_source.duplicate(true)
	var oracle: RefCounted = peers[0].oracle
	for autosave in [false, true]:
		var fixture := _with_entry_script(source, {"stop": "shop", "screens": [], "autosave": autosave})
		peers[0].owned_source = fixture[0]
		peers[0].oracle = fixture[1]
		peers[0].owned_announcement = _entry_announcement(fixture[0])
		driver.supplied_announcement.plan = fixture[0].plan.duplicate(true)
		driver.supplied_announcement.receipt = peers[0].owned_announcement.duplicate(true)
		_reseal_score(driver.supplied_announcement)
		assert_bool(driver.begin_replay_entry_story()).is_false()
		assert_bool(prior.released).is_false()
	peers[0].owned_source = source
	peers[0].oracle = oracle
	peers[0].owned_announcement = checkpoint.receipt.duplicate(true)
	driver.supplied_announcement = checkpoint.duplicate(true)
	driver.fail_scene = true
	assert_bool(driver.begin_replay_entry_story()).is_false()
	assert_str(driver.last_player_exit).is_equal("replay_entry_story_scene_failed")
	assert_object(driver.get("_replay_entry_story_scene")).is_null()
	assert_dict(driver.get("_replay_entry_story_binding")).is_empty()


func test_focus_during_final_fade_and_guest_back_clear_both_sessions() -> void:
	var contracts := _entry_story_models()
	for focus in [true, false]:
		var peers := await _story_connections(contracts)
		var drivers := [_entry_session(peers[0]), _entry_session(peers[1])]
		for driver in drivers:
			assert_bool(driver.begin_replay_entry_story()).is_true()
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
			assert_dict(driver.get("_replay_entry_story_binding")).is_empty()
			assert_dict(driver.get("_replay_entry_story_checkpoint")).is_empty()

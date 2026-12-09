## Actual ENet/original announcement scene; held prior-session contract is supplied explicitly.
extends "res://test/network_mini_game_replay_announcement_test.gd"

const SceneSession := preload("res://scripts/network_session.gd")
const OriginalFixture := preload("res://test/network_episode_announcement_test.gd")
var _ann_drivers: Array[Node] = []


class HeldAnnouncement:
	extends "res://scripts/network_mini_game_replay_announcement_owner.gd"
	var hold_final := false
	var fading := false

	func fade_black(steps: int, surf := VGA_SCREEN) -> void:
		fading = true
		while hold_final and _live():
			await get_tree().process_frame
		await super.fade_black(steps, surf)


class PriorOwner:
	extends Node2D
	var released := false

	func release() -> void:
		released = true


class AnnSession:
	extends "res://scripts/network_session.gd"
	var test_current: Node
	var supplied_plan := {}
	var announcement_entries := 0
	var fail_scene := false

	func replay_session_next_episode_checkpoint() -> Dictionary:
		return supplied_plan.duplicate(true) if test_current is PriorOwner and not test_current.released else {}


func _profile_wait(condition: Callable) -> void:
	# Native/provenance validation can exceed the inherited ten-second fixture wait.
	# Production agreement deadlines remain unchanged.
	var deadline := Time.get_ticks_msec() + 60000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func after_test() -> void:
	for driver in _ann_drivers:
		if is_instance_valid(driver):
			driver.stop()
	_ann_drivers.clear()
	await get_tree().process_frame
	await super.after_test()


func _change_announcement_scene(path: String, initialize: Callable, driver: Node) -> Node:
	if path == SceneSession.REPLAY_ANNOUNCEMENT_SCENE and driver.fail_scene:
		return null
	var scene: Node = load(path).instantiate() if path == SceneSession.REPLAY_ANNOUNCEMENT_SCENE else Node2D.new()
	if path == SceneSession.REPLAY_ANNOUNCEMENT_SCENE and driver.backend.player_for_view() == 2:
		scene.set_script(HeldAnnouncement)
		scene.hold_final = true
	auto_free(scene)
	if initialize.is_valid() and not initialize.call(scene):
		scene.free()
		return null
	if is_instance_valid(driver.test_current) and driver.test_current.is_inside_tree():
		remove_child(driver.test_current)
	driver.test_current = scene
	if path == SceneSession.REPLAY_ANNOUNCEMENT_SCENE:
		driver.announcement_entries += 1
	add_child(scene)
	return scene


func _announcement_session(peer: Node) -> Node:
	var driver: Node = auto_free(AnnSession.new())
	add_child(driver)
	driver.set_process(false)
	_ann_drivers.append(driver)
	driver.backend = peer
	driver.continuing = true
	driver.platform_name = func(): return "Android"
	driver.current_scene = func(): return driver.test_current
	driver.scene_change = _change_announcement_scene.bind(driver)
	var value := {
		"domain": "replay_session_next_episode",
		"plan": peer.replay_next_episode_result(),
		"agreement": peer.replay_next_episode_checkpoint(),
		"held": true
	}
	value["digest"] = ReplayAnnFlow.Data.digest(value)
	driver.supplied_plan = value
	var prior: Node = auto_free(PriorOwner.new())
	driver.test_current = prior
	driver.set("_replay_high_score_scene", prior)
	add_child(prior)
	peer.changed.connect(driver._backend_changed)
	return driver


func test_original_replay_announcement_session_pixels_input_and_both_actual_fades() -> void:
	var peers := await _announcement_connections()
	var drivers := [_announcement_session(peers[0]), _announcement_session(peers[1])]
	var old := [drivers[0].test_current, drivers[1].test_current]
	var files := [
		FileAccess.get_sha256(peers[0].profile_path),
		FileAccess.get_sha256(peers[1].profile_path),
		FileAccess.get_sha256(peers[0].score_path),
		FileAccess.get_sha256(peers[1].score_path)
	]
	for i in 2:
		assert_bool(drivers[i].begin_replay_announcement()).is_true()
		assert_bool(old[i].released).is_true()
	var host: Node = drivers[0].test_current
	var guest: Node = drivers[1].test_current
	await _profile_wait(func(): return host.get("_page_ready") and guest.get("_page_ready"))
	assert_object(host.get_script()).is_same(SceneSession.ReplayAnnouncementOwner)
	var original := OriginalFixture.OriginalAnnouncement.new()
	auto_free(original)
	add_child(original)
	await original._next_episode_announcement(peers[0].replay_next_episode_result().settings.episode)
	assert_bool(host.vga.indices(0) == original.vga.indices(0)).is_true()
	assert_bool(host.vga.image(0).get_data() == original.vga.image(0).get_data()).is_true()
	assert_bool(guest.vga.indices(0) == original.vga.indices(0)).is_true()
	guest._input(TyrianControls.key_event(KEY_SPACE))
	await get_tree().process_frame
	assert_bool(guest.get("_requested")).is_false()
	host._input(TyrianControls.key_event(KEY_SPACE))
	await _profile_wait(func(): return guest.fading and host.get("_finished_here"))
	for driver in drivers:
		assert_dict(driver.replay_session_announcement_checkpoint()).is_empty()
	guest.hold_final = false
	await _profile_wait(
		func():
			return (
				not drivers[0].get("_replay_announcement_checkpoint").is_empty()
				and not drivers[1].get("_replay_announcement_checkpoint").is_empty()
			)
	)
	for i in 2:
		var receipt: Dictionary = drivers[i].replay_session_announcement_checkpoint()
		assert_dict(receipt).is_not_empty()
		if receipt.is_empty():
			return
		assert_bool(receipt.held).is_true()
		assert_dict(receipt.receipt).is_equal(peers[i].replay_announcement_receipt())
		receipt.plan.settings.clear()
		assert_dict(drivers[i].replay_session_announcement_checkpoint().plan.settings).is_not_empty()
		assert_bool(drivers[i].begin_replay_announcement()).is_true()
		assert_int(drivers[i].announcement_entries).is_equal(1)
		assert_int(peers[i].seed_draws).is_equal(1 if i == 0 else 0)
		assert_dict(peers[i].get("_mini_campaign_state")).is_empty()
	(
		assert_array(
			[
				FileAccess.get_sha256(peers[0].profile_path),
				FileAccess.get_sha256(peers[1].profile_path),
				FileAccess.get_sha256(peers[0].score_path),
				FileAccess.get_sha256(peers[1].score_path)
			]
		)
		. is_equal(files)
	)

	var generation: int = drivers[0].get("_progress_generation")
	drivers[0].set("_progress_generation", generation + 1)
	assert_dict(drivers[0].replay_session_announcement_checkpoint()).is_empty()
	drivers[0].set("_progress_generation", generation)
	drivers[0].test_current = auto_free(Node2D.new())
	assert_dict(drivers[0].replay_session_announcement_checkpoint()).is_empty()
	drivers[0].test_current = host
	drivers[0].backend = peers[1]
	assert_dict(drivers[0].replay_session_announcement_checkpoint()).is_empty()
	drivers[0].backend = peers[0]


func test_announcement_session_prerequisite_failure_stale_callbacks_source_and_stop() -> void:
	var peers := await _announcement_connections()
	var driver := _announcement_session(peers[0])
	var prior: Node = driver.test_current
	var saved: Dictionary = driver.supplied_plan.duplicate(true)
	driver.supplied_plan.clear()
	assert_bool(driver.begin_replay_announcement()).is_false()
	assert_bool(prior.released).is_false()
	driver.supplied_plan = saved
	assert_bool(driver.begin_replay_announcement()).is_true()
	var owner: Node = driver.test_current
	var generation: int = driver.get("_progress_generation")
	driver._replay_announcement_finished(owner.get_instance_id(), generation - 1)
	driver._end_replay_announcement("stale", owner.get_instance_id() + 1, generation, peers[0].get_instance_id())
	driver._end_replay_announcement("stale", owner.get_instance_id(), generation - 1, peers[0].get_instance_id())
	driver._end_replay_announcement("stale", owner.get_instance_id(), generation, peers[0].get_instance_id() + 1)
	assert_object(driver.test_current).is_same(owner)
	assert_dict(driver.replay_session_announcement_checkpoint()).is_empty()
	peers[0].reward_available = false
	peers[0].changed.emit()
	await _profile_wait(func(): return driver.backend == null)
	assert_bool(owner.get("_released")).is_true()
	assert_dict(driver.get("_replay_announcement_binding")).is_empty()
	assert_dict(driver.get("_replay_announcement_checkpoint")).is_empty()
	driver._replay_announcement_finished(owner.get_instance_id(), generation)
	assert_dict(driver.replay_session_announcement_checkpoint()).is_empty()


func test_announcement_scene_factory_failure_and_focus_release_owner() -> void:
	var peers := await _announcement_connections()
	var driver := _announcement_session(peers[0])
	driver.fail_scene = true
	assert_bool(driver.begin_replay_announcement()).is_false()
	assert_str(driver.last_player_exit).is_equal("replay_announcement_scene_failed")
	assert_object(driver.get("_replay_announcement_scene")).is_null()
	for peer in peers:
		if is_instance_valid(peer):
			peer.stop()
	peers = await _announcement_connections()
	driver = _announcement_session(peers[0])
	assert_bool(driver.begin_replay_announcement()).is_true()
	var owner: Node = driver.test_current
	await _profile_wait(func(): return owner.get("_page_ready"))
	driver._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _profile_wait(func(): return driver.backend == null)
	assert_bool(owner.get("_released")).is_true()
	assert_dict(driver.get("_replay_announcement_binding")).is_empty()


func test_guest_back_and_disconnect_release_original_announcement_owner() -> void:
	var peers := await _announcement_connections()
	if not peers[0].running() or not peers[1].running():
		return
	var drivers := [_announcement_session(peers[0]), _announcement_session(peers[1])]
	for driver in drivers:
		assert_bool(driver.begin_replay_announcement()).is_true()
		driver.set_process(true)
	var guest: Node = drivers[1].test_current
	await _profile_wait(func(): return guest.get("_page_ready"))
	guest._input(TyrianControls.key_event(KEY_ESCAPE))
	await _profile_wait(func(): return drivers[1].backend == null)
	assert_bool(guest.get("_released")).is_true()
	await _profile_wait(func(): return drivers[0].backend == null)
	assert_dict(drivers[0].get("_replay_announcement_binding")).is_empty()

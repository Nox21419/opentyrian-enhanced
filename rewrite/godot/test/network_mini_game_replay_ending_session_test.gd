## Direct-ending session contract using native-derived descriptors and controlled scene/receipt authority.
extends "res://test/network_mini_game_replay_ending_test.gd"

const ReplaySession := preload("res://scripts/network_session.gd")
const SessionStoryData := preload("res://scripts/network_story_script.gd")


class DirectBackend:
	extends Node
	var ending: RefCounted
	var route: RefCounted
	var checkpoint := {}
	var stopped := false

	func running() -> bool:
		return not stopped

	func stop() -> void:
		stopped = true

	func player_for_view() -> int:
		return 1

	func prepare_restored_replay_ending() -> bool:
		return not stopped and not ending.descriptor().is_empty()

	func prepare_replay_ending_entry() -> Dictionary:
		return {"plan": ending.descriptor(), "route": route.descriptor()}

	func restored_replay_ending_plan() -> Dictionary:
		return ending.descriptor()

	func restored_replay_route() -> Dictionary:
		return route.descriptor()

	func restored_replay_route_current(expected: Dictionary) -> bool:
		return not stopped and route.descriptor() == expected

	func restored_replay_ending_checkpoint() -> Dictionary:
		return checkpoint.duplicate(true)


class DirectOwner:
	extends Node2D
	signal completed
	signal failed(reason: String)
	var released := false

	func bind(_backend: Node, decision: int) -> bool:
		return decision == 1

	func bind_prepared(_backend: Node, binding: Dictionary) -> bool:
		return not binding.is_empty()

	func release() -> void:
		released = true


func test_explicit_direct_ending_routes_once_holds_checkpoint_and_rejects_stale_callbacks_and_replacement() -> void:
	var parts := _owned_replay_ending(true)
	var backend := DirectBackend.new()
	backend.ending = parts[0]
	backend.route = parts[1][1]
	var driver: Node = auto_free(ReplaySession.new())
	add_child(driver)
	driver.set_process(false)
	add_child(backend)
	driver.backend = backend
	var holder := {"scene": null}
	driver.current_scene = func(): return holder.scene
	driver.scene_change = func(path: String, initialize: Callable):
		var scene: Node = auto_free(DirectOwner.new())
		scene.scene_file_path = path
		if initialize.is_valid() and not initialize.call(scene):
			return null
		holder.scene = scene
		add_child(scene)
		return scene
	driver.platform_name = func(): return "Windows"
	assert_bool(driver.begin_restored_replay_ending()).is_false()
	driver.platform_name = func(): return "Android"
	assert_bool(driver.begin_restored_replay_ending()).is_true()
	var scene: Node = holder.scene
	assert_str(scene.scene_file_path).is_equal(driver.REPLAY_ENDING_SCENE)
	assert_bool(driver.begin_restored_replay_ending()).is_true()
	assert_object(holder.scene).is_same(scene)
	assert_dict(driver.restored_replay_session_ending_checkpoint()).is_empty()
	var plan: Dictionary = parts[0].descriptor()
	var descriptor: Dictionary = parts[0].presentation({}, "cd".repeat(32))
	var receipt := SessionStoryData.receipt(
		descriptor, SessionStoryData.final_context(descriptor.script, descriptor.context)
	)
	backend.checkpoint = {
		"domain": "restored_replay_ending_checkpoint",
		"ending": plan,
		"presentation": descriptor,
		"receipt": receipt,
		"held": true
	}
	backend.checkpoint["digest"] = ReturnData.digest(backend.checkpoint)
	scene.completed.emit()  # Structural both-finish fixture; actual protocol is tested separately.
	assert_str(driver.last_player_exit).is_equal("replay_ending_agreed")
	var checkpoint: Dictionary = driver.restored_replay_session_ending_checkpoint()
	assert_dict(checkpoint).is_not_empty()
	checkpoint.ending.cash.clear()
	assert_int(driver.restored_replay_session_ending_checkpoint().ending.cash.size()).is_equal(2)
	var generation: int = driver.get("_progress_generation")
	driver._end_replay_ending("stale", scene.get_instance_id(), generation - 1)
	assert_object(driver.backend).is_same(backend)
	driver.set("_replay_ending_backend", 0)  # Simulate a callback whose retained backend identity no longer matches.
	driver._end_replay_ending("wrong_backend", scene.get_instance_id(), generation)
	assert_object(driver.backend).is_same(backend)
	assert_dict(driver.restored_replay_session_ending_checkpoint()).is_empty()
	driver.set("_replay_ending_backend", backend.get_instance_id())
	holder.scene = auto_free(Node2D.new())
	driver._drive_replay_ending()
	assert_str(driver.last_player_exit).is_equal("replay_ending_scene_replaced")
	assert_object(driver.backend).is_null()
	assert_bool(scene.released).is_true()
	assert_dict(driver.restored_replay_session_ending_checkpoint()).is_empty()

	var failed_backend := DirectBackend.new()
	failed_backend.ending = parts[0]
	failed_backend.route = parts[1][1]
	add_child(failed_backend)
	driver.backend = failed_backend
	driver.scene_change = func(_path: String, _initialize: Callable): return null
	assert_bool(driver.begin_restored_replay_ending()).is_false()
	assert_object(driver.backend).is_null()
	assert_str(driver.last_player_exit).is_equal("replay_ending_scene_failed")

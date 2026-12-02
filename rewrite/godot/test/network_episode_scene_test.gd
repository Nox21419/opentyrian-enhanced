## Original player presentation with explicit completed-screen/earned-ending fixtures.
extends "res://test/network_episode_adoption_test.gd"

const Session := preload("res://scripts/network_session.gd")
var _drivers: Array[Node] = []
var _saved_rate := 35


class FinishedScreen:
	extends Node
	var released := false
	var _handoff := false

	func release() -> void:
		released = true


class FreshPlayer:
	extends "res://scripts/network_player.gd"

	func _ready() -> void:
		super._ready()
		set_physics_process(false)


class Scenes:
	extends RefCounted
	var current: Node
	var parent: Node
	var track: Callable
	var paths := []
	var fail_player := false

	func read() -> Node:
		return current

	func change(path: String, prepare: Callable) -> Node:
		paths.append(path)
		if path == Session.PLAYER_SCENE and fail_player:
			return null
		var scene: Node = FreshPlayer.new() if path == Session.PLAYER_SCENE else FinishedScreen.new()
		scene.scene_file_path = path
		if prepare.is_valid() and not prepare.call(scene):
			scene.free()
			return null
		current = scene
		track.call(scene)
		parent.add_child(scene)
		return scene


func before_test() -> void:
	_saved_rate = Engine.physics_ticks_per_second
	super.before_test()


func after_test() -> void:
	for driver in _drivers:
		driver.stop()
	_drivers.clear()
	Engine.physics_ticks_per_second = _saved_rate
	await super.after_test()


func _track(scene: Node) -> void:
	_nodes.push_front(scene)


func _session_pair(shop := false) -> Array:
	var peers := await _load_pair()
	var drivers := []
	var screens := []
	var owners := []
	for i in 2:
		if shop:
			var owned := _shop_source()
			var choice := Shop.new("", ShopReader.new()).build(owned[1], owned[2], owned[0][1])
			var request := Shop.level_request(choice, owned[2])
			var manifest := Load.build(owned[1], owned[2], choice, request, owned[0][3], owned[0][1])
			manifest.source_core = peers[i].supplied.source_core
			peers[i].supplied = _sealed(manifest)
		var driver := Session.new()
		_drivers.append(driver)
		_nodes.push_front(driver)
		add_child(driver)
		driver.set_process(false)
		driver.backend = peers[i]
		driver.platform_name = func(): return "Android"
		driver.lobby.hosting = i == 0
		driver.continuing = true
		driver.set("_progress", Session.Progress.EPISODE_WAIT if shop else Session.Progress.ENDING_WAIT)
		driver.set("_story_done", true)
		driver.set("_story_sequence", 1)
		driver.last_player_exit = "episode_shop_start_agreed" if shop else "episode_entry_story_agreed"
		if shop:
			driver.set("_episode_shop_sequence", 1)
			driver.set("_episode_shop_choice", {"digest": peers[i].supplied.source_choice})
		var scene := FinishedScreen.new()
		scene.scene_file_path = Session.LOBBY_SCENE if shop else Session.ENTRY_STORY_SCENE
		_track(scene)
		add_child(scene)
		owners.append(scene)
		if not shop:
			driver.set("_story_scene", scene)
		var scenes := Scenes.new()
		scenes.current = scene
		scenes.parent = self
		scenes.track = _track
		driver.current_scene = scenes.read
		driver.scene_change = scenes.change
		peers[i].changed.connect(driver._queue_progress)
		drivers.append(driver)
		screens.append(scenes)
	return [peers, drivers, screens, owners]


func test_direct_and_shop_checkpoints_open_original_player_after_agreed_adoption() -> void:
	for shop in [false, true]:
		var setup := await _session_pair(shop)
		var peers: Array = setup[0]
		var drivers: Array = setup[1]
		var scenes: Array = setup[2]
		var original := [peers[0].simulation_for_view(), peers[1].simulation_for_view()]
		if not shop:
			drivers[0].set("_story_done", false)
			drivers[0]._process(0)
			assert_bool(drivers[0].get("_episode_load_queued")).is_false()
			drivers[0].set("_story_done", true)
		for driver in drivers:
			driver._process(0)
		await _until_load(func(): return not drivers[0].continuing and not drivers[1].continuing)
		for i in 2:
			assert_str(drivers[i].last_player_exit).is_equal("episode_continued")
			assert_array(scenes[i].paths).is_equal([Session.PLAYER_SCENE])
			assert_bool(is_instance_valid(original[i])).is_false()
			assert_bool(scenes[i].current.use_entry_fade).is_true()
			assert_bool(scenes[i].current.controller == drivers[i]).is_true()
			assert_int(peers[i].ticks_executed()).is_equal(0)
			assert_dict(peers[i].episode_history()).is_equal(peers[i].supplied.history)
			assert_bool(peers[i].capture_local(InputPolicy.neutral_frame(i + 1, peers[i].configuration()))).is_false()
			assert_dict(drivers[i].get("_episode_load_manifest")).is_empty()
		await _until_load(
			func(): return not scenes[0].current.entry_pending() and not scenes[1].current.entry_pending()
		)
		for peer in peers:
			assert_bool(peer.mark_view_ready()).is_true()
		await _until_load(func(): return peers[0].views_ready() and peers[1].views_ready())
		var deadline := Time.get_ticks_msec() + 10000
		while (peers[0].ticks_executed() < 10 or peers[1].ticks_executed() < 10) and Time.get_ticks_msec() < deadline:
			for i in 2:
				if peers[i].ticks_executed() >= 10:
					continue
				if peers[i].needs_local_input():
					(
						assert_bool(peers[i].capture_local(InputPolicy.neutral_frame(i + 1, peers[i].configuration())))
						. is_true()
					)
				if peers[i].advance():
					assert_bool(scenes[i].current.present_network_tick()).is_true()
			await get_tree().process_frame
		assert_int(peers[0].ticks_executed()).is_equal(10)
		assert_int(peers[1].ticks_executed()).is_equal(10)
		assert_str(peers[0].diagnostic_digest()).is_equal(peers[1].diagnostic_digest())
		for driver in drivers:
			driver.stop()


func test_external_replacement_and_focus_loss_cannot_replay_deferred_episode_load() -> void:
	for reason in ["replacement", "focus", "focus_loading"]:
		var setup := await _session_pair()
		var driver: Node = setup[1][0]
		var backend: Node = setup[0][0]
		var owner: Node = setup[3][0]
		var generation: int = driver.get("_progress_generation")
		var backend_id := backend.get_instance_id()
		var owner_id := owner.get_instance_id()
		var pending: Node
		if reason == "focus_loading":
			setup[0][1]._connection.transport.set_process(false)
			driver._process(0)
			await _until_load(func(): return driver.get("_episode_load_offered"))
			pending = backend.get("_pending_episode").get("_preview")
		else:
			driver._queue_episode_load()
		if reason == "replacement":
			var outside := FinishedScreen.new()
			outside.scene_file_path = "res://scenes/title.tscn"
			_track(outside)
			add_child(outside)
			setup[2][0].current = outside
		else:
			driver._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		await _until_load(func(): return not driver.continuing)
		driver._begin_episode_load(backend_id, owner_id, generation, 1)
		assert_bool(owner.released).is_true()
		assert_array(setup[2][0].paths).not_contains(Session.PLAYER_SCENE)
		assert_bool(is_instance_valid(backend)).is_false()
		if reason == "focus_loading":
			assert_bool(is_instance_valid(pending)).is_false()
		assert_str(driver.last_player_exit).is_equal(
			"continuation_scene_replaced" if reason == "replacement" else "continuation_focus_lost"
		)
		setup[1][1].stop()


func test_player_scene_failure_and_changed_manifest_return_to_lobby_without_pending_ownership() -> void:
	for reason in ["scene", "source"]:
		var setup := await _session_pair()
		var driver: Node = setup[1][0]
		var backend: Node = setup[0][0]
		if reason == "scene":
			setup[2][0].fail_player = true
			for controller in setup[1]:
				controller._process(0)
		else:
			setup[0][1]._connection.transport.set_process(false)
			driver._process(0)
			await _until_load(func(): return driver.get("_episode_load_offered"))
			backend.supplied = {}
			backend.changed.emit()
		await _until_load(func(): return not driver.continuing)
		assert_bool(is_instance_valid(backend)).is_false()
		assert_object(driver.get("_player_scene")).is_null()
		assert_dict(driver.get("_episode_load_manifest")).is_empty()
		assert_str(driver.last_player_exit).is_equal(
			"episode_player_failed" if reason == "scene" else "episode_load_source_changed"
		)
		assert_str(setup[2][0].paths.back()).is_equal(Session.LOBBY_SCENE)
		setup[1][1].stop()

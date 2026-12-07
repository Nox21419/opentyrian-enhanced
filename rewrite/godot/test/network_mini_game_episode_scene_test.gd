## Production session and original player, with explicit prior completion authority.
extends "res://test/network_mini_game_episode_adoption_test.gd"

const PlayerScenes := preload("res://test/network_episode_scene_test.gd")
const DriverScript := preload("res://scripts/network_session.gd")
var _auto_drivers: Array[Node] = []
var _saved_scene_rate := 35


func before_test() -> void:
	_saved_scene_rate = Engine.physics_ticks_per_second
	super.before_test()


func after_test() -> void:
	for driver in _auto_drivers:
		driver.stop()
	_auto_drivers.clear()
	Engine.physics_ticks_per_second = _saved_scene_rate
	await super.after_test()


func _restored_scene_pair(shop: bool, delayed := false) -> Array:
	var peers := await _after_peers(false, false, shop)
	if not shop:
		for peer in peers:
			peer.owned_plan = _entry_plan(peer.supplied, "level", false)
			peer.announcement = _announcement_for(peer.owned_plan)
	_attach_load_sources(peers)
	var drivers := []
	var screens := []
	var old := []
	for i in 2:
		var driver: Node = auto_free(TransitionSession.new())
		_auto_drivers.append(driver)
		driver.backend = peers[i]
		driver.continuing = true
		driver.allow_player_handoff = true
		driver.delayed = delayed
		driver.platform_name = func(): return "Android"
		driver.set("_mini_return_checkpoint", {"route": peers[i].mini_game_return_owner().descriptor()})
		driver.set("_restored_entry_checkpoint", {"route": peers[i].restored_episode_entry(), "held": true})
		var screen: Node = auto_free(PlayerScenes.FinishedScreen.new())
		screen.scene_file_path = driver.LOBBY_SCENE if shop else driver.RESTORED_ANNOUNCEMENT_SCENE
		add_child(screen)
		if shop:
			driver.set("_restored_episode_shop_menu", peers[i].restored_episode_shop_menu())
			driver.set("_restored_episode_shop_choice", peers[i].restored_episode_shop_start_result())
			driver.set(
				"_restored_after_shop_checkpoint", {"route": peers[i].restored_episode_after_shop(), "held": true}
			)
		else:
			driver.set("_restored_announcement_scene", screen)
			driver.get("_restored_transition").set("_plan", peers[i].owned_plan.duplicate(true))
		var scenes := PlayerScenes.Scenes.new()
		scenes.current = screen
		scenes.parent = self
		scenes.track = func(scene: Node): auto_free(scene)
		driver.current_scene = scenes.read
		driver.scene_change = scenes.change
		add_child(driver)
		drivers.append(driver)
		screens.append(scenes)
		old.append(screen)
	return [peers, drivers, screens, old]


func _until_player(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 120000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func test_restored_direct_and_post_shop_checkpoints_automatically_open_original_player_and_ready_then_tick() -> void:
	for shop in [false, true]:
		var setup := await _restored_scene_pair(shop)
		var peers: Array = setup[0]
		var drivers: Array = setup[1]
		var scenes: Array = setup[2]
		var native := [peers[0].simulation_for_view(), peers[1].simulation_for_view()]
		await _until_player(func(): return not drivers[0].continuing and not drivers[1].continuing)
		for i in 2:
			assert_str(drivers[i].last_player_exit).is_equal("restored_episode_continued")
			assert_array(scenes[i].paths).is_equal([DriverScript.PLAYER_SCENE])
			assert_bool(setup[3][i].released if not shop else setup[3][i].get("_handoff")).is_true()
			assert_bool(is_instance_valid(native[i])).is_false()
			assert_bool(scenes[i].current.use_entry_fade).is_true()
			assert_object(scenes[i].current.controller).is_same(drivers[i])
			assert_int(peers[i].ticks_executed()).is_equal(0)
			assert_dict(drivers[i].get("_mini_return_checkpoint")).is_empty()
			assert_dict(drivers[i].get("_restored_player_manifest")).is_empty()
			assert_bool(peers[i].capture_local(Frames.neutral_frame(i + 1, peers[i].configuration()))).is_false()
		await _until_player(
			func(): return not scenes[0].current.entry_pending() and not scenes[1].current.entry_pending()
		)
		for peer in peers:
			assert_bool(peer.mark_view_ready()).is_true()
		await _until_player(func(): return peers[0].views_ready() and peers[1].views_ready())
		var deadline := Time.get_ticks_msec() + 10000
		while (peers[0].ticks_executed() < 10 or peers[1].ticks_executed() < 10) and Time.get_ticks_msec() < deadline:
			for i in 2:
				if peers[i].ticks_executed() >= 10:
					continue
				if peers[i].needs_local_input():
					assert_bool(peers[i].capture_local(Frames.neutral_frame(i + 1, peers[i].configuration()))).is_true()
				if peers[i].advance():
					assert_bool(scenes[i].current.present_network_tick()).is_true()
			await get_tree().process_frame
		assert_int(peers[0].ticks_executed()).is_equal(10)
		assert_int(peers[1].ticks_executed()).is_equal(10)
		assert_str(peers[0].diagnostic_digest()).is_equal(peers[1].diagnostic_digest())
		for driver in drivers:
			driver.stop()
		for scene in scenes:
			if scene.current.is_inside_tree():
				remove_child(scene.current)
		await get_tree().process_frame


func test_restored_player_queue_is_android_receipt_and_generation_scoped() -> void:
	var setup := await _restored_scene_pair(false, true)
	var peers: Array = setup[0]
	var driver: Node = setup[1][0]
	var scene: Node = setup[3][0]
	var generation: int = driver.get("_progress_generation")
	driver.platform_name = func(): return "Windows"
	driver._queue_restored_player()
	assert_bool(driver.get("_restored_player_queued")).is_false()
	driver.platform_name = func(): return "Android"
	for ids in [
		[peers[0].get_instance_id(), scene.get_instance_id(), generation - 1],
		[peers[1].get_instance_id(), scene.get_instance_id(), generation]
	]:
		driver._begin_restored_player_load(ids[0], ids[1], ids[2])
		assert_bool(driver.get("_restored_player_loading")).is_false()
		assert_object(peers[0].get("_restored_pending_level")).is_null()
	driver.set("_restored_entry_checkpoint", {})
	driver._begin_restored_player_load(peers[0].get_instance_id(), scene.get_instance_id(), generation)
	assert_bool(driver.get("_restored_player_loading")).is_false()
	assert_array(setup[2][0].paths).is_empty()


func test_restored_player_replaced_source_and_wait_timeout_stop_without_opening_player() -> void:
	var setup := await _restored_scene_pair(false, true)
	var peers: Array = setup[0]
	var driver: Node = setup[1][0]
	var scenes: RefCounted = setup[2][0]
	var original: Node = setup[3][0]
	var generation: int = driver.get("_progress_generation")
	var replacement: Node = auto_free(PlayerScenes.FinishedScreen.new())
	scenes.current = replacement
	driver._begin_restored_player_load(peers[0].get_instance_id(), original.get_instance_id(), generation)
	assert_str(driver.last_player_exit).is_equal("restored_player_scene_replaced")
	assert_bool(DriverScript.PLAYER_SCENE in scenes.paths).is_false()
	for item in setup[1]:
		item.stop()
	await get_tree().process_frame
	setup = await _restored_scene_pair(false, true)
	driver = setup[1][0]
	driver.set("_restored_player_loading", true)
	driver.set("_restored_player_owner", setup[3][0])
	driver.set("_restored_player_deadline", 0)
	driver._drive_restored_player_load()
	assert_str(driver.last_player_exit).is_equal("restored_player_load_timeout")
	assert_bool(DriverScript.PLAYER_SCENE in setup[2][0].paths).is_false()


func test_restored_player_bind_failure_closes_adopted_backend_and_returns_lobby() -> void:
	var setup := await _restored_scene_pair(false, true)
	var driver: Node = setup[1][0]
	var source: Node = setup[0][0].simulation_for_view()
	setup[2][0].fail_player = true
	for item in setup[1]:
		item.delayed = false
	await _until_player(func(): return driver.last_player_exit == "restored_player_bind_failed")
	assert_bool(is_instance_valid(setup[0][0])).is_false()
	assert_bool(is_instance_valid(source)).is_false()
	assert_str(setup[2][0].current.scene_file_path).is_equal(driver.LOBBY_SCENE)
	assert_object(driver.get("_player_scene")).is_null()
	assert_bool(driver.get("_restored_player_loading")).is_false()

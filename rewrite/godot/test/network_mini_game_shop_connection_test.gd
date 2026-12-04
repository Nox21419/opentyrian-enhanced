## Production deferred shop entry and real menu, with a delayed guest scheduler.
extends "res://test/network_mini_game_campaign_connection_test.gd"

const ActualRestoredMenu := preload("res://scripts/network_arcade_menu.gd")

var _auto_shop_sessions := false


class AutoShopSession:
	extends "res://scripts/network_session.gd"
	var test_current: Node
	var delayed := false
	var pending_route := []
	var hold_ending_checkpoint := true
	var hold_effect_checkpoint := true

	func _queue_restored_effect_handoff() -> void:
		if not hold_effect_checkpoint:
			super._queue_restored_effect_handoff()

	func _prepare_player(scene: Node) -> bool:
		if not super._prepare_player(scene):
			return false
		test_current = scene
		if not backend.changed.is_connected(_backend_changed):
			backend.changed.connect(_backend_changed)
		delayed = backend.player_for_view() == 2
		lobby.hosting = not delayed
		return true

	func _start_mini_return_route(expected_backend: int, expected_scene: int) -> void:
		if delayed:
			pending_route = [expected_backend, expected_scene]
		else:
			super._start_mini_return_route(expected_backend, expected_scene)

	func release_route() -> void:
		delayed = false
		if not pending_route.is_empty():
			super._start_mini_return_route(pending_route[0], pending_route[1])

	func _open_restored_ending(expected_backend: int, generation: int, choice: String) -> void:
		if not hold_ending_checkpoint:
			super._open_restored_ending(expected_backend, generation, choice)

	func _return_to_lobby(_expected_scene: int) -> void:
		stop()


func before_test() -> void:
	super.before_test()
	_auto_shop_sessions = false


func _new_return_session() -> Node:
	if not _auto_shop_sessions:
		return super._new_return_session()
	var driver := AutoShopSession.new()
	driver.current_scene = func(): return driver.test_current
	driver.scene_change = func(path: String, initialize: Callable): return _change_owned_scene(driver, path, initialize)
	return driver


func _change_owned_scene(driver: Node, path: String, initialize: Callable) -> Node:
	var scene: Node
	if path == driver.ARCADE_SCENE:
		scene = auto_free(load(path).instantiate())
		assert_object(scene.get_script()).is_same(ActualRestoredMenu)
		scene.session_driver = driver
		scene.change_scene = func(destination: String): return _change_owned_scene(driver, destination, Callable())
	else:
		# Existing lobby is tested separately; keep this fixture's UI isolated.
		scene = auto_free(Node2D.new())
		scene.scene_file_path = path
	if initialize.is_valid() and not initialize.call(scene):
		scene.free()
		return null
	if is_instance_valid(driver.test_current) and driver.test_current.is_inside_tree():
		remove_child(driver.test_current)
	driver.test_current = scene
	add_child(scene)
	return scene


func test_automatic_restored_host_shop_preserves_saved_cash_and_stages_start_until_guest_local_entry() -> void:
	_auto_shop_sessions = true
	var pair := await _screen_pair(false, true)
	var peers: Array = pair[0]
	var drivers: Array = pair[2]
	await _until_mini(
		func():
			return (
				is_instance_valid(drivers[0].test_current)
				and drivers[0].test_current.scene_file_path == drivers[0].ARCADE_SCENE
				and drivers[0].test_current.idle
			)
	)
	var menu: Node = drivers[0].test_current
	assert_bool(peers[0].mini_game_campaign_applied()).is_true()
	assert_bool(peers[1].mini_game_campaign_applied()).is_false()
	assert_bool(drivers[0].continuing).is_true()
	assert_int(menu.get("_arcade_menu")).is_equal(9)
	assert_array(Array(menu.get("_state").loadout)).is_equal(Array(peers[0].mini_game_campaign_state().loadout))
	assert_str(drivers[0].continuation_cash(0)).is_equal("18446744073709551615")
	assert_str(drivers[0].continuation_cash(1)).is_equal("9223372036854775808")
	for index in [1, 2]:
		assert_bool(menu.menus.current().items[index].unavailable).is_true()
	assert_int(menu.vga.image(0).save_png("res://../../build/restored-network-shop.png")).is_equal(OK)
	assert_dict(drivers[0].restored_shop_choice_checkpoint()).is_empty()
	assert_bool(peers[1].propose_restored_shop_start()).is_false()
	menu.set("_phone_touch", true)
	var touch := InputEventMouseButton.new()
	touch.button_index = MOUSE_BUTTON_LEFT
	touch.position = Vector2(200, 42)
	touch.pressed = true
	menu.handle_mouse(touch)
	assert_bool(drivers[0].selecting_arcade).is_true()
	touch.pressed = false
	menu.handle_mouse(touch)
	await _until_mini(func(): return not peers[1].get("_restored_shop_early").is_empty())
	assert_bool(peers[1].mini_game_campaign_applied()).is_false()
	assert_dict(peers[0].restored_shop_start_checkpoint()).is_empty()
	drivers[1].release_route()
	await _until_mini(
		func():
			return (
				not drivers[0].restored_shop_choice_checkpoint().is_empty()
				and not drivers[1].restored_shop_choice_checkpoint().is_empty()
			)
	)
	var choice: Dictionary = drivers[0].restored_shop_choice_checkpoint()
	assert_dict(choice).is_equal(drivers[1].restored_shop_choice_checkpoint())
	assert_int(choice.choice.section).is_equal(26)
	var state: Dictionary = peers[0].mini_game_campaign_state()
	var oracle: RefCounted = ClassDB.instantiate("TyrianCampaign")
	oracle.load(Game.data_dir)
	var expected: Dictionary = oracle.run_script(
		state.settings.episode,
		26,
		state.settings.initial_difficulty,
		state.loadout[0],
		state.script_inputs.all_players_alive,
		state.script_inputs.cube_max,
		true,
		0
	)
	assert_dict(choice.choice.script).is_equal(expected)
	assert_str(choice.choice.kind).is_equal(expected.stop)
	assert_bool(choice.agreement.has("next_epoch")).is_false()
	for i in 2:
		assert_str(drivers[i].last_player_exit).is_equal("restored_shop_start_agreed")
		assert_str(drivers[i].test_current.scene_file_path).is_equal(drivers[i].LOBBY_SCENE)
		assert_object(peers[i].simulation_for_view()).is_null()
		assert_bool(peers[i].advance()).is_false()
		assert_bool(drivers[i].can_ready()).is_false()
	var source: Node = peers[1].get("_preparation").get("_preview")
	source.step(0, 0)  # Deliberate corruption of the controlled retained source.
	assert_bool(peers[1].propose_restored_shop_start()).is_false()
	assert_str(peers[1].error).is_equal("mini_game_restore_source_changed")
	await _until_mini(func(): return not is_instance_valid(drivers[1].backend))
	assert_dict(drivers[1].restored_shop_menu()).is_empty()
	for driver in drivers:
		if is_instance_valid(driver.test_current) and driver.test_current.is_inside_tree():
			remove_child(driver.test_current)
	_clear_screen_pair(pair)

## Actual ENet replay return with real host Arcade and isolated guest scene adapter.
extends "res://test/network_mini_game_replay_application_test.gd"

const ReplayArcade := preload("res://scripts/network_arcade_menu.gd")


class ReplayShopSession:
	extends "res://scripts/network_session.gd"
	var test_current: Node
	var hold_replay_ending := true

	func _open_replay_ending(expected_backend: int, generation: int, choice: String) -> void:
		if not hold_replay_ending:
			super._open_replay_ending(expected_backend, generation, choice)


func _change_replay_scene(driver: Node, path: String, initialize: Callable) -> Node:
	var scene: Node
	if path == driver.ARCADE_SCENE:
		scene = auto_free(load(path).instantiate())
		assert_object(scene.get_script()).is_same(ReplayArcade)
		scene.session_driver = driver
		scene.change_scene = func(destination: String): return _change_replay_scene(driver, destination, Callable())
	else:
		# Original lobby is separately tested; avoid its singleton in this two-session fixture.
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


func test_replay_return_host_original_shop_touch_start_waits_for_guest_and_holds_agreed_route() -> void:
	var result := await _replay_application_pair()
	if result.is_empty():
		return
	var pair: Array = result.pair
	var peers: Array = pair[0]
	var drivers := []
	for i in 2:
		var old: Node = pair[2][i]
		old.backend = null  # Explicit transfer from stopped fixture scheduler, not new backend ownership.
		var driver: Node = auto_free(ReplayShopSession.new())
		add_child(driver)
		driver.set_process(false)
		driver.backend = peers[i]
		driver.set("_compared", true)
		driver.platform_name = func(): return "Android"
		driver.current_scene = func(): return driver.test_current
		driver.scene_change = func(path: String, init: Callable): return _change_replay_scene(driver, path, init)
		driver.lobby.set_process(false)  # Dummy Options guard must not poll the independent backend peer.
		driver.lobby.hosting = i == 0
		driver.lobby.peer = ENetMultiplayerPeer.new()  # Options connection guard only; ENet backend is independent.
		drivers.append(driver)
	pair[2] = drivers
	assert_bool(drivers[0].begin_restored_replay_shop()).is_false()
	assert_bool(peers[0].apply_restored_replay_campaign()).is_true()
	peers[0].changed.connect(drivers[0]._backend_changed)
	drivers[0].platform_name = func(): return "Windows"
	assert_bool(drivers[0].begin_restored_replay_shop()).is_false()
	drivers[0].platform_name = func(): return "Android"
	assert_bool(drivers[0].begin_restored_replay_shop()).is_true()
	assert_bool(drivers[0].begin_restored_replay_shop()).is_true()
	drivers[0].set_process(true)
	await _until_replay(func(): return drivers[0].test_current.idle, peers)
	var menu: Node = drivers[0].test_current
	assert_str(menu.scene_file_path).is_equal(drivers[0].ARCADE_SCENE)
	assert_int(menu.get("_arcade_menu")).is_equal(9)
	assert_array(Array(menu.get("_state").loadout)).is_equal(Array(peers[0].mini_game_campaign_state().loadout))
	assert_str(drivers[0].continuation_cash(0)).is_equal("18446744073709551615")
	assert_str(drivers[0].continuation_cash(1)).is_equal("9223372036854775808")
	for row in [1, 2]:
		assert_bool(menu.menus.current().items[row].unavailable).is_true()
	assert_bool(drivers[0].begin_options()).is_true()
	assert_bool(drivers[0].selecting_options).is_true()
	assert_bool(drivers[0].finish_options()).is_true()
	assert_bool(drivers[0].selecting_arcade).is_true()
	assert_object(peers[0].get("_replay_shop_flow")).is_null()  # Idle menu/Options has no handshake deadline.
	var copied: Dictionary = drivers[0].restored_shop_menu()
	copied.cash.clear()
	assert_int(drivers[0].restored_shop_menu().cash.size()).is_equal(2)
	assert_int(menu.vga.image(0).save_png("res://../../build/replay-return-shop.png")).is_equal(OK)
	assert_bool(drivers[1].start_continuation_from_arcade()).is_false()
	menu.set("_phone_touch", true)
	var touch := InputEventMouseButton.new()
	touch.button_index = MOUSE_BUTTON_LEFT
	touch.position = Vector2(200, 42)
	touch.pressed = true
	menu.handle_mouse(touch)
	assert_bool(drivers[0].selecting_arcade).is_true()
	touch.pressed = false
	menu.handle_mouse(touch)
	await _until_replay(func(): return not peers[1].get("_replay_shop_early").is_empty(), peers)
	assert_bool(peers[1].mini_game_campaign_applied()).is_false()
	assert_dict(drivers[0].restored_replay_shop_choice_checkpoint()).is_empty()
	assert_bool(peers[1].apply_restored_replay_campaign()).is_true()
	peers[1].changed.connect(drivers[1]._backend_changed)
	assert_bool(drivers[1].begin_restored_replay_shop()).is_true()
	drivers[1].set_process(true)
	await _until_replay(
		func():
			return (
				not drivers[0].restored_replay_shop_choice_checkpoint().is_empty()
				and not drivers[1].restored_replay_shop_choice_checkpoint().is_empty()
			),
		peers
	)
	var choice: Dictionary = drivers[0].restored_replay_shop_choice_checkpoint()
	assert_dict(choice).is_equal(drivers[1].restored_replay_shop_choice_checkpoint())
	for i in 2:
		assert_str(drivers[i].last_player_exit).is_equal("replay_shop_start_agreed")
		assert_str(drivers[i].test_current.scene_file_path).is_equal(drivers[i].LOBBY_SCENE)
		assert_dict(drivers[i].restored_shop_choice_checkpoint()).is_empty()
		assert_bool(drivers[i].get("_handoff_queued")).is_false()
		assert_bool(drivers[i].can_ready()).is_false()
		assert_bool(drivers[i].can_start()).is_false()
		assert_object(peers[i].simulation_for_view()).is_null()
		assert_bool(peers[i].advance()).is_false()
	assert_bool(choice.agreement.has("next_epoch")).is_false()
	assert_str(choice.route.menu.autosave.kind).is_equal("retained_checkpoint")
	assert_bool(choice.route.menu.autosave.disk_write).is_false()
	var backend: Node = peers[1]
	var source: Node = backend.get("_preparation").get("_preview")
	source.step(0, 0)
	assert_dict(drivers[1].restored_shop_menu()).is_empty()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_str(drivers[1].last_player_exit).is_equal("replay_shop_disconnected")
	assert_dict(drivers[1].restored_replay_shop_choice_checkpoint()).is_empty()
	for driver in drivers:
		if is_instance_valid(driver.test_current) and driver.test_current.is_inside_tree():
			remove_child(driver.test_current)
	_clear_screen_pair(pair)

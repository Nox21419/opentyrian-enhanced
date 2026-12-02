extends GdUnitTestSuite

const SCENE := "res://scenes/network_arcade_menu.tscn"
const LOBBY := "res://scenes/network_lobby.tscn"
var _christmas_decided := false
var _christmas_active := false
var _episode := 1
var _campaign := false
var _modes := PackedInt32Array()


## UI contract only; the ENet session suite verifies source/intent ownership.
class MenuBackend:
	extends Node
	signal changed
	var menu := {}
	var proposals := 0
	var stopped := false

	func running() -> bool:
		return not stopped

	func readiness() -> Dictionary:
		return {"local": false, "remote": false}

	func episode_shop_menu(_sequence: int) -> Dictionary:
		return menu.duplicate(true)

	func propose_episode_shop_start(_sequence: int) -> bool:
		proposals += 1
		return true

	func stop() -> void:
		stopped = true


func before_test() -> void:
	_christmas_decided = Christmas.decided
	_christmas_active = Christmas.active
	# Menu navigation is independent of the date-triggered title prompt.
	Christmas.decided = true
	_episode = Game.episode
	_campaign = Game.campaign_active
	_modes = Game.campaign_modes.duplicate()
	NetworkSession.stop()


func after_test() -> void:
	for child in Effects.game_viewport.get_children():
		child.queue_free()
		Effects.game_viewport.remove_child(child)
	await get_tree().process_frame
	await get_tree().process_frame
	NetworkSession.stop()
	NetworkSession.set_process(true)
	Game.episode = _episode
	Game.campaign_active = _campaign
	Game.campaign_modes = _modes
	Christmas.set_active(_christmas_active)
	Christmas.decided = _christmas_decided


func after() -> void:
	Music.release_streams()
	Sfx.release_streams()
	await get_tree().process_frame
	await get_tree().process_frame


func _wait(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 4000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func _open() -> Node:
	assert_int(NetworkSession.host()).is_equal(OK)
	NetworkSession.selected_episode = 3
	NetworkSession.selected_difficulty = 4
	assert_bool(NetworkSession.begin_arcade_menu()).is_true()
	var menu: Node = Game.goto_scene(SCENE)
	await _wait(func(): return menu.idle)
	return menu


func test_continuation_reuses_original_arcade_options_and_start_without_new_startup() -> void:
	assert_int(NetworkSession.host()).is_equal(OK)
	NetworkSession.selected_episode = 1
	NetworkSession.selected_difficulty = 2
	assert_bool(NetworkSession.begin_arcade_menu()).is_true()
	# UI-only fixture: the real ENet/session suites own progression permissions.
	NetworkSession.set_process(false)
	NetworkSession.continuing = true
	NetworkSession.set("_progress", NetworkSession.Progress.ARCADE)
	NetworkSession.set("_progress_queued", true)
	var candidate := {
		"kind": "shop",
		"script": {"section": 4},
		"earned": {"cash": 1200, "cash2": 2400, "loadout": PackedInt32Array([11, 1, 2, 0, 3, 4, 2, 0, 0, 0, 0])}
	}
	NetworkSession.set("_progress_candidate", candidate)
	var menu: Node = Game.goto_scene(SCENE)
	await _wait(func(): return menu.idle)
	assert_int(menu.get("_state").cash).is_equal(1200)
	assert_int(menu.get("_state").loadout[2]).is_equal(2)
	var before: PackedByteArray = menu.vga.indices(0)
	candidate.earned.cash = 1300
	menu._render()
	await _wait(func(): return menu.idle)
	assert_bool(menu.vga.indices(0) != before).is_true()
	menu.set("_arcade_sel", 5)
	menu._arcade_function()
	await _wait(
		func():
			return (
				Effects.current_game_scene().scene_file_path == "res://scenes/network_options.tscn"
				and Effects.current_game_scene().idle
			)
	)
	assert_bool(NetworkSession.continuing).is_true()
	Effects.current_game_scene()._leave()
	await _wait(
		func(): return Effects.current_game_scene().scene_file_path == SCENE and Effects.current_game_scene().idle
	)
	Effects.current_game_scene().set("_arcade_sel", 2)
	Effects.current_game_scene()._arcade_function()
	await _wait(
		func(): return Effects.current_game_scene().scene_file_path == LOBBY and Effects.current_game_scene().idle
	)
	assert_bool(NetworkSession.continuing).is_true()
	assert_bool(NetworkSession.start_requested).is_false()
	assert_int(NetworkSession.get("_progress")).is_equal(NetworkSession.Progress.CHOOSING)
	assert_bool(NetworkSession.can_ready()).is_false()


func test_original_menu_records_start_without_launching_or_mutating_campaign() -> void:
	var menu := await _open()
	var peer: ENetMultiplayerPeer = NetworkSession.lobby.peer
	assert_int(menu.get("_arcade_menu")).is_equal(9)
	for row in [1, 2]:
		assert_bool(menu.menus.current().items[row].unavailable).is_true()
	menu.handle_action(TyrianControls.DOWN)
	assert_int(menu.get("_arcade_sel")).is_equal(5)
	menu.handle_action(TyrianControls.UP)
	assert_int(menu.get("_arcade_sel")).is_equal(2)
	menu.set("_phone_touch", true)
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = Vector2(200, 42)
	event.pressed = true
	menu.handle_mouse(event)
	assert_bool(NetworkSession.start_requested).is_false()
	event.pressed = false
	menu.handle_mouse(event)
	await _wait(
		func(): return Effects.current_game_scene().scene_file_path == LOBBY and Effects.current_game_scene().idle
	)
	assert_bool(NetworkSession.start_requested).is_true()
	assert_object(NetworkSession.lobby.peer).is_same(peer)
	assert_int(Game.episode).is_equal(_episode)
	assert_bool(Game.campaign_active).is_equal(_campaign)
	assert_array(Array(Game.campaign_modes)).is_equal(Array(_modes))


func test_fixed_rows_and_cancelled_touch_do_not_change_devices_or_request_start() -> void:
	var menu := await _open()
	menu.set("_phone_touch", true)
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = Vector2(200, 42)
	event.pressed = true
	menu.handle_mouse(event)
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(10, 10)
	menu.handle_mouse(motion)
	event.pressed = false
	menu.handle_mouse(event)
	assert_bool(NetworkSession.start_requested).is_false()
	for row in [3, 4]:
		menu.set("_arcade_sel", row)
		menu._arcade_function()
	assert_array(Array(Game.campaign_modes)).is_equal(Array(_modes))
	assert_str(Effects.current_game_scene().scene_file_path).is_equal(SCENE)
	Game.goto_scene(Game.SCENE_TITLE)
	await get_tree().process_frame
	assert_bool(NetworkSession.lobby.peer == null).is_true()
	assert_bool(NetworkSession.selecting_arcade).is_false()


func test_quit_confirmation_and_translated_labels() -> void:
	for language in ["en", "de", "es", "fr", "it", "pt"]:
		(
			assert_int(TyrianText.width("%s 2" % TyrianText.L("net_phone", language), TyrianScreen.NORMAL_FONT))
			. is_less_equal(122)
		)
		(
			assert_int(TyrianText.width(TyrianText.L("net_start_selected", language), TyrianScreen.SMALL_FONT))
			. is_less_equal(288)
		)
	var menu := await _open()
	menu.set("_arcade_sel", 6)
	menu._arcade_function()
	await _wait(func(): return menu.modal_active)
	menu.handle_action(TyrianControls.BACK)
	await _wait(func(): return not menu.modal_active and menu.idle)
	assert_bool(NetworkSession.lobby.hosting).is_true()
	menu._arcade_function()
	await _wait(func(): return menu.modal_active)
	# Original quit box: Y confirms directly, without changing local campaign.
	var event := InputEventKey.new()
	event.keycode = KEY_Y
	event.physical_keycode = KEY_Y
	event.pressed = true
	menu.handle_event(event)
	await _wait(func(): return Effects.current_game_scene().scene_file_path == Game.SCENE_TITLE)
	assert_bool(NetworkSession.lobby.peer == null).is_true()
	assert_bool(Game.campaign_active).is_equal(_campaign)


func test_next_episode_shop_uses_owned_episode_reward_cash_options_and_explicit_start() -> void:
	# UI-only host transport; freeing a live backend would close its borrowed lobby.
	assert_int(NetworkSession.lobby.host()).is_equal(OK)
	NetworkSession.set_process(false)
	var game_loadout := Game.loadout.duplicate()
	var backend := MenuBackend.new()
	add_child(backend)
	NetworkSession.backend = backend
	backend.menu = {
		"kind": "shop",
		"episode": 3,
		"source_plan": "ab".repeat(32),
		"source_entry": "cd".repeat(32),
		"digest": "ef".repeat(32),
		"script": {"section": 7},
		"earned":
		{
			"cash": -1,
			"cash2": -9223372036854775807 - 1,
			"loadout": PackedInt32Array([2, 23, 1, 24, 1, 4, 2, 0, 0, 0, 7])
		}
	}
	NetworkSession.selected_episode = 1
	NetworkSession.selected_difficulty = 2
	NetworkSession.continuing = true
	NetworkSession.selecting_arcade = true
	NetworkSession.set("_episode_menu", backend.menu.duplicate(true))
	NetworkSession.set("_episode_shop_sequence", 1)
	NetworkSession.set("_progress", NetworkSession.Progress.EPISODE_SHOP)
	NetworkSession.set("_progress_queued", true)
	var menu: Node = Game.goto_scene(SCENE)
	await _wait(func(): return menu.idle)
	assert_int(menu.get("_menu_episode")).is_equal(3)
	assert_int(Music.song_playing).is_equal(Music.shop_song(3, 7))
	assert_array(Array(Game.loadout)).is_equal(Array(game_loadout))
	assert_int(NetworkSession.selected_episode).is_equal(1)
	assert_int(Game.episode).is_equal(_episode)
	assert_array(Array(menu.get("_state").loadout)).is_equal(Array(backend.menu.earned.loadout))
	assert_str(NetworkSession.continuation_cash(0)).is_equal("18446744073709551615")
	assert_str(NetworkSession.continuation_cash(1)).is_equal("9223372036854775808")
	for row in [1, 2]:
		assert_bool(menu.menus.current().items[row].unavailable).is_true()
	assert_int(backend.proposals).is_equal(0)
	menu.set("_arcade_sel", 5)
	menu._arcade_function()
	await _wait(
		func():
			return (
				Effects.current_game_scene().scene_file_path == "res://scenes/network_options.tscn"
				and Effects.current_game_scene().idle
			)
	)
	assert_str(NetworkSession.continuation_cash(1)).is_equal("9223372036854775808")
	Effects.current_game_scene()._leave()
	await _wait(
		func(): return Effects.current_game_scene().scene_file_path == SCENE and Effects.current_game_scene().idle
	)
	assert_int(Effects.current_game_scene().get("_menu_episode")).is_equal(3)
	assert_int(backend.proposals).is_equal(0)
	Effects.current_game_scene().set("_arcade_sel", 2)
	Effects.current_game_scene()._arcade_function()
	await _wait(
		func(): return Effects.current_game_scene().scene_file_path == LOBBY and Effects.current_game_scene().idle
	)
	assert_int(backend.proposals).is_equal(1)
	assert_int(NetworkSession.get("_progress")).is_equal(NetworkSession.Progress.EPISODE_CHOOSING)
	assert_bool(NetworkSession.start_continuation_from_arcade()).is_false()
	assert_bool(NetworkSession.can_ready()).is_false()
	assert_bool(NetworkSession.start_requested).is_false()
	assert_int(Game.episode).is_equal(_episode)

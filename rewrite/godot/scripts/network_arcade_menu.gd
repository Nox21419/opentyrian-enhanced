## Approved host-operated original Arcade menu; no active campaign mutation.
extends "res://scripts/shop.gd"

const Rules := preload("res://scripts/network_initial_configuration.gd")

var session_driver: Node = NetworkSession
var change_scene: Callable = Game.goto_scene
var _menu_episode := 1
var _phone_touch := OS.get_name() == "Android"
var _phone_pressed := -1


func _ready() -> void:
	if not session_driver.selecting_arcade or not session_driver.lobby.hosting:
		change_scene.call_deferred("res://scenes/network_lobby.tscn")
		return
	_arcade_menu = 9
	_arcade_sel = session_driver.arcade_row
	var restored: Dictionary = session_driver.restored_shop_menu()
	var continuation: Dictionary = session_driver.continuation_menu()
	if session_driver.continuing and continuation.is_empty() and restored.is_empty():
		session_driver.stop()
		change_scene.call_deferred("res://scenes/network_lobby.tscn")
		return
	var preview := {}
	_menu_episode = session_driver.selected_episode
	if not restored.is_empty():
		preview = {"entry": restored.script}
		_menu_episode = restored.episode
	elif not continuation.is_empty():
		preview = {"entry": continuation.script}
		_menu_episode = continuation.get("episode", _menu_episode)
	else:
		preview = Rules.new(Game.data_dir).first_level(_menu_episode, session_driver.selected_difficulty)
	if preview.is_empty():
		session_driver.stop()
		change_scene.call_deferred("res://scenes/network_lobby.tscn")
		return
	Music.play_song(Music.shop_song(_menu_episode, int(preview.entry.section)))
	_state = {"menu": 9, "sel": 2, "loadout": PackedInt32Array([11, 1, 1, 0, 1, 4, 2, 0, 0, 0, 0]), "cash": 0}
	if not restored.is_empty():
		_state.loadout = restored.loadout.duplicate()
		var cash: PackedByteArray = restored.cash[0].hex_decode()
		cash.reverse()
		_state.cash = cash.decode_s64(0)
	elif not continuation.is_empty():
		_state.loadout = continuation.earned.loadout.duplicate()
		_state.cash = continuation.earned.cash
	vga.load_pic(VGA_SCREEN, 1, true)
	_background = vga.indices(VGA_SCREEN)
	_render()


func _render() -> void:
	idle = false
	_render_arcade()


func _arcade_item_metadata(row: int) -> Dictionary:
	return {"unavailable": row in [1, 2]}


func _decorate_arcade() -> void:
	for i in 2:
		vga.text_shade(
			VGA_SCREEN,
			25,
			50 + 10 * i,
			"%s %s" % [TyrianText.L("miscText_%d" % (40 + i)), session_driver.continuation_cash(i)],
			15,
			0,
			TyrianText.FULL_SHADE
		)
		vga.dstring(VGA_SCREEN, 186, 70 + i * 32, "%s %d" % [TyrianText.L("net_phone"), i + 1], NORMAL_FONT)
	vga.text_shade(VGA_SCREEN, 10, 187, TyrianText.L("net_connection_test"), 14, 1, 2)


func _arcade_action(action: StringName) -> void:
	if action in [TyrianControls.LEFT, TyrianControls.RIGHT]:
		return
	if action in [TyrianControls.UP, TyrianControls.DOWN]:
		var rows := [2, 5, 6]
		var direction := -1 if action == TyrianControls.UP else 1
		_arcade_sel = rows[posmod(rows.find(_arcade_sel) + direction, rows.size())]
		_state.sel = _arcade_sel
		Sfx.play(Sfx.CURSOR)
		_render()
		return
	super._arcade_action(action)


func _arcade_function() -> void:
	if _arcade_sel == 2:
		if session_driver.continuing:
			if not session_driver.start_continuation_from_arcade():
				return
		else:
			session_driver.finish_arcade_menu()
		change_scene.call("res://scenes/network_lobby.tscn")
	elif _arcade_sel == 6:
		_quit_request()
	elif _arcade_sel == 5 and session_driver.begin_options():
		change_scene.call("res://scenes/network_options.tscn")
	else:
		Sfx.play(Sfx.SPRING)


func _quit_request() -> void:
	idle = false
	if await quit_request_msg(TyrianText.L("miscText_28"), TyrianText.L("miscText_30")):
		session_driver.stop()
		change_scene.call(Game.SCENE_TITLE)
	else:
		_render()


func handle_event(event: InputEvent) -> void:
	# Help is a separate review step; preserve shared navigation.
	if TyrianControls.global_pressed(event, TyrianControls.HELP):
		return
	super.handle_event(event)


func handle_mouse(event: InputEvent) -> void:
	if not _phone_touch or modal_active:
		if (
			not modal_active
			and event is InputEventMouse
			and _arcade_row_2p_at(Vector2i(event.position.floor()), 6) in [1, 2]
		):
			return
		super.handle_mouse(event)
		return
	if not idle:
		return
	var p := Vector2i(event.position.floor())
	var row := _arcade_row_2p_at(p, 6)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_phone_pressed = row
		elif row >= 0 and row == _phone_pressed:
			_phone_pressed = -1
			if row in [0, 3, 4]:
				_arcade_sel = row + 2
				Sfx.play(Sfx.CLICK)
				_arcade_function()
		else:
			_phone_pressed = -1
	elif event is InputEventMouseMotion and row != _phone_pressed:
		_phone_pressed = -1


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_phone_pressed = -1


func _exit_tree() -> void:
	if session_driver.selecting_arcade:
		session_driver.stop()

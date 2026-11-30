## One original name-entry screen. Backend alone owns qualification and saves.
extends "res://scripts/network_story_view.gd"

signal completed(table: Dictionary)
signal failed(reason: String)
var _connection: Node
var _name_stage := {}
var _released := false
var _reported := false
var _submitted := false


func bind(connection: Node) -> bool:
	if (
		is_inside_tree()
		or is_instance_valid(_connection)
		or not is_instance_valid(connection)
		or not connection.running()
	):
		return false
	var stage: Dictionary = connection.high_scores_for_view()
	var entry: Dictionary = stage.get("entry", {})
	var role: int = connection.player_for_view()
	if (
		role not in [1, 2]
		or stage.get("phase") != "name"
		or not Config.hex_string(stage.get("source"), 64)
		or not Config.hex_string(stage.get("digest"), 64)
		or not Config.integer(stage.get("serial"), 1, 5)
		or entry.get("source") != stage.get("source")
		or not Config.integer(entry.get("score"), 0, 0x7fffffffffffffff)
		or not Config.integer(entry.get("player"), 0, 1)
		or not Config.integer(entry.get("mutators"), 0, 255)
		or not preload("res://scripts/network_high_score_wire.gd").valid_name(stage.get("text"))
	):
		return false
	_connection = connection
	_name_stage = stage.duplicate(true)
	_role = role
	_connection.changed.connect(_sync_name)
	return _role in [1, 2]


func _run() -> void:
	if _released or _name_stage.is_empty():
		return
	_active = true
	var entry: Dictionary = _name_stage.entry
	var result := await _enter_name(
		entry.score, entry.player, true, false, entry.mutators, HighScores.mutator_multiplier(entry.mutators)
	)
	if not _live():
		return
	if _role == 1:
		_submitted = true
		if not _connection.high_score_action("submit", _name_stage.serial, result.name, result.cancel):
			_abort("name_submission_failed")
			return
	while _live():
		_sync_name()
		await get_tree().process_frame


func _name_entry_ready() -> void:
	if not _live():
		return
	if not _connection.high_score_action("ready", _name_stage.serial):
		_abort("name_ready_failed")
	else:
		_sync_name()


func _name_initial_text() -> String:
	return _connection.high_scores_for_view().get("text", "") if is_instance_valid(_connection) else ""


func _name_changed() -> void:
	if _live() and _role == 1 and not _submitted:
		if not _connection.high_score_action("edit", _name_stage.serial, _name_text):
			_abort("name_edit_failed")


func _sync_name() -> void:
	if _released or _reported or not is_instance_valid(_connection):
		return
	if not _connection.running():
		_abort("name_session_closed")
		return
	var stage: Dictionary = _connection.high_scores_for_view()
	if stage.get("source") != _name_stage.source:
		_abort("name_source_changed")
		return
	if stage.get("phase") == "table" and stage.serial == _name_stage.serial + 1 and stage.entry == _name_stage.entry:
		_reported = true
		_active = false
		_hide_name_keyboard()
		name_entry = false
		mouse_cursor = false
		_name_touch.cancel()
		_name_keys.clear()
		completed.emit(stage)
	elif stage.get("digest") != _name_stage.digest:
		_abort("name_stage_changed")
	elif _role == 2 and name_entry and _name_text != stage.text:
		_name_text = stage.text
		_name_redraw = true


func _network_name_input_enabled() -> bool:
	return _live() and _role == 1 and name_entry and _name_ready and not _submitted


func _input(event: InputEvent) -> void:
	if _role == 2 and not _released and TyrianControls.menu_action(event) == TyrianControls.BACK:
		_abort("left_name_entry")
	elif _network_name_input_enabled():
		super._input(event)


func present(surf := VGA_SCREEN) -> void:
	if _live() and _role == 2:
		var prompt := TyrianText.L("net_wait_host")
		TyrianText.out_text_adjust(
			self, TyrianText.font_center(prompt, SMALL_FONT), 180, prompt, 15, 0, SMALL_FONT, false
		)
	super.present(surf)


func _abort(reason: String) -> void:
	if _released or _reported:
		return
	_reported = true
	_fail(reason)
	_hide_name_keyboard()
	failed.emit(reason)


func release() -> void:
	_released = true
	_active = false
	_hide_name_keyboard()
	_name_keys.clear()
	_name_touch.cancel()
	name_entry = false
	mouse_cursor = false
	_reset_story_input()
	if is_instance_valid(_connection) and _connection.changed.is_connected(_sync_name):
		_connection.changed.disconnect(_sync_name)
	_connection = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		release()

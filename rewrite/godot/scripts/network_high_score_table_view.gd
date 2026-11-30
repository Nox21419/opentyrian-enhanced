## Original post-entry table; backend owns rows, ordering and progression.
extends "res://scripts/network_story_view.gd"

const Model := preload("res://scripts/network_episode_high_scores.gd")
signal completed(next_stage: Dictionary)
signal failed(reason: String)
var _connection: Node
var _table_stage := {}
var _next_stage := {}
var _released := false
var _reported := false
var _table_ready := false
var _advance_requested := false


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
		or stage.get("phase") != "table"
		or not Config.hex_string(stage.get("source"), 64)
		or not Config.hex_string(stage.get("digest"), 64)
		or not Config.integer(stage.get("serial"), 2, 4)
		or entry.get("source") != stage.source
		or entry.get("table") not in [11, 13, 15, 17, 19]
		or not Config.integer(entry.get("slot"), 0, 2)
		or not Model.valid_rows(stage.get("rows"))
	):
		return false
	_connection = connection
	_table_stage = stage.duplicate(true)
	_role = role
	_local_red = connection.story_context().get("warning_red", false)
	_connection.changed.connect(_sync_table)
	return true


func _run() -> void:
	if _released or _table_stage.is_empty():
		return
	_active = true
	await _show_table(_table_stage.entry.table, _table_stage.entry.slot, false)
	if _live() and not _next_stage.is_empty():
		_reported = true
		_active = false
		completed.emit(_next_stage.duplicate(true))


func _high_score_rows(_table: int) -> Array:
	return _table_stage.rows.duplicate(true)


func _high_score_episode() -> int:
	return 1 + int((_table_stage.entry.table - 11) / 2)


func _high_score_prompt() -> String:
	return _story_prompt()


func _wait_high_score_table() -> void:
	if not _live():
		return
	_table_ready = true
	var skipped := _frame_count_max == 0
	if not _connection.high_score_action("ready", _table_stage.serial):
		_abort("table_ready_failed")
		return
	while _live() and _next_stage.is_empty():
		if _role == 1 and not _advance_requested and (skipped or _any_button()):
			_advance_requested = true
			if not _connection.high_score_action("advance", _table_stage.serial):
				_abort("table_advance_failed")
				return
		_sync_table()
		await get_tree().process_frame


func _sync_table() -> void:
	if _released or _reported or not is_instance_valid(_connection):
		return
	if not _connection.running():
		_abort("table_session_closed")
		return
	var stage: Dictionary = _connection.high_scores_for_view()
	if stage.get("source") != _table_stage.source:
		_abort("table_source_changed")
	elif stage.get("digest") == _table_stage.digest:
		pass
	elif _table_ready and stage.get("serial") == _table_stage.serial + 1 and stage.get("phase") in ["name", "done"]:
		_next_stage = stage.duplicate(true)
	else:
		_abort("table_stage_changed")


func fade_palette(steps: int, first := 0, last := 255, surf := VGA_SCREEN) -> void:
	await fade_palette_over_pointer(steps, first, last, surf)


func _input(event: InputEvent) -> void:
	if not _released and _role == 2 and TyrianControls.menu_action(event) == TyrianControls.BACK:
		_abort("left_high_score_table")
	else:
		super._input(event)


func _abort(reason: String) -> void:
	if _released or _reported:
		return
	_reported = true
	_fail(reason)
	failed.emit(reason)


func release() -> void:
	_released = true
	_active = false
	_reset_story_input()
	if is_instance_valid(_connection) and _connection.changed.is_connected(_sync_table):
		_connection.changed.disconnect(_sync_table)
	_connection = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		release()

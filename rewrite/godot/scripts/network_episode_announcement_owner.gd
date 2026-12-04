## Session-owned announcement; no reward/episode/profile effects.
extends "res://scripts/network_episode_announcement_view.gd"

signal completed
signal failed(reason: String)
var _connection: Node
var _decision := 0
var _released := false
var _reported := false
var _finished_here := false
var _failed_once := false


func bind(connection: Node, decision: int) -> bool:
	if (
		is_inside_tree()
		or is_instance_valid(_connection)
		or not is_instance_valid(connection)
		or not connection.running()
	):
		return false
	var descriptor: Dictionary = _owned_descriptor(connection, decision)
	if not bind_announcement(descriptor, connection.player_for_view()):
		return false
	_connection = connection
	_decision = decision
	page_ready.connect(_ready_page)
	advance_requested.connect(_request_page)
	finished.connect(_finished_locally)
	connection.changed.connect(_sync)
	return true


func _run() -> void:
	if _released or not is_instance_valid(_connection):
		return
	if not _prepare_owned_announcement():
		_abort("announcement_preparation_failed")
		return
	if _owned_for_view() != _descriptor:
		_abort("announcement_source_changed")
		return
	await super._run()
	_sync()


func _ready_page(page: int, digest: String) -> void:
	if not _owned_action("ready", page, digest):
		_abort("announcement_ready_failed")
	else:
		_sync()


func _request_page(page: int, digest: String) -> void:
	if not _owned_action("advance", page, digest):
		_abort("announcement_advance_failed")
	else:
		_sync()


func _finished_locally(_source_digest: String) -> void:
	_finished_here = true
	if not _owned_action("finish", 1, "", context_state()):
		_abort("announcement_finish_failed")
	else:
		_sync()


func _sync() -> void:
	if _released or _reported or not is_instance_valid(_connection):
		return
	if not _connection.running():
		_abort("announcement_session_closed")
		return
	if _owned_descriptor(_connection, _decision) != _descriptor:
		_abort("announcement_source_changed")
		return
	if _active and _page_ready and not _committed.has(1) and _owned_committed_page() == 1:
		if not commit_page(1, _digest):
			_abort("announcement_commit_failed")
			return
	if _finished_here and _owned_complete():
		_reported = true
		completed.emit()


func _live() -> bool:
	return not _released and super._live()


func _input(event: InputEvent) -> void:
	if not _released and (_role == 2 or _finished_here) and TyrianControls.menu_action(event) == TyrianControls.BACK:
		_abort("left_announcement")
	else:
		super._input(event)


func _abort(reason: String) -> void:
	if _released or _failed_once:
		return
	_failed_once = true
	_reported = true
	_fail(reason)
	failed.emit(reason)


func release() -> void:
	_released = true
	_active = false
	_reset_story_input()
	if is_instance_valid(_connection) and _connection.changed.is_connected(_sync):
		_connection.changed.disconnect(_sync)
	if page_ready.is_connected(_ready_page):
		page_ready.disconnect(_ready_page)
	if advance_requested.is_connected(_request_page):
		advance_requested.disconnect(_request_page)
	if finished.is_connected(_finished_locally):
		finished.disconnect(_finished_locally)
	_connection = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		release()


func _owned_descriptor(connection: Node, decision: int) -> Dictionary:
	return connection.episode_announcement_descriptor(decision)


func _prepare_owned_announcement() -> bool:
	return _connection.prepare_episode_announcement(_decision)


func _owned_for_view() -> Dictionary:
	return _connection.announcement_for_view(_decision)


func _owned_committed_page() -> int:
	return _connection.announcement_committed_page(_decision)


func _owned_complete() -> bool:
	return _connection.announcement_complete(_decision)


func _owned_action(action: String, page: int, digest: String, context := {}) -> bool:
	return _connection.announcement_action(_decision, action, page, digest, context)

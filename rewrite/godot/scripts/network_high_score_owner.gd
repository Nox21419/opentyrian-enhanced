## Session-owned name/table sequence and post-high-score held checkpoint.
extends TyrianScreen

const NameView := preload("res://scripts/network_high_score_name_view.gd")
const TableView := preload("res://scripts/network_high_score_table_view.gd")
signal completed
signal failed(reason: String)
var _connection: Node
var _decision := 0
var _source := ""
var _view: Node
var _view_serial := 0
var _generation := 0
var _queued := false
var _released := false
var _failed := false
var _reported := false
var _done_ready := false
var _done_finished := false
var _scores_started := false


func bind(connection: Node, decision: int) -> bool:
	if (
		is_inside_tree()
		or is_instance_valid(_connection)
		or not is_instance_valid(connection)
		or decision not in [1, 2]
	):
		return false
	if not connection.running() or not connection.story_complete(decision):
		return false
	var ending: Dictionary = connection.episode_end_plan(decision)
	if ending.is_empty():
		return false
	_connection = connection
	_decision = decision
	_source = ending.digest
	_connection.changed.connect(_queue_sync)
	return true


func _ready() -> void:
	mouse_cursor = false
	_start.call_deferred()


func _start() -> void:
	if not _live():
		return
	vga.clear(VGA_SCREEN, 0)
	present()
	if not _prepare_effects():
		_abort("episode_effect_preparation_failed")
	else:
		_queue_sync()


func _prepare_effects() -> bool:
	return _connection.prepare_episode_effects(_decision)


func _finish_effects() -> bool:
	if not _connection.episode_effects_complete():
		return false
	var descriptor: Dictionary = _connection.episode_effect_descriptor(_decision)
	var receipt: Dictionary = _connection.episode_effect_receipt()
	if (
		descriptor.is_empty()
		or descriptor.get("ending") != _source
		or receipt.get("descriptor") != descriptor.get("digest")
	):
		_abort("episode_effect_source_changed")
		return false
	if not _connection.publish_episode_effects(descriptor.digest):
		_abort("episode_effect_publication_failed")
		return false
	return true


func _queue_sync() -> void:
	if not _live() or _queued:
		return
	_queued = true
	_sync.call_deferred(_generation)


func _sync(generation: int) -> void:
	if generation != _generation or not _live():
		return
	_queued = false
	if not _connection.running():
		_abort("high_score_session_closed")
		return
	if not _scores_started:
		if not _finish_effects():
			return
		_scores_started = true
		if not _prepare_scores():
			_abort("high_score_preparation_failed")
			return
	if is_instance_valid(_view):
		return
	var stage: Dictionary = _connection.high_scores_for_view()
	if stage.is_empty():
		return  # Guest backend is waiting for the authenticated host OPEN.
	if stage.get("source") != _source:
		_abort("high_score_source_changed")
		return
	if stage.phase in ["name", "table"]:
		var view := _make_view(stage.phase)
		if not view.bind(_connection):
			view.free()
			_abort("high_score_view_binding_failed")
			return
		_view = view
		_view_serial = stage.serial
		view.completed.connect(_view_completed.bind(view.get_instance_id(), _view_serial, _generation))
		view.failed.connect(_view_failed.bind(view.get_instance_id(), _generation))
		add_child(view)
	elif stage.phase == "done":
		vga.clear(VGA_SCREEN, 0)
		present()
		if not _done_ready:
			_done_ready = true
			if not _connection.high_score_action("ready", stage.serial):
				_abort("high_score_done_ready_failed")
				return
		if not _done_finished:
			_done_finished = true
			if not _connection.high_score_action("finish", stage.serial):
				_abort("high_score_finish_failed")
				return
		if not _reported and _connection.high_scores_complete():
			_reported = true
			completed.emit()
	else:
		_abort("unsupported_high_score_stage")


func _make_view(phase: String) -> Node:
	return NameView.new() if phase == "name" else TableView.new()


func _prepare_scores() -> bool:
	return _connection.prepare_high_scores(_decision)


func _view_completed(stage: Dictionary, identity: int, serial: int, generation: int) -> void:
	if not _live() or generation != _generation or not is_instance_valid(_view) or _view.get_instance_id() != identity:
		return
	if stage.get("source") != _source or stage.get("serial") != serial + 1:
		_abort("high_score_view_lineage_changed")
		return
	_release_view()
	_queue_sync()


func _view_failed(reason: String, identity: int, generation: int) -> void:
	if _live() and generation == _generation and is_instance_valid(_view) and _view.get_instance_id() == identity:
		_abort(reason)


func _release_view() -> void:
	if is_instance_valid(_view):
		_view.release()
		remove_child(_view)
		_view.queue_free()
	_view = null
	_view_serial = 0


func _live() -> bool:
	return not _released and not _failed and is_inside_tree() and is_instance_valid(_connection)


func _input(event: InputEvent) -> void:
	if _live() and not is_instance_valid(_view) and TyrianControls.menu_action(event) == TyrianControls.BACK:
		_abort("left_ending")


func _abort(reason: String) -> void:
	if _released or _failed:
		return
	_failed = true
	_release_view()
	failed.emit(reason)


func release() -> void:
	_released = true
	_generation += 1
	_release_view()
	if is_instance_valid(_connection) and _connection.changed.is_connected(_queue_sync):
		_connection.changed.disconnect(_queue_sync)
	_connection = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		release()

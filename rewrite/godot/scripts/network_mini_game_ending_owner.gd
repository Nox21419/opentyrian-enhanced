## Original restored ending on both phones; host advances. No profile effects.
extends "res://scripts/network_episode_score_owner.gd"


func bind(connection: Node, decision: int) -> bool:
	if is_inside_tree() or is_instance_valid(_connection) or decision != 1:
		return false
	if not is_instance_valid(connection) or not connection.prepare_restored_episode_ending_plan():
		return false
	var plan: Dictionary = connection.restored_episode_ending_plan()
	if plan.is_empty():
		return false
	_connection = connection
	_decision = decision
	_expected_source = plan.digest
	_role = connection.player_for_view()
	page_ready.connect(_ready_page)
	advance_requested.connect(_request_page)
	finished.connect(_finished_locally)
	_connection.changed.connect(_sync)
	return _role in [1, 2]


func _prepare_presentation(background: String) -> bool:
	return _connection.prepare_restored_episode_ending(background)


func _descriptor_for_view() -> Dictionary:
	return _connection.restored_episode_ending_for_view()


func _ready_page(page: int, digest: String) -> void:
	if not _connection.mark_restored_ending_ready(page, digest):
		_abort("restored_ending_ready_failed")
	else:
		_sync()


func _request_page(page: int, digest: String) -> void:
	if not _connection.request_restored_ending_advance(page, digest):
		_abort("restored_ending_advance_failed")
	else:
		_sync()


func _finished_locally(_source_digest: String) -> void:
	_local_finished = true
	if not _connection.mark_restored_ending_finished(context_state()):
		_abort("restored_ending_finish_failed")
	else:
		_sync()


func _sync() -> void:
	if _released or _reported or not is_instance_valid(_connection):
		return
	if not _connection.running():
		_abort("restored_ending_session_closed")
		return
	if _active and _page_ready and not _committed.has(_page) and _connection.restored_ending_committed_page() >= _page:
		if not commit_page(_page, _digest):
			_abort("restored_ending_commit_failed")
			return
	if _local_finished and not _connection.restored_episode_ending_receipt().is_empty():
		_reported = true
		completed.emit()

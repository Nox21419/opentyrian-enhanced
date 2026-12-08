## Original replay ending on both phones; host advances. No profile effects.
extends "res://scripts/network_episode_score_owner.gd"


func bind(connection: Node, decision: int) -> bool:
	if is_inside_tree() or is_instance_valid(_connection) or decision != 1 or not is_instance_valid(connection):
		return false
	return bind_prepared(connection, connection.prepare_replay_ending_entry())


func bind_prepared(connection: Node, binding: Dictionary) -> bool:
	if is_inside_tree() or is_instance_valid(_connection) or not is_instance_valid(connection):
		return false
	if not connection.replay_ending_entry_current(binding):
		return false
	_connection = connection
	_decision = 1
	_expected_source = binding.plan.digest
	_role = connection.player_for_view()
	page_ready.connect(_ready_page)
	advance_requested.connect(_request_page)
	finished.connect(_finished_locally)
	_connection.changed.connect(_sync)
	return _role in [1, 2]


func _prepare_presentation(background: String) -> bool:
	return _connection.prepare_replay_ending_pages(background)


func _descriptor_for_view() -> Dictionary:
	return _connection.replay_ending_for_view()


func _ready_page(page: int, digest: String) -> void:
	if not _connection.mark_replay_ending_ready(page, digest):
		_abort("replay_ending_ready_failed")
	else:
		_sync()


func _request_page(page: int, digest: String) -> void:
	if not _connection.request_replay_ending_advance(page, digest):
		_abort("replay_ending_advance_failed")
	else:
		_sync()


func _finished_locally(_source_digest: String) -> void:
	_local_finished = true
	if not _connection.mark_replay_ending_finished(context_state()):
		_abort("replay_ending_finish_failed")
	else:
		_sync()


func _sync() -> void:
	if _released or _reported or not is_instance_valid(_connection):
		return
	if not _connection.running():
		_abort("replay_ending_session_closed")
		return
	if _active and _page_ready and not _committed.has(_page) and _connection.replay_ending_committed_page() >= _page:
		if not commit_page(_page, _digest):
			_abort("replay_ending_commit_failed")
			return
	if _local_finished and _connection.replay_ending_complete():
		_reported = true
		completed.emit()

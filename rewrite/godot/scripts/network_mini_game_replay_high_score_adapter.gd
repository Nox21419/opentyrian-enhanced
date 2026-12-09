## Owned replay facade for unchanged original name/table connection contracts.
extends Node

signal changed
var _backend: Node
var _source := ""
var _publication := ""
var _released := false


func bind(backend: Node) -> bool:
	if _released or is_instance_valid(_backend) or not is_instance_valid(backend) or not backend.running():
		return false
	var inputs: Dictionary = backend.replay_high_score_inputs()
	if inputs.is_empty():
		return false
	_backend = backend
	_source = inputs.ending.ending.digest
	_publication = inputs.publication.digest
	_backend.changed.connect(_changed)
	return true


func running() -> bool:
	return not _released and is_instance_valid(_backend) and _backend.running()


func current() -> bool:
	if not running():
		return false
	var inputs: Dictionary = _backend.replay_high_score_inputs()
	return (
		not inputs.is_empty() and inputs.ending.ending.digest == _source and inputs.publication.digest == _publication
	)


func player_for_view() -> int:
	return _backend.player_for_view() if running() else 0


func story_context() -> Dictionary:
	return _backend.story_context().duplicate(true) if running() else {}


func high_scores_for_view() -> Dictionary:
	return _backend.replay_high_scores_for_view() if current() else {}


func high_score_action(action: String, serial: int, name := "", cancel := false) -> bool:
	return current() and _backend.replay_high_score_action(action, serial, name, cancel)


func high_scores_complete() -> bool:
	return not checkpoint().is_empty()


func prepare_scores() -> bool:
	return current() and _backend.prepare_replay_high_scores()


func checkpoint() -> Dictionary:
	return _backend.replay_high_score_checkpoint() if current() else {}


func _changed() -> void:
	if not _released:
		changed.emit()


func release() -> void:
	_released = true
	if is_instance_valid(_backend) and _backend.changed.is_connected(_changed):
		_backend.changed.disconnect(_changed)
	_backend = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		release()

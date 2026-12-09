## Original replay name/table views; completion requires this owner's final handoff.
extends "res://scripts/network_high_score_owner.gd"

const ReplayAdapter := preload("res://scripts/network_mini_game_replay_high_score_adapter.gd")
var _adapter: Node


func bind(connection: Node, decision: int) -> bool:
	if is_inside_tree() or is_instance_valid(_connection) or _released or decision != 1:
		return false
	var adapter := ReplayAdapter.new()
	if not adapter.bind(connection):
		adapter.free()
		return false
	_adapter = adapter
	add_child(adapter)
	_connection = adapter
	_decision = 1
	_source = adapter.get("_source")
	_connection.changed.connect(_queue_sync)
	return true


func _prepare_effects() -> bool:
	return _finish_effects()


func _finish_effects() -> bool:
	return is_instance_valid(_adapter) and _adapter.current()


func _sync(generation: int) -> void:
	if generation != _generation or not _live():
		return
	if not _adapter.current():
		_abort("replay_high_score_source_changed")
		return
	super._sync(generation)


func _prepare_scores() -> bool:
	return _adapter.prepare_scores()


func checkpoint() -> Dictionary:
	if not _reported or _failed or _released or not is_inside_tree() or not is_instance_valid(_adapter):
		return {}
	return _adapter.checkpoint()


func release() -> void:
	super.release()
	if is_instance_valid(_adapter):
		_adapter.release()

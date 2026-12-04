## Original host name entry/shared tables after restored effects are published.
extends "res://scripts/network_high_score_owner.gd"


func bind(connection: Node, decision: int) -> bool:
	if is_inside_tree() or is_instance_valid(_connection) or not is_instance_valid(connection) or decision != 1:
		return false
	if not connection.running() or not connection.restored_episode_effects_published():
		return false
	var plan: Dictionary = connection.restored_episode_ending_plan()
	if plan.is_empty():
		return false
	_connection = connection
	_decision = 1
	_source = plan.digest
	_connection.changed.connect(_queue_sync)
	return true


func _prepare_effects() -> bool:
	return _finish_effects()


func _finish_effects() -> bool:
	return (
		_connection.restored_episode_effects_published()
		and _connection.restored_episode_ending_plan().get("digest") == _source
	)


func _prepare_scores() -> bool:
	return _connection.prepare_restored_high_scores()

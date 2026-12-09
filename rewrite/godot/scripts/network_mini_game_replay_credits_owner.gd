## Original credits presentation owned by one current replay post-score route.
extends "res://scripts/network_episode_credits_owner.gd"

const Data := preload("res://scripts/network_story_script.gd")
var _route := {}


func bind(connection: Node, decision: int) -> bool:
	if _released or _failed_once or is_inside_tree() or is_instance_valid(_connection) or decision != 1:
		return false
	if not is_instance_valid(connection) or not connection.running():
		return false
	var route: Dictionary = connection.replay_post_score_route()
	if route.is_empty() or not route.credits_required:
		return false
	_route = route.duplicate(true)
	if not super.bind(connection, decision):
		_route.clear()
		return false
	return true


func _owned_descriptor(connection: Node, decision: int) -> Dictionary:
	if _released or decision != 1 or _route.is_empty() or not is_instance_valid(connection) or not connection.running():
		return {}
	var current: Dictionary = connection.replay_post_score_route()
	return current.credits.duplicate(true) if current == _route else {}


func _prepare_owned_credits() -> bool:
	return not _owned_descriptor(_connection, _decision).is_empty() and _connection.prepare_replay_credits()


func _owned_credits_for_view() -> Dictionary:
	return _owned_descriptor(_connection, _decision)


func _owned_action(action: String, page: int, digest: String, context := {}) -> bool:
	return (
		not _owned_descriptor(_connection, _decision).is_empty()
		and _connection.replay_credits_action(action, page, digest, context)
	)


func _owned_committed_page() -> int:
	return (
		_connection.replay_credits_committed_page() if not _owned_descriptor(_connection, _decision).is_empty() else 0
	)


func _owned_complete() -> bool:
	return (
		not _owned_descriptor(_connection, _decision).is_empty() and not _connection.replay_credits_receipt().is_empty()
	)


func checkpoint() -> Dictionary:
	if _released or _failed_once or not _reported or not _finished_here or not is_inside_tree():
		return {}
	if _owned_descriptor(_connection, _decision).is_empty():
		return {}
	var receipt: Dictionary = _connection.replay_credits_receipt()
	if receipt != Data.receipt(_descriptor, context_state()):
		return {}
	var result := {
		"domain": "replay_credits_scene_checkpoint",
		"route": _route.digest,
		"credits": receipt.duplicate(true),
		"held": true
	}
	result["digest"] = Data.digest(result)
	return result


func release() -> void:
	super.release()
	_route.clear()

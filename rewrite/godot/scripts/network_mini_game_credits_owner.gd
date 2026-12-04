## The original approved both-phone credits, bound to restored post-score ownership.
extends "res://scripts/network_episode_credits_owner.gd"


func _owned_descriptor(connection: Node, _decision: int) -> Dictionary:
	return connection.restored_credits_descriptor()


func _prepare_owned_credits() -> bool:
	return _connection.prepare_restored_credits()


func _owned_credits_for_view() -> Dictionary:
	return _connection.restored_credits_for_view()


func _owned_action(action: String, page: int, digest: String, context := {}) -> bool:
	return _connection.restored_credits_action(action, page, digest, context)


func _owned_committed_page() -> int:
	return _connection.restored_credits_committed_page()


func _owned_complete() -> bool:
	return _connection.restored_credits_complete()

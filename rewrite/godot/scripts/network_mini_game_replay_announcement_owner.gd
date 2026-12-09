## The original approved both-phone announcement, bound to replay post-score ownership.
extends "res://scripts/network_episode_announcement_owner.gd"


func _owned_descriptor(connection: Node, _decision: int) -> Dictionary:
	return connection.replay_announcement_descriptor()


func _prepare_owned_announcement() -> bool:
	return _connection.prepare_replay_announcement()


func _owned_for_view() -> Dictionary:
	return _connection.replay_announcement_for_view()


func _owned_action(action: String, page: int, digest: String, context := {}) -> bool:
	return _connection.replay_announcement_action(action, page, digest, context)


func _owned_committed_page() -> int:
	return _connection.replay_announcement_committed_page()


func _owned_complete() -> bool:
	return _connection.replay_announcement_complete()

## Original shared post-shop story with restored source ownership.
extends "res://scripts/network_entry_story_owner.gd"


func _owned_route(connection: Node, _decision: int) -> Dictionary:
	return connection.restored_episode_after_shop()


func _owned_prepare(background: String) -> bool:
	return _connection.prepare_restored_after_shop_story(background)


func _owned_for_view() -> Dictionary:
	return _connection.restored_after_shop_story_for_view()


func _owned_ready(page: int, digest: String) -> bool:
	return _connection.restored_after_shop_story_action("ready", page, digest)


func _owned_advance(page: int, digest: String) -> bool:
	return _connection.restored_after_shop_story_action("advance", page, digest)


func _owned_finish(context: Dictionary) -> bool:
	return _connection.restored_after_shop_story_action("finish", 1, "", context)


func _owned_committed_page() -> int:
	return _connection.restored_after_shop_story_committed_page()


func _owned_complete() -> bool:
	return _connection.restored_after_shop_story_complete()

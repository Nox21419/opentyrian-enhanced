## Detached original palette-5 announcement. Caller owns agreement and adoption.
extends "res://scripts/network_story_view.gd"

const Announcement := preload("res://scripts/network_episode_announcement.gd")


func bind_announcement(descriptor: Dictionary, role: int) -> bool:
	return not is_inside_tree() and Announcement.valid(descriptor) and _bind_descriptor(descriptor, role)


func bind_script(_script: Dictionary, _source: String, _role: int, _context := {}, _background := "") -> bool:
	return false


func _run() -> void:
	if not Announcement.valid(_descriptor):
		return
	_active = true
	_page = 1
	_digest = page_digest(1)
	await _next_episode_announcement(_script.episode_announcement.episode)
	if not _live():
		return
	if not _committed.has(1):
		_fail("announcement_finished_before_commit")
		return
	_active = false
	finished.emit(_source)


func _wait_any_button() -> void:
	_reset_story_input()
	await _wait_page(false)

## Approved original mini-game Statistics on both phones; host advances.
extends "res://scripts/network_debrief.gd"

const ReturnRoute := preload("res://scripts/network_mini_game_return.gd")
var _return_identity := ""


## Never disguise a mini-game terminal as an ordinary Arcade result.
func bind(
	_result: RefCounted,
	_config: Dictionary,
	_role: int,
	_elapsed_seconds: int,
	_continuation := false,
	_bonus_completion := false
) -> bool:
	return false


func bind_return(route: ReturnRoute, role: int, elapsed_seconds: int) -> bool:
	if is_inside_tree() or not _snapshot.is_empty() or route == null or role not in [1, 2] or elapsed_seconds < 0:
		return false
	var owned := route.descriptor()
	if owned.is_empty() or not owned.show_statistics or owned.debrief.is_empty():
		return false
	_snapshot = owned.debrief.duplicate(true)
	_episode = owned.restore.episode
	_role = role
	_elapsed_seconds = elapsed_seconds
	_return_identity = owned.digest
	return true


func _debrief_two_players() -> bool:
	# Alive TIME WAR is original one-player-action, even in a network campaign.
	return false

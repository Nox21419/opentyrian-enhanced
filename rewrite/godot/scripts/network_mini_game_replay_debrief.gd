## Same approved original one-player Statistics, bound to owned replay evidence.
extends "res://scripts/network_mini_game_debrief.gd"

const ReplayReturn := preload("res://scripts/network_mini_game_replay_return.gd")


func bind_return(_route: ReturnRoute, _role: int, _elapsed_seconds: int) -> bool:
	return false


func bind_replay_return(route: ReplayReturn, role: int, elapsed_seconds: int) -> bool:
	if is_inside_tree() or not _snapshot.is_empty() or route == null or role not in [1, 2] or elapsed_seconds < 0:
		return false
	var owned := route.descriptor()
	if owned.is_empty() or not owned.show_statistics or owned.debrief.is_empty():
		return false
	_snapshot = owned.debrief.duplicate(true)
	_episode = owned.campaign.settings.episode
	_role = role
	_elapsed_seconds = elapsed_seconds
	_return_identity = owned.digest
	return true

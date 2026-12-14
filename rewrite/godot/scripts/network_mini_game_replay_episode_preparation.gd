## Separate replay grammar; unchanged independently owned native preparation.
extends "res://scripts/network_mini_game_episode_preparation.gd"

const ReplayIntent := preload("res://scripts/network_mini_game_replay_episode_load.gd")


func _valid_load_manifest(manifest: Dictionary) -> bool:
	return ReplayIntent.valid_manifest(manifest)

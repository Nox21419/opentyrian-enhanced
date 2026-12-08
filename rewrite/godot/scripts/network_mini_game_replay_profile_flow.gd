## Replay local profile receipt barrier. Ordinary/restored domains remain separate.
extends "res://scripts/network_episode_effect_flow.gd"

const ReplayModel := preload("res://scripts/network_mini_game_replay_effects.gd")
const ReplayWire := preload("res://scripts/network_mini_game_replay_profile_wire.gd")


func _descriptor_valid(descriptor: Dictionary) -> bool:
	return ReplayModel.valid(descriptor)


func _message_valid(message: Dictionary) -> bool:
	return ReplayWire.valid(message)

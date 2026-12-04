## Restored completion receipt barrier; ordinary flow defaults remain separate.
extends "res://scripts/network_episode_effect_flow.gd"

const RestoredModel := preload("res://scripts/network_mini_game_effects.gd")
const RestoredWire := preload("res://scripts/network_mini_game_effect_receipt_wire.gd")


func _descriptor_valid(descriptor: Dictionary) -> bool:
	return RestoredModel.valid(descriptor)


func _message_valid(message: Dictionary) -> bool:
	return RestoredWire.valid(message)

extends "res://scripts/network_reward_agreement.gd"

const RestoredModel := preload("res://scripts/network_mini_game_reward.gd")
const RestoredWire := preload("res://scripts/network_mini_game_reward_protocol.gd")


func begin_restored(context: Dictionary, source: Dictionary) -> bool:
	if not RestoredModel.valid_context(source) or context.get("decision") != 1:
		return _fail("invalid_restored_reward_source")
	for field in ["session", "epoch", "tick"]:
		if context.get(field) != source.ending[field]:
			return _fail("invalid_restored_reward_source")
	return _configure(context, [source], source.ending.digest)


func _build(roll: int) -> Dictionary:
	return RestoredModel.build(_inputs[0], roll)


func _decode(packet: PackedByteArray, sender: int) -> Dictionary:
	return RestoredWire.decode(packet, sender)


func _encode(message: Dictionary) -> PackedByteArray:
	return RestoredWire.encode(message)

extends "res://scripts/network_next_episode_agreement.gd"

const RestoredModel := preload("res://scripts/network_mini_game_reward.gd")
const RestoredWire := preload("res://scripts/network_mini_game_next_episode_protocol.gd")


func begin_restored(context: Dictionary, source: Dictionary, reward: Dictionary, builder: RefCounted) -> bool:
	if builder == null or context.get("decision") != 1 or not RestoredModel.valid(reward, source):
		return _fail("invalid_restored_next_episode_source")
	for field in ["session", "epoch", "tick"]:
		if context.get(field) != source.ending[field]:
			return _fail("invalid_restored_next_episode_source")
	return _configure(context, [source, reward], reward.digest, builder)


func _build(seed: String) -> Dictionary:
	return _builder.build(_inputs[0], _inputs[1], seed)


func _decode(packet: PackedByteArray, sender: int) -> Dictionary:
	return RestoredWire.decode(packet, sender)


func _encode(message: Dictionary) -> PackedByteArray:
	return RestoredWire.encode(message)

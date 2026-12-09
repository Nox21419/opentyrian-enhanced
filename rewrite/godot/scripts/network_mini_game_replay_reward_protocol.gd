## Replay-only reward framing with maintained fixed-size primitive validation.
extends RefCounted

const Base := preload("res://scripts/network_mini_game_reward_protocol.gd")
const MAGIC := "ORR1"
const BYTES := Base.BYTES


static func valid(message: Dictionary) -> bool:
	return Base.valid(message)


static func encode(message: Dictionary) -> PackedByteArray:
	var packet := Base.encode(message)
	return MAGIC.to_utf8_buffer() + packet.slice(4) if not packet.is_empty() else packet


static func decode(packet: PackedByteArray, sender: int) -> Dictionary:
	if packet.size() != BYTES or packet.slice(0, 4) != MAGIC.to_utf8_buffer():
		return {}
	return Base.decode(Base.MAGIC.to_utf8_buffer() + packet.slice(4), sender)

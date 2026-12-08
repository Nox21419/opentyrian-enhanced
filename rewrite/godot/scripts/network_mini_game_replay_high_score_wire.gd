## Replay-only framing; maintained bounded primitive validation is shared.
extends RefCounted

const Base := preload("res://scripts/network_mini_game_high_score_wire.gd")
const MAGIC := "ORS1"
const MAX_BYTES := Base.MAX_BYTES


static func valid(message: Dictionary) -> bool:
	return Base.valid(message)


static func encode(message: Dictionary) -> PackedByteArray:
	var packet := Base.encode(message)
	if packet.is_empty():
		return packet
	return MAGIC.to_utf8_buffer() + packet.slice(4)


static func decode(packet: PackedByteArray, sender: int) -> Dictionary:
	if packet.size() < 4 or packet.size() > MAX_BYTES or packet.slice(0, 4) != MAGIC.to_utf8_buffer():
		return {}
	return Base.decode(Base.MAGIC.to_utf8_buffer() + packet.slice(4), sender)

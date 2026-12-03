## Mini-game route/Statistics barriers, isolated from ordinary completion.
extends RefCounted

const Wire := preload("res://scripts/network_protocol.gd")
const MAGIC := "OT2D"
const KINDS := [Wire.Kind.LEVEL_RESULT, Wire.Kind.LEVEL_READY, Wire.Kind.LEVEL_ADVANCE]


static func encode(message: Dictionary) -> PackedByteArray:
	if message.get("kind") not in KINDS:
		return PackedByteArray()
	var packet := Wire.encode(message)
	if not packet.is_empty():
		for i in 4:
			packet[i] = MAGIC.to_utf8_buffer()[i]
	return packet


static func decode(packet: PackedByteArray, sender: int) -> Dictionary:
	if packet.size() not in [68, 72] or packet.slice(0, 4) != MAGIC.to_utf8_buffer():
		return {}
	var inner := packet.duplicate()
	for i in 4:
		inner[i] = "OT2N".to_utf8_buffer()[i]
	var message := Wire.decode(inner, inner.slice(8, 24).hex_encode(), inner.decode_u32(24), sender)
	return message if message.get("kind") in KINDS else {}

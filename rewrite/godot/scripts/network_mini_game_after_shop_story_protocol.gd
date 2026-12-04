## Distinct restored post-shop story domain around the fixed-size story control payload.
extends RefCounted

const Story := preload("res://scripts/network_protocol.gd")
const MAGIC := "OTT2"
const BYTES := 72
const KINDS := [Story.Kind.STORY_READY, Story.Kind.STORY_ADVANCE, Story.Kind.STORY_DONE]


static func encode(message: Dictionary) -> PackedByteArray:
	if message.get("kind") not in KINDS:
		return PackedByteArray()
	var payload := Story.encode(message)
	return MAGIC.to_utf8_buffer() + payload if payload.size() == BYTES - 4 else PackedByteArray()


static func decode(packet: PackedByteArray, sender: int) -> Dictionary:
	if packet.size() != BYTES or packet.slice(0, 4) != MAGIC.to_utf8_buffer():
		return {}
	var payload := packet.slice(4)
	var message := Story.decode(payload, payload.slice(8, 24).hex_encode(), payload.decode_u32(24), sender)
	return message if message.get("kind") in KINDS else {}

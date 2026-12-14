## Replay-specific fixed 96-byte profile receipt messages. Sender identity is supplied by the transport.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const MAGIC := "ORP1"
const BYTES := 96
const KINDS := ["ready", "applied", "ack", "published"]


static func valid(message: Dictionary) -> bool:
	return (
		message.size() == 8
		and message.get("kind") in KINDS
		and Config.integer(message.get("player"), 1, 2)
		and Config.integer(message.get("decision"), 1, 1)
		and Config.integer(message.get("epoch"), 1, 0xffffffff)
		and Config.integer(message.get("tick"), 1, 0xffffffff)
		and Config.hex_string(message.get("session"), 32)
		and Config.hex_string(message.get("descriptor"), 64)
		and (
			message.get("receipt") == ""
			if message.get("kind") == "ready"
			else Config.hex_string(message.get("receipt"), 64)
		)
	)


static func encode(message: Dictionary) -> PackedByteArray:
	if not valid(message):
		return PackedByteArray()
	var packet := PackedByteArray()
	packet.resize(BYTES)
	for i in 4:
		packet[i] = MAGIC.to_utf8_buffer()[i]
	packet[4] = KINDS.find(message.kind) + 1
	packet[5] = message.player
	packet[6] = message.decision
	packet.encode_u32(24, message.epoch)
	packet.encode_u32(28, message.tick)
	for field in [["session", 8], ["descriptor", 32], ["receipt", 64]]:
		var bytes: PackedByteArray = message[field[0]].hex_decode()
		for i in bytes.size():
			packet[field[1] + i] = bytes[i]
	return packet


static func decode(packet: PackedByteArray, sender: int) -> Dictionary:
	if (
		packet.size() != BYTES
		or packet.slice(0, 4) != MAGIC.to_utf8_buffer()
		or packet[4] < 1
		or packet[4] > KINDS.size()
		or packet[7] != 0
		or packet[5] != sender
	):
		return {}
	var kind: String = KINDS[packet[4] - 1]
	if kind == "ready" and packet.slice(64).hex_encode() != "00".repeat(32):
		return {}
	var result := {
		"kind": kind,
		"player": int(packet[5]),
		"decision": int(packet[6]),
		"session": packet.slice(8, 24).hex_encode(),
		"epoch": packet.decode_u32(24),
		"tick": packet.decode_u32(28),
		"descriptor": packet.slice(32, 64).hex_encode(),
		"receipt": "" if kind == "ready" else packet.slice(64).hex_encode()
	}
	return result if valid(result) else {}

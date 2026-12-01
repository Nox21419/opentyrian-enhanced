## Fixed context, retained seed and plan digest; no remote campaign data.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const MAGIC := "OT2J"
const BYTES := 104
const KINDS := ["offer", "ack", "commit"]


static func valid(message: Dictionary) -> bool:
	return (
		message.size() == 9
		and message.get("kind") in KINDS
		and Config.integer(message.get("player"), 1, 2)
		and message.player == (2 if message.kind == "ack" else 1)
		and Config.integer(message.get("decision"), 1, 2)
		and Config.integer(message.get("epoch"), 1, 0xffffffff)
		and Config.integer(message.get("tick"), 1, 0xffffffff)
		and Config.hex_string(message.get("seed"), 16)
		and Config.hex_string(message.get("session"), 32)
		and Config.hex_string(message.get("reward"), 64)
		and Config.hex_string(message.get("digest"), 64)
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
	for field in [["session", 8], ["reward", 32], ["digest", 64], ["seed", 96]]:
		var bytes: PackedByteArray = message[field[0]].hex_decode()
		for i in bytes.size():
			packet[field[1] + i] = bytes[i]
	return packet


static func decode(packet: PackedByteArray, sender: int) -> Dictionary:
	if (
		packet.size() != BYTES
		or packet.slice(0, 4) != MAGIC.to_utf8_buffer()
		or packet[4] < 1
		or packet[4] > 3
		or packet[7] != 0
		or packet[5] != sender
	):
		return {}
	var message := {
		"kind": KINDS[packet[4] - 1],
		"player": int(packet[5]),
		"decision": int(packet[6]),
		"seed": packet.slice(96, 104).hex_encode(),
		"epoch": packet.decode_u32(24),
		"tick": packet.decode_u32(28),
		"session": packet.slice(8, 24).hex_encode(),
		"reward": packet.slice(32, 64).hex_encode(),
		"digest": packet.slice(64, 96).hex_encode()
	}
	return message if valid(message) else {}

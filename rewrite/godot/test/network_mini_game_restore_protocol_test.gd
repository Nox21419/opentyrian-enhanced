extends GdUnitTestSuite

const Wire := preload("res://scripts/network_mini_game_restore_protocol.gd")
const FlightWire := preload("res://scripts/network_mini_game_handoff_protocol.gd")
const RewardWire := preload("res://scripts/network_reward_protocol.gd")
const Flow := preload("res://scripts/network_episode_load_agreement.gd")


class Transport:
	extends Node
	var packets: Array[PackedByteArray] = []
	var fail_send := false

	func send_packet(packet: PackedByteArray) -> int:
		if fail_send:
			return ERR_CONNECTION_ERROR
		packets.append(packet)
		return OK


func _message(kind := "offer") -> Dictionary:
	return {
		"kind": kind,
		"player": 2 if kind in ["ready", "ack"] else 1,
		"decision": 1,
		"session": "21".repeat(16),
		"epoch": 3,
		"tick": 47,
		"manifest": "32".repeat(32),
		"diagnostic": "43".repeat(32)
	}


func _flow(player: int, manifest := "32".repeat(32)) -> RefCounted:
	var context := _message()
	for key in ["kind", "manifest", "diagnostic"]:
		context.erase(key)
	context.player = player
	var flow := Flow.new(Wire)
	assert_bool(flow.begin(context, manifest, _message().diagnostic)).is_true()
	return flow


func test_codec_rejects_other_domains_roles_reserved_bytes_and_invalid_bounds() -> void:
	assert_str(Wire.MAGIC).is_not_equal(RewardWire.MAGIC)
	for kind in Wire.KINDS:
		var message := _message(kind)
		var packet := Wire.encode(message)
		assert_int(packet.size()).is_equal(96)
		assert_dict(Wire.decode(packet, message.player)).is_equal(message)
		assert_dict(Wire.decode(packet, 3 - message.player)).is_empty()
		assert_dict(FlightWire.decode(packet, message.player)).is_empty()
		packet[7] = 1
		assert_dict(Wire.decode(packet, message.player)).is_empty()
	assert_dict(Wire.decode(FlightWire.encode(_message()), 1)).is_empty()
	var reward := {
		"kind": "offer",
		"player": 1,
		"decision": 1,
		"session": "21".repeat(16),
		"epoch": 3,
		"tick": 47,
		"roll": 0,
		"ending": "32".repeat(32),
		"digest": "43".repeat(32)
	}
	var reward_packet := RewardWire.encode(reward)
	assert_int(reward_packet.size()).is_equal(96)
	assert_dict(Wire.decode(reward_packet, 1)).is_empty()
	assert_dict(RewardWire.decode(Wire.encode(_message()), 1)).is_empty()
	for field in ["decision", "tick", "epoch"]:
		var bad := _message()
		bad[field] = 0
		assert_bool(Wire.valid(bad)).is_false()
	var largest := _message()
	largest.epoch = 0xffffffff
	assert_bool(Wire.valid(largest)).is_true()


func test_full_proposal_mismatch_and_wrong_phase_cannot_complete() -> void:
	var host := _flow(1)
	var guest := _flow(2, "54".repeat(32))
	var transport: Node = auto_free(Transport.new())
	assert_bool(host.offer()).is_true()
	assert_bool(host.settle(transport)).is_true()
	assert_bool(guest.receive(transport.packets[0])).is_false()
	assert_str(guest.error).is_equal("episode_load_state_mismatch")
	assert_dict(guest.receipt()).is_empty()
	var premature := _flow(1)
	assert_bool(premature.receive(Wire.encode(_message("ack")))).is_false()
	assert_dict(premature.receipt()).is_empty()


func test_timeout_and_failed_send_do_not_produce_comparison_receipts() -> void:
	var expired := _flow(1)
	expired.set("_deadline", 0)
	assert_bool(expired.poll()).is_false()
	assert_dict(expired.receipt()).is_empty()
	var transport: Node = auto_free(Transport.new())
	transport.fail_send = true
	var host := _flow(1)
	assert_bool(host.offer()).is_true()
	assert_bool(host.settle(transport)).is_false()
	assert_dict(host.receipt()).is_empty()

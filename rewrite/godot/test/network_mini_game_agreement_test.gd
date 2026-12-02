## Native-derived owners, controlled terminal evidence; no live mini-game play.
extends "res://test/network_mini_game_restore_test.gd"

const MiniWire := preload("res://scripts/network_mini_game_protocol.gd")
const Flow := preload("res://scripts/network_mini_game_connection.gd")
const LoadWire := preload("res://scripts/network_episode_load_protocol.gd")


class PacketTransport:
	extends Node
	var connected := true
	var failing := false
	var packets: Array[PackedByteArray] = []

	func send_packet(packet: PackedByteArray) -> Error:
		if failing:
			return ERR_CONNECTION_ERROR
		packets.append(packet.duplicate())
		return OK


func _context(player: int) -> Dictionary:
	return {"session": "ab".repeat(16), "epoch": 2, "tick": 47, "player": player}


func _flows() -> Array:
	var flows := [Flow.new(), Flow.new()]
	var sources := [_restore_source(), _restore_source()]
	var transports := [auto_free(PacketTransport.new()), auto_free(PacketTransport.new())]
	for i in 2:
		assert_bool(flows[i].begin(_context(i + 1), sources[i][0])).is_true()
	return [flows, sources, transports]


func _send(pair: Array, sender: int) -> PackedByteArray:
	assert_bool(pair[0][sender].settle(pair[2][sender])).is_true()
	assert_int(pair[2][sender].packets.size()).is_equal(1)
	var packet: PackedByteArray = pair[2][sender].packets.pop_front()
	assert_bool(pair[0][1 - sender].receive(packet)).is_true()
	return packet


func _exchange(pair: Array, stage: int) -> Array:
	assert_bool(pair[0][1].offer()).is_false()
	assert_bool(pair[0][0].offer()).is_true()
	var packets := []
	for index in 5:
		packets.append(_send(pair, index % 2))
	assert_dict(pair[0][0].receipt(stage)).is_equal(pair[0][1].receipt(stage))
	assert_dict(pair[0][0].receipt(stage)).is_not_empty()
	return packets


func test_three_independent_owner_identities_agree_without_activation_receipts() -> void:
	var pair := _flows()
	assert_bool(pair[0][0].prepare_entry(pair[1][0][1])).is_false()
	var packets := _exchange(pair, 1)
	for i in 2:
		assert_bool(pair[0][i].prepare_entry(pair[1][i][1])).is_true()
	_exchange(pair, 2)
	for i in 2:
		assert_bool(pair[0][i].prepare_result(pair[1][i][2])).is_true()
	_exchange(pair, 3)
	var receipt: Dictionary = pair[0][0].receipt(3)
	assert_str(receipt.identity).is_equal(pair[1][0][2].record().digest)
	assert_str(receipt.parent).is_equal(pair[1][0][1].descriptor().digest)
	assert_bool(receipt.has("next_epoch")).is_false()
	for packet in packets:
		var sender: int = packet[5]
		assert_bool(pair[0][2 - sender].receive(packet)).is_true()
	assert_dict(pair[0][0].receipt(3)).is_equal(receipt)


func test_early_next_offer_waits_for_local_owner_without_extending_timeout() -> void:
	var pair := _flows()
	_exchange(pair, 1)
	assert_bool(pair[0][0].prepare_entry(pair[1][0][1])).is_true()
	assert_bool(pair[0][0].offer()).is_true()
	var offer := _send(pair, 0)
	var deadline: int = pair[0][1].get("_pending_deadline")
	assert_bool(pair[0][1].receive(offer)).is_true()
	assert_int(pair[0][1].get("_pending_deadline")).is_equal(deadline)
	assert_dict(pair[0][1].receipt(2)).is_empty()
	assert_bool(pair[0][1].prepare_entry(pair[1][1][1])).is_true()
	for sender in [1, 0, 1, 0]:
		_send(pair, sender)
	assert_dict(pair[0][0].receipt(2)).is_equal(pair[0][1].receipt(2))


func test_codec_rejects_wrong_roles_sizes_reserved_fields_and_other_protocols() -> void:
	var pair := _flows()
	assert_bool(pair[0][0].offer()).is_true()
	assert_bool(pair[0][0].settle(pair[2][0])).is_true()
	var packet: PackedByteArray = pair[2][0].packets[0]
	assert_int(packet.size()).is_equal(96)
	var message := MiniWire.decode(packet, 1)
	assert_dict(message).is_not_empty()
	assert_dict(LoadWire.decode(packet, 1)).is_empty()
	assert_dict(MiniWire.decode(packet, 2)).is_empty()
	for index in [4, 5, 6, 7]:
		var changed := packet.duplicate()
		changed[index] = 255
		assert_dict(MiniWire.decode(changed, 1)).is_empty()
	for size in [95, 97]:
		var changed := packet.duplicate()
		changed.resize(size)
		assert_dict(MiniWire.decode(changed, 1)).is_empty()
	message.decision = 3
	assert_int(MiniWire.encode(message).size()).is_equal(96)
	message.decision = 3.0
	assert_bool(MiniWire.encode(message).is_empty()).is_true()


func test_mismatch_premature_commit_and_future_context_fail_closed() -> void:
	for change in ["manifest", "diagnostic", "epoch", "decision", "kind"]:
		var pair := _flows()
		assert_bool(pair[0][0].offer()).is_true()
		assert_bool(pair[0][0].settle(pair[2][0])).is_true()
		var message := MiniWire.decode(pair[2][0].packets[0], 1)
		match change:
			"manifest", "diagnostic":
				message[change] = "ee".repeat(32)
			"epoch":
				message.epoch += 1
			"decision":
				message.decision = 3
			"kind":
				message.kind = "commit"
		assert_bool(pair[0][1].receive(MiniWire.encode(message))).is_false()
		assert_dict(pair[0][1].receipt(1)).is_empty()


func test_stale_packets_send_failure_disconnect_and_revoked_owners() -> void:
	var pair := _flows()
	assert_bool(pair[0][0].offer()).is_true()
	assert_bool(pair[0][0].settle(pair[2][0])).is_true()
	var message := MiniWire.decode(pair[2][0].packets[0], 1)
	message.session = "cd".repeat(16)
	assert_bool(pair[0][1].receive(MiniWire.encode(message))).is_true()
	message.session = _context(1).session
	message.epoch = 1
	assert_bool(pair[0][1].receive(MiniWire.encode(message))).is_true()
	pair[2][1].connected = false
	assert_bool(pair[0][1].settle(pair[2][1])).is_false()
	assert_dict(pair[0][1].receipt(1)).is_empty()
	pair = _flows()
	assert_bool(pair[0][0].offer()).is_true()
	pair[2][0].failing = true
	assert_bool(pair[0][0].settle(pair[2][0])).is_false()
	assert_dict(pair[0][0].receipt(1)).is_empty()
	pair = _flows()
	_exchange(pair, 1)
	pair[1][0][0].call("_fail", "revoked_fixture")
	assert_dict(pair[0][0].receipt(1)).is_empty()
	assert_str(pair[0][0].error).is_equal("changed_mini_game_owner")


func test_active_and_pending_timeouts_revoke_receipts_and_stop_is_final() -> void:
	var pair := _flows()
	pair[0][0].get("_flows")[1].set("_deadline", Time.get_ticks_msec())
	assert_bool(pair[0][0].poll()).is_false()
	pair = _flows()
	_exchange(pair, 1)
	assert_bool(pair[0][0].prepare_entry(pair[1][0][1])).is_true()
	assert_bool(pair[0][0].offer()).is_true()
	_send(pair, 0)
	pair[0][1].set("_pending_deadline", Time.get_ticks_msec())
	assert_bool(pair[0][1].poll()).is_false()
	assert_dict(pair[0][1].receipt(1)).is_empty()
	pair[0][0].stop()
	assert_bool(pair[0][0].poll()).is_false()

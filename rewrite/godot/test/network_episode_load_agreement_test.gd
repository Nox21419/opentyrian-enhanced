extends GdUnitTestSuite

const Agreement := preload("res://scripts/network_episode_load_agreement.gd")
const LoadWire := preload("res://scripts/network_episode_load_protocol.gd")
const ShopWire := preload("res://scripts/network_episode_shop_protocol.gd")
const Transport := preload("res://test/network_episode_reward_test.gd").Transport


func _context(player: int) -> Dictionary:
	return {"session": "ab".repeat(16), "epoch": 2, "tick": 47, "decision": 1, "player": player}


func _message(kind: String) -> Dictionary:
	var result := _context(2 if kind in ["ready", "ack"] else 1)
	result["kind"] = kind
	result["manifest"] = "cd".repeat(32)
	result["diagnostic"] = "ef".repeat(32)
	return result


func _flows() -> Array:
	var flows := [Agreement.new(), Agreement.new()]
	for i in 2:
		assert_bool(flows[i].begin(_context(i + 1), "cd".repeat(32), "ef".repeat(32))).is_true()
	return flows


func _wires() -> Array:
	return [auto_free(Transport.new()), auto_free(Transport.new())]


func _step(flows: Array, wires: Array, index: int) -> PackedByteArray:
	var sender := index % 2
	assert_bool(flows[sender].settle(wires[sender])).is_true()
	var packet: PackedByteArray = wires[sender].packets[-1]
	assert_bool(flows[1 - sender].receive(packet)).is_true()
	return packet


func test_codec_is_bounded_role_checked_and_separate_from_shop_controls() -> void:
	for kind in LoadWire.KINDS:
		var message := _message(kind)
		var packet := LoadWire.encode(message)
		assert_int(packet.size()).is_equal(96)
		assert_dict(LoadWire.decode(packet, message.player)).is_equal(message)
		assert_dict(LoadWire.decode(packet, 3 - message.player)).is_empty()
		assert_dict(ShopWire.decode(packet, message.player)).is_empty()
		packet[7] = 1
		assert_dict(LoadWire.decode(packet, message.player)).is_empty()
	for field in ["kind", "player", "decision", "epoch", "tick", "manifest", "diagnostic", "unknown"]:
		var message := _message("offer")
		match field:
			"kind":
				message[field] = "invalid"
			"player":
				message[field] = 2
			"decision":
				message[field] = 1.0
			"epoch":
				message[field] = 0xffffffff
			"tick":
				message[field] = 0
			"unknown":
				message[field] = true
			_:
				message[field] = "invalid"
		assert_bool(LoadWire.valid(message)).is_false()
		assert_array(Array(LoadWire.encode(message))).is_empty()
	var packet := LoadWire.encode(_message("offer"))
	packet.resize(97)
	assert_dict(LoadWire.decode(packet, 1)).is_empty()
	packet.resize(95)
	assert_dict(LoadWire.decode(packet, 1)).is_empty()


func test_five_successful_sends_gate_equal_receipts_and_duplicates_do_not_extend_deadline() -> void:
	var flows := _flows()
	var wires := _wires()
	var deadlines := [flows[0].get("_deadline"), flows[1].get("_deadline")]
	assert_bool(flows[1].offer()).is_false()
	assert_bool(flows[0].offer()).is_true()
	assert_bool(flows[0].offer()).is_true()
	for index in 5:
		for flow in flows:
			assert_dict(flow.receipt()).is_empty()
		var packet := _step(flows, wires, index)
		assert_bool(flows[1 - index % 2].receive(packet)).is_true()
		for i in 2:
			assert_int(flows[i].get("_deadline")).is_equal(deadlines[i])
	var receipt: Dictionary = flows[0].receipt()
	assert_dict(receipt).is_not_empty()
	assert_dict(flows[1].receipt()).is_equal(receipt)
	assert_int(receipt.next_epoch).is_equal(3)
	receipt.next_epoch = 99
	assert_int(flows[0].receipt().next_epoch).is_equal(3)
	var conflict := _message("release")
	conflict.diagnostic = "ff".repeat(32)
	assert_bool(flows[1].receive(LoadWire.encode(conflict))).is_false()
	assert_dict(flows[1].receipt()).is_empty()


func test_failed_send_at_each_handshake_phase_never_exposes_permission() -> void:
	for failed in 5:
		var flows := _flows()
		var wires := _wires()
		assert_bool(flows[0].offer()).is_true()
		for index in failed:
			_step(flows, wires, index)
		var sender := failed % 2
		wires[sender].failed = true
		assert_bool(flows[sender].settle(wires[sender])).is_false()
		assert_str(flows[sender].error).is_equal("episode_load_send_failed")
		assert_dict(flows[sender].receipt()).is_empty()
		assert_dict(flows[1 - sender].receipt()).is_empty()


func test_premature_controls_and_unflushed_offer_cannot_advance() -> void:
	for kind in ["ready", "commit", "ack", "release"]:
		var message := _message(kind)
		var flow: RefCounted = _flows()[2 - message.player]
		assert_bool(flow.receive(LoadWire.encode(message))).is_false()
		assert_dict(flow.receipt()).is_empty()
	var flow: RefCounted = _flows()[0]
	assert_bool(flow.offer()).is_true()
	assert_bool(flow.receive(LoadWire.encode(_message("ready")))).is_false()
	assert_str(flow.error).is_equal("episode_load_ready_before_offer_send")


func test_context_and_state_mismatch_fail_but_stale_session_epoch_are_ignored() -> void:
	for field in ["epoch", "tick", "decision", "manifest", "diagnostic"]:
		var flow: RefCounted = _flows()[1]
		var message := _message("offer")
		message[field] = 3 if field in ["epoch", "tick"] else (2 if field == "decision" else "ff".repeat(32))
		assert_bool(flow.receive(LoadWire.encode(message))).is_false()
		assert_dict(flow.receipt()).is_empty()
	for field in ["session", "epoch"]:
		var flow: RefCounted = _flows()[1]
		var message := _message("offer")
		message[field] = "ff".repeat(16) if field == "session" else 1
		assert_bool(flow.receive(LoadWire.encode(message))).is_true()
		assert_str(flow.error).is_empty()
		assert_int(flow.get("_phase")).is_equal(0)


func test_timeout_invalidates_receipt_without_duplicate_deadline_extension() -> void:
	var flows := _flows()
	var wires := _wires()
	assert_bool(flows[0].offer()).is_true()
	var packet := _step(flows, wires, 0)
	var deadline: int = flows[1].get("_deadline")
	assert_bool(flows[1].receive(packet)).is_true()
	assert_int(flows[1].get("_deadline")).is_equal(deadline)
	flows[1].set("_deadline", Time.get_ticks_msec() - 1)
	assert_bool(flows[1].poll()).is_false()
	assert_dict(flows[1].receipt()).is_empty()
	assert_str(flows[1].error).is_equal("episode_load_timeout")

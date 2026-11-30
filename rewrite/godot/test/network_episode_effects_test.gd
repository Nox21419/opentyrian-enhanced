extends "res://test/network_episode_end_test.gd"

const Effects := preload("res://scripts/network_episode_effects.gd")
const EffectFlow := preload("res://scripts/network_episode_effect_flow.gd")
const EffectWire := preload("res://scripts/network_episode_effect_wire.gd")
const Lobby := preload("res://scripts/lan_lobby.gd")


func _descriptor() -> Dictionary:
	var source := _ending_context(1)
	var run := {
		"finished_episode": 1,
		"started_episode": 1,
		"mutators": source[0].mutators,
		"had_mutator": source[0].mutators != 0,
		"deaths": 3,
		"completed_levels": 7,
		"tick": source[1].tick,
		"core": source[1].core,
		"source_result": source[1].digest,
		"source_configuration": source[1].config
	}
	return Effects.build(source[0], source[1], source[2], source[3], "ab".repeat(16), 2, run)


func _flows() -> Array:
	var descriptor := _descriptor()
	assert_dict(descriptor).is_not_empty()
	var peers := [EffectFlow.new(), EffectFlow.new()]
	for i in 2:
		assert_bool(peers[i].configure(descriptor, i + 1, 0)).is_true()
	descriptor.run.deaths = 99
	return peers


func _receipt(player: int) -> Dictionary:
	return {
		"source": "missing" if player == 1 else "cd".repeat(32),
		"profile": ("12" if player == 1 else "34").repeat(32),
		"unlocked": PackedInt32Array([1, 2] if player == 1 else []),
		"level_name": "Completed",
		"last_level_name": "Completed"
	}


func _transfer_effects(sender: RefCounted, receiver: RefCounted, player: int, now := 1) -> void:
	for message in sender.take_messages():
		var packet := EffectWire.encode(message)
		assert_int(packet.size()).is_equal(96)
		var decoded := EffectWire.decode(packet, player)
		assert_dict(decoded).is_equal(message)
		assert_bool(receiver.receive(decoded, now)).is_true()


func test_descriptor_binds_run_session_and_ending_without_aliasing() -> void:
	var descriptor := _descriptor()
	assert_bool(Effects.valid(descriptor)).is_true()
	for field in ["epoch", "tick", "decision", "session", "ending"]:
		var changed := descriptor.duplicate(true)
		changed[field] = 3 if changed[field] is int else "ff".repeat(16 if field == "session" else 32)
		assert_bool(Effects.valid(changed)).is_false()
	var source := _ending_context(1)
	var run: Dictionary = descriptor.run.duplicate(true)
	for field in ["source_result", "source_configuration", "core"]:
		var changed := run.duplicate(true)
		changed[field] = "ff".repeat(32)
		(
			assert_dict(Effects.build(source[0], source[1], source[2], source[3], descriptor.session, 2, changed))
			. is_empty()
		)
	var owned := Effects.build(source[0], source[1], source[2], source[3], descriptor.session, 2, run)
	run.deaths = 99
	assert_int(owned.run.deaths).is_equal(3)
	assert_dict(Effects.build(source[0], source[1], source[2], source[3], descriptor.session, 2, {})).is_empty()


func test_both_ready_and_explicit_asymmetric_receipts_and_ack_are_required() -> void:
	var peers := _flows()
	assert_bool(peers[0].may_apply()).is_false()
	assert_bool(peers[0].applied(_receipt(1), 1)).is_false()
	_transfer_effects(peers[0], peers[1], 1)
	assert_bool(peers[1].may_apply()).is_true()
	assert_bool(peers[0].may_apply()).is_false()
	_transfer_effects(peers[1], peers[0], 2)
	assert_bool(peers[0].applied(_receipt(1), 2)).is_true()
	assert_bool(peers[0].applied(_receipt(1), 2)).is_true()
	_transfer_effects(peers[0], peers[1], 1, 2)
	assert_bool(peers[0].complete()).is_false()
	assert_bool(peers[1].applied(_receipt(2), 2)).is_true()
	_transfer_effects(peers[1], peers[0], 2, 2)
	assert_bool(peers[0].complete()).is_true()
	assert_bool(peers[1].complete()).is_false()
	_transfer_effects(peers[0], peers[1], 1, 2)
	assert_bool(peers[1].complete()).is_true()
	assert_bool(peers[0].poll(999999)).is_true()


func test_duplicate_traffic_does_not_extend_timeout_and_conflicts_fail_closed() -> void:
	var peers := _flows()
	var ready: Dictionary = peers[0].take_messages()[0]
	assert_bool(peers[1].receive(ready, 1)).is_true()
	assert_bool(peers[1].receive(ready, EffectFlow.TIMEOUT_MS - 1)).is_true()
	assert_bool(peers[1].poll(EffectFlow.TIMEOUT_MS)).is_false()
	assert_bool(peers[1].complete()).is_false()
	peers = _flows()
	_transfer_effects(peers[0], peers[1], 1)
	_transfer_effects(peers[1], peers[0], 2)
	assert_bool(peers[0].applied(_receipt(1), 2)).is_true()
	var applied: Dictionary = peers[0].take_messages()[0]
	assert_bool(peers[1].receive(applied, 2)).is_true()
	assert_bool(peers[1].receive(applied, 2)).is_true()
	applied.receipt = "ff".repeat(32)
	assert_bool(peers[1].receive(applied, 2)).is_false()
	assert_str(peers[1].error).is_equal("conflicting_remote_effect_receipt")
	assert_array(peers[1].take_messages()).is_empty()


func test_wrong_context_sender_and_premature_ack_or_application_are_rejected() -> void:
	for field in ["player", "epoch", "tick", "session", "decision", "descriptor", "early_applied", "early_ack"]:
		var peers := _flows()
		var message: Dictionary = peers[0].take_messages()[0]
		match field:
			"player":
				message.player = 2
			"epoch", "tick", "decision":
				message[field] += 1
			"session":
				message.session = "ff".repeat(16)
			"descriptor":
				message.descriptor = "ff".repeat(32)
			_:
				message.kind = "applied" if field == "early_applied" else "ack"
				message.receipt = "ff".repeat(32)
		assert_bool(peers[1].receive(message, 1)).is_false()
		assert_bool(peers[1].complete()).is_false()


func test_codec_refuses_wrong_size_magic_reserved_role_and_ready_payload() -> void:
	var peers := _flows()
	var message: Dictionary = peers[0].take_messages()[0]
	var packet := EffectWire.encode(message)
	assert_dict(EffectWire.decode(packet, 2)).is_empty()
	for length in [0, 95, 97, 2048]:
		var changed := packet.duplicate()
		changed.resize(length)
		assert_dict(EffectWire.decode(changed, 1)).is_empty()
	for index in [0, 4, 5, 6, 7, 64]:
		var changed := packet.duplicate()
		changed[index] = 255
		assert_dict(EffectWire.decode(changed, 1)).is_empty()
	message.extra = true
	assert_bool(EffectWire.encode(message).is_empty()).is_true()


func test_invalid_local_receipts_cannot_authorize_effect_completion() -> void:
	for field in ["source", "profile", "unlocked", "level_name", "last_level_name"]:
		var peers := _flows()
		_transfer_effects(peers[0], peers[1], 1)
		_transfer_effects(peers[1], peers[0], 2)
		var receipt := _receipt(1)
		receipt[field] = PackedInt32Array([1, 1]) if field == "unlocked" else "invalid"
		assert_bool(peers[0].applied(receipt, 2)).is_false()
		assert_bool(peers[0].complete()).is_false()


func test_conflicting_local_receipt_and_wrong_ack_are_rejected() -> void:
	for conflicting_receipt in [true, false]:
		var peers := _flows()
		_transfer_effects(peers[0], peers[1], 1)
		_transfer_effects(peers[1], peers[0], 2)
		assert_bool(peers[0].applied(_receipt(1), 2)).is_true()
		if conflicting_receipt:
			assert_bool(peers[0].applied(_receipt(2), 2)).is_false()
			assert_str(peers[0].error).is_equal("conflicting_local_effect_receipt")
		else:
			var message: Dictionary = peers[0].take_messages()[0]
			message.player = 2
			message.kind = "ack"
			message.receipt = "ff".repeat(32)
			assert_bool(peers[0].receive(message, 2)).is_false()
			assert_str(peers[0].error).is_equal("invalid_episode_effect_ack")
		assert_bool(peers[0].complete()).is_false()
		assert_array(peers[0].take_messages()).is_empty()


func test_receipt_barrier_exchanges_fixed_packets_over_real_enet() -> void:
	var flows := _flows()
	var lobbies := [Lobby.new(), Lobby.new()]
	for i in 2:
		add_child(lobbies[i])
		lobbies[i].packet_received.connect(
			func(packet: PackedByteArray): assert_bool(flows[i].receive(EffectWire.decode(packet, 2 - i), 2)).is_true()
		)
	assert_int(lobbies[0].host(27743)).is_equal(OK)
	assert_int(lobbies[1].join("127.0.0.1", 27743)).is_equal(OK)
	var deadline := Time.get_ticks_msec() + 5000
	while not (lobbies[0].connected and lobbies[1].connected) and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(lobbies[0].connected and lobbies[1].connected).is_true()
	var applied := [false, false]
	var sent := 0
	var frame := 0
	while Time.get_ticks_msec() < deadline:
		for i in 2:
			if flows[i].may_apply() and (i == 0 or frame > 10):
				assert_bool(flows[i].applied(_receipt(i + 1), 2)).is_true()
				applied[i] = true
			for message in flows[i].take_messages():
				var packet := EffectWire.encode(message)
				assert_int(packet.size()).is_equal(96)
				assert_int(lobbies[i].send_packet(packet)).is_equal(OK)
				sent += 1
		if flows[0].complete() and flows[1].complete():
			break
		if not applied[1]:
			assert_bool(flows[0].complete()).is_false()
		frame += 1
		await get_tree().process_frame
	assert_bool(flows[0].complete() and flows[1].complete()).is_true()
	assert_int(sent).is_equal(6)
	for lobby in lobbies:
		lobby.free()

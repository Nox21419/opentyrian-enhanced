## Real transport with controlled descriptor inputs, not earned campaign history.
extends "res://test/network_mini_game_effects_test.gd"

const Agreement := preload("res://scripts/network_mini_game_effect_agreement.gd")
const CompareWire := preload("res://scripts/network_mini_game_effect_protocol.gd")
const OtherWire := preload("res://scripts/network_mini_game_shop_protocol.gd")


class Packets:
	extends Node
	var packets: Array[PackedByteArray] = []
	var failing := false

	func send_packet(packet: PackedByteArray) -> Error:
		if failing:
			return ERR_CONNECTION_ERROR
		packets.append(packet.duplicate())
		return OK


class Peer:
	extends "res://scripts/network_gameplay_connection.gd"
	var role := 1
	var descriptor := {}
	var available := true

	func _ready() -> void:
		super._ready()
		_connection.transport.changed.disconnect(_connection._connection_changed)
		_connection.startup = Startup.new(role, {}, func(_config): return true)
		_connection.startup.phase = Startup.Phase.RUNNING
		_pause.epoch = descriptor.epoch

	func running() -> bool:
		return error.is_empty() and _connection.transport.connected

	func _gameplay_context() -> Dictionary:
		return {"session": descriptor.session, "epoch": descriptor.epoch, "player": role}

	func restored_episode_effect_descriptor() -> Dictionary:
		return descriptor.duplicate(true) if available else {}

	func _changed() -> void:
		changed.emit()

	func _process(_delta: float) -> void:
		if running() and _restored_effect_agreement != null and not _restored_effect_agreement.poll():
			_fail(_restored_effect_agreement.error)


func _compare_context(descriptor: Dictionary, role: int) -> Dictionary:
	return {
		"session": descriptor.session, "epoch": descriptor.epoch, "tick": descriptor.tick, "decision": 1, "player": role
	}


func _comparisons() -> Array:
	var descriptor := _effect_build(_effect_inputs())
	var flows := [Agreement.new(), Agreement.new()]
	var transports := [auto_free(Packets.new()), auto_free(Packets.new())]
	for i in 2:
		assert_bool(flows[i].begin(_compare_context(descriptor, i + 1), descriptor)).is_true()
	return [flows, transports, descriptor]


func _transfer_comparison(pair: Array, sender: int) -> PackedByteArray:
	assert_bool(pair[0][sender].settle(pair[1][sender])).is_true()
	assert_int(pair[1][sender].packets.size()).is_equal(1)
	var packet: PackedByteArray = pair[1][sender].packets.pop_front()
	assert_bool(pair[0][1 - sender].receive(packet)).is_true()
	return packet


func test_matching_inputs_wait_for_every_send_then_return_same_held_comparison_receipt() -> void:
	var pair := _comparisons()
	assert_bool(pair[0][1].offer()).is_false()
	assert_bool(pair[0][0].offer()).is_true()
	var packets := []
	for i in 5:
		assert_dict(pair[0][0].receipt()).is_empty()
		assert_dict(pair[0][1].receipt()).is_empty()
		packets.append(_transfer_comparison(pair, i % 2))
	var receipt: Dictionary = pair[0][0].receipt()
	assert_dict(receipt).is_equal(pair[0][1].receipt())
	assert_str(receipt.domain).is_equal("restored_episode_effect_comparison")
	assert_str(receipt.manifest).is_equal(pair[2].digest)
	assert_str(receipt.diagnostic).is_equal(pair[2].presentation)
	assert_bool(receipt.held).is_true()
	assert_bool(receipt.has("next_epoch")).is_false()
	for packet in packets:
		assert_bool(pair[0][2 - packet[5]].receive(packet)).is_true()
	assert_dict(pair[0][0].receipt()).is_equal(receipt)
	receipt.manifest = "ee".repeat(32)
	assert_str(pair[0][0].receipt().manifest).is_equal(pair[2].digest)
	var changed: Dictionary = pair[2].duplicate(true)
	changed.run.deaths = 0
	_reseal(changed)
	assert_bool(pair[0][0].matches(changed)).is_false()


func test_codec_rejects_wrong_domain_size_sender_roles_and_reserved_bytes() -> void:
	var pair := _comparisons()
	assert_bool(pair[0][0].offer()).is_true()
	assert_bool(pair[0][0].settle(pair[1][0])).is_true()
	var packet: PackedByteArray = pair[1][0].packets[0]
	assert_int(packet.size()).is_equal(96)
	assert_dict(CompareWire.decode(packet, 1)).is_not_empty()
	assert_dict(CompareWire.decode(packet, 2)).is_empty()
	assert_dict(OtherWire.decode(packet, 1)).is_empty()
	assert_dict(CompareWire.decode(packet.slice(0, 95), 1)).is_empty()
	assert_dict(CompareWire.decode(packet + PackedByteArray([0]), 1)).is_empty()
	for offset in [0, 4, 5, 6, 7]:
		var wrong := packet.duplicate()
		wrong[offset] = 255
		assert_dict(CompareWire.decode(wrong, 1)).is_empty()
	var wrong_kind := CompareWire.decode(packet, 1)
	wrong_kind.kind = "ready"
	assert_bool(CompareWire.encode(wrong_kind).is_empty()).is_true()


func test_context_and_full_descriptor_mismatches_cannot_produce_receipts() -> void:
	for field in ["epoch", "tick", "decision", "manifest", "diagnostic"]:
		var pair := _comparisons()
		assert_bool(pair[0][0].offer()).is_true()
		assert_bool(pair[0][0].settle(pair[1][0])).is_true()
		var message := CompareWire.decode(pair[1][0].packets[0], 1)
		message[field] = message[field] + 1 if message[field] is int else "ee".repeat(32)
		assert_bool(pair[0][1].receive(CompareWire.encode(message))).is_false()
		assert_dict(pair[0][1].receipt()).is_empty()
	var pair := _comparisons()
	var descriptor: Dictionary = pair[2].duplicate(true)
	descriptor.run.deaths += 1
	_reseal(descriptor)
	var guest := Agreement.new()
	assert_bool(guest.begin(_compare_context(descriptor, 2), descriptor)).is_true()
	assert_bool(pair[0][0].offer()).is_true()
	assert_bool(pair[0][0].settle(pair[1][0])).is_true()
	assert_bool(guest.receive(pair[1][0].packets[0])).is_false()
	assert_dict(guest.receipt()).is_empty()


func test_timeout_failed_send_foreign_and_stale_controls_do_not_complete() -> void:
	var pair := _comparisons()
	assert_bool(pair[0][0].offer()).is_true()
	assert_bool(pair[0][0].settle(pair[1][0])).is_true()
	var message := CompareWire.decode(pair[1][0].packets[0], 1)
	message.epoch -= 1
	assert_bool(pair[0][1].receive(CompareWire.encode(message))).is_true()
	assert_dict(pair[0][1].receipt()).is_empty()
	message.epoch += 1
	message.session = "ee".repeat(16)
	assert_bool(pair[0][1].receive(CompareWire.encode(message))).is_true()
	assert_dict(pair[0][1].receipt()).is_empty()
	pair[0][1].get("_flow").set("_deadline", 0)
	assert_bool(pair[0][1].poll()).is_false()
	assert_dict(pair[0][1].receipt()).is_empty()
	pair[1][0].failing = true
	# A fresh sender still owns an unsent offer, which must never yield a receipt.
	var failed := _comparisons()
	failed[1][0].failing = true
	assert_bool(failed[0][0].offer()).is_true()
	assert_bool(failed[0][0].settle(failed[1][0])).is_false()
	assert_dict(failed[0][0].receipt()).is_empty()


func _until_comparison(predicate: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 10000
	while not predicate.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(predicate.call()).is_true()


func _comparison_peers() -> Array:
	var descriptor := _effect_build(_effect_inputs())
	var peers := [auto_free(Peer.new()), auto_free(Peer.new())]
	for i in 2:
		peers[i].role = i + 1
		peers[i].descriptor = descriptor.duplicate(true)
		add_child(peers[i])
	assert_int(peers[0].get("_connection").transport.host(27823)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27823)).is_equal(OK)
	await _until_comparison(func(): return peers[0].running() and peers[1].running())
	return peers


func test_real_enet_startup_forwards_comparison_and_stop_revokes_matching_receipts() -> void:
	var peers := await _comparison_peers()
	for peer in peers:
		assert_bool(peer.prepare_restored_episode_effect_comparison()).is_true()
	assert_bool(peers[1].propose_restored_episode_effect_comparison()).is_false()
	assert_bool(peers[0].propose_restored_episode_effect_comparison()).is_true()
	await _until_comparison(
		func():
			return (
				not peers[0].restored_episode_effect_comparison_receipt().is_empty()
				and not peers[1].restored_episode_effect_comparison_receipt().is_empty()
			)
	)
	var receipt: Dictionary = peers[0].restored_episode_effect_comparison_receipt()
	assert_dict(receipt).is_equal(peers[1].restored_episode_effect_comparison_receipt())
	assert_bool(receipt.held).is_true()
	assert_bool(receipt.has("next_epoch")).is_false()
	peers[0].stop()
	assert_dict(peers[0].restored_episode_effect_comparison_receipt()).is_empty()
	await _until_comparison(func(): return not peers[1].running())
	assert_dict(peers[1].restored_episode_effect_comparison_receipt()).is_empty()
	peers[1].stop()


func test_completed_comparison_is_permanently_revoked_when_local_evidence_disappears() -> void:
	var peers := await _comparison_peers()
	for peer in peers:
		assert_bool(peer.prepare_restored_episode_effect_comparison()).is_true()
	assert_bool(peers[0].propose_restored_episode_effect_comparison()).is_true()
	await _until_comparison(
		func():
			return (
				not peers[0].restored_episode_effect_comparison_receipt().is_empty()
				and not peers[1].restored_episode_effect_comparison_receipt().is_empty()
			)
	)
	peers[1].available = false
	assert_dict(peers[1].restored_episode_effect_comparison_receipt()).is_empty()
	assert_str(peers[1].error).is_equal("changed_restored_effect_inputs")
	peers[1].available = true
	assert_dict(peers[1].restored_episode_effect_comparison_receipt()).is_empty()
	for peer in peers:
		peer.stop()


func test_real_enet_requires_explicit_local_preparation_and_rejects_changed_inputs() -> void:
	var peers := await _comparison_peers()
	assert_bool(peers[0].prepare_restored_episode_effect_comparison()).is_true()
	assert_bool(peers[0].propose_restored_episode_effect_comparison()).is_true()
	await _until_comparison(func(): return not peers[1].error.is_empty())
	assert_str(peers[1].error).is_equal("restored_effect_comparison_before_preparation")
	for peer in peers:
		peer.stop()
	await get_tree().process_frame
	peers = await _comparison_peers()
	for peer in peers:
		assert_bool(peer.prepare_restored_episode_effect_comparison()).is_true()
	peers[1].descriptor.run.deaths += 1
	_reseal(peers[1].descriptor)
	assert_bool(peers[0].propose_restored_episode_effect_comparison()).is_true()
	await _until_comparison(func(): return not peers[1].error.is_empty())
	assert_str(peers[1].error).is_equal("changed_restored_effect_inputs")
	assert_dict(peers[1].restored_episode_effect_comparison_receipt()).is_empty()
	for peer in peers:
		peer.stop()

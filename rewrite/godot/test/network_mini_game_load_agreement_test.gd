## Protocol fixtures plus real native preparation/ENet routing below.
extends "res://test/network_mini_game_connection_test.gd"

const Bound := preload("res://scripts/network_mini_game_load_agreement.gd")
const BoundWire := preload("res://scripts/network_mini_game_load_protocol.gd")
const BoundPrepared := preload("res://scripts/network_mini_game_preparation.gd")
const SourcePrepared := preload("res://scripts/network_preparation.gd")
const MiniInput := preload("res://scripts/network_mini_game_inputs.gd")
const HashData := preload("res://scripts/network_story_script.gd")


class ControlledPreparation:
	extends "res://scripts/network_mini_game_preparation.gd"
	var state := {}
	var live := true
	var full_checks := 0

	func descriptor() -> Dictionary:
		return state.duplicate(true)

	func current() -> bool:
		return live

	func verify() -> bool:
		full_checks += 1
		return live


func _bound_pair() -> Array:
	var identity_pair := _flows()
	_exchange(identity_pair, 1)
	for i in 2:
		assert_bool(identity_pair[0][i].prepare_entry(identity_pair[1][i][1])).is_true()
	_exchange(identity_pair, 2)
	var flows := [Bound.new(), Bound.new()]
	var preparations := []
	for i in 2:
		var source: Array = identity_pair[1][i]
		var settings: Dictionary = source[0].descriptor().configuration
		var profile := MiniInput.build(source[1], settings.input_delay, settings.dedicated_special)
		var prepared := ControlledPreparation.new()
		prepared.state = {
			"intent": BoundPrepared.intent(source[0], source[1], profile, "0000000000000049"),
			"diagnostic": "cd".repeat(32),
			"held": true
		}
		prepared.state["digest"] = HashData.digest(prepared.state)
		assert_bool(flows[i].begin(_context(i + 1), prepared, identity_pair[0][i])).is_true()
		preparations.append(prepared)
	return [flows, preparations, identity_pair]


func _send_bound(pair: Array, sender: int) -> PackedByteArray:
	var transport: Node = pair[2][2][sender]
	assert_bool(pair[0][sender].settle(transport)).is_true()
	assert_int(transport.packets.size()).is_equal(1)
	var packet: PackedByteArray = transport.packets.pop_front()
	assert_bool(pair[0][1 - sender].receive(packet)).is_true()
	return packet


func _finish_bound(pair: Array) -> Array:
	assert_bool(pair[0][1].offer()).is_false()
	assert_bool(pair[0][0].offer()).is_true()
	var packets := []
	for index in 5:
		assert_dict(pair[0][0].receipt()).is_empty()
		assert_dict(pair[0][1].receipt()).is_empty()
		packets.append(_send_bound(pair, index % 2))
	return packets


func test_complete_preparation_receipts_wait_for_all_sends_and_remain_held() -> void:
	var pair := _bound_pair()
	var packets := _finish_bound(pair)
	var receipt: Dictionary = pair[0][0].receipt()
	assert_dict(receipt).is_equal(pair[0][1].receipt())
	assert_bool(receipt.held).is_true()
	assert_bool(receipt.has("next_epoch")).is_false()
	assert_str(receipt.preparation).is_equal(pair[1][0].state.digest)
	assert_str(receipt.profile).is_equal(pair[1][0].state.intent.profile.digest)
	assert_str(receipt.seed).is_equal("0000000000000049")
	assert_int(pair[1][0].full_checks).is_equal(2)
	for packet in packets:
		assert_bool(pair[0][2 - packet[5]].receive(packet)).is_true()
	receipt.profile = "ee".repeat(32)
	assert_str(pair[0][0].receipt().profile).is_equal(pair[1][0].state.intent.profile.digest)
	assert_int(pair[1][0].full_checks).is_equal(2)


func test_codec_separates_load_from_identity_and_rejects_wrong_types_roles_and_bytes() -> void:
	var pair := _bound_pair()
	assert_bool(pair[0][0].offer()).is_true()
	assert_bool(pair[0][0].settle(pair[2][2][0])).is_true()
	var packet: PackedByteArray = pair[2][2][0].packets[0]
	assert_int(packet.size()).is_equal(96)
	assert_dict(MiniWire.decode(packet, 1)).is_empty()
	assert_dict(LoadWire.decode(packet, 1)).is_empty()
	assert_dict(BoundWire.decode(packet, 2)).is_empty()
	for index in [4, 5, 6, 7]:
		var changed := packet.duplicate()
		changed[index] = 255
		assert_dict(BoundWire.decode(changed, 1)).is_empty()
	var message := BoundWire.decode(packet, 1)
	message.decision = 1.0
	assert_bool(BoundWire.encode(message).is_empty()).is_true()
	var context := _context(1)
	context.epoch = true
	assert_bool(Bound.new().begin(context, pair[1][0], pair[2][0][0])).is_false()


func test_manifest_diagnostic_and_context_mismatch_fail_before_receipt() -> void:
	for field in ["manifest", "diagnostic", "epoch", "tick", "kind"]:
		var pair := _bound_pair()
		assert_bool(pair[0][0].offer()).is_true()
		assert_bool(pair[0][0].settle(pair[2][2][0])).is_true()
		var message := BoundWire.decode(pair[2][2][0].packets[0], 1)
		match field:
			"manifest", "diagnostic":
				message[field] = "ee".repeat(32)
			"epoch", "tick":
				message[field] += 1
			"kind":
				message.kind = "commit"
		assert_bool(pair[0][1].receive(BoundWire.encode(message))).is_false()
		assert_dict(pair[0][1].receipt()).is_empty()


func test_stale_traffic_owner_change_timeouts_and_failed_sends_revoke_receipts() -> void:
	var pair := _bound_pair()
	assert_bool(pair[0][0].offer()).is_true()
	assert_bool(pair[0][0].settle(pair[2][2][0])).is_true()
	var message := BoundWire.decode(pair[2][2][0].packets[0], 1)
	message.session = "ee".repeat(16)
	assert_bool(pair[0][1].receive(BoundWire.encode(message))).is_true()
	pair[0][1].get("_exchange").set("_deadline", Time.get_ticks_msec())
	assert_bool(pair[0][1].poll()).is_false()
	assert_dict(pair[0][1].receipt()).is_empty()
	pair = _bound_pair()
	_finish_bound(pair)
	assert_dict(pair[0][0].receipt()).is_not_empty()
	pair[1][0].live = false
	assert_dict(pair[0][0].receipt()).is_empty()
	pair = _bound_pair()
	assert_bool(pair[0][0].offer()).is_true()
	pair[2][2][0].failing = true
	assert_bool(pair[0][0].settle(pair[2][2][0])).is_false()
	assert_dict(pair[0][0].receipt()).is_empty()
	pair[2][2][1].connected = false
	assert_bool(pair[0][1].settle(pair[2][2][1])).is_false()


func test_real_enet_agrees_two_native_preparations_without_adopting_and_revokes_changed_target() -> void:
	var pair := await _enet_pair()
	var peers: Array = pair[0]
	var sources: Array = pair[1]
	var preparations := []
	for i in 2:
		var settings: Dictionary = sources[i][0].descriptor().configuration
		var context := SourcePrepared.new()
		assert_bool(context.capture(Game.data_dir, PackedStringArray(), {}, settings.episode)).is_true()
		assert_bool(context.validate(settings)).is_true()
		assert_bool(context.prepare_preview()).is_true()
		peers[i].set("_preparation", context)
		assert_bool(peers[i].prepare_mini_game_checkpoint(sources[i][0])).is_true()
		var policy := MiniInput.build(sources[i][1], settings.input_delay, settings.dedicated_special)
		var prepared := BoundPrepared.new()
		assert_bool(prepared.prepare(context, sources[i][0], sources[i][1], policy, "0000000000000049")).is_true()
		preparations.append(prepared)
	assert_bool(peers[0].propose_mini_game_agreement()).is_true()
	await _until_mini(
		func(): return not peers[0].mini_game_receipt(1).is_empty() and not peers[1].mini_game_receipt(1).is_empty()
	)
	for i in 2:
		assert_bool(peers[i].prepare_mini_game_entry(sources[i][1])).is_true()
	assert_bool(peers[0].propose_mini_game_agreement()).is_true()
	await _until_mini(
		func(): return not peers[0].mini_game_receipt(2).is_empty() and not peers[1].mini_game_receipt(2).is_empty()
	)
	for i in 2:
		assert_bool(peers[i].prepare_mini_game_load(preparations[i])).is_true()
	assert_bool(peers[0].propose_mini_game_load()).is_true()
	await _until_mini(
		func():
			return not peers[0].mini_game_load_receipt().is_empty() and not peers[1].mini_game_load_receipt().is_empty()
	)
	assert_dict(peers[0].mini_game_load_receipt()).is_equal(peers[1].mini_game_load_receipt())
	for peer in peers:
		assert_bool(peer.get("_activated")).is_false()
		assert_bool(peer.mini_game_load_receipt().has("next_epoch")).is_false()
	# Independently valid native preparations with different seeds cannot agree.
	var different := BoundPrepared.new()
	var settings: Dictionary = sources[1][0].descriptor().configuration
	var policy := MiniInput.build(sources[1][1], settings.input_delay, settings.dedicated_special)
	(
		assert_bool(
			different.prepare(peers[1].get("_preparation"), sources[1][0], sources[1][1], policy, "0000000000000050")
		)
		. is_true()
	)
	var comparisons := [Bound.new(), Bound.new()]
	assert_bool(comparisons[0].begin(_context(1), preparations[0], peers[0].get("_mini_game"))).is_true()
	assert_bool(comparisons[1].begin(_context(2), different, peers[1].get("_mini_game"))).is_true()
	assert_bool(comparisons[0].offer()).is_true()
	var transport: Node = auto_free(PacketTransport.new())
	assert_bool(comparisons[0].settle(transport)).is_true()
	assert_bool(comparisons[1].receive(transport.packets[0])).is_false()
	assert_dict(comparisons[1].receipt()).is_empty()
	for comparison in comparisons:
		comparison.stop()
	different.clear()
	var changed: Node = preparations[1].get("_preview")
	changed.step(0, 0)
	assert_dict(peers[1].mini_game_load_receipt()).is_empty()
	assert_bool(is_instance_valid(changed)).is_false()
	for peer in peers:
		peer.stop()
		assert_dict(peer.mini_game_load_receipt()).is_empty()
	for prepared in preparations:
		prepared.clear()

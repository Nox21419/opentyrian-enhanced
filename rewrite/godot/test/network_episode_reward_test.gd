extends "res://test/network_episode_end_test.gd"

const Reward := preload("res://scripts/network_episode_reward.gd")
const Agreement := preload("res://scripts/network_reward_agreement.gd")
const RewardWire := preload("res://scripts/network_reward_protocol.gd")
const Lobby := preload("res://scripts/lan_lobby.gd")
var _nodes: Array[Node] = []


class Transport:
	extends Node
	var packets: Array[PackedByteArray] = []
	var failed := false

	func send_packet(packet: PackedByteArray) -> Error:
		if failed:
			return ERR_CONNECTION_ERROR
		packets.append(packet)
		return OK


func after_test() -> void:
	for node in _nodes:
		if is_instance_valid(node):
			node.free()
	_nodes.clear()
	Music.release_streams()
	Sfx.release_streams()
	await get_tree().process_frame
	await get_tree().process_frame
	super.after_test()


func _wrap_source() -> Array:
	for ep in range(1, 6):
		var source := _ending_context(ep)
		if source[2].script.jump_back_to_episode1:
			return source
	assert_bool(false).is_true()
	return []


func _flow(player: int, source: Array) -> RefCounted:
	var flow := Agreement.new()
	var context := {
		"session": "ab".repeat(16), "epoch": 2, "tick": source[1].tick, "decision": source[2].sequence, "player": player
	}
	assert_bool(flow.begin(context, source[0], source[1], source[2], source[3])).is_true()
	return flow


func _transport() -> Transport:
	var transport := Transport.new()
	_nodes.append(transport)
	return transport


func test_all_original_endings_and_rolls_match_maintained_equipment_assignment() -> void:
	for ep in range(1, 6):
		var source := _ending_context(ep)
		var wrap: bool = source[2].script.jump_back_to_episode1
		for roll in range(6) if wrap else [-1]:
			var outcome := Reward.build(source[0], source[1], source[2], source[3], roll)
			assert_dict(outcome).is_not_empty()
			assert_bool(Reward.valid(outcome, source[0], source[1], source[2], source[3])).is_true()
			var saved := [Game.loadout.duplicate(), Game.campaign_modes_extra.duplicate(true)]
			Game.loadout = source[1].stats.loadout.duplicate()
			Game.campaign_modes_extra = [0, 0, 0, source[1].stats.loadout2.duplicate()]
			if wrap and roll == 0:
				Game.give_super_carrot()
			var expected := [Game.loadout.duplicate(), Game.campaign_modes_extra[3].duplicate()]
			Game.loadout = saved[0]
			Game.campaign_modes_extra = saved[1]
			assert_array(Array(outcome.loadout)).is_equal(Array(expected[0]))
			assert_array(Array(outcome.loadout2)).is_equal(Array(expected[1]))
			assert_array(Array(outcome.carry)).is_equal(Array(source[1].stats.carry))
			assert_array(outcome.cash).is_equal(["ffffffffffffffff", "8000000000000000"])
			assert_int(outcome.loadout2[2]).is_equal(source[1].stats.loadout2[2])
			assert_int(outcome.loadout2[4]).is_equal(source[1].stats.loadout2[4])
			if outcome.won:
				assert_int(outcome.loadout[4]).is_equal(1)
			assert_dict(Reward.build(source[0], source[1], source[2], source[3], 6)).is_empty()


func test_entropy_rejection_has_six_equal_outcomes_and_no_biased_fallback() -> void:
	var counts := [0, 0, 0, 0, 0, 0]
	for value in 252:
		counts[Reward.roll_from_bytes(PackedByteArray([value]))] += 1
	assert_array(counts).is_equal([42, 42, 42, 42, 42, 42])
	assert_int(Reward.roll_from_bytes(PackedByteArray([252, 255, 6]))).is_equal(0)
	assert_int(Reward.roll_from_bytes(PackedByteArray([252, 253, 254, 255]))).is_equal(-1)
	assert_int(Reward.roll_from_bytes(PackedByteArray())).is_equal(-1)
	var oversized := PackedByteArray()
	oversized.resize(33)
	assert_int(Reward.roll_from_bytes(oversized)).is_equal(-1)


func test_offer_ack_commit_require_send_boundaries_and_retain_the_first_roll() -> void:
	var source := _wrap_source()
	var host := _flow(1, source)
	var guest := _flow(2, source)
	var host_wire := _transport()
	var guest_wire := _transport()
	assert_bool(host.propose(0)).is_true()
	assert_bool(host.propose(0)).is_true()
	assert_bool(host.result().is_empty()).is_true()
	assert_bool(host.settle(host_wire)).is_true()
	assert_int(host_wire.packets.size()).is_equal(1)
	var offer: PackedByteArray = host_wire.packets[0]
	assert_bool(guest.receive(offer)).is_true()
	assert_bool(guest.receive(offer)).is_true()
	assert_bool(guest.settle(guest_wire)).is_true()
	assert_bool(host.receive(guest_wire.packets[0])).is_true()
	assert_bool(host.complete()).is_false()
	host_wire.packets.clear()
	assert_bool(host.settle(host_wire)).is_true()
	assert_bool(host.complete()).is_true()
	assert_bool(guest.receive(host_wire.packets[0])).is_true()
	assert_bool(guest.settle(guest_wire)).is_true()
	assert_dict(host.result()).is_equal(guest.result())
	var owned: Dictionary = guest.result()
	owned.loadout[4] = 99
	assert_int(guest.result().loadout[4]).is_equal(1)
	assert_bool(host.propose(1)).is_false()
	assert_str(host.error).is_equal("conflicting_reward_choice")


func test_real_enet_agrees_one_outcome_without_native_or_game_mutation() -> void:
	var native: Node = ClassDB.instantiate("TyrianSim")
	_nodes.append(native)
	Mods.attach(native)
	(
		assert_bool(
			native.prepare_network_continuation(
				Game.data_dir, Fixture.configuration(), PackedInt32Array([3, 4, 5, 6, 1, 3, 2]), false
			)
		)
		. is_true()
	)
	var core: String = native.network_diagnostic_digest()
	var source := _wrap_source()
	var flows := [_flow(1, source), _flow(2, source)]
	var lobbies := [Lobby.new(), Lobby.new()]
	for i in 2:
		_nodes.append(lobbies[i])
		add_child(lobbies[i])
		lobbies[i].packet_received.connect(
			func(packet: PackedByteArray): assert_bool(flows[i].receive(packet)).is_true()
		)
	assert_int(lobbies[0].host(27751)).is_equal(OK)
	assert_int(lobbies[1].join("127.0.0.1", 27751)).is_equal(OK)
	var deadline := Time.get_ticks_msec() + 5000
	while not (lobbies[0].connected and lobbies[1].connected) and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(lobbies[0].connected and lobbies[1].connected).is_true()
	assert_bool(flows[0].propose(4)).is_true()
	while Time.get_ticks_msec() < deadline:
		for i in 2:
			assert_bool(flows[i].settle(lobbies[i])).is_true()
		if flows[0].complete() and flows[1].complete():
			break
		await get_tree().process_frame
	assert_bool(flows[0].complete() and flows[1].complete()).is_true()
	assert_dict(flows[0].result()).is_equal(flows[1].result())
	assert_bool(flows[0].result().won).is_false()
	assert_str(native.network_diagnostic_digest()).is_equal(core)


func test_codec_source_conflicts_timeout_and_send_failure_cannot_commit() -> void:
	var source := _wrap_source()
	var host := _flow(1, source)
	var wire := _transport()
	assert_bool(host.propose(0)).is_true()
	assert_bool(host.settle(wire)).is_true()
	var packet: PackedByteArray = wire.packets[0]
	assert_int(packet.size()).is_equal(96)
	assert_dict(RewardWire.decode(packet, 2)).is_empty()
	assert_dict(RewardWire.decode(packet.slice(1), 1)).is_empty()
	var malformed := packet.duplicate()
	malformed[7] = 7
	assert_dict(RewardWire.decode(malformed, 1)).is_empty()
	var guest := _flow(2, source)
	var changed := RewardWire.decode(packet, 1)
	changed.digest = "ff".repeat(32)
	assert_bool(guest.receive(RewardWire.encode(changed))).is_false()
	assert_bool(guest.complete()).is_false()
	guest = _flow(2, source)
	guest.set("_deadline", Time.get_ticks_msec())
	assert_bool(guest.poll()).is_false()
	wire.failed = true
	host = _flow(1, source)
	assert_bool(host.propose(0)).is_true()
	assert_bool(host.settle(wire)).is_false()
	assert_dict(host.result()).is_empty()


func test_premature_ack_commit_and_stale_traffic_cannot_change_the_choice() -> void:
	var source := _wrap_source()
	var host := _flow(1, source)
	assert_bool(host.propose(0)).is_true()
	var offer: Dictionary = host.get("_outbox")[0].duplicate()
	var ack := offer.duplicate()
	ack.player = 2
	ack.kind = "ack"
	assert_bool(host.receive(RewardWire.encode(ack))).is_false()
	assert_str(host.error).is_equal("reward_ack_before_offer_send")
	var guest := _flow(2, source)
	var stale := offer.duplicate()
	stale.epoch = 1
	var deadline: int = guest.get("_deadline")
	assert_bool(guest.receive(RewardWire.encode(stale))).is_true()
	assert_bool(guest.get("_outcome").is_empty()).is_true()
	assert_int(guest.get("_deadline")).is_equal(deadline)
	assert_bool(guest.receive(RewardWire.encode(offer))).is_true()
	var commit := offer.duplicate()
	commit.kind = "commit"
	assert_bool(guest.receive(RewardWire.encode(commit))).is_false()
	assert_str(guest.error).is_equal("reward_commit_before_ack_send")


func _change_stats(source: Array, field: String, value: Variant) -> Array:
	var changed := source.duplicate(true)
	changed[1].stats[field] = value
	changed[1].erase("digest")
	changed[1]["digest"] = StoryData.digest(changed[1])
	changed[2].source_result = changed[1].digest
	changed[2].earned = changed[1].stats.duplicate(true)
	changed[2].digest = Cursor.proposal_digest(changed[2])
	return changed


func test_life_byte_boundaries_and_invalid_source_equipment_are_not_laundered() -> void:
	var source := _wrap_source()
	var p1: PackedInt32Array = source[1].stats.loadout.duplicate()
	p1[4] = 255
	var p2: PackedInt32Array = source[1].stats.loadout2.duplicate()
	p2[2] = 255
	source = _change_stats(_change_stats(source, "loadout", p1), "loadout2", p2)
	var outcome := Reward.build(source[0], source[1], source[2], source[3], 0)
	assert_int(outcome.loadout[4]).is_equal(1)
	assert_int(outcome.loadout2[2]).is_equal(255)
	p1[4] = 256
	var invalid := _change_stats(source, "loadout", p1)
	assert_dict(Reward.build(invalid[0], invalid[1], invalid[2], invalid[3], 0)).is_empty()
	invalid = _change_stats(source, "carry", PackedInt32Array())
	assert_dict(Reward.build(invalid[0], invalid[1], invalid[2], invalid[3], 0)).is_empty()
	var non_wrap := _ending_context(1)
	assert_bool(non_wrap[2].script.jump_back_to_episode1).is_false()
	assert_dict(Reward.build(non_wrap[0], non_wrap[1], non_wrap[2], non_wrap[3], 0)).is_empty()

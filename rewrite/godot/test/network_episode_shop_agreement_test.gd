extends "res://test/network_episode_shop_test.gd"

const StartFlow := preload("res://scripts/network_episode_shop_agreement.gd")
const StartWire := preload("res://scripts/network_episode_shop_protocol.gd")


func _choice() -> Dictionary:
	var owned := _shop_source()
	return Shop.new("", ShopReader.new()).build(owned[1], owned[2], owned[0][1])


func _start_flow(role: int, choice: Dictionary) -> RefCounted:
	var flow := StartFlow.new()
	(
		assert_bool(
			flow.begin(
				{"session": "ab".repeat(16), "epoch": 2, "tick": 1, "decision": choice.sequence, "player": role}, choice
			)
		)
		. is_true()
	)
	return flow


func test_preparation_is_not_host_intent_and_send_boundaries_own_one_choice() -> void:
	var choice := _choice()
	var host := _start_flow(1, choice)
	var guest := _start_flow(2, choice)
	var wires := [_transport(), _transport()]
	assert_bool(host.settle(wires[0])).is_true()
	assert_array(wires[0].packets).is_empty()
	assert_bool(guest.propose()).is_false()
	assert_bool(host.propose()).is_true()
	assert_bool(host.propose()).is_true()
	assert_bool(host.settle(wires[0])).is_true()
	assert_int(wires[0].packets.size()).is_equal(1)
	var offer: PackedByteArray = wires[0].packets[0]
	var deadline: int = guest.get("_deadline")
	assert_bool(guest.receive(offer)).is_true()
	assert_bool(guest.receive(offer)).is_true()
	assert_int(guest.get("_deadline")).is_equal(deadline)
	assert_bool(guest.settle(wires[1])).is_true()
	assert_int(wires[1].packets.size()).is_equal(1)
	assert_bool(host.receive(wires[1].packets[0])).is_true()
	assert_dict(host.result()).is_empty()
	assert_bool(host.settle(wires[0])).is_true()
	assert_bool(guest.receive(wires[0].packets[-1])).is_true()
	assert_bool(guest.settle(wires[1])).is_true()
	assert_dict(host.result()).is_equal(choice)
	assert_dict(guest.result()).is_equal(choice)
	var owned: Dictionary = host.result()
	owned.settings.loadout1[4] = 99
	assert_int(host.result().settings.loadout1[4]).is_equal(1)
	assert_bool(host.receive(wires[1].packets[0])).is_true()
	assert_bool(host.settle(wires[0])).is_true()
	assert_int(wires[0].packets.size()).is_equal(2)


func test_codec_stale_source_conflict_and_premature_controls_cannot_commit() -> void:
	var choice := _choice()
	var host := _start_flow(1, choice)
	assert_bool(host.propose()).is_true()
	var offer: Dictionary = host.get("_outbox")[0].duplicate()
	var packet := StartWire.encode(offer)
	assert_int(packet.size()).is_equal(96)
	assert_dict(StartWire.decode(packet, 2)).is_empty()
	assert_dict(StartWire.decode(packet.slice(1), 1)).is_empty()
	var malformed := packet.duplicate()
	malformed[7] = 1
	assert_dict(StartWire.decode(malformed, 1)).is_empty()
	var ack := offer.duplicate()
	ack.kind = "ack"
	ack.player = 2
	assert_bool(host.receive(StartWire.encode(ack))).is_false()
	assert_str(host.error).is_equal("episode_shop_ack_before_offer_send")
	var guest := _start_flow(2, choice)
	assert_bool(guest.receive(packet)).is_true()
	var commit := offer.duplicate()
	commit.kind = "commit"
	assert_bool(guest.receive(StartWire.encode(commit))).is_false()
	assert_str(guest.error).is_equal("episode_shop_commit_before_ack_send")
	for field in ["session", "epoch"]:
		guest = _start_flow(2, choice)
		var stale := offer.duplicate()
		stale[field] = "ff".repeat(16) if field == "session" else 1
		var deadline: int = guest.get("_deadline")
		assert_bool(guest.receive(StartWire.encode(stale))).is_true()
		assert_int(guest.get("_outbox").size()).is_equal(0)
		assert_int(guest.get("_deadline")).is_equal(deadline)
	for field in ["entry", "digest", "tick", "epoch", "decision"]:
		guest = _start_flow(2, choice)
		var changed := offer.duplicate()
		changed[field] = (
			"ff".repeat(32) if field in ["entry", "digest"] else (2 if field == "decision" else offer[field] + 1)
		)
		assert_bool(guest.receive(StartWire.encode(changed))).is_false()
		assert_dict(guest.result()).is_empty()


func test_timeout_and_commit_send_failure_never_expose_a_result() -> void:
	var choice := _choice()
	var host := _start_flow(1, choice)
	var guest := _start_flow(2, choice)
	var wires := [_transport(), _transport()]
	assert_bool(host.propose()).is_true()
	assert_bool(host.settle(wires[0])).is_true()
	assert_bool(guest.receive(wires[0].packets[0])).is_true()
	assert_bool(guest.settle(wires[1])).is_true()
	assert_bool(host.receive(wires[1].packets[0])).is_true()
	wires[0].failed = true
	assert_bool(host.settle(wires[0])).is_false()
	assert_dict(host.result()).is_empty()
	assert_dict(guest.result()).is_empty()
	guest = _start_flow(2, choice)
	guest.set("_deadline", Time.get_ticks_msec())
	assert_bool(guest.poll()).is_false()
	assert_dict(guest.result()).is_empty()

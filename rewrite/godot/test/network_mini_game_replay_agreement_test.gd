## Native independent intents; queued transport tests, not live backend authority.
extends "res://test/network_mini_game_replay_test.gd"

const ReplayAgreement := preload("res://scripts/network_mini_game_replay_agreement.gd")
const ReplayCheckpoint := preload("res://scripts/network_mini_game_replay_checkpoint.gd")
const ReplayWire := preload("res://scripts/network_mini_game_replay_protocol.gd")


class ReplayTransport:
	extends Node
	var packets: Array[PackedByteArray] = []
	var fail_send := false

	func send_packet(packet: PackedByteArray) -> int:
		if fail_send:
			return ERR_CONNECTION_ERROR
		packets.append(packet.duplicate())
		return OK


func _replay_pair(ep := 4, shop := 39, section := 40) -> Array:
	var pair := []
	for i in 2:
		var source := _restore_source(ep, shop, section, false)
		var state := CampaignState.build(_return_route(source), source[0])
		var menu := RestoredShop.menu(state)
		var flow := ReplayAgreement.new(Game.data_dir)
		var context := {"session": "61".repeat(16), "epoch": 3, "player": i + 1, "tick": 47, "decision": 1}
		assert_bool(flow.begin(context, state, menu, 0)).is_true()
		pair.append([flow, state, menu, auto_free(ReplayTransport.new())])
	return pair


func _replay_exchange(pair: Array) -> Array:
	assert_bool(pair[0][0].offer(pair[0][1], pair[0][2])).is_true()
	var sent := []
	for turn in 5:
		var sender: Array = pair[turn % 2]
		var receiver: Array = pair[1 - turn % 2]
		assert_bool(sender[0].settle(sender[3], sender[1], sender[2])).is_true()
		var packets: Array = sender[3].packets.duplicate()
		sender[3].packets.clear()
		assert_int(packets.size()).is_equal(1)
		for packet in packets:
			sent.append(packet)
			assert_bool(receiver[0].receive(packet, receiver[1], receiver[2])).is_true()
	return sent


func test_three_native_peer_comparisons_retain_identical_checkpoints_without_epoch_rights() -> void:
	for path in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		var pair := _replay_pair(path[0], path[1], path[2])
		var owners := [ReplayCheckpoint.new(), ReplayCheckpoint.new()]
		assert_bool(owners[0].capture(pair[0][0], pair[0][1], pair[0][2])).is_false()
		var packets := _replay_exchange(pair)
		for i in 2:
			var peer: Array = pair[i]
			assert_bool(owners[i].capture(peer[0], peer[1], peer[2])).is_true()
			assert_bool(owners[i].capture(peer[0], peer[1], peer[2])).is_true()
			var checkpoint: Dictionary = owners[i].descriptor(peer[1], peer[2])
			assert_dict(checkpoint.campaign).is_equal(peer[1])
			assert_bool(checkpoint.agreement.has("next_epoch")).is_false()
			assert_bool(checkpoint.has("source_result")).is_false()
			assert_bool(checkpoint.held).is_true()
			checkpoint.campaign.cash.clear()
			assert_dict(owners[i].descriptor(peer[1], peer[2]).campaign).is_equal(peer[1])
		assert_dict(owners[0].descriptor(pair[0][1], pair[0][2])).is_equal(owners[1].descriptor(pair[1][1], pair[1][2]))
		for packet in packets:
			var receiver: Array = pair[2 - packet[5]]
			assert_bool(receiver[0].receive(packet, receiver[1], receiver[2])).is_true()


func test_source_drift_retires_checkpoint_and_incomplete_comparison_has_no_receipt() -> void:
	var pair := _replay_pair()
	assert_dict(pair[0][0].receipt(pair[0][1], pair[0][2])).is_empty()
	_replay_exchange(pair)
	var owner := ReplayCheckpoint.new()
	assert_bool(owner.capture(pair[0][0], pair[0][1], pair[0][2])).is_true()
	var changed: Dictionary = pair[0][1].duplicate(true)
	changed.settings.seed = "ee".repeat(8)
	assert_dict(owner.descriptor(changed, pair[0][2])).is_empty()
	assert_str(owner.error).is_equal("changed_replay_checkpoint_source")
	assert_dict(owner.descriptor(pair[0][1], pair[0][2])).is_empty()


func test_replay_domain_mismatch_send_failure_and_timeout_fail_closed() -> void:
	var pair := _replay_pair()
	assert_bool(pair[0][0].offer(pair[0][1], pair[0][2])).is_true()
	assert_bool(pair[0][0].settle(pair[0][3], pair[0][1], pair[0][2])).is_true()
	var packet: PackedByteArray = pair[0][3].packets[0]
	assert_int(packet.size()).is_equal(96)
	assert_dict(ShopWire.decode(packet, 1)).is_empty()
	assert_dict(ReplayWire.decode(packet, 2)).is_empty()
	packet[3] = 50
	assert_bool(pair[1][0].receive(packet, pair[1][1], pair[1][2])).is_false()
	assert_dict(pair[1][0].receipt(pair[1][1], pair[1][2])).is_empty()
	pair = _replay_pair()
	pair[0][3].fail_send = true
	assert_bool(pair[0][0].offer(pair[0][1], pair[0][2])).is_true()
	assert_bool(pair[0][0].settle(pair[0][3], pair[0][1], pair[0][2])).is_false()
	pair = _replay_pair()
	pair[0][0].get("_flow").set("_deadline", 0)
	assert_dict(pair[0][0].receipt(pair[0][1], pair[0][2])).is_empty()
	assert_str(pair[0][0].error).is_equal("episode_load_timeout")


func test_different_native_intents_cannot_agree_and_old_epoch_cannot_begin() -> void:
	var first := _replay_pair()
	var other := _replay_pair(1, 40, 41)
	assert_bool(first[0][0].offer(first[0][1], first[0][2])).is_true()
	assert_bool(first[0][0].settle(first[0][3], first[0][1], first[0][2])).is_true()
	assert_bool(other[1][0].receive(first[0][3].packets[0], other[1][1], other[1][2])).is_false()
	assert_str(other[1][0].error).is_equal("episode_load_state_mismatch")
	var flow := ReplayAgreement.new(Game.data_dir)
	var context := {"session": "61".repeat(16), "epoch": 2, "player": 1, "tick": 47, "decision": 1}
	assert_bool(flow.begin(context, first[0][1], first[0][2], 0)).is_false()


func test_checkpoint_rejects_replacement_agreement_owner_and_changed_menu() -> void:
	var first := _replay_pair()
	var second := _replay_pair()
	_replay_exchange(first)
	_replay_exchange(second)
	var owner := ReplayCheckpoint.new()
	assert_bool(owner.capture(first[0][0], first[0][1], first[0][2])).is_true()
	assert_bool(owner.capture(second[0][0], second[0][1], second[0][2])).is_false()
	assert_str(owner.error).is_equal("conflicting_replay_checkpoint")
	assert_dict(owner.descriptor(first[0][1], first[0][2])).is_empty()
	owner = ReplayCheckpoint.new()
	assert_bool(owner.capture(first[0][0], first[0][1], first[0][2])).is_true()
	var menu: Dictionary = first[0][2].duplicate(true)
	menu.script.map[1] = 42
	assert_dict(owner.descriptor(first[0][1], menu)).is_empty()
	assert_str(first[0][0].error).is_equal("changed_replay_source")

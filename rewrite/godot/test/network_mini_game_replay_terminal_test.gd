## Native return scripts/controlled terminals and explicit future flight contracts.
extends "res://test/network_mini_game_replay_return_test.gd"

const TerminalAgreement := preload("res://scripts/network_mini_game_replay_terminal_agreement.gd")
const TerminalControl := preload("res://scripts/network_mini_game_replay_terminal_protocol.gd")
const PriorRestoreControl := preload("res://scripts/network_mini_game_restore_protocol.gd")


func _terminal_peers(ep := 4, shop := 39, section := 40, mismatch := false, terminal_tick := 47) -> Array:
	var pair := []
	for i in 2:
		var source := _replay_return_context(ep, shop, section)
		var terminal := _restore_source(ep, shop, section, false)
		terminal[3].ticks = terminal_tick
		var owner := ReplayReturn.new(Game.data_dir)
		assert_bool(owner.capture(source[0], terminal[3], terminal_tick, mismatch and i == 1)).is_true()
		var route := owner.descriptor()
		var flight := {
			"domain": "restored_replay_flight",
			"session": "61".repeat(16),
			"epoch": 4,
			"checkpoint": route.checkpoint,
			"entry": route.terminal.entry,
			"handoff": "41".repeat(32),
			"preparation": "42".repeat(32),
			"prepared_receipt": "43".repeat(32)
		}
		flight["digest"] = ReturnData.digest(flight)
		var provider := func(): return flight.duplicate(true)
		var flow := TerminalAgreement.new()
		var context := {"session": flight.session, "epoch": 4, "tick": terminal_tick, "player": i + 1, "decision": 1}
		assert_bool(flow.begin(context, owner, provider)).is_true()
		pair.append([flow, owner, flight, terminal[3], source, context, auto_free(ReplayTransport.new())])
	return pair


func _terminal_exchange(pair: Array) -> Array:
	assert_bool(pair[0][0].offer()).is_true()
	var sent := []
	for turn in 5:
		var sender: Array = pair[turn % 2]
		var receiver: Array = pair[1 - turn % 2]
		assert_bool(sender[0].settle(sender[6])).is_true()
		assert_int(sender[6].packets.size()).is_equal(1)
		for packet in sender[6].packets:
			sent.append(packet.duplicate())
			assert_bool(receiver[0].receive(packet)).is_true()
		sender[6].packets.clear()
	return sent


func test_all_three_terminal_return_comparisons_bind_flight_and_remain_held() -> void:
	for path in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		var pair := _terminal_peers(path[0], path[1], path[2])
		assert_dict(pair[0][0].receipt()).is_empty()
		var sent := _terminal_exchange(pair)
		var receipt: Dictionary = pair[0][0].receipt()
		assert_dict(receipt).is_not_empty()
		assert_dict(receipt).is_equal(pair[1][0].receipt())
		assert_bool(receipt.held).is_true()
		assert_bool(receipt.has("next_epoch")).is_false()
		assert_str(receipt.flight).is_equal(pair[0][2].digest)
		assert_str(receipt.terminal).is_equal(pair[0][1].descriptor().terminal.digest)
		assert_str(receipt.get("return")).is_equal(pair[0][1].descriptor().digest)
		for packet in sent:
			assert_bool(pair[2 - packet[5]][0].receive(packet)).is_true()
		receipt.clear()
		assert_dict(pair[0][0].receipt()).is_not_empty()


func test_terminal_return_mismatch_and_cross_domain_controls_fail_closed() -> void:
	var pair := _terminal_peers(4, 39, 40, true)
	assert_bool(pair[0][0].offer()).is_true()
	assert_bool(pair[0][0].settle(pair[0][6])).is_true()
	var packet: PackedByteArray = pair[0][6].packets[0]
	assert_int(packet.size()).is_equal(96)
	assert_dict(PriorRestoreControl.decode(packet, 1)).is_empty()
	assert_dict(TerminalControl.decode(packet, 2)).is_empty()
	assert_bool(pair[1][0].receive(packet)).is_false()
	assert_str(pair[1][0].error).is_equal("episode_load_state_mismatch")
	assert_dict(pair[1][0].receipt()).is_empty()
	assert_bool(pair[0][0].receive(packet.slice(0, 4))).is_false()
	assert_str(pair[0][0].error).is_equal("invalid_episode_load_packet")
	assert_dict(pair[0][0].receipt()).is_empty()


func test_current_native_checkpoint_and_flight_drift_revoke_terminal_receipt() -> void:
	for change in ["native", "checkpoint", "flight"]:
		var pair := _terminal_peers()
		_terminal_exchange(pair)
		match change:
			"native":
				pair[0][3].ticks += 1
			"checkpoint":
				pair[0][4][1][1].settings.seed = "ee".repeat(8)
			"flight":
				pair[0][2].handoff = "ee".repeat(32)
		assert_dict(pair[0][0].receipt()).is_empty()
		assert_str(pair[0][0].error).is_equal("replay_terminal_owner_changed")


func test_wrong_flight_context_timeout_and_callback_cleanup_cannot_grant_receipt() -> void:
	var pair := _terminal_peers()
	for field in ["session", "epoch", "tick"]:
		var context: Dictionary = pair[0][5].duplicate(true)
		context[field] = "ff".repeat(16) if field == "session" else 5
		var flow := TerminalAgreement.new()
		assert_bool(flow.begin(context, pair[0][1], func(): return pair[0][2].duplicate(true))).is_false()
	var flight: Dictionary = pair[0][2].duplicate(true)
	flight.epoch = 3
	flight.erase("digest")
	flight["digest"] = ReturnData.digest(flight)
	var flow := TerminalAgreement.new()
	assert_bool(flow.begin(pair[0][5], pair[0][1], func(): return flight.duplicate(true))).is_false()
	flight = pair[0][2].duplicate(true)
	flight.checkpoint = "ee".repeat(32)
	flight.erase("digest")
	flight["digest"] = ReturnData.digest(flight)
	flow = TerminalAgreement.new()
	assert_bool(flow.begin(pair[0][5], pair[0][1], func(): return flight.duplicate(true))).is_false()
	pair[0][0].get("_exchange").set("_deadline", 0)
	assert_dict(pair[0][0].receipt()).is_empty()
	assert_str(pair[0][0].error).is_equal("episode_load_timeout")
	var gate := {"stop": false}
	flow = TerminalAgreement.new()
	var provider := func():
		if gate.stop:
			flow.stop()
		return pair[1][2].duplicate(true)
	assert_bool(flow.begin(pair[1][5], pair[1][1], provider)).is_true()
	gate.stop = true
	assert_dict(flow.receipt()).is_empty()

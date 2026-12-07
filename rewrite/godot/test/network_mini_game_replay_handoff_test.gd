## Real source/target natives and queued handoff; no live backend epoch/UI swap.
extends "res://test/network_mini_game_replay_preparation_test.gd"

const ReplayHandoff := preload("res://scripts/network_mini_game_replay_handoff.gd")
const ReplayFlight := preload("res://scripts/network_mini_game_replay_flight.gd")
const HandoffControl := preload("res://scripts/network_mini_game_replay_handoff_protocol.gd")
const ActualReplayReturn := preload("res://scripts/network_mini_game_replay_return.gd")
const ActualTerminalAgreement := preload("res://scripts/network_mini_game_replay_terminal_agreement.gd")
var _cancel_consumption := false


class CancelAfterConsume:
	extends "res://scripts/network_mini_game_replay_preparation.gd"
	var on_consumed: Callable

	func consume(expected: Dictionary) -> bool:
		if not super.consume(expected):
			return false
		var callback := on_consumed
		on_consumed = Callable()
		if callback.is_valid():
			callback.call()
		return true


func before_test() -> void:
	super.before_test()
	_cancel_consumption = false


func _new_prepared_replay() -> RefCounted:
	return CancelAfterConsume.new() if _cancel_consumption else super._new_prepared_replay()


func _handoff_context(player: int) -> Dictionary:
	return {"session": "61".repeat(16), "epoch": 3, "player": player, "tick": 47, "decision": 1}


func _handoff_exchange(flows: Array, transports: Array) -> Array:
	assert_bool(flows[0].offer()).is_true()
	var sent := []
	for turn in 5:
		var sender: int = turn % 2
		assert_bool(flows[sender].settle(transports[sender])).is_true()
		assert_int(transports[sender].packets.size()).is_equal(1)
		for packet in transports[sender].packets:
			sent.append(packet.duplicate())
			assert_bool(flows[1 - sender].receive(packet)).is_true()
		transports[sender].packets.clear()
	return sent


func _handoff_targets(ep := 4, shop := 39, section := 40) -> Array:
	var targets := _prepared_replays(ep, shop, section)
	var loaded := [ReplayLoad.new(), ReplayLoad.new()]
	var transports := [auto_free(ReplayTransport.new()), auto_free(ReplayTransport.new())]
	for i in 2:
		assert_bool(loaded[i].begin(_handoff_context(i + 1), targets[i][0])).is_true()
	_handoff_exchange(loaded, transports)
	var handoffs := [ReplayHandoff.new(), ReplayHandoff.new()]
	for i in 2:
		assert_bool(handoffs[i].begin(_handoff_context(i + 1), targets[i][0], loaded[i])).is_true()
	return [targets, loaded, handoffs, transports]


func test_three_handoffs_transfer_exact_native_once_and_keep_checkpoint_after_preflight_retires() -> void:
	for path in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		var pair := _handoff_targets(path[0], path[1], path[2])
		var flights := [ReplayFlight.new(), ReplayFlight.new()]
		assert_bool(flights[0].adopt(pair[2][0], pair[0][0][0])).is_false()
		var sent := _handoff_exchange(pair[2], pair[3])
		var receipt: Dictionary = pair[2][0].receipt()
		assert_dict(receipt).is_equal(pair[2][1].receipt())
		for i in 2:
			var prepared: RefCounted = pair[0][i][0]
			var native: Node = prepared.get("_preview")
			var checkpoint: Dictionary = prepared.get("_checkpoint").duplicate(true)
			assert_bool(flights[i].adopt(pair[2][i], prepared)).is_true()
			assert_object(flights[i].native_for_binding()).is_same(native)
			assert_int(flights[i].identity().epoch).is_equal(4)
			assert_dict(flights[i].checkpoint()).is_equal(checkpoint)
			assert_bool(ReplayFlight.new().adopt(pair[2][i], prepared)).is_false()
			assert_bool(prepared.verify()).is_false()
			assert_bool(is_instance_valid(native)).is_true()
			pair[0][i][3][1].settings.seed = "ee".repeat(8)
			assert_bool(flights[i].current()).is_true()
			var copy: Dictionary = flights[i].checkpoint()
			copy.campaign.cash.clear()
			assert_dict(flights[i].checkpoint()).is_equal(checkpoint)
			assert_str(pair[0][i][1].get("_preview").network_diagnostic_digest()).is_equal(pair[0][i][4])
		assert_dict(flights[0].identity()).is_equal(flights[1].identity())
		for packet in sent:
			assert_bool(pair[2][2 - packet[5]].receive(packet)).is_true()
		for i in 2:
			pair[2][i].stop()
			assert_bool(flights[i].current()).is_true()
			var native: Node = flights[i].native_for_binding()
			flights[i].clear()
			assert_bool(is_instance_valid(native)).is_false()


func test_actual_retained_flight_binds_native_terminal_and_shared_return_agreement() -> void:
	var pair := _handoff_targets()
	_handoff_exchange(pair[2], pair[3])
	var flights := [ReplayFlight.new(), ReplayFlight.new()]
	var terminal_flows := [ActualTerminalAgreement.new(), ActualTerminalAgreement.new()]
	for i in 2:
		assert_bool(flights[i].adopt(pair[2][i], pair[0][i][0])).is_true()
		var native: Node = flights[i].native_for_binding()
		for _tick in 30000:
			if native.level_ended():
				break
			native.set_new_key(true)
			native.step(0, 0)
		assert_bool(native.level_ended()).is_true()
		assert_bool(flights[i].current()).is_true()
		var route := ActualReplayReturn.new(Game.data_dir)
		assert_bool(route.capture(Callable(flights[i], "checkpoint"), native, native.tick())).is_true()
		var context := _handoff_context(i + 1)
		context.epoch = 4
		context.tick = native.tick()
		assert_bool(terminal_flows[i].begin(context, route, Callable(flights[i], "identity"))).is_true()
	_handoff_exchange(terminal_flows, pair[3])
	assert_dict(terminal_flows[0].receipt()).is_equal(terminal_flows[1].receipt())
	for flight in flights:
		flight.clear()
	assert_dict(terminal_flows[0].receipt()).is_empty()


func test_handoff_rejects_wrong_owner_context_overflow_and_callback_stop_during_claim() -> void:
	_cancel_consumption = true
	var pair := _handoff_targets()
	var wrong := ReplayHandoff.new()
	assert_bool(wrong.begin(_handoff_context(1), pair[0][1][0], pair[1][0])).is_false()
	wrong = ReplayHandoff.new()
	var context := _handoff_context(1)
	context.epoch = 4
	assert_bool(wrong.begin(context, pair[0][0][0], pair[1][0])).is_false()
	var probe := {
		"session": "61".repeat(16),
		"epoch": 0xffffffff,
		"player": 1,
		"tick": 47,
		"decision": 1,
		"kind": "offer",
		"manifest": "41".repeat(32),
		"diagnostic": "42".repeat(32)
	}
	assert_bool(HandoffControl.valid(probe)).is_false()
	_handoff_exchange(pair[2], pair[3])
	var prepared: RefCounted = pair[0][0][0]
	prepared.set("on_consumed", Callable(pair[2][0], "stop"))
	var native: Node = prepared.get("_preview")
	var flight := ReplayFlight.new()
	assert_bool(flight.adopt(pair[2][0], prepared)).is_false()
	assert_dict(flight.identity()).is_empty()
	assert_bool(is_instance_valid(native)).is_false()

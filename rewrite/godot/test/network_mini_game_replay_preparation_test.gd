## Native detached replay targets; source agreements/terminals remain fixtures.
extends "res://test/network_mini_game_replay_agreement_test.gd"

const ReplayPrepared := preload("res://scripts/network_mini_game_replay_preparation.gd")
const ReplayLoad := preload("res://scripts/network_mini_game_replay_load.gd")
const ReplayLoadWire := preload("res://scripts/network_mini_game_replay_load_protocol.gd")
const ReplaySource := preload("res://scripts/network_preparation.gd")
var _replay_resources: Array[RefCounted] = []


func _new_prepared_replay() -> RefCounted:
	return ReplayPrepared.new()


func after_test() -> void:
	for owner in _replay_resources:
		owner.clear()
	_replay_resources.clear()
	super.after_test()


func _prepared_replays(ep := 4, shop := 39, section := 40, seeds := ["0000000000000049", "0000000000000049"]) -> Array:
	var pair := _replay_pair(ep, shop, section)
	_replay_exchange(pair)
	var targets := []
	for i in 2:
		var peer: Array = pair[i]
		var owner := ReplayCheckpoint.new()
		assert_bool(owner.capture(peer[0], peer[1], peer[2])).is_true()
		var source := ReplaySource.new()
		_replay_resources.append(source)
		assert_bool(source.capture(Game.data_dir, PackedStringArray(), {}, ep)).is_true()
		assert_bool(source.validate(_config(ep))).is_true()
		assert_bool(source.prepare_preview()).is_true()
		var before: String = source.get("_preview").network_diagnostic_digest()
		var prepared := _new_prepared_replay()
		_replay_resources.push_front(prepared)
		var provider := func(): return owner.descriptor(peer[1], peer[2])
		seed(372123)
		var expected_random := randi()
		seed(372123)
		assert_bool(prepared.prepare(source, provider, seeds[i])).is_true()
		assert_int(randi()).is_equal(expected_random)
		targets.append([prepared, source, owner, peer, before])
	return targets


func test_native_replay_targets_preserve_source_saved_values_and_original_mode_profiles() -> void:
	for path in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		var pair := _prepared_replays(path[0], path[1], path[2])
		assert_dict(pair[0][0].descriptor()).is_equal(pair[1][0].descriptor())
		for target in pair:
			var prepared: RefCounted = target[0]
			var descriptor: Dictionary = prepared.descriptor()
			assert_dict(descriptor).is_not_empty()
			if descriptor.is_empty():
				return
			assert_int(prepared.get("_preview").tick()).is_equal(0)
			assert_str(target[1].get("_preview").network_diagnostic_digest()).is_equal(target[4])
			assert_int(descriptor.profile.primary).is_equal(1)
			assert_int(descriptor.profile.companion).is_equal(0 if path[2] == 40 else 2)
			assert_int(descriptor.profile.ending).is_equal(1)
			assert_int(descriptor.request.difficulty).is_equal(target[3][1].settings.difficulty)
			assert_bool(descriptor.request.all_players_alive).is_equal(target[3][1].script_inputs.all_players_alive)
			assert_int(descriptor.request.cube_max).is_equal(target[3][1].script_inputs.cube_max)
			assert_bool(descriptor.request.has("cash1")).is_false()
			assert_bool(descriptor.has("next_epoch")).is_false()
			assert_bool(prepared.verify()).is_true()
			var native: Node = prepared.get("_preview")
			prepared.clear()
			assert_bool(is_instance_valid(native)).is_false()


func test_replay_prepared_peer_comparison_binds_full_native_state_and_seed() -> void:
	var pair := _prepared_replays()
	var flows := [ReplayLoad.new(), ReplayLoad.new()]
	var transports := [auto_free(ReplayTransport.new()), auto_free(ReplayTransport.new())]
	for i in 2:
		var context := {"session": "61".repeat(16), "epoch": 3, "player": i + 1, "tick": 47, "decision": 1}
		assert_bool(flows[i].begin(context, pair[i][0])).is_true()
	assert_dict(flows[0].receipt()).is_empty()
	assert_bool(flows[0].offer()).is_true()
	for turn in 5:
		var sender: int = turn % 2
		assert_bool(flows[sender].settle(transports[sender])).is_true()
		for packet in transports[sender].packets:
			assert_dict(ReplayWire.decode(packet, sender + 1)).is_empty()
			assert_bool(flows[1 - sender].receive(packet)).is_true()
		transports[sender].packets.clear()
	assert_dict(flows[0].receipt()).is_equal(flows[1].receipt())
	assert_bool(flows[0].receipt().has("next_epoch")).is_false()
	assert_str(flows[0].receipt().seed).is_equal("0000000000000049")
	var native: Node = pair[0][0].get("_preview")
	native.step(0, 0)
	assert_dict(flows[0].receipt()).is_empty()
	assert_bool(is_instance_valid(native)).is_false()


func test_replay_preparation_refuses_missing_checkpoint_bad_seed_and_source_drift() -> void:
	var pair := _prepared_replays()
	var missing := ReplayPrepared.new()
	assert_bool(missing.prepare(pair[0][1], func(): return {}, "0000000000000049")).is_false()
	assert_str(missing.error).is_equal("replay_preparation_before_checkpoint")
	missing.clear()
	assert_bool(missing.prepare(pair[0][1], func(): return {}, "bad")).is_false()
	var source_native: Node = pair[0][1].get("_preview")
	source_native.step(0, 0)
	assert_bool(pair[0][0].verify()).is_false()
	assert_str(pair[0][0].error).is_equal("replay_source_changed")
	assert_bool(is_instance_valid(source_native)).is_true()
	var target_native: Node = pair[1][0].get("_preview")
	pair[1][3][1].settings.seed = "ee".repeat(8)
	assert_bool(pair[1][0].verify()).is_false()
	assert_bool(is_instance_valid(target_native)).is_false()


func test_different_replay_seeds_or_parent_context_cannot_agree() -> void:
	var pair := _prepared_replays(4, 39, 40, ["0000000000000049", "0000000000000050"])
	var flows := [ReplayLoad.new(), ReplayLoad.new()]
	for i in 2:
		var context := {"session": "61".repeat(16), "epoch": 3, "player": i + 1, "tick": 47, "decision": 1}
		assert_bool(flows[i].begin(context, pair[i][0])).is_true()
	assert_bool(flows[0].offer()).is_true()
	var transport: Node = auto_free(ReplayTransport.new())
	assert_bool(flows[0].settle(transport)).is_true()
	assert_bool(flows[1].receive(transport.packets[0])).is_false()
	assert_dict(flows[1].receipt()).is_empty()
	assert_str(flows[1].error).is_equal("episode_load_state_mismatch")
	var wrong := ReplayLoad.new()
	(
		assert_bool(
			wrong.begin({"session": "61".repeat(16), "epoch": 4, "player": 1, "tick": 47, "decision": 1}, pair[0][0])
		)
		. is_false()
	)
	assert_str(wrong.error).is_equal("replay_load_context_mismatch")


func test_cheap_checkpoint_hint_cannot_bypass_final_full_validation() -> void:
	var pair := _prepared_replays()
	var peer: Array = pair[0][3]
	var owner: RefCounted = pair[0][2]
	var checkpoint: Dictionary = owner.descriptor(peer[1], peer[2])
	var gate := {"valid": true}
	var full := func(): return owner.descriptor(peer[1], peer[2]) if gate.valid else {}
	var cheap := func(): return checkpoint.duplicate(true)
	var prepared := ReplayPrepared.new()
	_replay_resources.push_front(prepared)
	assert_bool(prepared.prepare(pair[0][1], full, "0000000000000049", cheap)).is_true()
	var native: Node = prepared.get("_preview")
	gate.valid = false
	assert_bool(prepared.current()).is_true()
	assert_bool(prepared.verify()).is_false()
	assert_str(prepared.error).is_equal("replay_checkpoint_changed")
	assert_bool(is_instance_valid(native)).is_false()

## Queued replay framing/ownership; real isolated native profile evidence and host file reader.
extends "res://test/network_mini_game_replay_high_scores_test.gd"

const ReplayScoreConnection := preload("res://scripts/network_mini_game_replay_high_score_connection.gd")
const ReplayScoreWire := preload("res://scripts/network_mini_game_replay_high_score_wire.gd")
const RestoredScoreWire := preload("res://scripts/network_mini_game_high_score_wire.gd")
var _score_memory := []


class InputProvider:
	extends RefCounted
	var inputs := {}

	func current() -> Dictionary:
		return inputs.duplicate(true)


class ScorePackets:
	extends Node
	var packets: Array[PackedByteArray] = []
	var fail_send := false

	func send_packet(packet: PackedByteArray) -> int:
		if fail_send:
			return ERR_CONNECTION_ERROR
		packets.append(packet)
		return OK


func before_test() -> void:
	super.before_test()
	_score_memory = Bank.t2k_high_scores.duplicate(true)


func after_test() -> void:
	Bank.t2k_high_scores = _score_memory.duplicate(true)
	super.after_test()


func _score_pair(qualifying := false) -> Array:
	var pair := []
	var inputs := _published_score_inputs()
	if qualifying:
		inputs = _qualifying_score_inputs(inputs)
	for player in [1, 2]:
		var owner := InputProvider.new()
		owner.inputs = inputs.duplicate(true)
		owner.inputs.publication.receipt.player = player
		_reseal_score(owner.inputs.publication)
		var plan: Dictionary = inputs.ending.ending
		var context := {
			"session": plan.session, "epoch": plan.epoch, "tick": plan.tick, "decision": 1, "player": player
		}
		var connection := ReplayScoreConnection.new()
		var path := _replay_profile_path() + ".scores"
		_profile_paths.append(path)
		assert_bool(connection.begin_replay(context, owner.current, path)).is_true()
		var transport: Node = auto_free(ScorePackets.new())
		pair.append([connection, owner, transport, path, context])
	return pair


func _score_transfer(sender: Array, receiver: Array) -> void:
	assert_bool(sender[0].settle(sender[2])).is_true()
	for packet in sender[2].packets:
		assert_bool(receiver[0].receive_packet(packet)).is_true()
	sender[2].packets.clear()


func test_replay_done_stage_requires_both_ready_finish_and_never_creates_guest_writer() -> void:
	var pair := _score_pair()
	var host: RefCounted = pair[0][0]
	var guest: RefCounted = pair[1][0]
	assert_object(host.profile).is_not_null()
	assert_object(guest.profile).is_null()
	assert_dict(host.checkpoint()).is_empty()
	_score_transfer(pair[0], pair[1])
	assert_dict(host.flow.snapshot()).is_equal(guest.flow.snapshot())
	assert_str(host.flow.snapshot().phase).is_equal("done")
	var serial: int = host.flow.snapshot().serial
	assert_bool(host.flow.ready(serial, Time.get_ticks_msec())).is_true()
	_score_transfer(pair[0], pair[1])
	assert_bool(host.flow.finish(Time.get_ticks_msec())).is_true()
	assert_dict(host.checkpoint()).is_empty()
	assert_bool(guest.flow.ready(serial, Time.get_ticks_msec())).is_true()
	_score_transfer(pair[1], pair[0])
	assert_bool(host.flow.finish(Time.get_ticks_msec())).is_true()
	_score_transfer(pair[0], pair[1])
	assert_dict(host.checkpoint()).is_empty()
	assert_bool(guest.flow.finish(Time.get_ticks_msec())).is_true()
	_score_transfer(pair[1], pair[0])
	for side in pair:
		assert_dict(side[0].checkpoint()).is_not_empty()
		var checkpoint: Dictionary = side[0].checkpoint()
		checkpoint.context.clear()
		assert_dict(side[0].checkpoint().context).is_not_empty()
		assert_bool(FileAccess.file_exists(side[3])).is_false()
		assert_bool(side[0].begin_replay(side[4], side[1].current, side[3])).is_true()
		assert_bool(side[0].begin_replay(side[4], side[1].current, side[3] + "changed")).is_false()
		assert_dict(side[0].checkpoint()).is_not_empty()
	pair[0][1].inputs.clear()
	assert_dict(host.checkpoint()).is_empty()
	assert_bool(host.settle(pair[0][2])).is_false()


func test_replay_wire_context_role_and_source_failure_cannot_progress_or_write() -> void:
	var pair := _score_pair()
	assert_bool(pair[0][0].settle(pair[0][2])).is_true()
	var packet: PackedByteArray = pair[0][2].packets[0]
	assert_dict(RestoredScoreWire.decode(packet, 1)).is_empty()
	assert_dict(ReplayScoreWire.decode(packet, 2)).is_empty()
	assert_dict(ReplayScoreWire.decode(packet + PackedByteArray([120]), 1)).is_empty()
	var decoded := ReplayScoreWire.decode(packet, 1)
	assert_dict(decoded).is_not_empty()
	assert_bool(pair[1][0].receive_packet(RestoredScoreWire.encode(decoded))).is_false()
	var bad: Dictionary = pair[1][4].duplicate()
	bad.tick += 1
	assert_bool(ReplayScoreConnection.new().begin_replay(bad, pair[1][1].current, pair[1][3])).is_false()
	pair[1][1].inputs.clear()
	assert_bool(pair[1][0].receive_packet(packet)).is_false()
	assert_bool(FileAccess.file_exists(pair[1][3])).is_false()
	pair[0][2].fail_send = true
	assert_bool(pair[0][0].flow.ready(1, Time.get_ticks_msec())).is_true()
	assert_bool(pair[0][0].settle(pair[0][2])).is_false()
	assert_dict(pair[0][0].checkpoint()).is_empty()
	assert_bool(FileAccess.file_exists(pair[0][3])).is_false()


## Synthetic current-provider contract for positive cash; not earned native provenance.
func _qualifying_score_inputs(inputs: Dictionary) -> Dictionary:
	var result := inputs.duplicate(true)
	var plan: Dictionary = result.ending.ending
	plan.cash = ["00000000004c4b40", "0000000000989680"]
	plan.history.initial_episode = plan.episode
	plan.history.repeated = false
	plan.effects.high_score_check = true
	plan.settings.cash1 = plan.cash[0]
	plan.settings.cash2 = plan.cash[1]
	_reseal_score(plan)
	var script := ReplayScores.RestoredEnding.presentation(plan)
	var descriptor := ReplayScores.Data.prepare(script, plan.digest, {}, "43".repeat(32))
	result.ending.presentation = descriptor
	result.ending.receipt = ReplayScores.Data.receipt(
		descriptor, ReplayScores.Data.final_context(script, descriptor.context)
	)
	_reseal_score(result.ending)
	var effect: Dictionary = result.publication.descriptor
	effect.ending = plan.digest
	effect.ending_checkpoint = result.ending.digest
	effect.presentation = result.ending.receipt.digest
	_reseal_score(effect)
	var comparison: Dictionary = result.publication.comparison
	comparison.ending = plan.digest
	comparison.inputs = effect.digest
	comparison.manifest = effect.digest
	comparison.diagnostic = effect.presentation
	_reseal_score(comparison)
	result.publication.receipt.descriptor = effect.digest
	_reseal_score(result.publication)
	assert_bool(ReplayScores.inputs_valid(result.ending, result.publication)).is_true()
	return result


func test_replay_qualifying_host_saves_only_after_peer_ready_and_preserves_other_tables() -> void:
	var pair := _score_pair(true)
	var host: RefCounted = pair[0][0]
	var guest: RefCounted = pair[1][0]
	var before: Array = host.profile.bank()
	_score_transfer(pair[0], pair[1])
	assert_str(host.flow.snapshot().phase).is_equal("name")
	var names := 0
	while host.flow.snapshot().phase != "done":
		var stage: Dictionary = host.snapshot()
		assert_dict(guest.snapshot()).is_equal(stage)
		var prior_hash := FileAccess.get_sha256(pair[0][3]) if FileAccess.file_exists(pair[0][3]) else "missing"
		assert_bool(host.flow.ready(stage.serial, Time.get_ticks_msec())).is_true()
		_score_transfer(pair[0], pair[1])
		if stage.phase == "name":
			assert_bool(host.flow.edit("REPLAY %d" % names)).is_true()
			assert_bool(host.flow.submit("REPLAY %d" % names, false, Time.get_ticks_msec())).is_true()
			assert_dict(host.flow.pending_transaction()).is_empty()
			var held_hash := FileAccess.get_sha256(pair[0][3]) if FileAccess.file_exists(pair[0][3]) else "missing"
			assert_str(held_hash).is_equal(prior_hash)
			assert_bool(guest.flow.submit("GUEST", false, Time.get_ticks_msec())).is_false()
			names += 1
		else:
			assert_bool(host.flow.advance(stage.serial, Time.get_ticks_msec())).is_true()
		assert_bool(guest.flow.ready(stage.serial, Time.get_ticks_msec())).is_true()
		_score_transfer(pair[1], pair[0])
		_score_transfer(pair[0], pair[1])
	assert_int(names).is_equal(2)
	assert_bool(FileAccess.file_exists(pair[0][3])).is_true()
	assert_bool(FileAccess.file_exists(pair[1][3])).is_false()
	var table: int = host.flow.get("_model").table
	var after: Array = host.profile.bank()
	for index in 20:
		if index != table:
			assert_array(after[index]).is_equal(before[index])
	assert_object(guest.profile).is_null()
	assert_str(after[table][0].name).is_equal("REPLAY 0")


func test_replay_host_file_conflict_revokes_owned_stage_and_does_not_replace_file() -> void:
	var pair := _score_pair(true)
	var host: RefCounted = pair[0][0]
	assert_dict(host.snapshot()).is_not_empty()
	var file := FileAccess.open(pair[0][3], FileAccess.WRITE)
	file.store_string("external conflict")
	file.close()
	assert_dict(host.snapshot()).is_empty()
	assert_dict(host.checkpoint()).is_empty()
	assert_bool(host.settle(pair[0][2])).is_false()
	assert_str(FileAccess.get_file_as_string(pair[0][3])).is_equal("external conflict")
	assert_bool(FileAccess.file_exists(pair[1][3])).is_false()

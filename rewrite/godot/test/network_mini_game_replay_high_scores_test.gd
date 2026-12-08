## Detached replay ranking with real isolated receipts and controlled ending ownership.
extends "res://test/network_mini_game_replay_publication_test.gd"

const ReplayScores := preload("res://scripts/network_mini_game_replay_high_scores.gd")
const MaintainedScores := preload("res://scripts/network_mini_game_high_scores.gd")
const Bank := preload("res://scripts/high_scores.gd")


func _published_score_inputs() -> Dictionary:
	var pair := [_profile_side(), _profile_side(2)]
	_pump_replay_profiles(pair)
	var executor: RefCounted = pair[0][0]
	assert_bool(executor.publish(executor.receipt().descriptor, func(_bundle: Dictionary): return true)).is_true()
	return {"ending": _replay_effect_inputs()[1], "publication": executor.publication_checkpoint()}


func test_replay_ranking_reuses_original_signed_cash_and_owned_initialization() -> void:
	var inputs := _published_score_inputs()
	var rows: Array = Bank.default_high_scores()[17]
	var replay := ReplayScores.new()
	var original := MaintainedScores.new()
	assert_bool(replay.begin_replay(inputs.ending, inputs.publication, rows)).is_true()
	assert_bool(original.begin_restored(inputs.ending.ending, rows)).is_true()
	assert_int(replay.table).is_equal(original.table)
	assert_int(replay.difficulty).is_equal(original.difficulty)
	assert_int(replay.mutators).is_equal(original.mutators)
	assert_dict(replay.entry()).is_equal(original.entry())
	assert_array(replay.rows()).is_equal(original.rows())
	assert_bool(replay.complete()).is_equal(original.complete())
	assert_bool(replay.begin_replay(inputs.ending, inputs.publication, rows)).is_false()
	assert_bool(ReplayScores.new().begin_replay(inputs.ending, inputs.publication, [])).is_false()
	# Signed full-width negative campaign balances do not become unsigned highscores.
	assert_bool(original.complete()).is_true()


func test_replay_score_boundary_rejects_partial_resealed_and_cross_ending_evidence() -> void:
	var inputs := _published_score_inputs()
	assert_bool(ReplayScores.inputs_valid(inputs.ending, inputs.publication)).is_true()
	for field in ["published", "held", "receipt", "comparison", "descriptor"]:
		var changed: Dictionary = inputs.publication.duplicate(true)
		changed.erase(field)
		_reseal_score(changed)
		assert_bool(ReplayScores.inputs_valid(inputs.ending, changed)).is_false()
	var changed: Dictionary = inputs.publication.duplicate(true)
	changed.receipt.player = 3
	_reseal_score(changed)
	assert_bool(ReplayScores.inputs_valid(inputs.ending, changed)).is_false()
	changed = inputs.publication.duplicate(true)
	changed.descriptor.application = "00".repeat(32)
	_reseal_score(changed.descriptor)
	_reseal_score(changed)
	assert_bool(ReplayScores.inputs_valid(inputs.ending, changed)).is_false()
	changed = inputs.publication.duplicate(true)
	changed.receipt.profile.level_name = "Unfinished"
	_reseal_score(changed)
	assert_bool(ReplayScores.inputs_valid(inputs.ending, changed)).is_false()
	var other: Dictionary = _replay_effect_inputs(true)[1]
	assert_bool(ReplayScores.inputs_valid(other, inputs.publication)).is_false()


func _reseal_score(value: Dictionary) -> void:
	value.erase("digest")
	value["digest"] = ReplayScores.Data.digest(value)


func test_enet_read_only_score_inputs_require_current_local_publication() -> void:
	var peers := await _replay_profile_peers()
	for peer in peers:
		assert_dict(peer.replay_high_score_inputs()).is_empty()
	assert_bool(peers[0].prepare_replay_episode_profile()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_profile_early").is_empty())
	assert_bool(peers[1].prepare_replay_episode_profile()).is_true()
	await _profile_wait(
		func(): return peers[0].replay_episode_profile_complete() and peers[1].replay_episode_profile_complete()
	)
	for peer in peers:
		assert_dict(peer.replay_high_score_inputs()).is_empty()
		var source: String = peer.restored_replay_episode_effect_descriptor().digest
		assert_bool(peer.publish_replay_episode_profile(source)).is_true()
		var inputs: Dictionary = peer.replay_high_score_inputs()
		assert_bool(ReplayScores.inputs_valid(inputs.ending, inputs.publication)).is_true()
		var model := ReplayScores.new()
		assert_bool(model.begin_replay(inputs.ending, inputs.publication, Bank.default_high_scores()[17])).is_true()
		inputs.ending.clear()
		assert_dict(peer.replay_high_score_inputs().ending).is_not_empty()
		peer.inputs[0].clear()
		assert_dict(peer.replay_high_score_inputs()).is_empty()
	for peer in peers:
		peer.stop()

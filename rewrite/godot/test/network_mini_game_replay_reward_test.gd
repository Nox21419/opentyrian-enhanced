## Immutable replay reward proposals; native-derived saved values, controlled wrap evidence.
extends "res://test/network_mini_game_replay_credits_test.gd"

const ReplayReward := preload("res://scripts/network_mini_game_replay_reward.gd")
const MaintainedReward := preload("res://scripts/network_mini_game_reward.gd")


func _replay_reward_parts(wrap := false) -> Array:
	var inputs := _published_score_inputs()
	var application: Dictionary = _replay_effect_inputs()[2]
	if wrap:
		var plan: Dictionary = inputs.ending.ending
		plan.script.jump_back_to_episode1 = true
		plan.script.next_episode = 1
		plan.effects.next_episode = 1
		plan.effects.set_repeated = true
		plan.effects.super_carrot_random_choice_required = true
		_reseal_score(plan)
		var script := ReplayScores.RestoredEnding.presentation(plan)
		var descriptor := ReplayScores.Data.prepare(script, plan.digest, {}, "43".repeat(32))
		inputs.ending.presentation = descriptor
		inputs.ending.receipt = ReplayScores.Data.receipt(
			descriptor, ReplayScores.Data.final_context(script, descriptor.context)
		)
		_reseal_score(inputs.ending)
		var effect: Dictionary = inputs.publication.descriptor
		effect.ending = plan.digest
		effect.ending_checkpoint = inputs.ending.digest
		effect.presentation = inputs.ending.receipt.digest
		_reseal_score(effect)
		var comparison: Dictionary = inputs.publication.comparison
		comparison.ending = plan.digest
		comparison.inputs = effect.digest
		comparison.manifest = effect.digest
		comparison.diagnostic = effect.presentation
		_reseal_score(comparison)
		inputs.publication.receipt.descriptor = effect.digest
		_reseal_score(inputs.publication)
	var completion := _pure_completion(inputs)
	var route := ReplayPost.build(inputs, completion)
	var credits := (
		ReplayPost.Data.receipt(
			route.credits, ReplayPost.Data.final_context(route.credits.script, route.credits.context)
		)
		if route.credits_required
		else {}
	)
	var source := ReplayReward.context(application, inputs, completion, credits)
	assert_bool(ReplayReward.valid_context(source)).is_true()
	return [source, application, inputs, completion, credits]


func test_replay_reward_all_rolls_match_approved_original_bytes_without_rng_or_source_mutation() -> void:
	for wrap in [false, true]:
		var source: Dictionary = _replay_reward_parts(wrap)[0]
		var original := source.duplicate(true)
		for roll in range(6) if wrap else [-1]:
			seed(787125)
			var expected_random := randi()
			seed(787125)
			var outcome := ReplayReward.build(source, roll)
			assert_int(randi()).is_equal(expected_random)
			assert_bool(ReplayReward.valid(outcome, source)).is_true()
			var maintained := MaintainedReward.build(source.original, roll)
			for field in ["won", "wrap", "roll", "loadout", "loadout2", "cash", "carry", "next_episode"]:
				assert_bool(outcome[field] == maintained[field]).is_true()
			assert_array(outcome.cash).is_equal(source.application.state.cash)
			assert_array(Array(outcome.carry)).is_equal(Array(source.application.state.carry))
			if wrap and roll == 0:
				assert_array(Array(outcome.loadout.slice(0, 5))).is_equal([2, 23, 1, 24, 1])
				assert_int(outcome.loadout2[3]).is_equal(24)
			assert_int(outcome.loadout2[4]).is_equal(source.application.state.loadout2[4])
			outcome.loadout[4] = 99
			assert_dict(source).is_equal(original)
		assert_dict(ReplayReward.build(source, -1 if wrap else 0)).is_empty()


func test_peer_local_profile_and_score_receipts_share_exact_reward_prerequisite_and_outcome() -> void:
	var parts := _replay_reward_parts(true)
	var first: Dictionary = parts[0]
	var inputs: Dictionary = parts[2].duplicate(true)
	inputs.publication.receipt.player = 2
	inputs.publication.receipt.profile.profile = "ab".repeat(32)
	_reseal_score(inputs.publication)
	var completion := _pure_completion(inputs)
	var second := ReplayReward.context(parts[1], inputs, completion, parts[4])
	assert_bool(ReplayReward.valid_context(second)).is_true()
	assert_bool(first.digest != second.digest).is_true()
	assert_dict(first.shared).is_equal(second.shared)
	for roll in 6:
		assert_dict(ReplayReward.build(first, roll)).is_equal(ReplayReward.build(second, roll))
	second.shared.clear()
	assert_dict(first.shared).is_not_empty()


func test_replay_reward_rejects_resealed_application_state_and_unaccounted_completion_or_credits() -> void:
	var parts := _replay_reward_parts(true)
	assert_dict(ReplayReward.context(parts[1], parts[2], parts[3], {})).is_empty()
	assert_dict(ReplayReward.context(parts[1], parts[2], {}, parts[4])).is_empty()
	var application: Dictionary = parts[1].duplicate(true)
	application.state.carry[0] += 1
	_reseal_score(application.state)
	_reseal_score(application)
	assert_dict(ReplayReward.context(application, parts[2], parts[3], parts[4])).is_empty()
	var completion: Dictionary = parts[3].duplicate(true)
	completion.context.player = 3
	_reseal_score(completion)
	assert_dict(ReplayReward.context(parts[1], parts[2], completion, parts[4])).is_empty()
	var source: Dictionary = parts[0].duplicate(true)
	source.shared.application = "00".repeat(32)
	_reseal_score(source.shared)
	_reseal_score(source)
	assert_bool(ReplayReward.valid_context(source)).is_false()
	var outcome := ReplayReward.build(parts[0], 0)
	outcome.loadout2[4] += 1
	_reseal_score(outcome)
	assert_bool(ReplayReward.valid(outcome, parts[0])).is_false()


func test_live_replay_reward_source_requires_actual_application_and_installed_saved_state() -> void:
	var peers := await _completed_credits_pair(false)
	var before := []
	for peer in peers:
		before.append([FileAccess.get_sha256(peer.profile_path), FileAccess.get_sha256(peer.score_path)])
		assert_dict(peer.restored_replay_campaign_application()).is_empty()
		assert_dict(peer.replay_reward_context()).is_empty()
	for i in 2:
		assert_str(FileAccess.get_sha256(peers[i].profile_path)).is_equal(before[i][0])
		assert_str(FileAccess.get_sha256(peers[i].score_path)).is_equal(before[i][1])
		peers[i].stop()

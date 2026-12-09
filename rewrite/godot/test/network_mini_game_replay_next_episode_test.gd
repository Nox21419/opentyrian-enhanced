## Detached replay projection with actual native campaign parser and controlled source lineage.
extends "res://test/network_mini_game_replay_reward_test.gd"

const NextProposal := preload("res://scripts/network_mini_game_replay_next_episode.gd")
const MaintainedNext := preload("res://scripts/network_mini_game_next_episode.gd")
const EPISODE_SEED := "1234567890abcdef"


class ProjectionCampaign:
	extends RefCounted
	var native: RefCounted
	var calls := []
	var available := true
	var forced := {}

	func _init() -> void:
		native = ClassDB.instantiate("TyrianCampaign")
		native.load(Game.data_dir)

	func episode_available(episode: int) -> bool:
		return available and native.episode_available(episode)

	func run_script(
		ep: int, section: int, difficulty: int, ship: int, alive: bool, cubes: int, two: bool, timed: int
	) -> Dictionary:
		calls.append([ep, section, difficulty, ship, alive, cubes, two, timed])
		return (
			forced.duplicate(true)
			if not forced.is_empty()
			else native.run_script(ep, section, difficulty, ship, alive, cubes, two, timed)
		)


func test_replay_projection_matches_maintained_native_entry_and_exact_saved_inputs_for_all_rolls() -> void:
	for wrap in [false, true]:
		var source: Dictionary = _replay_reward_parts(wrap)[0]
		var source_before := source.duplicate(true)
		for roll in range(6) if wrap else [-1]:
			var reward := ReplayReward.build(source, roll)
			var reward_before := reward.duplicate(true)
			var oracle := ProjectionCampaign.new()
			var builder := NextProposal.new(Game.data_dir, oracle)
			seed(613991)
			var expected_random := randi()
			seed(613991)
			var plan := builder.build(source, reward, EPISODE_SEED)
			assert_int(randi()).is_equal(expected_random)
			assert_dict(plan).is_not_empty()
			if plan.is_empty():
				return
			var state: Dictionary = source.original.campaign
			(
				assert_array(oracle.calls[0])
				. is_equal(
					[
						reward.next_episode,
						1,
						state.settings.initial_difficulty,
						reward.loadout[0],
						state.script_inputs.all_players_alive,
						state.script_inputs.cube_max,
						true,
						0,
					]
				)
			)
			var canonical := MaintainedReward.build(source.original, roll)
			var maintained := MaintainedNext.new(Game.data_dir, oracle)
			var expected: Dictionary = maintained.build(source.original, canonical, EPISODE_SEED)
			for field in expected:
				if field not in ["domain", "prerequisite", "reward", "digest"]:
					assert_bool(plan[field] == expected[field]).is_true()
			assert_bool(builder.valid(plan, source, reward)).is_true()
			assert_int(plan.settings.difficulty).is_equal(state.settings.difficulty)
			assert_array([plan.settings.cash1, plan.settings.cash2]).is_equal(state.cash)
			assert_array(Array(plan.carry)).is_equal(Array(state.carry))
			assert_array(plan.settings.loadout1).is_equal(Array(reward.loadout.slice(0, 10)))
			assert_array(plan.settings.loadout2).is_equal(Array(reward.loadout2.slice(0, 10)))
			assert_bool(plan.history.repeated).is_equal(state.history.repeated or wrap)
			plan.settings.loadout1[0] = 99
			assert_dict(source).is_equal(source_before)
			assert_dict(reward).is_equal(reward_before)


func test_replay_next_episode_shared_plan_ignores_peer_local_profile_and_score_receipt_identity() -> void:
	var parts := _replay_reward_parts(true)
	var first: Dictionary = parts[0]
	var inputs: Dictionary = parts[2].duplicate(true)
	inputs.publication.receipt.player = 2
	inputs.publication.receipt.profile.profile = "ab".repeat(32)
	_reseal_score(inputs.publication)
	var second := ReplayReward.context(parts[1], inputs, _pure_completion(inputs), parts[4])
	assert_bool(first.digest != second.digest).is_true()
	var reward := ReplayReward.build(first, 0)
	var builder := NextProposal.new(Game.data_dir)
	assert_dict(builder.build(first, reward, EPISODE_SEED)).is_equal(builder.build(second, reward, EPISODE_SEED))


func test_replay_projection_rejects_invalid_source_seed_reward_plan_and_unavailable_or_unsupported_entry() -> void:
	var source: Dictionary = _replay_reward_parts()[0]
	var reward := ReplayReward.build(source, -1)
	var oracle := ProjectionCampaign.new()
	var builder := NextProposal.new(Game.data_dir, oracle)
	assert_dict(builder.build(source, reward, "INVALID")).is_empty()
	var changed := reward.duplicate(true)
	changed.loadout2[4] += 1
	_reseal_score(changed)
	assert_dict(builder.build(source, changed, EPISODE_SEED)).is_empty()
	assert_array(oracle.calls).is_empty()
	oracle.available = false
	assert_dict(builder.build(source, reward, EPISODE_SEED)).is_empty()
	assert_array(oracle.calls).is_empty()
	oracle.available = true
	oracle.forced = {"stop": "episode_end"}
	assert_dict(builder.build(source, reward, EPISODE_SEED)).is_empty()
	oracle.forced = {"stop": "level", "mini_game": {}}
	assert_dict(builder.build(source, reward, EPISODE_SEED)).is_empty()
	oracle.forced.clear()
	var plan := builder.build(source, reward, EPISODE_SEED)
	plan.settings.difficulty += 1
	_reseal_score(plan)
	assert_bool(builder.valid(plan, source, reward)).is_false()
	changed = source.duplicate(true)
	changed.shared.effect_inputs = "00".repeat(32)
	_reseal_score(changed.shared)
	_reseal_score(changed)
	assert_dict(builder.build(changed, reward, EPISODE_SEED)).is_empty()

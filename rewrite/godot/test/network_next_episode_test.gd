extends "res://test/network_episode_reward_test.gd"

const NextEpisode := preload("res://scripts/network_next_episode.gd")


class ScriptFixture:
	extends RefCounted
	var calls := []
	var available := true
	var response := {
		"stop": "level",
		"lvl_file_num": 1,
		"next_level": 2,
		"screens": [],
		"bonus": false,
		"normal_bonus": false,
		"autosave": false
	}

	func episode_available(_episode: int) -> bool:
		return available

	func run_script(
		episode: int, section: int, difficulty: int, ship: int, alive: bool, cubes: int, two: bool, timed: int
	) -> Dictionary:
		calls.append([episode, section, difficulty, ship, alive, cubes, two, timed])
		return response.duplicate(true)


func _reward_for(source: Array) -> Dictionary:
	return Reward.build(source[0], source[1], source[2], source[3], 0 if source[2].script.jump_back_to_episode1 else -1)


func test_native_section_one_plan_preserves_reward_history_and_adjusted_difficulty() -> void:
	var builder := NextEpisode.new(Game.data_dir)
	var oracle: RefCounted = ClassDB.instantiate("TyrianCampaign")
	oracle.load(Game.data_dir)
	for episode in range(1, 6):
		var source := _ending_context(episode)
		var reward := _reward_for(source)
		var plan := builder.build(source[0], source[1], source[2], source[3], reward, "1234567890abcdef")
		assert_dict(plan).is_not_empty()
		assert_bool(builder.valid(plan, source[0], source[1], source[2], source[3], reward)).is_true()
		var expected: Dictionary = oracle.run_script(
			reward.next_episode,
			1,
			source[0].initial_difficulty,
			reward.loadout[0],
			source[1].stats.all_players_alive,
			source[1].stats.cube_max,
			true,
			0
		)
		expected["start_section"] = 1
		assert_dict(plan.entry).is_equal(expected)
		assert_int(plan.settings.episode).is_equal(reward.next_episode)
		assert_int(plan.settings.difficulty).is_equal(source[2].network_difficulty)
		assert_int(plan.history.initial_episode).is_equal(source[3].initial_episode)
		assert_bool(plan.history.repeated).is_equal(source[3].repeated or reward.wrap)
		assert_array(plan.settings.loadout1).is_equal(Array(reward.loadout.slice(0, 10)))
		assert_array(plan.settings.loadout2).is_equal(Array(reward.loadout2.slice(0, 10)))
		assert_str(plan.settings.cash1).is_equal("ffffffffffffffff")
		assert_str(plan.settings.cash2).is_equal("8000000000000000")
		assert_bool(plan.settings.has("level_file")).is_false()
		assert_array(Array(plan.carry)).is_equal(Array(reward.carry))


func test_parser_uses_debrief_alive_and_cubes_without_inferring_reward_lives() -> void:
	var source := _change_stats(_wrap_source(), "all_players_alive", false)
	var reward := _reward_for(source)
	var parser := ScriptFixture.new()
	var builder := NextEpisode.new("", parser)
	var plan := builder.build(source[0], source[1], source[2], source[3], reward, "1234567890abcdef")
	assert_dict(plan).is_not_empty()
	assert_array(parser.calls[0]).is_equal(
		[reward.next_episode, 1, source[0].initial_difficulty, 2, false, source[1].stats.cube_max, true, 0]
	)
	assert_int(plan.settings.loadout1[4]).is_equal(1)
	var repeated_history: Dictionary = source[3].duplicate()
	repeated_history.repeated = true
	var repeated_reward := Reward.build(source[0], source[1], source[2], repeated_history, 0)
	var repeated := builder.build(
		source[0], source[1], source[2], repeated_history, repeated_reward, "1234567890abcdef"
	)
	assert_bool(repeated.history.repeated).is_true()
	plan.carry[0] = 99
	assert_int(reward.carry[0]).is_equal(source[1].stats.carry[0])
	parser.available = false
	assert_dict(builder.build(source[0], source[1], source[2], source[3], reward, "1234567890abcdef")).is_empty()
	parser.available = true
	parser.response.stop = "eof"
	assert_dict(builder.build(source[0], source[1], source[2], source[3], reward, "1234567890abcdef")).is_empty()


func test_native_request_keeps_full_carry_and_refuses_unaccounted_story_shop_autosave() -> void:
	var source := _wrap_source()
	var reward := _reward_for(source)
	var parser := ScriptFixture.new()
	var builder := NextEpisode.new("", parser)
	var plan := builder.build(source[0], source[1], source[2], source[3], reward, "1234567890abcdef")
	var request := NextEpisode.level_request(plan)
	assert_bool(Next.valid_request(request)).is_true()
	var native: Node = ClassDB.instantiate("TyrianSim")
	_nodes.append(native)
	Mods.attach(native)
	(
		assert_bool(
			native.prepare_network_continuation(
				Game.data_dir, request.configuration, request.carry, request.bonus_level
			)
		)
		. is_true()
	)
	assert_int(native.tick()).is_equal(0)
	var stats: Dictionary = native.level_stats()
	assert_int(stats.loadout[0]).is_equal(2)
	assert_int(stats.loadout[4]).is_equal(1)
	assert_int(stats.loadout2[3]).is_equal(24)
	assert_int(stats.loadout2[2]).is_equal(reward.loadout2[2])
	assert_int(native.player_dict(0).cash).is_equal(-1)
	assert_int(native.player_dict(1).cash).is_equal(-9223372036854775807 - 1)
	assert_array(Array(native.campaign_carry())).is_equal(Array(reward.carry))
	parser.response.screens = [{"directive": "]W 00[", "text": PackedStringArray(["NEXT EPISODE STORY"])}]
	plan = builder.build(source[0], source[1], source[2], source[3], reward, "1234567890abcdef")
	assert_dict(NextEpisode.level_request(plan)).is_empty()
	var descriptor := StoryData.prepare(plan.entry, plan.digest, {}, "")
	var receipt := StoryData.receipt(descriptor, StoryData.final_context(plan.entry, descriptor.context))
	assert_bool(Next.valid_request(NextEpisode.level_request(plan, {"script": receipt}))).is_true()
	parser.response.autosave = true
	plan = builder.build(source[0], source[1], source[2], source[3], reward, "1234567890abcdef")
	assert_bool(plan.entry.autosave).is_true()
	assert_dict(NextEpisode.level_request(plan, {"script": receipt})).is_empty()
	parser.response = {"stop": "shop", "screens": [], "map": PackedInt32Array([1, 7]), "autosave": false}
	plan = builder.build(source[0], source[1], source[2], source[3], reward, "1234567890abcdef")
	assert_str(plan.kind).is_equal("shop")
	assert_dict(NextEpisode.level_request(plan)).is_empty()


func test_plan_and_reward_changes_fail_independent_validation() -> void:
	var source := _wrap_source()
	var reward := _reward_for(source)
	var parser := ScriptFixture.new()
	var builder := NextEpisode.new("", parser)
	var plan := builder.build(source[0], source[1], source[2], source[3], reward, "1234567890abcdef")
	plan.history.initial_episode = 5 if source[3].initial_episode != 5 else 1
	plan.erase("digest")
	plan["digest"] = StoryData.digest(plan)
	assert_bool(builder.valid(plan, source[0], source[1], source[2], source[3], reward)).is_false()
	reward.loadout[4] = 99
	assert_dict(builder.build(source[0], source[1], source[2], source[3], reward, "1234567890abcdef")).is_empty()
	var review := source.duplicate(true)
	review[2].difficulty_rule_review_required = true
	review[2].digest = Cursor.proposal_digest(review[2])
	var review_reward := _reward_for(review)
	assert_dict(builder.build(review[0], review[1], review[2], review[3], review_reward, "1234567890abcdef")).is_empty()

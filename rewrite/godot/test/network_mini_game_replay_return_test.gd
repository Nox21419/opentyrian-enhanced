## Native scripts plus controlled final-stat nodes; no earned replay authority.
extends "res://test/network_mini_game_replay_agreement_test.gd"

const ReplayReturn := preload("res://scripts/network_mini_game_replay_return.gd")


func _replay_return_context(ep := 4, shop := 39, section := 40) -> Array:
	var pair := _replay_pair(ep, shop, section)
	_replay_exchange(pair)
	var peer: Array = pair[0]
	var owner := ReplayCheckpoint.new()
	assert_bool(owner.capture(peer[0], peer[1], peer[2])).is_true()
	var provider := func(): return owner.descriptor(peer[1], peer[2])
	return [provider, peer, owner]


func test_three_replay_death_and_abandonment_routes_keep_saved_campaign_and_native_scripts() -> void:
	var oracle: RefCounted = ClassDB.instantiate("TyrianCampaign")
	oracle.load(Game.data_dir)
	for path in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		var context := _replay_return_context(path[0], path[1], path[2])
		for abandoned in [false, true]:
			var terminal := _restore_source(path[0], path[1], path[2], abandoned, abandoned)
			var owner := ReplayReturn.new(Game.data_dir)
			seed(372123)
			var expected := randi()
			seed(372123)
			assert_bool(owner.capture(context[0], terminal[3], 47, abandoned)).is_true()
			assert_int(randi()).is_equal(expected)
			var route := owner.descriptor()
			assert_dict(route).is_not_empty()
			if route.is_empty():
				return
			assert_dict(route.campaign).is_equal(context[1][1])
			assert_str(route.kind).is_equal("return_to_checkpoint")
			assert_bool(route.show_statistics).is_false()
			assert_dict(route.debrief).is_empty()
			var inputs: Dictionary = route.script_inputs
			assert_int(inputs.section).is_equal(path[1])
			assert_bool(inputs.all_players_alive).is_equal(abandoned)
			assert_dict(route.script).is_equal(
				oracle.run_script(
					inputs.episode,
					inputs.section,
					inputs.initial_difficulty,
					inputs.ship,
					abandoned,
					inputs.cube_max,
					true,
					0
				)
			)
			assert_bool(route.has("next_epoch")).is_false()
			assert_bool(owner.capture(context[0], terminal[3], 47, abandoned)).is_true()
			route.campaign.cash.clear()
			assert_dict(owner.descriptor().campaign).is_equal(context[1][1])


func test_successful_time_war_replay_keeps_terminal_earnings_separate_from_saved_state() -> void:
	var context := _replay_return_context()
	var terminal := _restore_source()
	var owner := ReplayReturn.new(Game.data_dir)
	assert_bool(owner.capture(context[0], terminal[3], 47)).is_true()
	var route := owner.descriptor()
	assert_bool(route.show_statistics).is_true()
	assert_str(route.kind).is_equal("next_section_with_checkpoint")
	assert_int(route.script_inputs.section).is_equal(41)
	assert_int(route.script_inputs.cube_max).is_equal(terminal[2].record().stats.cube_max)
	assert_str(route.script.stop).is_equal("episode_end")
	assert_int(route.script.section).is_equal(43)
	assert_int(route.debrief.cash2).is_equal(terminal[2].record().stats.cash2)
	assert_array(route.campaign.cash).is_equal(["ffffffffffffffff", "8000000000000000"])
	assert_dict(route.campaign).is_equal(context[1][1])


func test_replay_return_refuses_unsupported_terminal_context_and_stale_native_or_checkpoint() -> void:
	for path in [[1, 40, 41], [4, 44, 45]]:
		var context := _replay_return_context(path[0], path[1], path[2])
		var terminal := _restore_source(path[0], path[1], path[2], true)
		var owner := ReplayReturn.new(Game.data_dir)
		assert_bool(owner.capture(context[0], terminal[3], 47)).is_false()
		assert_str(owner.error).is_equal("unsupported_replay_completion")
	var context := _replay_return_context()
	var terminal := _restore_source()
	var owner := ReplayReturn.new(Game.data_dir)
	assert_bool(owner.capture(func(): return {}, terminal[3], 47)).is_false()
	owner = ReplayReturn.new(Game.data_dir)
	assert_bool(owner.capture(context[0], terminal[3], 46)).is_false()
	owner = ReplayReturn.new(Game.data_dir)
	assert_bool(owner.capture(context[0], terminal[3], 47)).is_true()
	terminal[3].ticks += 1
	assert_dict(owner.descriptor()).is_empty()
	assert_str(owner.error).is_equal("replay_return_native_changed")
	terminal = _restore_source()
	owner = ReplayReturn.new(Game.data_dir)
	assert_bool(owner.capture(context[0], terminal[3], 47)).is_true()
	context[1][1].settings.seed = "ee".repeat(8)
	assert_dict(owner.descriptor()).is_empty()
	assert_str(owner.error).is_equal("replay_return_checkpoint_changed")


func test_mixed_survivors_bonus_exits_changed_reads_and_conflicting_recapture_fail_closed() -> void:
	var context := _replay_return_context()
	for field in ["mixed", "bonus", "drift"]:
		var terminal := _restore_source()
		match field:
			"mixed":
				terminal[3].values.all_players_alive = false
			"bonus":
				terminal[3].values.bonus_level = true
			"drift":
				terminal[3].drift = true
		var owner := ReplayReturn.new(Game.data_dir)
		assert_bool(owner.capture(context[0], terminal[3], 47)).is_false()
		assert_dict(owner.descriptor()).is_empty()
		assert_bool(is_instance_valid(terminal[3])).is_true()
	var terminal := _restore_source()
	var owner := ReplayReturn.new(Game.data_dir)
	assert_bool(owner.capture(context[0], terminal[3], 47)).is_true()
	assert_bool(owner.capture(context[0], terminal[3], 47, true)).is_false()
	assert_str(owner.error).is_equal("conflicting_replay_return")
	assert_dict(owner.descriptor()).is_empty()
	assert_bool(owner.capture(context[0], terminal[3], 47)).is_false()

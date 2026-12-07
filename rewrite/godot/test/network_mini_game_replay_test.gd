## Native replay intent fixtures; no live checkpoint/peer/selection authority.
extends "res://test/network_mini_game_destination_test.gd"

const ReplayIntent := preload("res://scripts/network_mini_game_replay.gd")


func test_native_three_replays_retain_saved_campaign_and_exact_script_without_rng_draws() -> void:
	var oracle: RefCounted = ClassDB.instantiate("TyrianCampaign")
	oracle.load(Game.data_dir)
	for path in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		for abandoned in [false, true]:
			var source := _restore_source(path[0], path[1], path[2], abandoned, abandoned)
			var state := CampaignState.build(_return_route(source), source[0])
			var original := state.duplicate(true)
			var menu := RestoredShop.menu(state)
			var owner := ReplayIntent.new(Game.data_dir)
			seed(372123)
			var expected := randi()
			seed(372123)
			assert_bool(owner.capture(state, menu, 0)).is_true()
			assert_int(randi()).is_equal(expected)
			var intent := owner.descriptor()
			assert_dict(intent).is_not_empty()
			if intent.is_empty():
				return
			assert_dict(intent.campaign).is_equal(original)
			assert_dict(intent.selection).is_equal({"index": 0, "label": 5, "section": path[2]})
			var inputs: Dictionary = intent.script_inputs
			assert_dict(intent.script).is_equal(
				oracle.run_script(
					inputs.episode,
					path[2],
					inputs.initial_difficulty,
					inputs.ship,
					inputs.all_players_alive,
					inputs.cube_max,
					true,
					0
				)
			)
			assert_bool(intent.has("next_epoch")).is_false()
			assert_bool(intent.has("agreement")).is_false()
			assert_bool(owner.capture(state, menu, 0)).is_true()
			intent.campaign.cash[0] = "0000000000000000"
			intent.script.clear()
			assert_dict(owner.descriptor().campaign).is_equal(original)
			assert_dict(state).is_equal(original)


func test_replay_refuses_non_mini_game_indices_and_changed_sources() -> void:
	var source := _restore_source(4, 39, 40, false)
	var state := CampaignState.build(_return_route(source), source[0])
	var menu := RestoredShop.menu(state)
	for index in [-1, 1, 2, 65535]:
		var owner := ReplayIntent.new(Game.data_dir)
		assert_bool(owner.capture(state, menu, index)).is_false()
		assert_dict(owner.descriptor()).is_empty()
	var changed_menu := menu.duplicate(true)
	changed_menu.script.map[1] = 42
	assert_bool(ReplayIntent.new(Game.data_dir).capture(state, changed_menu, 0)).is_false()
	var owner := ReplayIntent.new(Game.data_dir)
	assert_bool(owner.capture(state, menu, 0)).is_true()
	var changed := state.duplicate(true)
	changed.settings.seed = "ee".repeat(8)
	changed.erase("digest")
	changed["digest"] = ReturnData.digest(changed)
	assert_bool(owner.capture(changed, RestoredShop.menu(changed), 0)).is_false()
	assert_str(owner.error).is_equal("conflicting_restored_replay")
	assert_dict(owner.descriptor()).is_empty()
	assert_bool(owner.capture(state, menu, 0)).is_false()

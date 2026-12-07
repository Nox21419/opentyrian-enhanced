## Shipped native route audit with controlled terminals; no live map selection.
extends "res://test/network_mini_game_destination_test.gd"


func test_every_return_shop_map_destination_is_accounted_without_selecting_it() -> void:
	var native: RefCounted = ClassDB.instantiate("TyrianCampaign")
	native.load(Game.data_dir)
	var count := 0
	for path in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		for abandoned in [false, true]:
			var source := _restore_source(path[0], path[1], path[2], abandoned, abandoned)
			var state := CampaignState.build(_return_route(source), source[0])
			var original := state.duplicate(true)
			var menu := RestoredShop.menu(state)
			assert_dict(menu).is_not_empty()
			if menu.is_empty():
				return
			var map: PackedInt32Array = menu.script.map
			assert_array(Array(map)).is_equal([5, path[2], 21, 26 if path[0] == 1 else 42])
			print("RETURN MAP ", path, " abandoned=", abandoned, " pairs=", map)
			for index in range(1, map.size(), 2):
				var inputs: Dictionary = state.script_inputs
				seed(372123)
				var expected := randi()
				seed(372123)
				var script: Dictionary = native.run_script(
					inputs.episode,
					map[index],
					inputs.initial_difficulty,
					inputs.ship,
					inputs.all_players_alive,
					inputs.cube_max,
					true,
					0
				)
				assert_int(randi()).is_equal(expected)
				assert_bool(script.get("stop") in ["level", "shop", "episode_end"]).is_true()
				assert_bool(script.has("mini_game")).is_equal(index == 1)
				assert_str(script.stop).is_equal("level" if index == 1 else "episode_end")
				print("RETURN TARGET ", inputs.episode, "/", map[index], " ", _summary(script))
				count += 1
			assert_dict(state).is_equal(original)
	print("RETURN MAP TARGET COUNT ", count)
	assert_int(count).is_equal(12)


func test_all_successful_mini_game_return_destinations_keep_owned_effects_and_saved_state() -> void:
	for path in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		var source := _restore_source(path[0], path[1], path[2], true)
		var saved: Dictionary = source[0].descriptor()
		if path[0] != 4 or path[2] != 40:
			var policy := Restore.new()
			assert_bool(_restore(policy, source)).is_false()
			assert_str(policy.error).is_equal("unsupported_mini_game_completion")
			continue
		var route := _return_route(source)
		var owned: Dictionary = route.descriptor()
		assert_dict(owned).is_not_empty()
		if owned.is_empty():
			return
		assert_bool(owned.show_statistics).is_true()
		assert_bool(owned.script_inputs.all_players_alive).is_true()
		assert_int(owned.script_inputs.cube_max).is_equal(source[2].record().stats.cube_max)
		assert_array(owned.restore.cash).is_equal(saved.cash)
		assert_array(Array(owned.restore.carry)).is_equal(Array(saved.stats.carry))
		assert_dict(owned.restore.history).is_equal(saved.history)
		assert_str(owned.script.stop).is_equal("episode_end")
		assert_int(owned.script.section).is_equal(43)
		assert_bool(owned.script.has("mini_game")).is_false()
		assert_int(owned.script.screens.size()).is_equal(10)
		assert_array(Array(owned.script.songs)).is_equal([36, 7])
		print("SUCCESS RETURN ", path, " inputs=", owned.script_inputs, " script=", _summary(owned.script))


func _summary(script: Dictionary) -> Dictionary:
	return {
		"stop": script.get("stop"),
		"section": script.get("section"),
		"next_level": script.get("next_level", -1),
		"level_file": script.get("lvl_file_num", -1),
		"mini_game": script.has("mini_game"),
		"screens": script.get("screens", []).size(),
		"songs": script.get("songs", []),
		"autosave": script.get("autosave", false)
	}

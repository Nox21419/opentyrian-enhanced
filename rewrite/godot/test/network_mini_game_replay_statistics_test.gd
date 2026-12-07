## Original replay Statistics rendering with controlled successful TIME WAR data.
extends "res://test/network_mini_game_replay_return_test.gd"

const ReplayDebrief := preload("res://scripts/network_mini_game_replay_debrief.gd")


class FastReplayDebrief:
	extends "res://scripts/network_mini_game_replay_debrief.gd"

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame


func test_both_roles_render_original_single_player_replay_statistics_and_host_time() -> void:
	var context := _replay_return_context()
	var terminal := _restore_source()
	terminal[3].cash = [1200, 0]
	terminal[3].values["credits_start"] = 1100
	terminal[3].values["damage_by_bay"] = PackedInt32Array([80, 20, 0, 0, 0])
	var owner := ReplayReturn.new(Game.data_dir)
	assert_bool(owner.capture(context[0], terminal[3], 47)).is_true()
	for role in [1, 2]:
		var view: Node = auto_free(FastReplayDebrief.new())
		assert_bool(view.bind_replay_return(owner, role, 125)).is_true()
		view.set("_touch_stats", true)
		add_child(view)
		assert_bool(await _wait_return(func(): return view.idle)).is_true()
		assert_bool(view._debrief_two_players()).is_false()
		assert_array(view.cube_xs).is_empty()
		assert_array(view.glow_log).contains(["%s %d" % [TyrianText.L("miscText_27"), 1200]])
		assert_str(view._debrief_data().level_name).is_equal(owner.descriptor().debrief.level_name)
		assert_bool(view.commit_phase(2)).is_false()
		assert_bool(view.commit_phase(1)).is_true()
		assert_bool(await _wait_return(func(): return view.stats_shown)).is_true()
		assert_array(view.get("_stats_lines")).contains([["ls_time", "2:05"]])
		assert_int(view.vga.image(0).save_png("res://../../build/replay-statistics-%d.png" % role)).is_equal(OK)
		var requests: Array[int] = []
		var done := [false]
		view.advance_requested.connect(func(stage: int): requests.append(stage))
		view.finished.connect(func(): done[0] = true)
		view.handle_action(TyrianControls.ACCEPT)
		view.handle_action(TyrianControls.ACCEPT)
		assert_array(requests).is_equal([2] if role == 1 else [])
		assert_bool(done[0]).is_false()
		assert_bool(view.commit_phase(2)).is_true()
		assert_bool(await _wait_return(func(): return done[0])).is_true()
		view.queue_free()
		await get_tree().process_frame


func test_replay_statistics_rejects_ordinary_binding_death_and_bad_roles() -> void:
	var context := _replay_return_context()
	var terminal := _restore_source(4, 39, 40, false)
	var owner := ReplayReturn.new(Game.data_dir)
	assert_bool(owner.capture(context[0], terminal[3], 47)).is_true()
	var view: Node = auto_free(ReplayDebrief.new())
	assert_bool(view.bind_replay_return(owner, 1, 0)).is_false()
	assert_bool(view.bind_return(_return_route(_restore_source()), 1, 0)).is_false()
	assert_bool(view.bind(null, {}, 1, 0)).is_false()
	terminal = _restore_source()
	owner = ReplayReturn.new(Game.data_dir)
	assert_bool(owner.capture(context[0], terminal[3], 47)).is_true()
	assert_bool(view.bind_replay_return(owner, 0, 125)).is_false()
	assert_bool(view.bind_replay_return(owner, 1, -1)).is_false()

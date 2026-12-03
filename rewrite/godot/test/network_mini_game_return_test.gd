## Native route reads with controlled terminal evidence, not an earned mini-game.
extends "res://test/network_mini_game_restore_test.gd"

const ReturnRoute := preload("res://scripts/network_mini_game_return.gd")
const ReturnData := preload("res://scripts/network_story_script.gd")
const ReturnView := preload("res://scripts/network_mini_game_debrief.gd")


class FastReturnView:
	extends "res://scripts/network_mini_game_debrief.gd"

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame


class FadeReturnView:
	extends "res://scripts/network_mini_game_debrief.gd"

	func _ready() -> void:
		pass


func _comparison(source: Array) -> Array:
	var policy := Restore.new()
	assert_bool(_restore(policy, source)).is_true()
	var terminal := {
		"session": "61".repeat(16),
		"epoch": 2,
		"tick": source[2].record().tick,
		"stage": 3,
		"identity": source[2].record().digest,
		"parent": source[1].descriptor().digest
	}
	terminal["digest"] = ReturnData.digest(terminal)
	var handoff := "17".repeat(32)
	var candidate := {"restore": policy.descriptor(), "terminal": terminal, "handoff": handoff, "epoch": 3}
	var receipt := {
		"session": terminal.session,
		"epoch": 3,
		"tick": terminal.tick,
		"decision": 1,
		"manifest": ReturnData.digest(candidate),
		"diagnostic": terminal.identity,
		"held": true
	}
	receipt["digest"] = ReturnData.digest(receipt)
	return [receipt, terminal, handoff]


func _capture_return(owner: RefCounted, source: Array, evidence: Array) -> bool:
	return owner.capture(source[0], source[1], source[2], evidence[0], evidence[1], evidence[2])


func _return_route(source: Array) -> RefCounted:
	var route := ReturnRoute.new(Game.data_dir)
	assert_bool(_capture_return(route, source, _comparison(source))).is_true()
	assert_str(route.error).is_empty()
	return route


func test_native_return_routes_keep_saved_state_and_explicit_original_script_inputs() -> void:
	var campaign: RefCounted = ClassDB.instantiate("TyrianCampaign")
	campaign.load(Game.data_dir)
	for target in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		for abandoned in [false, true]:
			var source := _restore_source(target[0], target[1], target[2], abandoned, abandoned)
			var saved: Dictionary = source[0].descriptor()
			var route := _return_route(source)
			var owned: Dictionary = route.descriptor()
			if owned.is_empty():
				return
			assert_bool(owned.show_statistics).is_false()
			assert_dict(owned.debrief).is_empty()
			assert_int(owned.script_inputs.cube_max).is_equal(saved.stats.cube_max)
			assert_bool(owned.script_inputs.all_players_alive).is_equal(abandoned)
			assert_bool(owned.script_inputs.two_player_or_action).is_true()
			var expected: Dictionary = campaign.run_script(
				saved.episode,
				saved.restore_section,
				saved.initial_difficulty,
				saved.stats.loadout[0],
				abandoned,
				saved.stats.cube_max,
				true,
				0
			)
			assert_dict(owned.script).is_equal(expected)
			assert_array(owned.restore.cash).is_equal(saved.cash)
			assert_array(Array(owned.restore.loadout2)).is_equal(Array(saved.stats.loadout2))
			assert_array(Array(owned.restore.carry)).is_equal(Array(saved.stats.carry))
			assert_dict(owned.restore.history).is_equal(saved.history)
			assert_int(owned.restore.difficulty).is_equal(saved.difficulty)
			assert_bool(_capture_return(route, source, _comparison(source))).is_true()


func test_alive_time_war_separates_terminal_debrief_from_saved_state_and_keeps_script_effects() -> void:
	var source := _restore_source()
	var route := _return_route(source)
	var owned: Dictionary = route.descriptor()
	assert_bool(owned.show_statistics).is_true()
	assert_int(owned.script_inputs.cube_max).is_equal(source[2].record().stats.cube_max)
	assert_array(owned.restore.cash).is_equal(["ffffffffffffffff", "8000000000000000"])
	assert_int(owned.debrief.cash2).is_equal(4294967296)
	var campaign: RefCounted = ClassDB.instantiate("TyrianCampaign")
	campaign.load(Game.data_dir)
	var saved: Dictionary = source[0].descriptor()
	var expected: Dictionary = campaign.run_script(
		4,
		source[1].descriptor().script.next_level,
		saved.initial_difficulty,
		saved.stats.loadout[0],
		true,
		owned.script_inputs.cube_max,
		true,
		0
	)
	assert_dict(owned.script).is_equal(expected)
	var original := owned.duplicate(true)
	owned.script.clear()
	owned.restore.loadout2[0] = 99
	owned.debrief.cash = 0
	assert_dict(route.descriptor()).is_equal(original)
	seed(98321)
	var expected_random := randi()
	seed(98321)
	assert_bool(_capture_return(route, source, _comparison(source))).is_true()
	assert_int(randi()).is_equal(expected_random)


func test_return_rejects_wrong_receipt_lineage_even_when_rehashed() -> void:
	var source := _restore_source()
	for change in ["manifest", "diagnostic", "session", "epoch", "tick", "held", "extra", "terminal", "handoff"]:
		var evidence := _comparison(source)
		match change:
			"manifest", "diagnostic":
				evidence[0][change] = "ee".repeat(32)
			"session":
				evidence[0].session = "21".repeat(16)
			"epoch":
				evidence[0].epoch = 2
			"tick":
				evidence[0].tick = 99
			"held":
				evidence[0].held = false
			"extra":
				evidence[0]["extra"] = true
			"terminal":
				evidence[1].parent = "ee".repeat(32)
			"handoff":
				evidence[2] = "ee".repeat(32)
		for receipt in [evidence[0], evidence[1]]:
			receipt.erase("digest")
			receipt["digest"] = ReturnData.digest(receipt)
		var route := ReturnRoute.new(Game.data_dir)
		assert_bool(_capture_return(route, source, evidence)).is_false()
		assert_dict(route.descriptor()).is_empty()
	var unagreed := _comparison(source)
	unagreed[0].erase("digest")
	assert_bool(_capture_return(ReturnRoute.new(Game.data_dir), source, unagreed)).is_false()


func _wait_return(predicate: Callable) -> bool:
	var deadline := Time.get_ticks_msec() + 10000
	while not predicate.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	return predicate.call()


func test_return_holds_unsupported_stops_and_rejects_changed_script_recapture() -> void:
	var source := _restore_source()
	var evidence := _comparison(source)
	var route := ReturnRoute.new(Game.data_dir)
	assert_bool(_capture_return(route, source, evidence)).is_true()
	var reader := ScriptReader.new()
	reader.response = route.descriptor().script
	reader.response["changed_effect"] = true
	route.get("_rules").set("_campaign", reader)
	assert_bool(_capture_return(route, source, evidence)).is_false()
	assert_str(route.error).is_equal("conflicting_mini_game_return")
	assert_dict(route.descriptor()).is_empty()
	for stop in ["title", "eof"]:
		var unsupported := ReturnRoute.new(Game.data_dir)
		reader.response = {"stop": stop}
		unsupported.get("_rules").set("_campaign", reader)
		assert_bool(_capture_return(unsupported, source, evidence)).is_false()
		assert_str(unsupported.error).is_equal("unsupported_mini_game_return_stop")


func test_both_roles_use_original_single_player_statistics_and_only_host_requests_advance() -> void:
	var source := _restore_source()
	source[3].cash = [1200, 0]
	source[3].values["credits_start"] = 1100
	source[3].values["damage_by_bay"] = PackedInt32Array([80, 20, 0, 0, 0])
	var visible_terminal := Terminal.new()
	assert_bool(visible_terminal.capture(source[3], source[1], 47)).is_true()
	source[2] = visible_terminal
	var route := _return_route(source)
	for role in [1, 2]:
		var view: Node = auto_free(FastReturnView.new())
		assert_bool(view.bind_return(route, role, 125)).is_true()
		view.set("_touch_stats", true)
		add_child(view)
		assert_bool(await _wait_return(func(): return view.idle)).is_true()
		assert_int(view.vga.image(0).save_png("res://../../build/network-mini-summary-%d.png" % role)).is_equal(OK)
		assert_bool(view._debrief_two_players()).is_false()
		assert_array(view.cube_xs).is_empty()
		assert_array(view.glow_log).contains(
			["%s %d" % [TyrianText.L("miscText_27"), int(route.descriptor().debrief.cash)]]
		)
		assert_bool(view.commit_phase(2)).is_false()
		assert_bool(view.commit_phase(1)).is_true()
		assert_bool(await _wait_return(func(): return view.stats_shown)).is_true()
		assert_array(view.get("_stats_lines")).contains([["ls_time", "2:05"]])
		assert_int(view.vga.image(0).save_png("res://../../build/network-mini-statistics-%d.png" % role)).is_equal(OK)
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


func test_statistics_rejects_death_and_ordinary_binding_and_cancels_original_fade_on_exit() -> void:
	var death := _return_route(_restore_source(1, 40, 41, false))
	var view: Node = auto_free(FadeReturnView.new())
	assert_bool(view.bind_return(death, 1, 0)).is_false()
	assert_bool(view.bind(null, {}, 1, 0)).is_false()
	assert_bool(view.bind_return(_return_route(_restore_source()), 2, 125)).is_true()
	add_child(view)
	var replacement: Array[PackedByteArray] = []
	view.presented.connect(
		func(_surface: int):
			remove_child(view)
			view.vga.set_colors(Color.MAGENTA, 0, 255)
			replacement.append(view.vga.palette_bytes()),
		CONNECT_ONE_SHOT
	)
	await view.fade_black(15)
	assert_int(replacement.size()).is_equal(1)
	assert_bool(view.vga.palette_bytes() == replacement[0]).is_true()

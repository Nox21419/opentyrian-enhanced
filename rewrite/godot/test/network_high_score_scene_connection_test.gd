extends "res://test/network_high_score_connection_test.gd"

const SessionDriver := preload("res://scripts/network_session.gd")
const EndingScenes := preload("res://test/network_episode_score_scene_connection_test.gd")


class FastName:
	extends "res://scripts/network_high_score_name_view.gd"

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame


class FastTable:
	extends "res://scripts/network_high_score_table_view.gd"

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame


class FastOwner:
	extends "res://scripts/network_high_score_owner.gd"

	# Presentation-only fixture: its controlled failed run must not award effects.
	func _prepare_effects() -> bool:
		return true

	func _finish_effects() -> bool:
		return true

	func _make_view(phase: String) -> Node:
		return FastName.new() if phase == "name" else FastTable.new()


func _track(scene: Node) -> void:
	_nodes.push_front(scene)


func test_live_session_owns_both_name_table_pairs_saves_host_and_holds_original_native() -> void:
	var bank := Scores.default_high_scores()
	for row in bank[11]:
		row.score = 0
	Scores.t2k_high_scores = bank
	Scores.save_scores()
	var pair := await _terminal_pair(true)
	if pair.is_empty():
		return
	var peers: Array = pair[0]
	var originals := [peers[0].simulation_for_view(), peers[1].simulation_for_view()]
	var core: String = peers[0].diagnostic_digest()
	var tick: int = peers[0].ticks_executed()
	var drivers := []
	var scenes := []
	for i in 2:
		peers[i].set("_campaign_cursor", EndingScenes.ScoreCandidate.new())
		var driver := SessionDriver.new()
		add_child(driver)
		_nodes.append(driver)
		driver.backend = peers[i]
		driver.lobby.hosting = i == 0
		driver.platform_name = func(): return "Android"
		driver.set("_player_scene", pair[1][i])
		var fixture := EndingScenes.EndingScenes.new()
		fixture.current = pair[1][i]
		fixture.parent = self
		fixture.track = _track
		fixture.high_score_factory = func(): return FastOwner.new()
		driver.current_scene = fixture.read
		driver.scene_change = fixture.change
		peers[i].changed.connect(driver._backend_changed)
		drivers.append(driver)
		scenes.append(fixture)
	for i in 2:
		assert_bool(drivers[i].continue_player(pair[1][i])).is_true()
	for page in [1, 2]:
		await _wait_decision(
			func():
				return (
					scenes[0].current.scene_file_path == SessionDriver.ENDING_SCENE
					and scenes[1].current.scene_file_path == SessionDriver.ENDING_SCENE
					and scenes[0].current.get("_page") == page
					and scenes[1].current.get("_page") == page
					and scenes[0].current.get("_page_ready")
					and scenes[1].current.get("_page_ready")
				)
		)
		scenes[0].current._input(TyrianControls.key_event(KEY_SPACE))
		await _wait_decision(
			func(): return peers[0].story_committed_page(1) == page and peers[1].story_committed_page(1) == page
		)
	var names := {}
	var tables := {}
	var deadline := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < deadline and not (drivers[0].ending_checkpoint() and drivers[1].ending_checkpoint()):
		var owner: Node = scenes[0].current
		if owner.scene_file_path == SessionDriver.HIGH_SCORES_SCENE:
			var view: Node = owner.get("_view")
			var stage: Dictionary = peers[0].high_scores_for_view()
			if (
				is_instance_valid(view)
				and stage.get("phase") == "name"
				and view.get("_name_ready")
				and not names.has(stage.serial)
			):
				var name := "PLAYER %d" % (stage.entry.player + 1)
				names[stage.serial] = name
				for character in name:
					var key := InputEventKey.new()
					key.pressed = true
					key.unicode = character.unicode_at(0)
					view._unhandled_input(key)
				view._unhandled_input(TyrianControls.key_event(KEY_ENTER))
			elif (
				is_instance_valid(view)
				and stage.get("phase") == "table"
				and view.get("_table_ready")
				and not tables.has(stage.serial)
			):
				tables[stage.serial] = true
				view._input(TyrianControls.key_event(KEY_SPACE))
		await get_tree().process_frame
	assert_bool(drivers[0].ending_checkpoint() and drivers[1].ending_checkpoint()).is_true()
	assert_int(names.size()).is_equal(2)
	assert_int(tables.size()).is_equal(2)
	var written: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Scores.SCORES_PATH))
	assert_str(written.tables[11][0].name).is_equal(names[1])
	assert_str(written.tables[11][1].name).is_equal(names[3])
	for i in 2:
		assert_bool(peers[i].high_scores_complete()).is_true()
		assert_str(peers[i].diagnostic_digest()).is_equal(core)
		assert_int(peers[i].ticks_executed()).is_equal(tick)
		assert_object(peers[i].simulation_for_view()).is_same(originals[i])
		assert_dict(peers[i].next_level_request()).is_empty()
		assert_str(drivers[i].last_player_exit).is_equal("episode_high_scores_agreed")
		assert_int(scenes[i].paths.count(SessionDriver.HIGH_SCORES_SCENE)).is_equal(1)
	assert_object(peers[1].get("_high_scores").profile).is_null()
	scenes[1].current._input(TyrianControls.key_event(KEY_ESCAPE))
	await _wait_decision(func(): return not drivers[0].continuing and not drivers[1].continuing)
	for i in 2:
		assert_object(drivers[i].backend).is_null()
		assert_bool(is_instance_valid(originals[i])).is_false()
		assert_str(scenes[i].current.scene_file_path).is_equal(SessionDriver.LOBBY_SCENE)

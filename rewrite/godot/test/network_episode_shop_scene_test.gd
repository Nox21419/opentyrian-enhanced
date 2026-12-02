## Real ENet/backend/session ownership; synthetic scenes and eligible ending fixture.
extends "res://test/network_entry_story_connection_test.gd"


func _shop_drivers(post_story := false) -> Array:
	var peers := await _entry_pair(true)
	if post_story:
		for peer in peers:
			peer.entry_parser.after_shop.screens = [
				{"directive": "]W  10[", "text": PackedStringArray(["AFTER SHOP FIRST"])},
				{"directive": "]W  00[", "text": PackedStringArray(["AFTER SHOP SECOND"])},
				{"directive": "]C", "text": PackedStringArray()}
			]
	for peer in peers:
		assert_bool(peer.prepare_entry_story(1, "ab".repeat(32))).is_true()
	var descriptor: Dictionary = peers[0].entry_story_for_view(1)
	for page in range(1, descriptor.pages.size() + 1):
		for peer in peers:
			assert_bool(peer.mark_entry_story_ready(1, page, descriptor.pages[page - 1])).is_true()
		assert_bool(peers[0].request_entry_story_advance(1, page, descriptor.pages[page - 1])).is_true()
		await _until(
			func():
				return peers[0].entry_story_committed_page(1) == page and peers[1].entry_story_committed_page(1) == page
		)
	var final := StoryData.final_context(descriptor.script, descriptor.context)
	for peer in peers:
		assert_bool(peer.mark_entry_story_finished(1, final)).is_true()
	await _until(func(): return peers[0].entry_story_complete(1) and peers[1].entry_story_complete(1))
	var drivers := []
	var currents := []
	var paths := [[], []]
	for i in 2:
		var driver := Driver.new()
		_nodes.push_front(driver)
		add_child(driver)
		driver.set_process(false)
		driver.backend = peers[i]
		peers[i].changed.connect(driver._queue_progress)
		driver.lobby.hosting = i == 0
		driver.continuing = true
		driver.platform_name = func(): return "Android"
		driver.selected_episode = 5
		driver.set("_progress", Driver.Progress.ENDING_WAIT)
		driver.set("_story_sequence", 1)
		driver.set("_story_done", true)
		driver.last_player_exit = "episode_entry_story_agreed"
		var old := Checkpoint.new()
		old.scene_file_path = Driver.ENTRY_STORY_SCENE
		_nodes.append(old)
		add_child(old)
		driver.set("_story_scene", old)
		var current := [old]
		currents.append(current)
		driver.current_scene = func(): return current[0]
		driver.scene_change = func(path: String, _prepare: Callable):
			paths[i].append(path)
			var scene := Checkpoint.new()
			scene.scene_file_path = path
			_nodes.push_front(scene)
			current[0] = scene
			add_child(scene)
			return scene
		driver._process(0)
		await _until(func(): return driver.get("_progress") == Driver.Progress.EPISODE_SHOP)
		assert_bool(old.released).is_true()
		drivers.append(driver)
	return [peers, drivers, currents, paths]


func test_owned_shop_routes_host_and_guest_then_waits_for_explicit_start_agreement() -> void:
	var native: Node = ClassDB.instantiate("TyrianSim")
	_nodes.append(native)
	Mods.attach(native)
	(
		assert_bool(
			native.prepare_network_continuation(
				Game.data_dir, Fixture.configuration(), PackedInt32Array([3, 4, 5, 6, 1, 3, 2]), false
			)
		)
		. is_true()
	)
	var core: String = native.network_diagnostic_digest()
	var setup := await _shop_drivers()
	var peers: Array = setup[0]
	var drivers: Array = setup[1]
	assert_str(setup[2][0][0].scene_file_path).is_equal(Driver.ARCADE_SCENE)
	assert_str(setup[2][1][0].scene_file_path).is_equal(Driver.LOBBY_SCENE)
	assert_bool(drivers[0].selecting_arcade).is_true()
	assert_bool(drivers[1].selecting_arcade).is_false()
	assert_int(drivers[0].continuation_menu().episode).is_equal(peers[0].agreed_next_episode(1).settings.episode)
	assert_int(drivers[0].selected_episode).is_equal(5)
	assert_str(drivers[0].continuation_cash(0)).is_equal("18446744073709551615")
	assert_str(drivers[0].continuation_cash(1)).is_equal("9223372036854775808")
	assert_int(drivers[0].continuation_menu().earned.loadout[4]).is_equal(1)
	for i in 2:
		assert_object(peers[i].get("_episode_shop")).is_null()
		for attempt in 3:
			drivers[i]._process(0)
	await get_tree().process_frame
	assert_bool(drivers[1].start_continuation_from_arcade()).is_false()
	assert_bool(drivers[0].start_continuation_from_arcade()).is_true()
	assert_bool(drivers[0].start_continuation_from_arcade()).is_false()
	drivers[0]._move_progress_scene(Driver.LOBBY_SCENE)
	await _until(func(): return drivers[0].episode_shop_checkpoint() and drivers[1].episode_shop_checkpoint())
	for i in 2:
		assert_str(drivers[i].last_player_exit).is_equal("episode_shop_start_agreed")
		assert_dict(drivers[i].get("_episode_shop_choice")).is_equal(peers[i].agreed_episode_shop_start(1))
		assert_bool(drivers[i].start_continuation_from_arcade()).is_false()
		# This interlude fixture has no native source preparation. Exercise its story
		# scheduler only; automatic native loading is covered by network_episode_scene.
		for attempt in 3:
			drivers[i]._queue_after_shop_story()
	await get_tree().process_frame
	assert_bool(drivers[0].episode_shop_checkpoint() and drivers[1].episode_shop_checkpoint()).is_true()
	assert_str(native.network_diagnostic_digest()).is_equal(core)


func test_shop_source_change_and_focus_loss_clear_context_without_restarting() -> void:
	var setup := await _shop_drivers()
	var peers: Array = setup[0]
	var drivers: Array = setup[1]
	peers[0].eligible = false
	drivers[0]._drive_progress()
	assert_bool(drivers[0].continuing).is_false()
	assert_str(drivers[0].last_player_exit).is_equal("episode_shop_source_changed")
	assert_dict(drivers[0].get("_episode_menu")).is_empty()
	drivers[1]._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _until(func(): return not drivers[1].continuing)
	assert_dict(drivers[1].get("_episode_menu")).is_empty()
	assert_dict(drivers[1].get("_episode_shop_choice")).is_empty()
	assert_int(drivers[1].get("_episode_shop_sequence")).is_equal(0)


func test_external_shop_scene_replacement_is_preserved() -> void:
	var setup := await _shop_drivers()
	var driver: Node = setup[1][0]
	var outside := Checkpoint.new()
	outside.scene_file_path = "res://scenes/title.tscn"
	_nodes.append(outside)
	add_child(outside)
	setup[2][0][0] = outside
	var count: int = setup[3][0].size()
	driver._drive_progress()
	assert_bool(driver.continuing).is_false()
	assert_str(driver.last_player_exit).is_equal("continuation_scene_replaced")
	assert_int(setup[3][0].size()).is_equal(count)
	assert_bool(outside.released).is_false()

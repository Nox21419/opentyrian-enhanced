## Real ENet/player scene barriers; final-boundary evidence is controlled.
extends "res://test/network_mini_game_handoff_test.gd"


func _until_mini(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 45000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


class FastMiniDebrief:
	extends "res://scripts/network_mini_game_debrief.gd"
	var hold_fade := false
	var fade_entered := false

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame

	func fade_black(steps: int, surf := VGA_SCREEN) -> void:
		fade_entered = true
		while hold_fade and is_inside_tree():
			await get_tree().process_frame
		await super.fade_black(steps, surf)


class FastMiniPlayer:
	extends "res://scripts/network_player.gd"
	var hold_fade := false

	func _new_mini_debrief() -> Node:
		var screen := FastMiniDebrief.new()
		screen.hold_fade = hold_fade
		return screen


func _new_return_session() -> Node:
	return FlightSession.new()


func _screen_pair(alive := true, native_terminal := false) -> Array:
	if not alive:
		_flight_route = [1, 40, 41]
	var pair := await _flight_pair()
	var peers: Array = pair[0]
	var drivers := []
	var scenes := []
	for i in 2:
		assert_bool(peers[i].adopt_mini_game()).is_true()
		assert_bool(peers[i].mark_view_ready()).is_true()
		var driver: Node = auto_free(_new_return_session())
		add_child(driver)
		driver.backend = peers[i]
		driver.set("_compared", true)  # Startup already completed by the ENet fixture.
		driver.platform_name = func(): return "Android"
		var scene: Node = auto_free(load(driver.PLAYER_SCENE).instantiate())
		scene.set_script(FastMiniPlayer)
		scene.hold_fade = i == 1
		assert_bool(driver._prepare_player(scene)).is_true()
		add_child(scene)
		scene.set_physics_process(false)  # Controlled final boundary, no live flight.
		drivers.append(driver)
		scenes.append(scene)
	await _until_mini(func(): return peers[0].views_ready() and peers[1].views_ready())
	await _until_mini(func(): return not scenes[0].entry_pending() and not scenes[1].entry_pending())
	for i in 2:
		var source: Array = pair[1][i]
		var result: RefCounted = source[2]
		if native_terminal:
			var native: Node = peers[i].simulation_for_view()
			for _tick in 30000:
				if native.level_ended():
					break
				native.set_new_key(true)  # Acknowledge original Game Over when reached.
				native.step(0, 0)
			assert_bool(native.level_ended()).is_true()
			result = Terminal.new()
			assert_bool(result.capture(native, source[1], native.tick())).is_true()
			# The native ending is real; this fixture aligns the detached clock/view boundary.
			peers[i].get("_runner").set("ticks_executed", native.tick())
			scenes[i].set("_presented_tick", native.tick())
		elif not alive:
			# Native-derived Galaga entry plus an explicitly controlled death record.
			source[3].values.all_players_alive = false
			source[3].values.any_player_alive = false
			result = Terminal.new()
			assert_bool(result.capture(source[3], source[1], 47)).is_true()
		peers[i].set("_mini_terminal", result)
		peers[i].set("_mini_elapsed", 125 if i == 0 else 0)
		assert_bool(peers[i].prepare_mini_game_result(result)).is_true()
		scenes[i].set("_ending", true)
	assert_bool(peers[0].propose_mini_game_agreement()).is_true()
	for scene in scenes:
		scene._sync_completion()
	return [peers, pair[2], drivers, scenes]


func _clear_screen_pair(pair: Array) -> void:
	for scene in pair[3]:
		scene._detach()
	for driver in pair[2]:
		driver.stop()
	for prepared in pair[1]:
		prepared.clear()


func test_live_original_statistics_wait_for_guest_and_both_final_fades_before_session_handoff() -> void:
	var pair := await _screen_pair()
	var peers: Array = pair[0]
	var drivers: Array = pair[2]
	var scenes: Array = pair[3]
	await _until_mini(func(): return scenes[0].get("_debrief") != null and scenes[1].get("_debrief") != null)
	for i in 2:
		assert_str(peers[i].error).is_empty()
		assert_str(drivers[i].get("_setup_error")).is_empty()
		assert_str(drivers[i].last_player_exit).is_empty()
	var screens := [scenes[0].get("_debrief"), scenes[1].get("_debrief")]
	if screens[0] == null or screens[1] == null:
		for i in 2:
			var flow: RefCounted = peers[i].get("_mini_screens")
			print(
				"MINI SCREEN STATE ",
				i,
				" flow=",
				(
					[flow.get("_tick"), flow.get("_remote_tick"), flow.get("_matched"), flow.get("_outbox"), flow.error]
					if flow != null
					else []
				),
				" ending=",
				scenes[i].get("_ending"),
				" syncing=",
				scenes[i].get("_syncing_mini")
			)
		_clear_screen_pair(pair)
		return
	await _until_mini(func(): return screens[0].idle and screens[1].idle)
	for i in 2:
		assert_bool(peers[i].mini_game_screens_agreed()).is_true()
		assert_int(peers[i].mini_game_elapsed_seconds()).is_equal(125)
		assert_dict(drivers[i].mini_game_return_checkpoint()).is_empty()
		assert_int(peers[i].ticks_executed()).is_equal(0)
		assert_bool(peers[i].prepare_continuation()).is_false()
	# Guest cannot advance even after both screens are ready.
	screens[1].set("_input_seen", true)
	screens[1]._any_button()
	assert_bool(peers[1].request_mini_game_screen_advance(1)).is_false()
	assert_int(peers[0].mini_game_screen_phase()).is_equal(0)
	assert_bool(peers[0].request_mini_game_screen_advance(1)).is_true()
	await _until_mini(func(): return screens[0].stats_shown and screens[1].stats_shown)
	screens[1].handle_action(TyrianControls.ACCEPT)
	assert_int(peers[0].mini_game_screen_phase()).is_equal(1)
	screens[0].handle_action(TyrianControls.ACCEPT)
	await _until_mini(func(): return screens[0].fade_entered and screens[1].fade_entered)
	assert_dict(drivers[0].mini_game_return_checkpoint()).is_empty()
	assert_dict(drivers[1].mini_game_return_checkpoint()).is_empty()
	assert_int(peers[0].mini_game_screen_phase()).is_equal(2)
	assert_bool(peers[0].apply_mini_game_campaign()).is_false()
	assert_dict(peers[0].mini_game_campaign_state()).is_empty()
	screens[1].hold_fade = false
	await _until_mini(
		func():
			return (
				not drivers[0].mini_game_return_checkpoint().is_empty()
				and not drivers[1].mini_game_return_checkpoint().is_empty()
			)
	)
	assert_dict(drivers[0].mini_game_return_checkpoint()).is_equal(drivers[1].mini_game_return_checkpoint())
	for i in 2:
		assert_str(drivers[i].last_player_exit).is_equal("mini_game_return_agreed")
		assert_bool(scenes[i].is_physics_processing()).is_false()
		assert_object(scenes[i].get("sim")).is_null()
		assert_int(peers[i].ticks_executed()).is_equal(0)
		assert_bool(peers[i].is_mini_game()).is_true()  # Held checkpoint, no restore claim.
	var returned: Dictionary = drivers[0].mini_game_return_checkpoint()
	returned.route.restore.history.clear()
	assert_dict(drivers[0].mini_game_return_checkpoint()).is_equal(drivers[1].mini_game_return_checkpoint())
	# Original held scene still handles focus loss after its flight borrow detached.
	scenes[0].notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _until_mini(func(): return not is_instance_valid(drivers[0].backend))
	assert_dict(drivers[0].mini_game_return_checkpoint()).is_empty()
	_clear_screen_pair(pair)


func test_live_galaga_death_skips_statistics_but_agrees_return_before_detaching_views() -> void:
	var pair := await _screen_pair(false)
	var drivers: Array = pair[2]
	await _until_mini(
		func():
			return (
				not drivers[0].mini_game_return_checkpoint().is_empty()
				and not drivers[1].mini_game_return_checkpoint().is_empty()
			)
	)
	for i in 2:
		assert_object(pair[3][i].get("_debrief")).is_null()
		assert_bool(drivers[i].mini_game_return_checkpoint().route.show_statistics).is_false()
		assert_str(drivers[i].mini_game_return_checkpoint().route.script.stop).is_equal("shop")
	# The synthetic tick-47 record is not authority to replace a live native target.
	assert_bool(drivers[0].apply_mini_game_campaign()).is_false()
	assert_str(pair[0][0].error).is_equal("mini_game_return_terminal_changed")
	assert_dict(pair[0][0].mini_game_campaign_state()).is_empty()
	_clear_screen_pair(pair)

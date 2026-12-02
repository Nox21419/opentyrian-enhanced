## Native preparation only; no live scene, input ownership or restore.
extends "res://test/network_mini_game_entry_test.gd"


func _request(ep: int, section: int) -> Dictionary:
	return {
		"episode": ep,
		"section": section,
		"initial_difficulty": 2,
		"difficulty": 3,
		"ship": 11,
		"all_players_alive": true,
		"cube_max": 0,
		"seed": "0000000000000049",
		"processor_type": 4,
		"explosion_style": 0,
		"hitstop": false,
		"particles": false,
		"screenshake": false
	}


func _script(request: Dictionary) -> Dictionary:
	var campaign: RefCounted = ClassDB.instantiate("TyrianCampaign")
	campaign.load(Game.data_dir)
	return campaign.run_script(
		request.episode,
		request.section,
		request.initial_difficulty,
		request.ship,
		request.all_players_alive,
		request.cube_max,
		true,
		0
	)


func _node() -> Node:
	var native: Node = auto_free(ClassDB.instantiate("TyrianSim"))
	Mods.attach(native)
	return native


func _local(request: Dictionary, script: Dictionary) -> Node:
	var native := _node()
	native.set_loadout(script.mini_game.loadout)
	native.set_modes(script.mini_game.modes)
	native.set_modes_extra(0, 0, request.initial_difficulty, script.mini_game.loadout2)
	native.set_campaign_state(request.initial_difficulty, PackedInt32Array())
	native.set_processor_type(request.processor_type)
	native.set_screen_fx(request.screenshake, request.processor_type)
	native.set_effects(request.hitstop, request.explosion_style, 0, false, request.particles)
	(
		assert_bool(native.load_level(Game.data_dir, request.episode, script.lvl_file_num, request.difficulty, 73))
		. is_true()
	)
	return native


func test_three_native_preparations_match_local_core_and_frame_progress() -> void:
	for route in [[1, 41], [4, 45], [4, 40]]:
		var request := _request(route[0], route[1])
		var script := _script(request)
		var local := _local(request, script)
		var native := _node()
		assert_bool(native.prepare_network_mini_game(Game.data_dir, request, script)).is_true()
		assert_int(native.tick()).is_equal(0)
		assert_int(native.state_hash()).is_equal(local.state_hash())
		assert_array(Array(native.loadout())).is_equal(Array(script.mini_game.loadout))
		assert_bool(native.start_network_presentation()).is_true()
		for tick in 600:
			var mask := 16 | (1 if tick % 80 < 40 else 2)
			for sim in [local, native]:
				sim.step(mask, 0)
			assert_int(native.state_hash()).is_equal(local.state_hash())
			assert_str(native.frame_line()).is_equal(local.frame_line())
			assert_dict(native.player_dict(1)).is_equal(local.player_dict(1))


func test_native_peers_ignore_local_history_and_start_presentation_without_changing_core() -> void:
	var request := _request(1, 41)
	var script := _script(request)
	var first := _node()
	assert_bool(first.prepare_network_mini_game(Game.data_dir, request, script)).is_true()
	var before: String = first.network_diagnostic_digest()
	assert_int(before.length()).is_equal(64)
	_local(request, script)
	var second := _node()
	assert_bool(second.prepare_network_mini_game(Game.data_dir, request, script)).is_true()
	assert_str(second.network_diagnostic_digest()).is_equal(before)
	var core: int = first.state_hash()
	for sim in [first, second]:
		assert_bool(sim.start_network_presentation()).is_true()
		assert_bool(sim.start_network_presentation()).is_true()
	assert_int(first.state_hash()).is_equal(core)
	for tick in 90:
		for sim in [first, second]:
			sim.step(16, 0)
		assert_str(first.network_diagnostic_digest()).is_equal(second.network_diagnostic_digest())


func test_malformed_requests_payload_changes_and_occupied_nodes_are_rejected() -> void:
	var request := _request(1, 41)
	var script := _script(request)
	var native := _node()
	for pair in [
		["seed", "FFFFFFFFFFFFFFFF"],
		["difficulty", 0],
		["initial_difficulty", 5],
		["episode", 0],
		["section", 0],
		["cube_max", 256],
		["ship", 256],
		["all_players_alive", 1],
		["processor_type", 4.0],
		["unknown", true],
		["carry", PackedInt32Array([0, 0, 0, 0, 0, 0, 0])],
		["cash1", "ffffffffffffffff"]
	]:
		var changed := request.duplicate(true)
		changed[pair[0]] = pair[1]
		assert_bool(native.prepare_network_mini_game(Game.data_dir, changed, script)).is_false()
		assert_str(native.network_diagnostic_digest()).is_empty()
	for field in ["modes", "loadout", "loadout2"]:
		var changed := script.duplicate(true)
		changed.mini_game[field][0] += 1
		assert_bool(native.prepare_network_mini_game(Game.data_dir, request, changed)).is_false()
	var changed := script.duplicate(true)
	changed.level_name = "altered"
	assert_bool(native.prepare_network_mini_game(Game.data_dir, request, changed)).is_false()
	changed = script.duplicate(true)
	changed.lvl_file_num = float(changed.lvl_file_num)
	assert_bool(native.prepare_network_mini_game(Game.data_dir, request, changed)).is_false()
	changed = script.duplicate(true)
	changed.mini_game.initial_difficulty = 2.0
	assert_bool(native.prepare_network_mini_game(Game.data_dir, request, changed)).is_false()
	assert_bool(native.prepare_network_mini_game(Game.data_dir.path_join("absent"), request, script)).is_false()
	assert_bool(native.prepare_network_mini_game(Game.data_dir, _request(1, 26), _script(_request(1, 26)))).is_false()
	assert_bool(native.prepare_network_mini_game(Game.data_dir, request, script)).is_true()
	var digest: String = native.network_diagnostic_digest()
	assert_bool(native.prepare_network_mini_game(Game.data_dir, request, script)).is_false()
	assert_str(native.network_diagnostic_digest()).is_equal(digest)


func test_modern_effect_preparation_matches_local_and_retains_peer_isolation() -> void:
	var request := _request(4, 45)
	request.hitstop = true
	request.particles = true
	request.screenshake = true
	request.explosion_style = 2
	var script := _script(request)
	var local := _local(request, script)
	var native := _node()
	var other := _node()
	for sim in [native, other]:
		assert_bool(sim.prepare_network_mini_game(Game.data_dir, request, script)).is_true()
		assert_bool(sim.start_network_presentation()).is_true()
	for tick in 600:
		for sim in [local, native, other]:
			sim.step(16, 0)
		assert_int(native.state_hash()).is_equal(local.state_hash())
		assert_str(native.frame_line()).is_equal(local.frame_line())
		assert_str(native.network_diagnostic_digest()).is_equal(other.network_diagnostic_digest())

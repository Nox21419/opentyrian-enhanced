## Native script/default choices; state candidates here are detached fixtures.
extends "res://test/network_mini_game_campaign_test.gd"

const RestoredShop := preload("res://scripts/network_mini_game_shop.gd")
const ShopWire := preload("res://scripts/network_mini_game_shop_protocol.gd")
const OtherWire := preload("res://scripts/network_mini_game_restore_protocol.gd")


func test_native_three_restored_shops_and_default_start_keep_exact_saved_state_and_autosave_ownership() -> void:
	var oracle: RefCounted = ClassDB.instantiate("TyrianCampaign")
	oracle.load(Game.data_dir)
	for path in [[1, 40, 41, 26], [4, 44, 45, 42], [4, 39, 40, 42]]:
		var source := _restore_source(path[0], path[1], path[2], false)
		var state := CampaignState.build(_return_route(source), source[0])
		var menu := RestoredShop.menu(state)
		assert_dict(menu).is_not_empty()
		if menu.is_empty():
			return
		assert_array(menu.cash).is_equal(["ffffffffffffffff", "8000000000000000"])
		assert_array(Array(menu.loadout2)).is_equal(Array(state.loadout2))
		assert_str(menu.autosave.kind).is_equal("retained_checkpoint")
		assert_str(menu.autosave.checkpoint).is_equal(state.checkpoint)
		assert_bool(menu.autosave.disk_write).is_false()
		assert_bool(menu.has("earned")).is_false()
		var builder := RestoredShop.new(Game.data_dir)
		seed(372123)
		var random_value := randi()
		seed(372123)
		var choice := builder.start(state, menu)
		assert_int(randi()).is_equal(random_value)
		assert_int(choice.section).is_equal(path[3])
		assert_dict(choice.entry).is_equal(menu.script)
		assert_array(choice.cash).is_equal(state.cash)
		assert_array(Array(choice.carry)).is_equal(Array(state.carry))
		var expected: Dictionary = oracle.run_script(
			path[0],
			path[3],
			state.settings.initial_difficulty,
			state.loadout[0],
			state.script_inputs.all_players_alive,
			state.script_inputs.cube_max,
			true,
			0
		)
		assert_dict(choice.script).is_equal(expected)
		assert_bool(choice.held).is_true()
		menu.cash[0] = "0000000000000000"
		assert_array(RestoredShop.menu(state).cash).is_equal(state.cash)
		assert_dict(builder.start(state, menu)).is_empty()


func test_restored_shop_rejects_unaccounted_effects_and_rehashed_wrong_saved_values() -> void:
	var source := _restore_source(1, 40, 41, false)
	var original := CampaignState.build(_return_route(source), source[0])
	for change in ["pages", "songs", "save", "autosave", "cash", "loadout", "carry", "level", "epoch"]:
		var state := original.duplicate(true)
		match change:
			"pages":
				state.script.screens.append({"directive": "]Wn 03[", "text": PackedStringArray(["held"])})
			"songs":
				state.script.songs = PackedInt32Array([0])
			"save":
				state.script.save_level = 1
			"autosave":
				state.script.autosave = false
			"cash":
				state.cash[0] = "0000000000000000"
			"loadout":
				state.loadout2[0] = 99
			"carry":
				state.carry[5] = 999
			"level":
				state.source_level_file = 999
			"epoch":
				state.input_epoch = 0
		state.erase("digest")
		state["digest"] = ReturnData.digest(state)
		assert_dict(RestoredShop.menu(state)).is_empty()
	var ending_source := _restore_source()
	assert_dict(RestoredShop.menu(CampaignState.build(_return_route(ending_source), ending_source[0]))).is_empty()


func test_restored_shop_control_domain_roles_and_fixed_shape_are_separate() -> void:
	var message := {
		"kind": "offer",
		"player": 1,
		"decision": 1,
		"epoch": 3,
		"tick": 47,
		"session": "61".repeat(16),
		"manifest": "32".repeat(32),
		"diagnostic": "43".repeat(32)
	}
	var packet := ShopWire.encode(message)
	assert_int(packet.size()).is_equal(96)
	assert_dict(ShopWire.decode(packet, 1)).is_equal(message)
	assert_dict(ShopWire.decode(packet, 2)).is_empty()
	assert_dict(OtherWire.decode(packet, 1)).is_empty()
	assert_dict(ShopWire.decode(OtherWire.encode(message), 1)).is_empty()
	packet[7] = 1
	assert_dict(ShopWire.decode(packet, 1)).is_empty()


func test_restored_start_mismatch_does_not_grant_a_receipt() -> void:
	var Engine := preload("res://scripts/network_episode_load_agreement.gd")
	var source := _restore_source(1, 40, 41, false)
	var state := CampaignState.build(_return_route(source), source[0])
	var menu := RestoredShop.menu(state)
	var choice := RestoredShop.new(Game.data_dir).start(state, menu)
	var host := Engine.new(ShopWire)
	var guest := Engine.new(ShopWire)
	for i in 2:
		var flow := host if i == 0 else guest
		var context := {"session": "61".repeat(16), "epoch": 3, "player": i + 1, "tick": 47, "decision": 1}
		assert_bool(flow.begin(context, choice.digest if i == 0 else "ee".repeat(32), menu.digest)).is_true()
	assert_bool(host.offer()).is_true()
	var outgoing: Array = host.get("_outbox")
	assert_bool(guest.receive(ShopWire.encode(outgoing[0]))).is_false()
	assert_str(guest.error).is_equal("episode_load_state_mismatch")
	assert_dict(guest.receipt()).is_empty()

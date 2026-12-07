## Detached native route fixtures; receipt shape is not earned peer authority.
extends "res://test/network_mini_game_shop_test.gd"

const LevelRoute := preload("res://scripts/network_mini_game_destination.gd")


func _route_checkpoint(state: Dictionary) -> Dictionary:
	var menu := RestoredShop.menu(state)
	var choice := RestoredShop.new(Game.data_dir).start(state, menu)
	var receipt := {
		"session": "61".repeat(16),
		"epoch": 3,
		"tick": 47,
		"decision": 1,
		"manifest": choice.digest,
		"diagnostic": menu.digest,
		"held": true
	}
	receipt["digest"] = ReturnData.digest(receipt)
	var checkpoint := {"choice": choice, "agreement": receipt, "held": true}
	checkpoint["digest"] = ReturnData.digest(checkpoint)
	return checkpoint


func test_native_restored_destination_retains_saved_values_without_rng_or_authority() -> void:
	var source := _restore_source(4, 39, 40, true, true)
	var state := CampaignState.build(_return_route(source), source[0])
	var checkpoint := _route_checkpoint(state)
	var builder := LevelRoute.new(Game.data_dir)
	seed(372123)
	var expected := randi()
	seed(372123)
	var route := builder.derive(state, checkpoint)
	assert_int(randi()).is_equal(expected)
	assert_dict(route).is_not_empty()
	if route.is_empty():
		return
	for field in ["cash", "carry", "loadout", "loadout2", "history", "script_inputs"]:
		assert_that(route[field]).is_equal(state[field])
	assert_int(route.configuration.episode).is_equal(state.settings.episode)
	assert_str(route.configuration.seed).is_equal(state.settings.seed)
	assert_str(route.kind).is_equal("episode_end")
	assert_bool(route.effects_pending).is_true()
	assert_dict(route.script).is_equal(checkpoint.choice.script)
	assert_bool(route.reset_episode_observer).is_false()
	assert_bool(route.held).is_true()
	assert_bool(route.has("next_epoch")).is_false()
	route.cash[0] = "0000000000000000"
	assert_array(builder.derive(state, checkpoint).cash).is_equal(state.cash)


func test_native_restored_destination_rejects_resealed_wrong_choice_and_receipt() -> void:
	var source := _restore_source(4, 39, 40, true, true)
	var state := CampaignState.build(_return_route(source), source[0])
	var original := _route_checkpoint(state)
	var builder := LevelRoute.new(Game.data_dir)
	assert_dict(builder.derive(state, {})).is_empty()
	for change in ["choice", "manifest", "diagnostic", "epoch", "held", "extra"]:
		var checkpoint := original.duplicate(true)
		match change:
			"choice":
				checkpoint.choice.script.section += 1
			"manifest":
				checkpoint.agreement.manifest = "ee".repeat(32)
			"diagnostic":
				checkpoint.agreement.diagnostic = "ee".repeat(32)
			"epoch":
				checkpoint.agreement.epoch = 0
			"held":
				checkpoint.held = false
			"extra":
				checkpoint.agreement["next_epoch"] = 4
		checkpoint.agreement.erase("digest")
		checkpoint.agreement["digest"] = ReturnData.digest(checkpoint.agreement)
		checkpoint.erase("digest")
		checkpoint["digest"] = ReturnData.digest(checkpoint)
		assert_dict(builder.derive(state, checkpoint)).is_empty()
	var changed := state.duplicate(true)
	changed.settings.seed = "ee".repeat(8)
	changed.erase("digest")
	changed["digest"] = ReturnData.digest(changed)
	assert_dict(builder.derive(changed, original)).is_empty()


func test_all_three_original_default_return_shops_lead_to_owned_episode_endings() -> void:
	var builder := LevelRoute.new(Game.data_dir)
	for path in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		var source := _restore_source(path[0], path[1], path[2], false)
		var state := CampaignState.build(_return_route(source), source[0])
		var route := builder.derive(state, _route_checkpoint(state))
		assert_dict(route).is_not_empty()
		if route.is_empty():
			return
		assert_str(route.kind).is_equal("episode_end")
		assert_bool(route.effects_pending).is_true()
		assert_bool(route.script.has("lvl_file_num")).is_false()

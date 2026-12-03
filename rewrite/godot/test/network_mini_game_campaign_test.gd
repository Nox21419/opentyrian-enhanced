extends "res://test/network_mini_game_return_test.gd"

const CampaignState := preload("res://scripts/network_mini_game_campaign.gd")


func test_saved_campaign_builder_keeps_full_width_values_and_temporary_debrief_separate() -> void:
	var source := _restore_source()
	var route := _return_route(source)
	var saved: Dictionary = source[0].descriptor()
	var state := CampaignState.build(route, source[0])
	assert_dict(state).is_not_empty()
	if state.is_empty():
		return
	assert_array(state.cash).is_equal(saved.cash)
	assert_str(state.settings.cash1).is_equal("ffffffffffffffff")
	assert_str(state.settings.cash2).is_equal("8000000000000000")
	assert_array(Array(state.loadout)).is_equal(Array(saved.stats.loadout))
	assert_array(Array(state.loadout2)).is_equal(Array(saved.stats.loadout2))
	assert_array(Array(state.carry)).is_equal(Array(saved.stats.carry))
	assert_dict(state.history).is_equal(saved.history)
	assert_int(state.settings.difficulty).is_equal(saved.difficulty)
	assert_int(state.debrief.cash2).is_equal(4294967296)
	assert_bool(state.applied).is_true()
	assert_bool(state.route_pending).is_true()
	assert_str(state.script.stop).is_equal("episode_end")
	var original := state.duplicate(true)
	state.loadout[0] = 99
	state.settings.loadout1[0] = 99
	state.script.clear()
	assert_dict(CampaignState.build(route, source[0])).is_equal(original)


func test_saved_campaign_builder_rejects_different_checkpoint_and_changed_saved_policy() -> void:
	var first := _restore_source()
	var other := _restore_source(1, 40, 41, false)
	var route := _return_route(first)
	assert_dict(CampaignState.build(route, other[0])).is_empty()
	var body: Dictionary = route.get("_descriptor")
	body.restore.carry[0] += 1
	route.set("_descriptor", body)
	assert_dict(CampaignState.build(route, first[0])).is_empty()

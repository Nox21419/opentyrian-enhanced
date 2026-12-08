## Native script destinations with structural application/presentation fixtures.
extends "res://test/network_mini_game_replay_campaign_test.gd"

const ReplayRouteOwner := preload("res://scripts/network_mini_game_replay_route.gd")


func _route_application(ep := 4, shop := 39, section := 40, alive := false, terminal_tick := 47) -> Dictionary:
	var pair := _terminal_peers(ep, shop, section, false, terminal_tick)
	if alive:
		for i in 2:
			var terminal := _restore_source(ep, shop, section, true)
			terminal[3].ticks = terminal_tick
			var owner := ReplayReturn.new(Game.data_dir)
			assert_bool(owner.capture(pair[i][4][0], terminal[3], terminal_tick)).is_true()
			pair[i][1] = owner
			var flight: Dictionary = pair[i][2]
			var flow := TerminalAgreement.new()
			assert_bool(flow.begin(pair[i][5], owner, func(): return flight.duplicate(true))).is_true()
			pair[i][0] = flow
	_terminal_exchange(pair)
	var terminal := {
		"domain": "restored_replay_terminal_checkpoint",
		"flight": pair[0][2].duplicate(true),
		"route": pair[0][1].descriptor(),
		"agreement": pair[0][0].receipt(),
		"held": true
	}
	terminal["digest"] = ReturnData.digest(terminal)
	var screens := {
		"domain": "restored_replay_screens_checkpoint",
		"terminal": terminal,
		"elapsed_seconds": 125,
		"phase": 3,
		"held": true
	}
	screens["digest"] = ReturnData.digest(screens)
	var retained: Dictionary = pair[0][4][0].call()
	var application := {
		"domain": "restored_replay_campaign_application",
		"screens": screens,
		"retained": retained,
		"preparation": {},
		"state": ReplayCampaignModel.build(screens, retained),
		"applied": true
	}
	application["digest"] = ReturnData.digest(application)
	return application


func test_three_original_shop_destinations_are_owned_copied_and_held() -> void:
	for path in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		var application := _route_application(path[0], path[1], path[2])
		var owner := ReplayRouteOwner.new(Game.data_dir)
		seed(372123)
		var expected := randi()
		seed(372123)
		assert_bool(owner.capture(func(): return application.duplicate(true))).is_true()
		assert_int(randi()).is_equal(expected)
		var route := owner.descriptor()
		assert_dict(route).is_not_empty()
		if route.is_empty():
			return
		assert_str(route.kind).is_equal("shop")
		assert_dict(route.state).is_equal(application.state)
		assert_str(route.menu.source).is_equal(application.state.digest)
		assert_str(route.start.menu).is_equal(route.menu.digest)
		assert_str(route.start.kind).is_equal("episode_end")
		assert_bool(route.held).is_true()
		assert_bool(route.has("agreement")).is_false()
		assert_bool(route.has("next_epoch")).is_false()
		route.state.cash.clear()
		assert_array(owner.descriptor().state.cash).is_equal(["ffffffffffffffff", "8000000000000000"])
		owner.clear()
		assert_dict(owner.descriptor()).is_empty()


func test_successful_time_war_retains_direct_ending_without_shop_or_effect_authority() -> void:
	var application := _route_application(4, 39, 40, true)
	var owner := ReplayRouteOwner.new(Game.data_dir)
	assert_bool(owner.capture(func(): return application.duplicate(true))).is_true()
	var route := owner.descriptor()
	assert_dict(route).is_not_empty()
	if route.is_empty():
		return
	assert_str(route.kind).is_equal("episode_end")
	assert_int(route.script.section).is_equal(43)
	assert_dict(route.menu).is_empty()
	assert_dict(route.start).is_empty()
	assert_bool(route.has("effects")).is_false()
	assert_dict(route.state.debrief).is_not_empty()


func test_application_mismatch_drift_and_callback_clear_revoke_route() -> void:
	var application := _route_application()
	for field in ["state", "screens", "domain"]:
		var changed := application.duplicate(true)
		match field:
			"state":
				changed.state.cash.clear()
			"screens":
				changed.screens.phase = 2
			"domain":
				changed.domain = "ordinary_campaign_application"
		changed.erase("digest")
		changed["digest"] = ReturnData.digest(changed)
		var rejected := ReplayRouteOwner.new(Game.data_dir)
		assert_bool(rejected.capture(func(): return changed.duplicate(true))).is_false()
		assert_dict(rejected.descriptor()).is_empty()
	var owner := ReplayRouteOwner.new(Game.data_dir)
	assert_bool(owner.capture(func(): return application.duplicate(true))).is_true()
	application.state.cash.clear()
	assert_dict(owner.descriptor()).is_empty()
	assert_str(owner.error).is_equal("replay_route_application_changed")
	application = _route_application()
	owner = ReplayRouteOwner.new(Game.data_dir)
	var gate := {"clear": false}
	var provider := func():
		if gate.clear:
			owner.clear()
		return application.duplicate(true)
	assert_bool(owner.capture(provider)).is_true()
	gate.clear = true
	assert_dict(owner.descriptor()).is_empty()

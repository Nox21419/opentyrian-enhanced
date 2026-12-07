## Pure value builder with explicit structural screen-finish fixtures, not authority.
extends "res://test/network_mini_game_replay_terminal_test.gd"

const ReplayCampaignModel := preload("res://scripts/network_mini_game_replay_campaign.gd")


func _replay_application_values() -> Array:
	var pair := _terminal_peers()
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
	return [screens, retained]


func test_replay_campaign_state_preserves_every_saved_value_and_separates_new_provenance() -> void:
	var values := _replay_application_values()
	var before: Dictionary = values[1].duplicate(true)
	seed(372123)
	var random_value := randi()
	seed(372123)
	var state := ReplayCampaignModel.build(values[0], values[1])
	assert_int(randi()).is_equal(random_value)
	assert_dict(state).is_not_empty()
	if state.is_empty():
		return
	for field in ["settings", "loadout", "loadout2", "cash", "carry", "history", "source_level_file"]:
		assert_that(state[field]).is_equal(before.campaign[field])
	assert_array(state.cash).is_equal(["ffffffffffffffff", "8000000000000000"])
	assert_str(state.checkpoint).is_equal(before.digest)
	assert_str(state.comparison).is_equal(values[0].digest)
	assert_int(state.input_epoch).is_equal(4)
	assert_bool(state.applied).is_true()
	assert_bool(state.route_pending).is_true()
	assert_dict(state.script).is_equal(values[0].terminal.route.script)
	state.cash.clear()
	assert_dict(values[1]).is_equal(before)


func test_replay_campaign_rejects_incomplete_or_resealed_mismatched_parents() -> void:
	var values := _replay_application_values()
	assert_dict(ReplayCampaignModel.build({}, values[1])).is_empty()
	for change in ["phase", "elapsed", "receipt", "terminal_type"]:
		var screens: Dictionary = values[0].duplicate(true)
		match change:
			"phase":
				screens.phase = 2
			"elapsed":
				screens.elapsed_seconds = -1
			"receipt":
				screens.terminal.agreement.diagnostic = "ee".repeat(32)
				screens.terminal.agreement.erase("digest")
				screens.terminal.agreement["digest"] = ReturnData.digest(screens.terminal.agreement)
				screens.terminal.erase("digest")
				screens.terminal["digest"] = ReturnData.digest(screens.terminal)
			"terminal_type":
				screens.terminal = "not an owner"
		screens.erase("digest")
		screens["digest"] = ReturnData.digest(screens)
		assert_dict(ReplayCampaignModel.build(screens, values[1])).is_empty()
	var retained: Dictionary = values[1].duplicate(true)
	retained.campaign.settings.seed = "ee".repeat(8)
	retained.erase("digest")
	retained["digest"] = ReturnData.digest(retained)
	assert_dict(ReplayCampaignModel.build(values[0], retained)).is_empty()

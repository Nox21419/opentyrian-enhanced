## Inherits result fixtures and Game/save mutation sentinels.
extends "res://test/network_campaign_cursor_test.gd"

const Checkpoint := preload("res://scripts/network_campaign_checkpoint.gd")


func _checkpoint_source(ep := 1, section := 40) -> Array:
	var config := _config(ep)
	var record := _record(config, {"bonus_level": true, "next_level": section}, [-1, -9223372036854775807 - 1])
	var cursor := Cursor.new(Game.data_dir)
	assert_bool(cursor.begin(config)).is_true()
	var proposal := cursor.completed(record)
	return [cursor, config, record, {"initial_episode": 1, "repeated": true}, proposal.digest]


func _capture(owner: RefCounted, source: Array) -> bool:
	return owner.capture(source[0], source[1], source[2], source[3], source[4])


func test_native_optional_shops_preserve_both_players_and_exact_cash() -> void:
	for route in [[1, 40], [4, 38], [4, 39], [4, 44], [4, 48]]:
		var source := _checkpoint_source(route[0], route[1])
		var owner := Checkpoint.new()
		assert_bool(_capture(owner, source)).is_true()
		var saved := owner.descriptor()
		assert_dict(saved).is_not_empty()
		if saved.is_empty():
			return
		assert_array(saved.cash).is_equal(["ffffffffffffffff", "8000000000000000"])
		assert_dict(saved.stats).is_equal(source[2].stats)
		assert_dict(saved.configuration).is_equal(source[1])
		assert_dict(saved.history).is_equal(source[3])
		assert_int(saved.restore_section).is_equal(source[0].completed(source[2]).script.save_level)
		assert_int(saved.difficulty).is_equal(source[0].completed(source[2]).network_difficulty)
		assert_bool(saved.applied).is_false()
		assert_bool(_capture(owner, source)).is_true()
		assert_dict(owner.descriptor()).is_equal(saved)


func test_checkpoint_copies_are_isolated_and_conflicting_history_poisoned() -> void:
	var source := _checkpoint_source()
	var owner := Checkpoint.new()
	assert_bool(_capture(owner, source)).is_true()
	var saved := owner.descriptor()
	var digest: String = saved.digest
	saved.stats.loadout2[4] = 99
	saved.configuration.loadout1[0] = 99
	saved.history.repeated = false
	saved.script.save_level = 1
	assert_str(owner.descriptor().digest).is_equal(digest)
	assert_int(owner.descriptor().stats.loadout2[4]).is_equal(source[2].stats.loadout2[4])
	source[3].repeated = false
	assert_bool(_capture(owner, source)).is_false()
	assert_str(owner.error).is_equal("conflicting_checkpoint")
	assert_dict(owner.descriptor()).is_empty()
	assert_bool(_capture(owner, _checkpoint_source())).is_false()


func test_changed_agreement_configuration_and_result_are_rejected() -> void:
	for change in ["digest", "episode", "settings", "result", "history", "section"]:
		var source := _checkpoint_source()
		match change:
			"digest":
				source[4] = "ee".repeat(32)
			"episode":
				source[1].episode = 2
			"settings":
				source[1].seed = "1234567890abcdef"
			"result":
				source[2].stats.cash2 = 0
			"history":
				source[3].initial_episode = 0
			"section":
				source[2].stats.next_level = 44
		var owner := Checkpoint.new()
		assert_bool(_capture(owner, source)).is_false()
		assert_dict(owner.descriptor()).is_empty()


func test_ordinary_shops_and_executed_mini_games_do_not_grant_checkpoint_ownership() -> void:
	for route in [[1, 1], [1, 41], [4, 40], [4, 45]]:
		var source := _checkpoint_source(route[0], route[1])
		var owner := Checkpoint.new()
		assert_bool(_capture(owner, source)).is_false()
		assert_dict(owner.descriptor()).is_empty()


func test_source_aliases_randomness_and_changed_parent_cannot_change_a_checkpoint() -> void:
	var source := _checkpoint_source()
	var owner := Checkpoint.new()
	seed(7183)
	var expected := randi()
	seed(7183)
	assert_bool(_capture(owner, source)).is_true()
	assert_int(randi()).is_equal(expected)
	var saved := owner.descriptor()
	source[2].stats.loadout[0] = 99
	source[2].stats.carry[0] = 99
	source[1].loadout2[0] = 99
	source[3].initial_episode = 2
	assert_dict(owner.descriptor()).is_equal(saved)
	assert_bool(_capture(owner, _checkpoint_source(4, 44))).is_false()
	assert_str(owner.error).is_equal("conflicting_checkpoint")
	assert_dict(owner.descriptor()).is_empty()


func test_malformed_autosave_effects_are_rejected_even_with_local_hashes() -> void:
	for change in ["save_level", "section", "autosave", "mini_game"]:
		var config := _config()
		var record := _record(config)
		var cursor := Cursor.new(Game.data_dir)
		assert_bool(cursor.begin(config)).is_true()
		var oracle: RefCounted = ClassDB.instantiate("TyrianCampaign")
		oracle.load(Game.data_dir)
		var reader := ScriptReader.new()
		reader.response = oracle.run_script(1, 40, 2, 11, true, 0, true, 0)
		match change:
			"save_level", "section":
				reader.response[change] = 0
			"autosave":
				reader.response.autosave = 1
			"mini_game":
				reader.response["mini_game"] = {"modes": [0]}
		cursor.set("_campaign", reader)
		var proposal := cursor.completed(record)
		assert_dict(proposal).is_not_empty()
		if proposal.is_empty():
			assert_str(cursor.error).is_empty()
			return
		var owner := Checkpoint.new()
		(
			assert_bool(
				owner.capture(cursor, config, record, {"initial_episode": 1, "repeated": false}, proposal.digest)
			)
			. is_false()
		)
		assert_dict(owner.descriptor()).is_empty()

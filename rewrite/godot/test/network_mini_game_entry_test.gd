## Inherits native checkpoint fixtures and Game/save mutation sentinels.
extends "res://test/network_campaign_checkpoint_test.gd"

const Entry := preload("res://scripts/network_mini_game_entry.gd")


func _entry_source(ep: int, shop: int) -> Array:
	var source := _checkpoint_source(ep, shop)
	var checkpoint := Checkpoint.new()
	assert_bool(_capture(checkpoint, source)).is_true()
	return [source[0], checkpoint, checkpoint.descriptor().digest]


func test_native_three_mini_games_keep_exact_modes_loadouts_and_checkpoint_identity() -> void:
	var oracle: RefCounted = ClassDB.instantiate("TyrianCampaign")
	oracle.load(Game.data_dir)
	for route in [[1, 40, 41, 1], [4, 44, 45, 1], [4, 39, 40, 0]]:
		var source := _entry_source(route[0], route[1])
		var owner := Entry.new()
		assert_bool(owner.capture(source[0], source[1], source[2], route[2])).is_true()
		var entry := owner.descriptor()
		assert_dict(entry).is_not_empty()
		if entry.is_empty():
			return
		var saved: Dictionary = source[1].descriptor()
		var expected: Dictionary = oracle.run_script(route[0], route[2], 2, saved.stats.loadout[0], true, 0, true, 0)
		assert_dict(entry.script).is_equal(expected)
		assert_str(entry.checkpoint).is_equal(source[2])
		assert_str(entry.source_proposal).is_equal(saved.source_proposal)
		assert_bool(entry.held).is_true()
		assert_int(entry.script.mini_game.modes[0]).is_equal(0)
		assert_int(entry.script.mini_game.modes[1]).is_equal(route[3])
		assert_int(entry.script.mini_game.loadout[10]).is_equal(0)
		assert_int(entry.script.mini_game.loadout2.size()).is_equal(10 if route[3] else 0)
		assert_bool(owner.capture(source[0], source[1], source[2], route[2])).is_true()
		assert_dict(owner.descriptor()).is_equal(entry)


func test_skip_destinations_and_arbitrary_sections_are_not_mini_game_entries() -> void:
	for route in [[1, 40, 26], [4, 44, 42], [4, 39, 42], [1, 40, 45], [4, 39, 45]]:
		var source := _entry_source(route[0], route[1])
		var owner := Entry.new()
		assert_bool(owner.capture(source[0], source[1], source[2], route[2])).is_false()
		assert_dict(owner.descriptor()).is_empty()
		assert_str(source[0].error).is_empty()


func test_wrong_checkpoint_cursor_and_changed_parent_are_rejected() -> void:
	var first := _entry_source(1, 40)
	var other := _entry_source(4, 44)
	assert_bool(Entry.new().capture(first[0], first[1], "ee".repeat(32), 41)).is_false()
	assert_bool(Entry.new().capture(other[0], first[1], first[2], 45)).is_false()
	var owner := Entry.new()
	assert_bool(owner.capture(first[0], first[1], first[2], 41)).is_true()
	assert_bool(owner.capture(other[0], other[1], other[2], 45)).is_false()
	assert_str(owner.error).is_equal("conflicting_mini_game_entry")
	assert_dict(owner.descriptor()).is_empty()
	assert_bool(owner.capture(first[0], first[1], first[2], 41)).is_false()


func test_entry_copies_and_lookup_leave_checkpoint_rng_and_arcade_choice_unchanged() -> void:
	var source := _entry_source(1, 40)
	var saved: Dictionary = source[1].descriptor()
	var arcade: Dictionary = source[0].preview_arcade_start(saved.source_proposal)
	assert_int(arcade.next_section).is_equal(26)
	seed(82593)
	var expected := randi()
	seed(82593)
	var owner := Entry.new()
	assert_bool(owner.capture(source[0], source[1], source[2], 41)).is_true()
	assert_int(randi()).is_equal(expected)
	var entry := owner.descriptor()
	var digest: String = entry.digest
	entry.script.mini_game.modes[0] = 1
	entry.script.mini_game.loadout[0] = 99
	assert_str(owner.descriptor().digest).is_equal(digest)
	assert_int(owner.descriptor().script.mini_game.modes[0]).is_equal(0)
	assert_dict(source[1].descriptor()).is_equal(saved)
	assert_dict(source[0].preview_arcade_start(saved.source_proposal)).is_equal(arcade)


func test_malformed_native_mini_game_payloads_are_held_out() -> void:
	var oracle: RefCounted = ClassDB.instantiate("TyrianCampaign")
	oracle.load(Game.data_dir)
	var original: Dictionary = oracle.run_script(1, 41, 2, 11, true, 0, true, 0)
	for change in ["mode", "companion", "primary", "difficulty", "cash", "autosave", "extra"]:
		var source := _entry_source(1, 40)
		var reader := ScriptReader.new()
		reader.response = original.duplicate(true)
		match change:
			"mode":
				reader.response.mini_game.modes[0] = 1
			"companion":
				reader.response.mini_game.loadout2 = PackedInt32Array()
			"primary":
				reader.response.mini_game.loadout = [1]
			"difficulty":
				reader.response.mini_game.initial_difficulty = true
			"cash":
				reader.response.mini_game.loadout[10] = 1
			"autosave":
				reader.response.autosave = 1
			"extra":
				reader.response.mini_game.extra = 1
		source[0].set("_campaign", reader)
		var owner := Entry.new()
		assert_bool(owner.capture(source[0], source[1], source[2], 41)).is_false()
		assert_dict(owner.descriptor()).is_empty()


func test_destination_lookup_rejects_invalid_maps_and_retains_earned_context() -> void:
	for map in [PackedInt32Array([5]), PackedInt32Array([5, 0]), PackedInt32Array(), [5, 41]]:
		var config := _config()
		var record := _record(config)
		var cursor := Cursor.new(Game.data_dir)
		assert_bool(cursor.begin(config)).is_true()
		var oracle: RefCounted = ClassDB.instantiate("TyrianCampaign")
		oracle.load(Game.data_dir)
		var reader := ScriptReader.new()
		reader.response = oracle.run_script(1, 40, 2, 11, true, 0, true, 0)
		reader.response.map = map
		cursor.set("_campaign", reader)
		var proposal := cursor.completed(record)
		assert_dict(proposal).is_not_empty()
		if proposal.is_empty():
			return
		assert_dict(cursor.preview_shop_destination(proposal.digest, 41)).is_empty()
	var source := _entry_source(1, 40)
	var saved: Dictionary = source[1].descriptor()
	var reader := ScriptReader.new()
	reader.response = {"stop": "level"}
	source[0].set("_campaign", reader)
	assert_dict(source[0].preview_shop_destination(saved.source_proposal, 41)).is_equal(reader.response)
	assert_array(reader.calls[0]).is_equal(
		[
			1,
			41,
			saved.initial_difficulty,
			saved.stats.loadout[0],
			saved.stats.all_players_alive,
			saved.stats.cube_max,
			true,
			0
		]
	)

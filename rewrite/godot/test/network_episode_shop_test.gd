## Original Start data derivation, not remote choice agreement/adoption authority.
extends "res://test/network_episode_entry_test.gd"

const Shop := preload("res://scripts/network_episode_shop.gd")


class ShopReader:
	extends RefCounted
	var calls := []
	var response := {
		"stop": "level",
		"lvl_file_num": 1,
		"next_level": 2,
		"bonus": false,
		"normal_bonus": false,
		"screens": [],
		"autosave": false
	}

	func run_script(
		episode: int, section: int, difficulty: int, ship: int, alive: bool, cubes: int, two: bool, timed: int
	) -> Dictionary:
		calls.append([episode, section, difficulty, ship, alive, cubes, two, timed])
		return response.duplicate(true)


func _shop_source(map := PackedInt32Array(), screens := []) -> Array:
	var source := _change_stats(_change_stats(_wrap_source(), "all_players_alive", false), "cube_max", 255)
	var parser := ScriptFixture.new()
	parser.response = {
		"stop": "shop", "section": 12, "map": map.duplicate(), "screens": screens.duplicate(true), "autosave": false
	}
	var plan := NextEpisode.new(Game.data_dir, parser).build(
		source[0], source[1], source[2], source[3], _reward_for(source), "1234567890abcdef"
	)
	var announcement := _announcement_receipt(plan)
	var route := Entry.derive(plan, announcement)
	if route.stage == "story":
		var receipt := StoryData.receipt(route.story, StoryData.final_context(plan.entry, route.story.context))
		route = Entry.derive(plan, announcement, receipt)
	return [source, plan, route]


func test_original_section_or_last_map_choice_uses_reward_and_debrief_without_readjustment() -> void:
	for map in [PackedInt32Array(), PackedInt32Array([1, 7, 2, 19])]:
		var owned := _shop_source(map)
		var reader := ShopReader.new()
		var builder := Shop.new("", reader)
		var choice := builder.build(owned[1], owned[2], owned[0][1])
		assert_dict(choice).is_not_empty()
		assert_bool(builder.valid(choice, owned[1], owned[2], owned[0][1])).is_true()
		assert_array(reader.calls[0]).is_equal(
			[
				owned[1].settings.episode,
				13 if map.is_empty() else 19,
				owned[1].settings.initial_difficulty,
				2,
				false,
				255,
				true,
				0
			]
		)
		assert_int(choice.settings.loadout1[4]).is_equal(1)
		assert_str(choice.settings.seed).is_equal(owned[1].settings.seed)
		assert_dict(choice.settings).is_equal(owned[1].settings)
		assert_dict(choice.history).is_equal(owned[1].history)
		assert_array(Array(choice.carry)).is_equal(Array(owned[1].carry))
		assert_dict(choice.entry).is_equal(owned[1].entry)
		choice.settings.loadout1[4] = 99
		assert_int(builder.build(owned[1], owned[2], owned[0][1]).settings.loadout1[4]).is_equal(1)


func test_native_shop_ledgers_match_native_start_scripts_for_all_target_episodes() -> void:
	var oracle: RefCounted = ClassDB.instantiate("TyrianCampaign")
	oracle.load(Game.data_dir)
	for episode in range(1, 6):
		var source := _ending_context(episode)
		var plan := NextEpisode.new(Game.data_dir).build(
			source[0], source[1], source[2], source[3], _reward_for(source), "1234567890abcdef"
		)
		var entry := {}
		# Controlled native-shop ledger: not a claim that section 1 is this shop.
		for section in range(1, 256):
			entry = oracle.run_script(
				plan.settings.episode,
				section,
				plan.settings.initial_difficulty,
				plan.settings.loadout1[0],
				source[1].stats.all_players_alive,
				source[1].stats.cube_max,
				true,
				0
			)
			if entry.get("stop") == "shop":
				break
		assert_str(entry.get("stop", "")).is_equal("shop")
		plan.entry = entry.duplicate(true)
		plan.kind = "shop"
		plan = _sealed(plan)
		var announcement := _announcement_receipt(plan)
		var route := Entry.derive(plan, announcement)
		if route.stage == "story":
			var receipt := StoryData.receipt(route.story, StoryData.final_context(entry, route.story.context))
			route = Entry.derive(plan, announcement, receipt)
		assert_str(route.stage).is_equal("shop")
		var choice := Shop.new(Game.data_dir).build(plan, route, source[1])
		assert_dict(choice).is_not_empty()
		var map: PackedInt32Array = entry.get("map", PackedInt32Array())
		var section: int = entry.section + 1 if map.is_empty() else map[-1]
		assert_dict(choice.script).is_equal(
			oracle.run_script(
				plan.settings.episode,
				section,
				plan.settings.initial_difficulty,
				plan.settings.loadout1[0],
				source[1].stats.all_players_alive,
				source[1].stats.cube_max,
				true,
				0
			)
		)


func test_source_record_ledger_and_map_mutations_fail_independent_validation() -> void:
	var owned := _shop_source()
	var builder := Shop.new("", ShopReader.new())
	var choice := builder.build(owned[1], owned[2], owned[0][1])
	choice.settings.difficulty += 1
	choice = _sealed(choice)
	assert_bool(builder.valid(choice, owned[1], owned[2], owned[0][1])).is_false()
	for field in ["source", "settings", "stage"]:
		var route: Dictionary = owned[2].duplicate(true)
		if field == "settings":
			route.settings.loadout1[0] = 99
		else:
			route[field] = "ff".repeat(32) if field == "source" else "story"
		route = _sealed(route)
		assert_dict(builder.build(owned[1], route, owned[0][1])).is_empty()
	var record: Dictionary = owned[0][1].duplicate(true)
	record.stats.cube_max = 0
	record = _sealed(record)
	assert_dict(builder.build(owned[1], owned[2], record)).is_empty()
	for map in [PackedInt32Array([1]), PackedInt32Array([1, 0]), PackedInt32Array([1, 65536])]:
		owned = _shop_source(map)
		assert_dict(builder.build(owned[1], owned[2], owned[0][1])).is_empty()


func test_both_story_sources_are_required_before_independent_native_preparation() -> void:
	var owned := _shop_source(PackedInt32Array([1, 7]), [{"directive": "]M 25[", "text": PackedStringArray()}])
	var reader := ShopReader.new()
	reader.response.screens = [{"directive": "]W  00[", "text": PackedStringArray(["AFTER SHOP"])}]
	var choice := Shop.new("", reader).build(owned[1], owned[2], owned[0][1])
	assert_dict(Shop.level_request(choice, owned[2])).is_empty()
	var descriptor := StoryData.prepare(choice.script, choice.digest, {}, "")
	var receipt := StoryData.receipt(descriptor, StoryData.final_context(choice.script, descriptor.context))
	var request := Shop.level_request(choice, owned[2], receipt)
	assert_bool(Next.valid_request(request)).is_true()
	assert_str(request.story_receipts.entry.source).is_equal(owned[1].digest)
	assert_str(request.story_receipts.script.source).is_equal(choice.digest)
	var wrong := StoryData.prepare(choice.script, owned[1].digest, {}, "")
	assert_dict(Shop.level_request(choice, owned[2], StoryData.receipt(wrong, wrong.context))).is_empty()
	var native: Node = ClassDB.instantiate("TyrianSim")
	_nodes.append(native)
	Mods.attach(native)
	(
		assert_bool(
			native.prepare_network_continuation(
				Game.data_dir, request.configuration, request.carry, request.bonus_level
			)
		)
		. is_true()
	)
	assert_int(native.tick()).is_equal(0)
	assert_int(native.player_dict(0).cash).is_equal(-1)
	assert_int(native.player_dict(1).cash).is_equal(-9223372036854775807 - 1)
	assert_array(Array(native.campaign_carry())).is_equal(Array(owned[1].carry))
	assert_array(Array(native.level_stats().loadout.slice(0, 10))).is_equal(owned[1].settings.loadout1)


func test_pending_effects_and_non_level_stops_are_retained_without_loading() -> void:
	var owned := _shop_source()
	for mode in ["autosave", "mini_game", "map", "songs", "shop", "episode_end", "title", "eof"]:
		var reader := ShopReader.new()
		if mode in ["shop", "episode_end", "title", "eof"]:
			reader.response.stop = mode
		elif mode == "map":
			reader.response[mode] = PackedInt32Array([1, 7])
		elif mode == "songs":
			reader.response[mode] = PackedInt32Array([25])
		else:
			reader.response[mode] = true
		var choice := Shop.new("", reader).build(owned[1], owned[2], owned[0][1])
		assert_dict(choice).is_not_empty()
		assert_dict(choice.script).is_equal(reader.response)
		assert_dict(Shop.level_request(choice, owned[2])).is_empty()

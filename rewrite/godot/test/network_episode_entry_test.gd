extends "res://test/network_next_episode_test.gd"

const Entry := preload("res://scripts/network_episode_entry.gd")
const Announcement := preload("res://scripts/network_episode_announcement.gd")


func _entry_plan(parser: RefCounted = null) -> Dictionary:
	var source := _wrap_source()
	return NextEpisode.new(Game.data_dir, parser).build(
		source[0], source[1], source[2], source[3], _reward_for(source), "1234567890abcdef"
	)


func _announcement_receipt(plan: Dictionary) -> Dictionary:
	var descriptor := Announcement.build(plan)
	return StoryData.receipt(descriptor, StoryData.final_context(descriptor.script, descriptor.context))


func _sealed(plan: Dictionary) -> Dictionary:
	var result := plan.duplicate(true)
	result.erase("digest")
	result["digest"] = StoryData.digest(result)
	return result


func test_all_native_entries_retain_full_script_settings_history_and_carry() -> void:
	var builder := NextEpisode.new(Game.data_dir)
	for episode in range(1, 6):
		var source := _ending_context(episode)
		var plan := builder.build(source[0], source[1], source[2], source[3], _reward_for(source), "1234567890abcdef")
		var receipt := _announcement_receipt(plan)
		var route := Entry.derive(plan, receipt)
		assert_dict(route).is_not_empty()
		assert_bool(Entry.valid(route, plan, receipt)).is_true()
		assert_dict(route.script).is_equal(plan.entry)
		assert_dict(route.settings).is_equal(plan.settings)
		assert_dict(route.history).is_equal(plan.history)
		assert_array(Array(route.carry)).is_equal(Array(plan.carry))
		if route.stage != "level":
			assert_dict(route.request).is_empty()
		var original := route.duplicate(true)
		route.settings.loadout1[4] = 99
		route.carry[0] = 99
		assert_dict(Entry.derive(plan, receipt)).is_equal(original)


func test_exact_announcement_receipt_and_source_are_required() -> void:
	var plan := _entry_plan(ScriptFixture.new())
	var receipt := _announcement_receipt(plan)
	assert_dict(Entry.derive(plan, {})).is_empty()
	for field in ["source", "presentation", "digest", "context", "extra"]:
		var changed := receipt.duplicate(true)
		changed[field] = {"warning_red": true, "use_last_bank": false} if field == "context" else "ff".repeat(32)
		assert_dict(Entry.derive(plan, changed)).is_empty()
	var changed := plan.duplicate(true)
	changed.settings.seed = "ffffffffffffffff"
	assert_dict(Entry.derive(changed, receipt)).is_empty()
	changed = _sealed(changed)
	assert_dict(Entry.derive(changed, receipt)).is_empty()
	var route := Entry.derive(plan, receipt)
	route.stage = "shop"
	assert_bool(Entry.valid(route, plan, receipt)).is_false()


func test_story_receipt_is_bound_to_context_background_and_exact_original_pages() -> void:
	var parser := ScriptFixture.new()
	parser.response.screens = [{"directive": "]W 10[", "text": PackedStringArray(["ORIGINAL ENTRY WARNING"])}]
	var plan := _entry_plan(parser)
	var announce := _announcement_receipt(plan)
	var context := {"warning_red": true, "use_last_bank": false}
	var background := "ab".repeat(32)
	var route := Entry.derive(plan, announce, {}, context, background)
	assert_str(route.stage).is_equal("story")
	assert_dict(route.request).is_empty()
	var receipt := StoryData.receipt(route.story, StoryData.final_context(plan.entry, route.story.context))
	var complete := Entry.derive(plan, announce, receipt, context, background)
	assert_str(complete.stage).is_equal("level")
	assert_bool(Next.valid_request(complete.request)).is_true()
	assert_dict(Entry.derive(plan, announce, receipt, {}, background)).is_empty()
	assert_dict(Entry.derive(plan, announce, receipt, context, "ff".repeat(32))).is_empty()
	var with_map := plan.duplicate(true)
	with_map.entry["map"] = PackedInt32Array([1, 7])
	with_map = _sealed(with_map)
	var pending := Entry.derive(with_map, _announcement_receipt(with_map), {}, context, background)
	var mapped_receipt := StoryData.receipt(
		pending.story, StoryData.final_context(with_map.entry, pending.story.context)
	)
	var held := Entry.derive(with_map, _announcement_receipt(with_map), mapped_receipt, context, background)
	assert_str(held.stage).is_equal("blocked")
	assert_str(held.reason).is_equal("unapplied_map")
	assert_dict(held.script).is_equal(with_map.entry)
	assert_dict(held.story_receipt).is_equal(mapped_receipt)
	assert_dict(held.request).is_empty()
	plan.entry.screens[0].text = PackedStringArray(["CHANGED"])
	plan = _sealed(plan)
	assert_dict(Entry.derive(plan, _announcement_receipt(plan), receipt, context, background)).is_empty()


func test_shop_and_unaccounted_effects_never_project_a_default_level() -> void:
	var parser := ScriptFixture.new()
	parser.response = {
		"stop": "shop",
		"screens": [{"directive": "]M 25[", "text": PackedStringArray()}],
		"songs": PackedInt32Array([25]),
		"map": PackedInt32Array([1, 7]),
		"autosave": false
	}
	var plan := _entry_plan(parser)
	var announce := _announcement_receipt(plan)
	var route := Entry.derive(plan, announce)
	assert_str(route.stage).is_equal("story")
	var receipt := StoryData.receipt(route.story, StoryData.final_context(plan.entry, route.story.context))
	route = Entry.derive(plan, announce, receipt)
	assert_str(route.stage).is_equal("shop")
	assert_dict(route.request).is_empty()
	assert_dict(route.script).is_equal(parser.response.merged({"start_section": 1}))
	for reason in ["autosave", "mini_game", "unsupported_story", "unplayed_songs", "unapplied_map"]:
		plan = _entry_plan(ScriptFixture.new())
		match reason:
			"autosave":
				plan.entry.autosave = true
			"mini_game":
				plan.entry["mini_game"] = {}
			"unsupported_story":
				plan.entry.screens = [{"directive": "]Z", "text": PackedStringArray()}]
			"unplayed_songs":
				plan.entry["songs"] = PackedInt32Array([25])
			"unapplied_map":
				plan.entry["map"] = PackedInt32Array([1, 7])
		plan = _sealed(plan)
		route = Entry.derive(plan, _announcement_receipt(plan))
		assert_str(route.stage).is_equal("blocked")
		assert_str(route.reason).is_equal(reason)
		assert_dict(route.script).is_equal(plan.entry)
		assert_dict(route.request).is_empty()
	plan.entry["map"] = "invalid"
	plan = _sealed(plan)
	assert_dict(Entry.derive(plan, _announcement_receipt(plan))).is_empty()


func test_effect_free_request_prepares_native_with_exact_rewarded_cash_equipment_and_carry() -> void:
	var plan := _entry_plan(ScriptFixture.new())
	var route := Entry.derive(plan, _announcement_receipt(plan))
	assert_str(route.stage).is_equal("level")
	assert_bool(Next.valid_request(route.request)).is_true()
	var native: Node = ClassDB.instantiate("TyrianSim")
	_nodes.append(native)
	Mods.attach(native)
	(
		assert_bool(
			native.prepare_network_continuation(
				Game.data_dir, route.request.configuration, route.request.carry, route.request.bonus_level
			)
		)
		. is_true()
	)
	assert_int(native.tick()).is_equal(0)
	assert_int(native.player_dict(0).cash).is_equal(-1)
	assert_int(native.player_dict(1).cash).is_equal(-9223372036854775807 - 1)
	assert_array(Array(native.campaign_carry())).is_equal(Array(plan.carry))
	assert_array(Array(native.level_stats().loadout.slice(0, 10))).is_equal(plan.settings.loadout1)
	assert_array(Array(native.level_stats().loadout2.slice(0, 10))).is_equal(plan.settings.loadout2)
	assert_dict(Entry.derive(plan, _announcement_receipt(plan), {"extra": true})).is_empty()

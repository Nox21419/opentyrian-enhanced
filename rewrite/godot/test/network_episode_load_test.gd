## Detached load intent with native campaign data; no live adoption permission.
extends "res://test/network_episode_shop_test.gd"

const Load := preload("res://scripts/network_episode_load.gd")


func test_direct_manifest_preserves_history_request_and_native_tick_zero() -> void:
	var source := _wrap_source()
	var plan := _entry_plan(ScriptFixture.new())
	var entry := Entry.derive(plan, _announcement_receipt(plan))
	assert_str(entry.stage).is_equal("level")
	var manifest := Load.build(plan, entry, {}, entry.request, source[3], source[1])
	assert_dict(manifest).is_not_empty()
	assert_dict(manifest.previous_history).is_equal(source[3])
	assert_bool(manifest.history.repeated).is_true()
	assert_bool(source[3].repeated).is_false()
	assert_bool(manifest.reset_episode_observer).is_true()
	assert_str(manifest.source_core).is_equal(source[1].core)
	var native: Node = ClassDB.instantiate("TyrianSim")
	_nodes.append(native)
	Mods.attach(native)
	var request: Dictionary = manifest.request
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
	manifest.request.configuration.loadout1[4] = 99
	manifest.history.initial_episode = 5
	assert_dict(Load.build(plan, entry, {}, entry.request, source[3], source[1]).request).is_equal(entry.request)
	assert_dict(plan.previous_history).is_equal(source[3])


func test_shop_manifest_requires_explicit_choice_and_exact_story_receipts() -> void:
	var owned := _shop_source(
		PackedInt32Array([1, 7]), [{"directive": "]W  00[", "text": PackedStringArray(["BEFORE"])}]
	)
	var parser := ShopReader.new()
	parser.response.screens = [{"directive": "]W  10[", "text": PackedStringArray(["AFTER"])}]
	var choice := Shop.new("", parser).build(owned[1], owned[2], owned[0][1])
	var descriptor := StoryData.prepare(
		choice.script, choice.digest, {"warning_red": false, "use_last_bank": false}, ""
	)
	var receipt := StoryData.receipt(descriptor, StoryData.final_context(choice.script, descriptor.context))
	var request := Shop.level_request(choice, owned[2], receipt)
	assert_dict(request).is_not_empty()
	assert_dict(Load.build(owned[1], owned[2], {}, request, owned[0][3], owned[0][1])).is_empty()
	var manifest := Load.build(owned[1], owned[2], choice, request, owned[0][3], owned[0][1])
	assert_dict(manifest).is_not_empty()
	assert_str(manifest.source_choice).is_equal(choice.digest)
	assert_str(manifest.request.story_receipts.entry.source).is_equal(owned[1].digest)
	assert_str(manifest.request.story_receipts.script.source).is_equal(choice.digest)
	request.story_receipts.erase("script")
	request = _sealed(request)
	assert_dict(Load.build(owned[1], owned[2], choice, request, owned[0][3], owned[0][1])).is_empty()


func test_manifest_rejects_changed_history_sources_and_pending_effects() -> void:
	var source := _wrap_source()
	var plan := _entry_plan(ScriptFixture.new())
	var entry := Entry.derive(plan, _announcement_receipt(plan))
	for field in ["previous_history", "history", "source_result", "source_configuration", "carry", "settings"]:
		var changed := plan.duplicate(true)
		match field:
			"previous_history", "history":
				changed[field].initial_episode = 1
			"carry":
				changed.carry[0] += 1
			"settings":
				changed.settings.cash1 = "0000000000000001"
			_:
				changed[field] = "ff".repeat(32)
		changed = _sealed(changed)
		assert_dict(Load.build(changed, entry, {}, entry.request, source[3], source[1])).is_empty()
	var pending := entry.duplicate(true)
	pending.stage = "story"
	pending = _sealed(pending)
	assert_dict(Load.build(plan, pending, {}, entry.request, source[3], source[1])).is_empty()
	assert_dict(Load.build(plan, entry, {}, entry.request, {"initial_episode": 5}, source[1])).is_empty()
	assert_dict(Load.build(plan, entry, {}, entry.request, source[3], {})).is_empty()

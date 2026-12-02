extends "res://test/network_episode_entry_test.gd"

const Shop := preload("res://scripts/network_episode_shop.gd")
const ShopFixture := preload("res://test/network_episode_shop_test.gd")


func test_music_accounting_uses_renderer_zero_based_prefixes_and_exact_sequence() -> void:
	var script := {
		"screens":
		[
			{"directive": "]M 025[", "text": PackedStringArray()},
			{"directive": "]M 000[", "text": PackedStringArray()},
			{"directive": "]M -1tail", "text": PackedStringArray()}
		],
		"songs": PackedInt32Array([24, -1, -2])
	}
	assert_bool(Entry._music_accounted(script)).is_true()
	for wrong in [
		PackedInt32Array([25, 0, -1]), PackedInt32Array([-2, -1, 24]), PackedInt32Array([24]), PackedInt32Array()
	]:
		script.songs = wrong
		assert_bool(Entry._music_accounted(script)).is_false()


func test_native_music_bearing_shop_results_keep_receipts_and_can_project_level_requests() -> void:
	var native: RefCounted = ClassDB.instantiate("TyrianCampaign")
	native.load(Game.data_dir)
	var covered := 0
	for pair in [[1, 11], [2, 20], [4, 23]]:
		var script: Dictionary = native.run_script(pair[0], pair[1], 2, 11, true, 0, true, 0)
		assert_str(script.stop).is_equal("shop")
		assert_bool(script.songs.is_empty()).is_false()
		assert_bool(Entry._music_accounted(script)).is_true()
		# Explicit target-entry contract fixture, not a claim section 1 starts here.
		var plan := _entry_plan(ScriptFixture.new())
		plan.entry = script.duplicate(true)
		plan.kind = "shop"
		plan = _sealed(plan)
		var route := Entry.derive(plan, _announcement_receipt(plan))
		assert_str(route.stage).is_equal("story")
		var receipt := StoryData.receipt(route.story, StoryData.final_context(script, route.story.context))
		route = Entry.derive(plan, _announcement_receipt(plan), receipt)
		assert_str(route.stage).is_equal("shop")
		assert_dict(route.story_receipt).is_equal(receipt)
		var choice := Shop.new("", ShopFixture.ShopReader.new()).build(plan, route, _wrap_source()[1])
		assert_dict(choice).is_not_empty()
		assert_bool(Next.valid_request(Shop.level_request(choice, route))).is_true()
		covered += 1
	assert_int(covered).is_equal(3)

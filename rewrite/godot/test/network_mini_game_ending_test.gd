## Controlled route/terminal fixtures; never a synthetic ordinary completion.
extends "res://test/network_mini_game_campaign_test.gd"

const RestoredEnding := preload("res://scripts/network_mini_game_ending.gd")
const RestoredShop := preload("res://scripts/network_mini_game_shop.gd")
const Hint := preload("res://scripts/network_episode_hint.gd")
const Score := preload("res://scripts/network_episode_score.gd")
const EndingWire := preload("res://scripts/network_mini_game_ending_protocol.gd")
const OtherStoryWire := preload("res://scripts/network_entry_story_protocol.gd")
const InputWire := preload("res://scripts/network_protocol.gd")
const EndingPages := preload("res://scripts/network_story_pages.gd")


func _ending_fixture(post_shop := false) -> Array:
	var source := _restore_source(1, 40, 41, false) if post_shop else _restore_source()
	var route := _return_route(source)
	var state := CampaignState.build(route, source[0])
	var start := {}
	if post_shop:
		var menu := RestoredShop.menu(state)
		var choice := RestoredShop.new(Game.data_dir).start(state, menu)
		var receipt := {
			"session": route.descriptor().comparison.session,
			"epoch": state.input_epoch,
			"decision": 1,
			"tick": route.descriptor().policy.terminal.tick,
			"manifest": choice.digest,
			"diagnostic": menu.digest,
			"held": true
		}
		receipt["digest"] = ReturnData.digest(receipt)
		start = {"choice": choice, "agreement": receipt, "held": true}
		start["digest"] = ReturnData.digest(start)
	return [source, route, state, start]


func _ending_plan(parts: Array) -> Dictionary:
	return RestoredEnding.new(Game.data_dir).build(parts[2], parts[1], parts[0][0], parts[3])


func test_direct_and_post_shop_endings_keep_saved_cash_pages_music_and_unapplied_effects() -> void:
	for post_shop in [false, true]:
		var parts := _ending_fixture(post_shop)
		var plan := _ending_plan(parts)
		assert_dict(plan).is_not_empty()
		if plan.is_empty():
			return
		assert_array(plan.cash).is_equal(["ffffffffffffffff", "8000000000000000"])
		assert_dict(plan.settings).is_equal(parts[2].settings)
		assert_bool(plan.effects.applied).is_false()
		assert_bool(plan.source_choice.is_empty()).is_equal(not post_shop)
		var expected: Dictionary = parts[3].choice.script if post_shop else parts[2].script
		assert_dict(plan.script).is_equal(expected)
		seed(45123)
		var expected_random := randi()
		seed(45123)
		var script := RestoredEnding.presentation(plan)
		assert_int(randi()).is_equal(expected_random)
		assert_bool(Score.valid_script(script)).is_true()
		assert_array(script.episode_score.cash).is_equal(plan.cash)
		assert_int(script.screens.size()).is_equal(plan.script.screens.size() + 1)
		assert_array(script.screens.slice(0, -1)).is_equal(plan.script.screens)
		assert_array(Array(script.songs)).is_equal(Array(plan.script.songs))
		assert_str(Score.lines(script)[1]).is_equal("%s 9223372036854775808" % TyrianText.L("miscText_49"))
		var original := plan.duplicate(true)
		plan.cash[0] = "0000000000000000"
		plan.script.screens.clear()
		assert_dict(_ending_plan(parts)).is_equal(original)


func test_wrong_applied_state_and_rehashed_start_receipts_cannot_own_an_ending() -> void:
	var parts := _ending_fixture(true)
	for field in ["manifest", "diagnostic", "session", "epoch", "tick", "held"]:
		var changed: Array = parts.duplicate(true)
		changed[3] = parts[3].duplicate(true)
		var receipt: Dictionary = changed[3].agreement
		match field:
			"manifest", "diagnostic":
				receipt[field] = "ee".repeat(32)
			"session":
				receipt.session = "ee".repeat(16)
			"epoch":
				receipt.epoch = 4
			"tick":
				receipt.tick = 99
			"held":
				receipt.held = false
		receipt.erase("digest")
		receipt["digest"] = ReturnData.digest(receipt)
		changed[3].erase("digest")
		changed[3]["digest"] = ReturnData.digest(changed[3])
		assert_dict(_ending_plan(changed)).is_empty()
	var missing: Array = parts.duplicate()
	missing[3] = {}
	assert_dict(_ending_plan(missing)).is_empty()
	var modified: Array = parts.duplicate()
	modified[2] = parts[2].duplicate(true)
	modified[2].cash[0] = "0000000000000000"
	modified[2].erase("digest")
	modified[2]["digest"] = ReturnData.digest(modified[2])
	assert_dict(_ending_plan(modified)).is_empty()


func test_ending_wire_is_fixed_story_only_and_cannot_cross_domains() -> void:
	var message := {
		"kind": InputWire.Kind.STORY_READY,
		"session": "61".repeat(16),
		"epoch": 3,
		"player": 1,
		"tick": 47,
		"sequence": (1 << 16) + 1,
		"digest": "43".repeat(32)
	}
	var packet := EndingWire.encode(message)
	assert_int(packet.size()).is_equal(72)
	assert_dict(EndingWire.decode(packet, 1)).is_equal(message)
	assert_dict(EndingWire.decode(packet, 2)).is_empty()
	assert_dict(OtherStoryWire.decode(packet, 1)).is_empty()
	assert_dict(EndingWire.decode(OtherStoryWire.encode(message), 1)).is_empty()
	message.kind = InputWire.Kind.LEVEL_READY
	assert_bool(EndingWire.encode(message).is_empty()).is_true()


func test_wrong_ending_page_context_and_render_timeout_cannot_complete() -> void:
	var plan := _ending_plan(_ending_fixture())
	var descriptor := ReturnData.prepare(RestoredEnding.presentation(plan), plan.digest, {}, "43".repeat(32))
	for wrong_epoch in [false, true]:
		var flow := EndingPages.new()
		assert_bool(flow.configure(plan.session, 3, 1, 47, 1, descriptor)).is_true()
		assert_bool(flow.ready(1, ReturnData.page_digest(descriptor, 1), 0)).is_true()
		var message := {
			"kind": InputWire.Kind.STORY_READY,
			"session": plan.session,
			"epoch": 4 if wrong_epoch else 3,
			"player": 2,
			"tick": 47,
			"sequence": (1 << 16) + 1,
			"digest": ReturnData.page_digest(descriptor, 1) if wrong_epoch else "ee".repeat(32)
		}
		assert_bool(flow.receive(EndingWire.decode(EndingWire.encode(message), 2), 0)).is_false()
		assert_bool(flow.complete()).is_false()
	var expired := EndingPages.new()
	assert_bool(expired.configure(plan.session, 3, 1, 47, 1, descriptor)).is_true()
	assert_bool(expired.ready(1, ReturnData.page_digest(descriptor, 1), 0)).is_true()
	assert_bool(expired.poll(EndingPages.RENDER_TIMEOUT_MS)).is_false()
	assert_bool(expired.complete()).is_false()

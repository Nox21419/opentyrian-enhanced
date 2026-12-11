## Native route classification and actual ENet Start gate; prior campaign contracts controlled.
extends "res://test/network_mini_game_replay_episode_shop_agreement_test.gd"

const ReplayAfter := preload("res://scripts/network_mini_game_replay_episode_after_shop.gd")
const RestoredAfter := preload("res://scripts/network_mini_game_episode_after_shop.gd")


func _after_proof(parts: Array, choice: Dictionary) -> Dictionary:
	var value := {
		"domain": "replay_episode_shop_start_agreement",
		"source": parts[0].prerequisite.source.digest,
		"next_agreement": parts[0].agreement.digest,
		"entry": parts[2].digest,
		"candidate": choice.digest,
		"context": parts[0].agreement.context.duplicate(true),
		"held": true
	}
	value["digest"] = ReplayAfter.Data.digest(value)
	return value


func _after_value(parts: Array, receipt := {}, context := {}, background := "") -> Dictionary:
	var menu: Dictionary = parts[4].menu(parts[0], parts[1], parts[2])
	var choice: Dictionary = parts[4].start(parts[0], parts[1], parts[2], menu)
	return ReplayAfter.new(parts[4]).derive(
		parts[0], parts[1], parts[2], choice, _after_proof(parts, choice), receipt, context, background
	)


func test_native_post_start_route_preserves_saved_fields_map_policy_and_rng_without_request() -> void:
	for with_map in [false, true]:
		var contracts := _shop_contracts(with_map)
		var routes := []
		for parts in contracts:
			var original: Dictionary = parts[0].duplicate(true)
			seed(18214)
			var expected_rng := randi()
			seed(18214)
			var route := _after_value(parts)
			assert_int(randi()).is_equal(expected_rng)
			assert_dict(route).is_not_empty()
			if route.is_empty():
				return
			assert_str(route.domain).is_equal("replay_episode_after_shop")
			assert_bool(route.held).is_true()
			assert_dict(route.request).is_empty()
			for field in [
				"settings",
				"carry",
				"history",
				"source_script_inputs",
				"source_application",
				"effect_inputs",
				"campaign_checkpoint"
			]:
				assert_that(route[field]).is_equal(parts[0].plan[field])
			assert_array(route.cash).is_equal(parts[0].prerequisite.reward.cash)
			assert_array(Array(route.loadout)).is_equal(Array(parts[0].prerequisite.reward.loadout))
			assert_array(Array(route.loadout2)).is_equal(Array(parts[0].prerequisite.reward.loadout2))
			var inputs: Dictionary = route.script_inputs
			assert_int(inputs.section).is_equal(3 if with_map else 2)
			assert_dict(route.script).is_equal(
				parts[3].native.run_script(
					inputs.episode,
					inputs.section,
					inputs.initial_difficulty,
					inputs.ship,
					inputs.all_players_alive,
					inputs.cube_max,
					true,
					0
				)
			)
			assert_dict(parts[0]).is_equal(original)
			routes.append(route)
		assert_str(routes[0].source).is_equal(routes[1].source)
		assert_str(routes[0].local_entry).is_not_equal(routes[1].local_entry)
		assert_str(routes[0].start_agreement).is_not_equal(routes[1].start_agreement)


func test_post_start_story_requires_exact_detached_final_receipt_context_and_background() -> void:
	var parts: Array = _shop_contracts()[0]
	parts[3].forced = {
		"stop": "level",
		"screens": [{"directive": "]W  10[", "text": PackedStringArray(["AFTER SHOP"])}],
		"map": PackedInt32Array(),
		"songs": PackedInt32Array()
	}
	var context := {"warning_red": false, "use_last_bank": true}
	var background := "ab".repeat(32)
	var route := _after_value(parts, {}, context, background)
	assert_str(route.stage).is_equal("story")
	assert_str(route.story.background).is_equal(background)
	assert_bool(route.story.context.use_last_bank).is_false()
	var receipt := ReplayAfter.Data.receipt(
		route.story, ReplayAfter.Data.final_context(route.script, route.story.context)
	)
	var finished := _after_value(parts, receipt, context, background)
	assert_str(finished.stage).is_equal("level")
	assert_dict(finished.request).is_empty()
	assert_dict(_after_value(parts, receipt, context, "cd".repeat(32))).is_empty()
	assert_dict(_after_value(parts, receipt, {"warning_red": true, "use_last_bank": false}, background)).is_empty()
	receipt.context.warning_red = false
	assert_dict(_after_value(parts, receipt, context, background)).is_empty()


func test_post_start_blocks_effects_and_refuses_resealed_candidate_receipt_or_foreign_domain() -> void:
	var parts: Array = _shop_contracts()[0]
	var base := {"stop": "level", "screens": [], "map": PackedInt32Array(), "songs": PackedInt32Array()}
	for violation in [
		"unsupported_stop", "autosave", "unsupported_story", "unplayed_songs", "nested_shop", "unapplied_map"
	]:
		var script := base.duplicate(true)
		match violation:
			"unsupported_stop":
				script.stop = "episode_end"
			"autosave":
				script["autosave"] = true
			"unsupported_story":
				script.screens = [{"directive": "]X", "text": PackedStringArray()}]
			"unplayed_songs":
				script.songs = PackedInt32Array([1])
			"nested_shop":
				script.stop = "shop"
			"unapplied_map":
				script.map = PackedInt32Array([1, 2])
		parts[3].forced = script
		var route := _after_value(parts)
		assert_str(route.get("stage", "missing_" + violation)).is_equal("blocked")
		assert_str(route.get("reason", "missing_" + violation)).is_equal(violation)
		assert_dict(route.get("request", {"missing": true})).is_empty()
	parts[3].forced = base
	var menu: Dictionary = parts[4].menu(parts[0], parts[1], parts[2])
	var choice: Dictionary = parts[4].start(parts[0], parts[1], parts[2], menu)
	var agreement := _after_proof(parts, choice)
	var model := ReplayAfter.new(parts[4])
	assert_dict(model.derive(parts[0], parts[1], parts[2], choice, {})).is_empty()
	var changed := agreement.duplicate(true)
	changed.context.player = 3
	_reseal_score(changed)
	assert_dict(model.derive(parts[0], parts[1], parts[2], choice, changed)).is_empty()
	changed = choice.duplicate(true)
	changed.cash[0] = "0000000000000000"
	_reseal_score(changed)
	assert_dict(model.derive(parts[0], parts[1], parts[2], changed, agreement)).is_empty()
	assert_dict(RestoredAfter.derive(choice, parts[4]._shared_entry(parts[2]))).is_empty()
	parts[3].forced = {"stop": "level", "mini_game": "galaga", "screens": []}
	assert_dict(model.derive(parts[0], parts[1], parts[2], choice, agreement)).is_empty()
	assert_dict(ReplayAfter.new(null).derive(parts[0], parts[1], parts[2], choice, agreement)).is_empty()


func test_enet_backend_route_requires_matched_start_copies_and_revokes_native_source_and_stop() -> void:
	var peers := await _start_connections()
	for peer in peers:
		assert_dict(peer.replay_episode_after_shop()).is_empty()
	assert_bool(peers[0].propose_replay_episode_shop_start()).is_true()
	await _profile_wait(func(): return peers[1].replay_episode_shop_start_pending())
	assert_dict(peers[0].replay_episode_after_shop()).is_empty()
	assert_dict(peers[1].replay_episode_after_shop()).is_empty()
	assert_bool(peers[1].prepare_replay_episode_shop_start()).is_true()
	await _profile_wait(
		func():
			return (
				not peers[0].replay_episode_shop_start_result().is_empty()
				and not peers[1].replay_episode_shop_start_result().is_empty()
			)
	)
	for peer in peers:
		var route: Dictionary = peer.replay_episode_after_shop()
		assert_dict(route).is_not_empty()
		assert_bool(route.held).is_true()
		assert_dict(route.request).is_empty()
		route.settings.clear()
		assert_dict(peer.replay_episode_after_shop().settings).is_not_empty()
		assert_object(peer.simulation_for_view()).is_null()
		assert_int(peer.seed_draws).is_equal(0)
		assert_bool(peer.advance()).is_false()
	peers[0].oracle.forced = {"stop": "title"}
	assert_dict(peers[0].replay_episode_after_shop()).is_empty()
	peers[1].source_available = false
	assert_dict(peers[1].replay_episode_after_shop()).is_empty()
	for peer in peers:
		peer.stop()
		assert_dict(peer.replay_episode_after_shop()).is_empty()

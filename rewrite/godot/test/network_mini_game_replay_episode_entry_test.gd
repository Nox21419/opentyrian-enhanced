## Detached entry routing; native plans/current ENet controls, controlled campaign provenance.
extends "res://test/network_mini_game_replay_announcement_test.gd"

const ReplayEntryModel := preload("res://scripts/network_mini_game_replay_episode_entry.gd")


func _entry_announcement(value: Dictionary) -> Dictionary:
	var descriptor := ReplayAnnFlow.Model.build(value.plan)
	return ReplayAnnFlow.Data.receipt(
		descriptor, ReplayAnnFlow.Data.final_context(descriptor.script, descriptor.context)
	)


func _with_entry_script(value: Dictionary, script: Dictionary) -> Array:
	var oracle := ProjectionFixture.ProjectionCampaign.new()
	oracle.forced = script.duplicate(true)
	var projection := SeedFlow.ReplayNext.new(Game.data_dir, oracle)
	var owned := value.duplicate(true)
	owned.plan = projection.build(value.prerequisite.source, value.prerequisite.reward, PLAN_SEED)
	if not owned.plan.is_empty():
		owned.agreement.plan = owned.plan.digest
		_reseal_score(owned.agreement)
	return [owned, oracle]


func test_native_replay_entry_preserves_exact_fields_local_lineage_and_rng_without_request() -> void:
	var pair := _announcement_models()
	var routes := []
	var builder := ReplayEntryModel.new()
	for side in pair:
		var value: Dictionary = side[1].value
		var original := value.duplicate(true)
		seed(83012)
		var expected := randi()
		seed(83012)
		var route := builder.derive(value, _entry_announcement(value))
		assert_int(randi()).is_equal(expected)
		assert_dict(route).is_not_empty()
		if route.is_empty():
			return
		assert_str(route.domain).is_equal("replay_episode_entry")
		for field in ["settings", "script_inputs", "source_script_inputs", "history"]:
			assert_dict(route[field]).is_equal(value.plan[field])
		assert_dict(route.script).is_equal(value.plan.entry)
		assert_array(Array(route.carry)).is_equal(Array(value.plan.carry))
		assert_str(route.reward_source).is_equal(value.prerequisite.source.digest)
		assert_str(route.next_agreement).is_equal(value.agreement.digest)
		assert_str(route.source_application).is_equal(value.plan.source_application)
		assert_dict(route.request).is_empty()
		assert_dict(value).is_equal(original)
		routes.append(route)
	assert_str(routes[0].source).is_equal(routes[1].source)
	assert_str(routes[0].stage).is_equal(routes[1].stage)
	assert_str(routes[0].reward_source).is_not_equal(routes[1].reward_source)
	assert_dict(routes[0].script).is_equal(routes[1].script)


func test_synthetic_native_entries_keep_story_gate_and_block_unaccounted_effects() -> void:
	var value: Dictionary = _announcement_models()[0][1].value
	for kind in ["shop", "level"]:
		var script := {"stop": kind, "section": 1, "screens": [], "map": PackedInt32Array(), "autosave": false}
		var fixture := _with_entry_script(value, script)
		var builder := ReplayEntryModel.new(fixture[1])
		var announcement := _entry_announcement(fixture[0])
		var route := builder.derive(fixture[0], announcement)
		assert_str(route.stage).is_equal(kind)
		assert_dict(route.request).is_empty()
		script.screens = [
			{"directive": "]W  10[", "text": PackedStringArray(["ENTRY"])},
			{"directive": "]C", "text": PackedStringArray()}
		]
		fixture = _with_entry_script(value, script)
		builder = ReplayEntryModel.new(fixture[1])
		announcement = _entry_announcement(fixture[0])
		route = builder.derive(fixture[0], announcement, {}, {}, "ab".repeat(32))
		assert_str(route.stage).is_equal("story")
		var receipt := ReplayAnnFlow.Data.receipt(
			route.story, ReplayAnnFlow.Data.final_context(script, route.story.context)
		)
		var ready := builder.derive(fixture[0], announcement, receipt, {}, "ab".repeat(32))
		assert_str(ready.stage).is_equal(kind)
		assert_dict(ready.request).is_empty()
		assert_bool(builder.valid(ready, fixture[0], announcement, receipt, {}, "ab".repeat(32))).is_true()
		receipt.context.warning_red = false
		assert_dict(builder.derive(fixture[0], announcement, receipt, {}, "ab".repeat(32))).is_empty()
	for effect in ["autosave", "songs", "map", "unsupported_story", "mini_game"]:
		var script := {"stop": "level", "section": 1, "screens": [], "map": PackedInt32Array(), "autosave": false}
		match effect:
			"autosave":
				script.autosave = true
			"songs":
				script["songs"] = PackedInt32Array([2])
			"map":
				script.map = PackedInt32Array([1, 7])
			"unsupported_story":
				script.screens = [{"directive": "]?", "text": PackedStringArray()}]
			"mini_game":
				script["mini_game"] = "galaga"
		var fixture := _with_entry_script(value, script)
		if effect == "mini_game":
			assert_dict(fixture[0].plan).is_empty()
			continue
		var route := ReplayEntryModel.new(fixture[1]).derive(fixture[0], _entry_announcement(fixture[0]))
		assert_str(route.stage).is_equal("blocked")
		assert_str(route.reason).is_equal(
			{
				"autosave": "autosave",
				"songs": "unplayed_songs",
				"map": "unapplied_map",
				"unsupported_story": "unsupported_story"
			}[effect]
		)
		assert_dict(route.request).is_empty()


func test_entry_rejects_missing_changed_or_resealed_evidence_and_invalid_story_context() -> void:
	var value: Dictionary = _announcement_models()[0][1].value
	var announcement := _entry_announcement(value)
	var builder := ReplayEntryModel.new()
	assert_dict(builder.derive(value, {})).is_empty()
	var changed := announcement.duplicate(true)
	changed.source = "00".repeat(32)
	_reseal_score(changed)
	assert_dict(builder.derive(value, changed)).is_empty()
	for field in ["plan", "agreement", "prerequisite"]:
		changed = value.duplicate(true)
		changed[field].clear()
		assert_dict(builder.derive(changed, announcement)).is_empty()
	changed = value.duplicate(true)
	changed.plan.settings.cash1 = "0000000000000000"
	_reseal_score(changed.plan)
	changed.agreement.plan = changed.plan.digest
	_reseal_score(changed.agreement)
	assert_dict(builder.derive(changed, _entry_announcement(changed))).is_empty()
	var fixture := _with_entry_script(
		value, {"stop": "shop", "screens": [{"directive": "]C", "text": PackedStringArray()}]}
	)
	builder = ReplayEntryModel.new(fixture[1])
	announcement = _entry_announcement(fixture[0])
	assert_dict(builder.derive(fixture[0], announcement, {}, {"warning_red": 1}, "ab".repeat(32))).is_empty()
	assert_dict(builder.derive(fixture[0], announcement, {}, {}, "bad")).is_empty()
	fixture[1].available = false
	assert_dict(builder.derive(fixture[0], announcement)).is_empty()


func test_enet_entry_preview_waits_for_both_finishes_and_stays_read_only() -> void:
	var peers := await _announcement_connections()
	for peer in peers:
		assert_dict(peer.replay_episode_entry_preview()).is_empty()
		assert_bool(peer.prepare_replay_announcement()).is_true()
	var descriptor: Dictionary = peers[0].replay_announcement_for_view()
	var digest := ReplayAnnFlow.Data.page_digest(descriptor, 1)
	for peer in peers:
		assert_bool(peer.replay_announcement_action("ready", 1, digest)).is_true()
	assert_bool(peers[0].replay_announcement_action("advance", 1, digest)).is_true()
	await _profile_wait(
		func():
			return (
				peers[0].replay_announcement_committed_page() == 1
				and peers[1].replay_announcement_committed_page() == 1
			)
	)
	var context := ReplayAnnFlow.Data.final_context(descriptor.script, descriptor.context)
	assert_bool(peers[0].replay_announcement_action("finish", 1, "", context)).is_true()
	assert_dict(peers[0].replay_episode_entry_preview()).is_empty()
	assert_bool(peers[1].replay_announcement_action("finish", 1, "", context)).is_true()
	await _profile_wait(
		func(): return peers[0].replay_announcement_complete() and peers[1].replay_announcement_complete()
	)
	var files := [
		FileAccess.get_sha256(peers[0].profile_path),
		FileAccess.get_sha256(peers[1].profile_path),
		FileAccess.get_sha256(peers[0].score_path),
		FileAccess.get_sha256(peers[1].score_path)
	]
	for peer in peers:
		seed(13419)
		var expected := randi()
		seed(13419)
		var route: Dictionary = peer.replay_episode_entry_preview()
		assert_int(randi()).is_equal(expected)
		assert_dict(route).is_not_empty()
		if route.is_empty():
			return
		assert_dict(route.request).is_empty()
		var before := route.duplicate(true)
		route.settings.clear()
		assert_dict(peer.replay_episode_entry_preview()).is_equal(before)
		assert_dict(peer.get("_mini_campaign_state")).is_empty()
		assert_int(peer.seed_draws).is_equal(1 if peer == peers[0] else 0)
	(
		assert_array(
			[
				FileAccess.get_sha256(peers[0].profile_path),
				FileAccess.get_sha256(peers[1].profile_path),
				FileAccess.get_sha256(peers[0].score_path),
				FileAccess.get_sha256(peers[1].score_path)
			]
		)
		. is_equal(files)
	)
	peers[0].reward_available = false
	assert_dict(peers[0].replay_episode_entry_preview()).is_empty()
	for peer in peers:
		peer.stop()
		assert_dict(peer.replay_episode_entry_preview()).is_empty()

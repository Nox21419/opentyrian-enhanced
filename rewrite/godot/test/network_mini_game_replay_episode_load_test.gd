## Replay request grammar/native projection; earlier campaign authority controlled.
extends "res://test/network_mini_game_replay_after_shop_story_test.gd"

const ReplayEpisodeIntent := preload("res://scripts/network_mini_game_replay_episode_load.gd")
const LoadFixture := preload("res://test/fixtures/network_setup.gd")
const LoadSettings := preload("res://scripts/network_level_configuration.gd")
const SourceContext := preload("res://scripts/network_preparation.gd")
const InitialRules := preload("res://scripts/network_initial_configuration.gd")
var _source_contexts: Array[RefCounted] = []


class LoadPeer:
	extends AfterPeer

	func _replay_episode_load_builder() -> RefCounted:
		return ReplayEpisodeIntent.new(oracle)


func after_test() -> void:
	for context in _source_contexts:
		context.clear()
	_source_contexts.clear()
	await super.after_test()


func _load_anchor() -> Dictionary:
	return {"identity": LoadFixture.identity(), "configuration": LoadSettings.digest(LoadFixture.configuration())}


func _load_shop_parts(with_story := false) -> Array:
	var pair := _shop_contracts(true, with_story)
	for parts in pair:
		if with_story:
			var descriptor: Dictionary = parts[2].story
			var receipt := ReplayAfter.Data.receipt(
				descriptor, ReplayAfter.Data.final_context(descriptor.script, descriptor.context)
			)
			parts[2] = ReplayEntryModel.new(parts[3]).derive(
				parts[0], parts[1], receipt, descriptor.context, descriptor.background
			)
		var inputs: Dictionary = parts[0].plan.script_inputs
		var script: Dictionary = parts[3].native.run_script(
			inputs.episode,
			3,
			inputs.initial_difficulty,
			inputs.ship,
			inputs.all_players_alive,
			inputs.cube_max,
			true,
			0
		)
		assert_str(script.stop).is_equal("level")
		script.screens = []
		script.songs = PackedInt32Array()
		if with_story:
			script.screens = [{"directive": "]W  10[", "text": PackedStringArray(["LOAD STORY"])}]
			script.songs = PackedInt32Array()
		parts[3].forced = script
	return pair


func _load_values(parts: Array, finish := true) -> Array:
	var menu: Dictionary = parts[4].menu(parts[0], parts[1], parts[2])
	var choice: Dictionary = parts[4].start(parts[0], parts[1], parts[2], menu)
	var agreement := _after_proof(parts, choice)
	var after := ReplayAfter.new(parts[4]).derive(parts[0], parts[1], parts[2], choice, agreement)
	if finish and after.stage == "story":
		var receipt := ReplayAfter.Data.receipt(
			after.story, ReplayAfter.Data.final_context(after.script, after.story.context)
		)
		after = ReplayAfter.new(parts[4]).derive(parts[0], parts[1], parts[2], choice, agreement, receipt)
	var manifest := ReplayEpisodeIntent.new(parts[3]).build(
		parts[0], parts[1], parts[2], choice, agreement, after, _load_anchor()
	)
	return [manifest, choice, agreement, after]


func test_shared_shop_manifest_preserves_exact_inputs_receipts_history_and_rng() -> void:
	for story in [false, true]:
		var values := []
		for parts in _load_shop_parts(story):
			seed(11836)
			var expected := randi()
			seed(11836)
			var result := _load_values(parts)
			assert_int(randi()).is_equal(expected)
			var manifest: Dictionary = result[0]
			assert_bool(ReplayEpisodeIntent.valid_manifest(manifest)).is_true()
			if manifest.is_empty():
				return
			assert_bool(ReplayEpisodeIntent.valid_request(manifest.request)).is_true()
			assert_bool(ReplayEpisodeIntent.Original.valid_manifest(manifest)).is_false()
			assert_bool(ReplayEpisodeIntent.Original.valid_request(manifest.request)).is_false()
			assert_dict(manifest.request.configuration).is_equal(
				parts[0].plan.settings.merged({"level_file": result[1].script.lvl_file_num}, true)
			)
			assert_array(Array(manifest.request.loadout)).is_equal(Array(parts[0].prerequisite.reward.loadout))
			assert_array(Array(manifest.request.loadout2)).is_equal(Array(parts[0].prerequisite.reward.loadout2))
			assert_array(manifest.request.cash).is_equal(parts[0].prerequisite.reward.cash)
			assert_array(Array(manifest.request.carry)).is_equal(Array(parts[0].plan.carry))
			assert_dict(manifest.request.script_inputs).is_equal(result[1].script_inputs)
			assert_dict(manifest.history).is_equal(parts[0].plan.history)
			assert_bool(manifest.reset_episode_observer).is_true()
			if story:
				assert_dict(manifest.request.story_receipts.entry).is_equal(parts[2].story_receipt)
				assert_dict(manifest.request.story_receipts.script).is_equal(result[3].story_receipt)
				assert_bool(manifest.request.presentation.warning_red).is_true()
			values.append(manifest)
		assert_dict(values[0]).is_equal(values[1])


func test_direct_entry_manifest_and_pending_or_stale_routes_cannot_bypass_receipts() -> void:
	var base: Dictionary = _announcement_models()[0][1].value
	var script := InitialRules.new(Game.data_dir).first_level(
		base.plan.settings.episode, base.plan.settings.initial_difficulty
	)
	script.erase("entry")
	var fixture := _with_entry_script(base, script)
	var source: Dictionary = fixture[0]
	var announcement := _entry_announcement(source)
	var entry := ReplayEntryModel.new(fixture[1]).derive(source, announcement)
	if entry.stage == "story":
		var receipt := ReplayAfter.Data.receipt(
			entry.story, ReplayAfter.Data.final_context(entry.script, entry.story.context)
		)
		entry = ReplayEntryModel.new(fixture[1]).derive(source, announcement, receipt)
	var model := ReplayEpisodeIntent.new(fixture[1])
	var value := model.build(source, announcement, entry, {}, {}, {}, _load_anchor())
	assert_bool(ReplayEpisodeIntent.valid_manifest(value)).is_true()
	assert_str(value.source_choice).is_empty()
	assert_str(value.source_after).is_empty()
	assert_str(value.request.parent).is_empty()
	for parts in _load_shop_parts(true):
		assert_dict(_load_values(parts, false)[0]).is_empty()
		var ready := _load_values(parts)
		var changed: Dictionary = ready[3].duplicate(true)
		changed.story_receipt.clear()
		_reseal_score(changed)
		(
			assert_dict(
				ReplayEpisodeIntent.new(parts[3]).build(
					parts[0], parts[1], parts[2], ready[1], ready[2], changed, _load_anchor()
				)
			)
			. is_empty()
		)
		(
			assert_dict(
				ReplayEpisodeIntent.new(parts[3]).build(
					parts[0], {}, parts[2], ready[1], ready[2], ready[3], _load_anchor()
				)
			)
			. is_empty()
		)


func test_replay_manifest_strict_fields_domains_history_script_and_request_grammar() -> void:
	var value: Dictionary = _load_values(_load_shop_parts()[0])[0]
	assert_bool(ReplayEpisodeIntent.valid_manifest(value)).is_true()
	for field in ReplayEpisodeIntent.FIELDS:
		var changed := value.duplicate(true)
		changed.erase(field)
		assert_bool(ReplayEpisodeIntent.valid_manifest(changed)).is_false()
	for field in ["domain", "source_application", "history", "request", "extra"]:
		var changed := value.duplicate(true)
		match field:
			"history":
				changed.history.initial_episode = 0
			"request":
				changed.request.script_inputs.two_player_or_action = false
				_reseal_score(changed.request)
			_:
				changed[field] = "wrong"
		_reseal_score(changed)
		assert_bool(ReplayEpisodeIntent.valid_manifest(changed)).is_false()
	assert_bool(ReplayEpisodeIntent.valid_request({})).is_false()


func test_enet_backend_manifest_gate_real_source_anchor_copies_and_revocation_without_preparation() -> void:
	var parts := _load_shop_parts(true)
	var peers := []
	for i in 2:
		var peer: Node = auto_free(LoadPeer.new())
		peer.role = i + 1
		peer.owned_source = parts[i][0].duplicate(true)
		peer.owned_announcement = parts[i][1].duplicate(true)
		peer.supplied_route = parts[i][2].duplicate(true)
		peer.oracle = parts[i][3]
		add_child(peer)
		peers.append(peer)
	assert_int(peers[0].get("_connection").transport.host(27850)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27850)).is_equal(OK)
	await _profile_wait(func(): return peers[0].running() and peers[1].running())
	for peer in peers:
		var context := SourceContext.new()
		_source_contexts.append(context)
		var configuration := LoadFixture.configuration()
		configuration.episode = 4
		configuration.level_file = (
			InitialRules.new(Game.data_dir).first_level(4, configuration.initial_difficulty).lvl_file_num
		)
		assert_bool(context.capture(Game.data_dir, PackedStringArray(), {}, 4)).is_true()
		assert_bool(context.validate(configuration)).is_true()
		peer.set("_preparation", context)
		assert_dict(peer.replay_episode_load_manifest()).is_empty()
	assert_bool(peers[0].propose_replay_episode_shop_start()).is_true()
	await _profile_wait(func(): return peers[1].replay_episode_shop_start_pending())
	assert_bool(peers[1].prepare_replay_episode_shop_start()).is_true()
	await _profile_wait(
		func():
			return (
				not peers[0].replay_episode_shop_start_result().is_empty()
				and not peers[1].replay_episode_shop_start_result().is_empty()
			)
	)
	for peer in peers:
		assert_dict(peer.replay_episode_load_manifest()).is_empty()
		assert_bool(peer.prepare_replay_after_shop_story(STORY_BACKGROUND)).is_true()
	var descriptor: Dictionary = peers[0].replay_after_shop_story_for_view()
	for page in range(1, descriptor.pages.size() + 1):
		var digest := AfterFlow.Data.page_digest(descriptor, page)
		for peer in peers:
			assert_bool(peer.replay_after_shop_story_action("ready", page, digest)).is_true()
		assert_bool(peers[0].replay_after_shop_story_action("advance", page, digest)).is_true()
		await _profile_wait(
			func():
				return (
					peers[0].replay_after_shop_story_committed_page() == page
					and peers[1].replay_after_shop_story_committed_page() == page
				)
		)
	var final_context := AfterFlow.Data.final_context(descriptor.script, descriptor.context)
	assert_bool(peers[0].replay_after_shop_story_action("finish", 1, "", final_context)).is_true()
	assert_dict(peers[0].replay_episode_load_manifest()).is_empty()
	assert_bool(peers[1].replay_after_shop_story_action("finish", 1, "", final_context)).is_true()
	await _profile_wait(
		func(): return peers[0].replay_after_shop_story_complete() and peers[1].replay_after_shop_story_complete()
	)
	for peer in peers:
		var context: RefCounted = peer.get("_preparation")
		var before: Dictionary = context.configuration()
		var initial_calls: int = peer.oracle.calls.size()
		var started := Time.get_ticks_usec()
		var manifest: Dictionary = peer.replay_episode_load_manifest()
		var projections: int = peer.oracle.calls.size() - initial_calls
		# Keep fresh native validation, without recursively rebuilding each receipt.
		assert_int(projections).is_between(1, 20)
		print("REPLAY_MANIFEST projections=", projections, " elapsed_us=", Time.get_ticks_usec() - started)
		assert_bool(ReplayEpisodeIntent.valid_manifest(manifest)).is_true()
		if manifest.is_empty():
			return
		assert_dict(manifest.source_identity).is_equal(context.identity())
		manifest.request.configuration.clear()
		assert_bool(ReplayEpisodeIntent.valid_manifest(peer.replay_episode_load_manifest())).is_true()
		assert_dict(context.configuration()).is_equal(before)
		assert_int(peer.seed_draws).is_equal(0)
		assert_object(peer.simulation_for_view()).is_null()
		assert_bool(peer.advance()).is_false()
	peers[0].source_available = false
	assert_dict(peers[0].replay_episode_load_manifest()).is_empty()
	peers[1].oracle.forced = {"stop": "title"}
	assert_dict(peers[1].replay_episode_load_manifest()).is_empty()
	for peer in peers:
		peer.stop()
		assert_dict(peer.replay_episode_load_manifest()).is_empty()

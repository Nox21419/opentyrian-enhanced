## Detached shared menu/default Start; native post-shop script, controlled initial shop/provenance.
extends "res://test/network_mini_game_replay_entry_story_test.gd"

const ReplayShopModel := preload("res://scripts/network_mini_game_replay_episode_shop.gd")


class ShopOracle:
	extends ProjectionFixture.ProjectionCampaign
	var initial := {}

	func run_script(
		ep: int, section: int, difficulty: int, ship: int, alive: bool, cubes: int, two: bool, timed: int
	) -> Dictionary:
		if section == 1:
			calls.append([ep, section, difficulty, ship, alive, cubes, two, timed])
			return initial.duplicate(true)
		return super.run_script(ep, section, difficulty, ship, alive, cubes, two, timed)


class ShopPreviewPeer:
	extends StoryPeer
	var supplied_route := {}
	var route_available := true

	func replay_episode_entry() -> Dictionary:
		return supplied_route.duplicate(true) if running() and source_available and route_available else {}

	func _replay_episode_shop_builder() -> RefCounted:
		return ReplayShopModel.new(oracle)


func _shop_contracts(with_map := false, with_story := false) -> Array:
	var bases := _announcement_models()
	var pair := []
	for i in 2:
		var script := {
			"stop": "shop",
			"section": 1,
			"screens": [],
			"autosave": false,
			"map": PackedInt32Array([1, 2, 2, 3]) if with_map else PackedInt32Array()
		}
		if with_story:
			script.screens = [
				{"directive": "]W  10[", "text": PackedStringArray(["SHOP"])},
				{"directive": "]C", "text": PackedStringArray()}
			]
		var fixture := _with_entry_script(bases[i][1].value, script)
		var oracle := ShopOracle.new()
		oracle.initial = fixture[0].plan.entry.duplicate(true)
		var announcement := _entry_announcement(fixture[0])
		var route := ReplayEntryModel.new(oracle).derive(fixture[0], announcement)
		pair.append([fixture[0], announcement, route, oracle, ReplayShopModel.new(oracle)])
	return pair


func test_replay_shop_shared_menu_native_start_preserves_exact_inputs_money_and_rng() -> void:
	for with_map in [false, true]:
		var pair := _shop_contracts(with_map)
		var menus := []
		var choices := []
		for parts in pair:
			var before: Dictionary = parts[0].duplicate(true)
			seed(42112)
			var expected := randi()
			seed(42112)
			var menu: Dictionary = parts[4].menu(parts[0], parts[1], parts[2])
			var choice: Dictionary = parts[4].start(parts[0], parts[1], parts[2], menu)
			assert_int(randi()).is_equal(expected)
			assert_dict(menu).is_not_empty()
			assert_dict(choice).is_not_empty()
			if choice.is_empty():
				return
			var section := 3 if with_map else 2
			assert_int(choice.section).is_equal(section)
			var inputs: Dictionary = parts[0].plan.script_inputs
			assert_array(parts[3].calls[-1]).is_equal(
				[
					inputs.episode,
					section,
					inputs.initial_difficulty,
					inputs.ship,
					inputs.all_players_alive,
					inputs.cube_max,
					true,
					0
				]
			)
			assert_dict(choice.script).is_equal(
				parts[3].native.run_script(
					inputs.episode,
					section,
					inputs.initial_difficulty,
					inputs.ship,
					inputs.all_players_alive,
					inputs.cube_max,
					true,
					0
				)
			)
			for field in ["settings", "history", "carry"]:
				assert_bool(choice[field] == parts[0].plan[field]).is_true()
			for field in ["cash", "loadout", "loadout2"]:
				assert_bool(menu[field] == parts[0].prerequisite.reward[field]).is_true()
			assert_bool(choice.held).is_true()
			assert_bool(choice.has("source_result")).is_false()
			assert_bool(choice.has("request")).is_false()
			assert_dict(parts[0]).is_equal(before)
			menus.append(menu)
			choices.append(choice)
		assert_dict(menus[0]).is_equal(menus[1])
		assert_dict(choices[0]).is_equal(choices[1])
		assert_str(pair[0][2].digest).is_not_equal(pair[1][2].digest)


func test_shop_requires_finished_story_and_refuses_resealed_route_menu_and_native_mini_game() -> void:
	var parts: Array = _shop_contracts(false, true)[0]
	assert_str(parts[2].stage).is_equal("story")
	assert_dict(parts[4].menu(parts[0], parts[1], parts[2])).is_empty()
	var descriptor: Dictionary = parts[2].story
	var receipt := ReplayStoryFlow.Data.receipt(
		descriptor, ReplayStoryFlow.Data.final_context(descriptor.script, descriptor.context)
	)
	var route := ReplayEntryModel.new(parts[3]).derive(
		parts[0], parts[1], receipt, descriptor.context, descriptor.background
	)
	var menu: Dictionary = parts[4].menu(parts[0], parts[1], route)
	assert_dict(menu).is_not_empty()
	var changed := route.duplicate(true)
	changed.settings.cash1 = "0000000000000000"
	_reseal_score(changed)
	assert_dict(parts[4].menu(parts[0], parts[1], changed)).is_empty()
	changed = menu.duplicate(true)
	changed.cash[0] = "0000000000000000"
	_reseal_score(changed)
	assert_dict(parts[4].start(parts[0], parts[1], route, changed)).is_empty()
	parts[3].forced = {"stop": "level", "mini_game": "galaga"}
	assert_dict(parts[4].start(parts[0], parts[1], route, menu)).is_empty()
	parts[3].forced = {"stop": "episode_end", "screens": []}
	var held: Dictionary = parts[4].start(parts[0], parts[1], route, menu)
	assert_str(held.kind).is_equal("episode_end")
	assert_bool(held.held).is_true()


func test_replay_shop_refuses_missing_announcement_or_agreement_and_direct_destination() -> void:
	var parts: Array = _shop_contracts()[0]
	assert_dict(parts[4].menu(parts[0], {}, parts[2])).is_empty()
	var changed: Dictionary = parts[0].duplicate(true)
	changed.agreement.plan = "00".repeat(32)
	_reseal_score(changed.agreement)
	assert_dict(parts[4].menu(changed, parts[1], parts[2])).is_empty()
	var fixture := _with_entry_script(parts[0], {"stop": "level", "screens": [], "map": PackedInt32Array()})
	var oracle := ShopOracle.new()
	oracle.initial = fixture[0].plan.entry.duplicate(true)
	var announcement := _entry_announcement(fixture[0])
	var route := ReplayEntryModel.new(oracle).derive(fixture[0], announcement)
	assert_str(route.stage).is_equal("level")
	assert_dict(ReplayShopModel.new(oracle).menu(fixture[0], announcement, route)).is_empty()


func test_enet_read_only_shop_api_copies_current_contract_and_revokes_on_source_loss() -> void:
	var contracts := _shop_contracts()
	var peers := []
	for i in 2:
		var peer: Node = auto_free(ShopPreviewPeer.new())
		peer.role = i + 1
		peer.owned_source = contracts[i][0].duplicate(true)
		peer.owned_announcement = contracts[i][1].duplicate(true)
		peer.supplied_route = contracts[i][2].duplicate(true)
		peer.oracle = contracts[i][3]
		add_child(peer)
		peers.append(peer)
	assert_int(peers[0].get("_connection").transport.host(27847)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27847)).is_equal(OK)
	await _profile_wait(func(): return peers[0].running() and peers[1].running())
	for peer in peers:
		peer.announcement_available = false
		assert_dict(peer.replay_episode_shop_menu()).is_empty()
		peer.announcement_available = true
		peer.route_available = false
		assert_dict(peer.replay_episode_shop_preview()).is_empty()
		peer.route_available = true
		var menu: Dictionary = peer.replay_episode_shop_menu()
		var choice: Dictionary = peer.replay_episode_shop_preview()
		assert_dict(menu).is_not_empty()
		assert_dict(choice).is_not_empty()
		if choice.is_empty():
			return
		var saved := choice.duplicate(true)
		choice.settings.clear()
		assert_dict(peer.replay_episode_shop_preview()).is_equal(saved)
		assert_dict(peer.get("_mini_campaign_state")).is_empty()
		assert_int(peer.seed_draws).is_equal(0)
	assert_dict(peers[0].replay_episode_shop_menu()).is_equal(peers[1].replay_episode_shop_menu())
	peers[0].source_available = false
	assert_dict(peers[0].replay_episode_shop_preview()).is_empty()
	for peer in peers:
		peer.stop()
		assert_dict(peer.replay_episode_shop_menu()).is_empty()

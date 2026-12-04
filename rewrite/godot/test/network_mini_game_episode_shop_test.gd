## Native shop routing and controlled completed-source ownership; real ENet/menu.
extends "res://test/network_mini_game_episode_entry_test.gd"

const RestoredScore := preload("res://scripts/network_episode_score.gd")
const RestoredShopModel := preload("res://scripts/network_mini_game_episode_shop.gd")
const EpisodeShopWire := preload("res://scripts/network_mini_game_episode_shop_protocol.gd")
const OriginalShopWire := preload("res://scripts/network_episode_shop_protocol.gd")
const ShopAgreement := preload("res://scripts/network_episode_shop_agreement.gd")


class ShopPeer:
	extends EntryPeer
	var shop_parser: RefCounted

	func restored_episode_reward_result() -> Dictionary:
		return RestoredReward.build(supplied, -1) if running() and available else {}

	func _restored_episode_shop_builder() -> RefCounted:
		return RestoredShopModel.new(Game.data_dir, shop_parser)

	func _process(delta: float) -> void:
		super._process(delta)
		if running() and _restored_episode_shop != null and not _restored_episode_shop.poll():
			_fail(_restored_episode_shop.error)


func _shop_sources(post_shop := false, with_map := false) -> Array:
	var source := _reward_source(false, post_shop)
	var reward := RestoredReward.build(source, -1)
	var plan := RestoredNext.new(Game.data_dir).build(source, reward, SEED)
	# Explicit completed shop entry contract; initial settings/native plan are real.
	plan.kind = "shop"
	plan.entry = {
		"stop": "shop",
		"section": 1,
		"map": PackedInt32Array([1, 2, 2, 3]) if with_map else PackedInt32Array(),
		"screens": [],
		"autosave": false
	}
	_reseal(plan)
	var route := RestoredEntry.derive(plan, _announcement_for(plan))
	return [source, reward, plan, route]


func test_restored_episode_shop_native_default_start_keeps_saved_values_and_exact_alive_inputs() -> void:
	var native: RefCounted = ClassDB.instantiate("TyrianCampaign")
	native.load(Game.data_dir)
	for post_shop in [false, true]:
		for with_map in [false, true]:
			var parts := _shop_sources(post_shop, with_map)
			var menu := RestoredShopModel.menu(parts[0], parts[1], parts[2], parts[3])
			assert_dict(menu).is_not_empty()
			var oracle := RecordingCampaign.new()
			var builder := RestoredShopModel.new(Game.data_dir, oracle)
			seed(9124)
			var expected_rng := randi()
			seed(9124)
			var choice := builder.start(parts[0], parts[1], parts[2], parts[3], menu)
			assert_int(randi()).is_equal(expected_rng)
			assert_dict(choice).is_not_empty()
			var section := 3 if with_map else 2
			assert_int(choice.section).is_equal(section)
			var inputs: Dictionary = parts[2].script_inputs
			assert_array(oracle.calls[0]).is_equal(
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
				native.run_script(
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
			assert_array(menu.cash).is_equal(parts[1].cash)
			assert_array(Array(menu.loadout)).is_equal(Array(parts[1].loadout))
			assert_array(Array(menu.loadout2)).is_equal(Array(parts[1].loadout2))
			assert_dict(choice.settings).is_equal(parts[2].settings)
			assert_dict(choice.history).is_equal(parts[2].history)
			assert_array(Array(choice.carry)).is_equal(Array(parts[2].carry))
			assert_bool(choice.held).is_true()
			assert_bool(choice.has("source_result")).is_false()
			assert_bool(choice.has("request")).is_false()
			menu.cash[0] = "0000000000000000"
			assert_dict(builder.start(parts[0], parts[1], parts[2], parts[3], menu)).is_empty()


func _shop_peers() -> Array:
	var parts := _shop_sources()
	var peers := [auto_free(ShopPeer.new()), auto_free(ShopPeer.new())]
	for i in 2:
		peers[i].role = i + 1
		peers[i].supplied = parts[0].duplicate(true)
		peers[i].owned_plan = parts[2].duplicate(true)
		peers[i].announcement = _announcement_for(parts[2])
		peers[i].descriptor = {"session": parts[0].ending.session, "epoch": parts[0].ending.epoch}
		add_child(peers[i])
	assert_int(peers[0].get("_connection").transport.host(27831)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27831)).is_equal(OK)
	await _until_comparison(func(): return peers[0].running() and peers[1].running())
	return peers


func test_restored_episode_shop_start_real_enet_late_guest_source_loss_and_stop_hold_results() -> void:
	var peers := await _shop_peers()
	var epoch: int = peers[0].get("_pause").epoch
	assert_bool(peers[1].propose_restored_episode_shop_start()).is_false()
	assert_bool(peers[0].propose_restored_episode_shop_start()).is_true()
	assert_dict(peers[0].restored_episode_shop_start_result()).is_empty()
	assert_bool(peers[0].propose_restored_episode_shop_start()).is_true()
	await _until_comparison(
		func():
			return (
				not peers[0].restored_episode_shop_start_result().is_empty()
				and not peers[1].restored_episode_shop_start_result().is_empty()
			)
	)
	var choice: Dictionary = peers[0].restored_episode_shop_start_result()
	assert_dict(choice).is_equal(peers[1].restored_episode_shop_start_result())
	assert_dict(choice).is_equal(peers[0].restored_episode_shop_preview())
	for peer in peers:
		assert_int(peer.get("_pause").epoch).is_equal(epoch)
		assert_object(peer.simulation_for_view()).is_null()
		assert_bool(peer.advance()).is_false()
	peers[0].available = false
	assert_dict(peers[0].restored_episode_shop_start_result()).is_empty()
	assert_str(peers[0].error).is_equal("restored_episode_shop_source_changed")
	for peer in peers:
		peer.stop()
		assert_dict(peer.restored_episode_shop_start_result()).is_empty()


func _shop_driver(peer: Node, delayed := false) -> Node:
	var driver := _entry_session(peer, delayed)
	driver.lobby.hosting = peer.role == 1
	# Only the Options ownership gate needs a peer here; ENet is owned by backend.
	driver.lobby.peer = ENetMultiplayerPeer.new()
	driver.lobby.set_process(false)
	driver._hold_restored_entry(peer.restored_episode_entry())
	driver.scene_change = func(path: String, _initialize: Callable):
		var scene: Node
		if path == driver.ARCADE_SCENE:
			scene = auto_free(load(path).instantiate())
			scene.session_driver = driver
			scene.change_scene = func(target: String): return driver.scene_change.call(target, Callable())
		else:
			scene = auto_free(HeldEnding.new())
			scene.scene_file_path = path
		var old: Node = driver.test_current
		if old.is_inside_tree():
			remove_child(old)
		driver.test_current = scene
		driver.opened += 1
		add_child(scene)
		return scene
	return driver


func test_restored_episode_shop_original_host_menu_options_and_start_preserve_exact_cash_equipment() -> void:
	var peers := await _shop_peers()
	var drivers := [_shop_driver(peers[0]), _shop_driver(peers[1], true)]
	await _until_comparison(func(): return drivers[0].test_current.scene_file_path == drivers[0].ARCADE_SCENE)
	var menu: Node = drivers[0].test_current
	drivers[0].set("_restored_shop_choice", {"digest": "ee".repeat(32)})
	assert_dict(drivers[0].restored_shop_choice_checkpoint()).is_empty()
	var owned: Dictionary = peers[0].restored_episode_shop_menu()
	assert_int(menu.get("_menu_episode")).is_equal(owned.episode)
	assert_int(Music.song_playing).is_equal(Music.shop_song(owned.episode, owned.script.section))
	assert_array(Array(menu.get("_state").loadout)).is_equal(Array(owned.loadout))
	assert_str(drivers[0].continuation_cash(0)).is_equal(RestoredScore.decimal(owned.cash[0]))
	assert_str(drivers[0].continuation_cash(1)).is_equal(RestoredScore.decimal(owned.cash[1]))
	assert_int(menu.get("_arcade_menu")).is_equal(9)
	for row in [1, 2]:
		assert_bool(menu.menus.current().items[row].unavailable).is_true()
	assert_object(peers[0].get("_restored_episode_shop")).is_null()
	menu.set("_arcade_sel", 5)
	menu._arcade_function()
	assert_bool(drivers[0].selecting_options).is_true()
	assert_str(drivers[0].test_current.scene_file_path).is_equal("res://scenes/network_options.tscn")
	assert_bool(drivers[0].finish_options()).is_true()
	drivers[0].scene_change.call(drivers[0].ARCADE_SCENE, Callable())
	menu = drivers[0].test_current
	assert_bool(drivers[1].start_continuation_from_arcade()).is_false()
	menu.set("_arcade_sel", 2)
	menu._arcade_function()
	assert_bool(drivers[0].selecting_arcade).is_false()
	await _until_comparison(func(): return not peers[1].restored_episode_shop_start_result().is_empty())
	assert_int(drivers[1].opened).is_equal(0)
	drivers[1].delayed = false
	await _until_comparison(
		func():
			return (
				not drivers[0].restored_episode_shop_choice_checkpoint().is_empty()
				and not drivers[1].restored_episode_shop_choice_checkpoint().is_empty()
			)
	)
	assert_dict(drivers[0].restored_episode_shop_choice_checkpoint()).is_equal(
		drivers[1].restored_episode_shop_choice_checkpoint()
	)
	for driver in drivers:
		assert_str(driver.test_current.scene_file_path).is_equal(driver.LOBBY_SCENE)
		(
			assert_bool(
				driver.last_player_exit in ["restored_episode_shop_start_agreed", "restored_episode_after_shop_agreed"]
			)
			. is_true()
		)
	await _clear_entry_drivers(drivers)


class RejectShopSend:
	extends Node

	func send_packet(_packet: PackedByteArray) -> int:
		return ERR_CANT_CONNECT


func test_restored_episode_shop_agreement_send_barriers_domain_conflicts_failure_and_timeout() -> void:
	var parts := _shop_sources()
	var menu := RestoredShopModel.menu(parts[0], parts[1], parts[2], parts[3])
	var choice := RestoredShopModel.new(Game.data_dir).start(parts[0], parts[1], parts[2], parts[3], menu)
	var flows := [ShopAgreement.new(EpisodeShopWire), ShopAgreement.new(EpisodeShopWire)]
	var transports := [auto_free(Packets.new()), auto_free(Packets.new())]
	for i in 2:
		assert_bool(flows[i].begin(_agreement_context(parts[0], i + 1), choice)).is_true()
	assert_bool(flows[1].propose()).is_false()
	assert_bool(flows[0].propose()).is_true()
	var offer := PackedByteArray()
	for i in 3:
		assert_dict(flows[0].result()).is_empty()
		var sender := i % 2
		assert_bool(flows[sender].settle(transports[sender])).is_true()
		var packet: PackedByteArray = transports[sender].packets.pop_front()
		assert_dict(OriginalShopWire.decode(packet, sender + 1)).is_empty()
		assert_dict(EpisodeShopWire.decode(packet.slice(0, 95), sender + 1)).is_empty()
		if i == 0:
			offer = packet
		assert_bool(flows[1 - sender].receive(packet)).is_true()
	assert_bool(flows[1].settle(transports[1])).is_true()
	assert_dict(flows[0].result()).is_equal(flows[1].result())
	var failed := ShopAgreement.new(EpisodeShopWire)
	assert_bool(failed.begin(_agreement_context(parts[0], 1), choice)).is_true()
	assert_bool(failed.propose()).is_true()
	assert_bool(failed.settle(auto_free(RejectShopSend.new()))).is_false()
	assert_dict(failed.result()).is_empty()
	var expired := ShopAgreement.new(EpisodeShopWire)
	assert_bool(expired.begin(_agreement_context(parts[0], 1), choice)).is_true()
	expired.set("_deadline", 0)
	assert_bool(expired.poll()).is_false()
	assert_dict(expired.result()).is_empty()
	var changed := ShopAgreement.new(EpisodeShopWire)
	assert_bool(changed.begin(_agreement_context(parts[0], 2), choice)).is_true()
	var message := EpisodeShopWire.decode(offer, 1)
	message.digest = "ee".repeat(32)
	assert_bool(changed.receive(EpisodeShopWire.encode(message))).is_false()
	assert_dict(changed.result()).is_empty()


func test_restored_episode_shop_rejects_rehashed_changed_saved_settings_history_inputs_and_missing_receipts() -> void:
	for field in ["difficulty", "history", "inputs", "source_campaign", "map", "story_receipt"]:
		var parts := _shop_sources()
		var plan: Dictionary = parts[2]
		match field:
			"difficulty":
				plan.settings.difficulty -= 1
			"history":
				plan.history.repeated = not plan.history.repeated
			"inputs":
				plan.script_inputs.all_players_alive = not plan.script_inputs.all_players_alive
			"source_campaign":
				plan.source_campaign = "ee".repeat(32)
			"map":
				plan.entry.map = PackedInt32Array([1])
			"story_receipt":
				plan.entry.screens = [{"directive": "]W  00[", "text": PackedStringArray(["PENDING"])}]
		_reseal(plan)
		var route := RestoredEntry.derive(plan, _announcement_for(plan))
		assert_dict(RestoredShopModel.menu(parts[0], parts[1], plan, route)).is_empty()


func test_restored_episode_shop_missing_local_entry_cannot_accept_first_offer_or_prepare_candidate() -> void:
	var peers := await _shop_peers()
	var choice: Dictionary = peers[0].restored_episode_shop_preview()
	peers[1].announcement = {}
	assert_dict(peers[1].restored_episode_shop_menu()).is_empty()
	assert_bool(peers[1].prepare_restored_episode_shop_start()).is_false()
	var source: Dictionary = peers[0].supplied.ending
	var packet := EpisodeShopWire.encode(
		{
			"kind": "offer",
			"player": 1,
			"session": source.session,
			"epoch": source.epoch,
			"tick": source.tick,
			"decision": 1,
			"entry": choice.source_entry,
			"digest": choice.digest
		}
	)
	assert_int(peers[0].get("_connection").transport.send_packet(packet)).is_equal(OK)
	await _until_comparison(func(): return not peers[1].error.is_empty())
	assert_str(peers[1].error).is_equal("restored_episode_shop_context_mismatch")
	assert_object(peers[1].get("_restored_episode_shop")).is_null()
	for peer in peers:
		peer.stop()


func test_restored_episode_shop_deferred_identity_and_replaced_scene_cannot_open_menu() -> void:
	var peers := await _shop_peers()
	var driver := _shop_driver(peers[0], true)
	var original: Node = driver.test_current
	var generation: int = driver.get("_progress_generation")
	for ids in [
		[peers[0].get_instance_id(), original.get_instance_id(), generation - 1],
		[peers[1].get_instance_id(), original.get_instance_id(), generation],
		[peers[0].get_instance_id(), peers[1].get_instance_id(), generation]
	]:
		driver._open_restored_episode_shop(ids[0], ids[1], ids[2])
		assert_int(driver.opened).is_equal(0)
		assert_bool(original.released).is_false()
	driver.test_current = auto_free(HeldEnding.new())
	driver._open_restored_episode_shop(peers[0].get_instance_id(), original.get_instance_id(), generation)
	assert_str(driver.last_player_exit).is_equal("restored_episode_shop_scene_replaced")
	assert_int(driver.opened).is_equal(1)
	assert_str(driver.test_current.scene_file_path).is_equal(driver.LOBBY_SCENE)
	assert_dict(driver.get("_restored_episode_shop_menu")).is_empty()
	assert_dict(driver.restored_episode_shop_choice_checkpoint()).is_empty()
	peers[1].stop()
	await get_tree().process_frame

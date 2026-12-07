## Matched Start uses real agreement; eligible prior episode authority is controlled.
extends "res://test/network_mini_game_episode_shop_test.gd"

const RestoredAfterData := preload("res://scripts/network_mini_game_episode_after_shop.gd")
const RestoredAfterWire := preload("res://scripts/network_mini_game_after_shop_story_protocol.gd")
const OrdinaryAfterWire := preload("res://scripts/network_after_shop_story_protocol.gd")
const RestoredAfterOwner := preload("res://scripts/network_mini_game_after_shop_story_owner.gd")


class DestinationParser:
	extends RecordingCampaign
	var screens := []

	func run_script(
		episode: int, section: int, difficulty: int, ship: int, alive: bool, cubes: int, two: bool, timed: int
	) -> Dictionary:
		var script: Dictionary = super.run_script(episode, section, difficulty, ship, alive, cubes, two, timed)
		script.screens = screens.duplicate(true)
		return script


class AfterPeer:
	extends ShopPeer

	func _process(delta: float) -> void:
		super._process(delta)
		if running() and _restored_after_shop_story != null and not _restored_after_shop_story.poll():
			_fail(_restored_after_shop_story.error)
		if (
			running()
			and not _restored_after_shop_story_early.is_empty()
			and Time.get_ticks_msec() >= _restored_after_shop_story_early.time + EntryPages.RENDER_TIMEOUT_MS
		):
			_fail("restored_after_shop_story_timeout")


class FastAfter:
	extends "res://scripts/network_mini_game_after_shop_story_owner.gd"
	var fading := false
	var finish_fade := false

	func fade_palette(_steps: int, first := 0, last := 255, _surf := VGA_SCREEN) -> void:
		vga.set_palette(first, last)

	func fade_black(_steps: int, _surf := VGA_SCREEN) -> void:
		if _entry_active:
			return
		fading = true
		while not finish_fade and _live():
			await get_tree().process_frame

	func _out_char_glow(_x: int, _y: int, _text: String) -> void:
		pass


func _after_peers(with_story := true, inherit_context := false, agreed := true) -> Array:
	var parts := _shop_sources()
	if inherit_context:
		parts[2].entry.screens = [{"directive": "]W  10[", "text": PackedStringArray(["ENTRY WARNING"])}]
		_reseal(parts[2])
	var peers := [auto_free(_new_after_peer()), auto_free(_new_after_peer())]
	for i in 2:
		peers[i].role = i + 1
		peers[i].supplied = parts[0].duplicate(true)
		peers[i].owned_plan = parts[2].duplicate(true)
		peers[i].announcement = _announcement_for(parts[2])
		peers[i].descriptor = {"session": parts[0].ending.session, "epoch": parts[0].ending.epoch}
		var parser := DestinationParser.new()
		if with_story:
			# Explicit post-shop script contract around the real native destination.
			parser.screens = [
				{"directive": "]W  00[", "text": PackedStringArray(["AFTER FIRST"])},
				{"directive": "]W  10[", "text": PackedStringArray(["AFTER SECOND"])},
				{"directive": "]C", "text": PackedStringArray()}
			]
		peers[i].shop_parser = parser
		add_child(peers[i])
	assert_int(peers[0].get("_connection").transport.host(27832)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27832)).is_equal(OK)
	await _until_comparison(func(): return peers[0].running() and peers[1].running())
	if inherit_context:
		for peer in peers:
			assert_bool(peer.prepare_restored_entry_story("ab".repeat(32))).is_true()
		var descriptor: Dictionary = peers[0].restored_entry_story_for_view()
		for peer in peers:
			assert_bool(peer.restored_entry_story_action("ready", 1, descriptor.pages[0])).is_true()
		assert_bool(peers[0].restored_entry_story_action("advance", 1, descriptor.pages[0])).is_true()
		await _until_comparison(
			func():
				return (
					peers[0].restored_entry_story_committed_page() == 1
					and peers[1].restored_entry_story_committed_page() == 1
				)
		)
		var final := ReturnData.final_context(descriptor.script, descriptor.context)
		for peer in peers:
			assert_bool(peer.restored_entry_story_action("finish", 1, "", final)).is_true()
		await _until_comparison(
			func(): return peers[0].restored_entry_story_complete() and peers[1].restored_entry_story_complete()
		)
	if agreed:
		assert_bool(peers[0].propose_restored_episode_shop_start()).is_true()
		await _until_comparison(
			func():
				return (
					not peers[0].restored_episode_shop_start_result().is_empty()
					and not peers[1].restored_episode_shop_start_result().is_empty()
				)
		)
	return peers


func _after_driver(peer: Node, delayed := false) -> Node:
	var driver: Node = auto_free(TransitionSession.new())
	driver.backend = peer
	driver.continuing = true
	driver.delayed = delayed
	driver.platform_name = func(): return "Android"
	driver.test_current = auto_free(HeldEnding.new())
	driver.test_current.scene_file_path = driver.LOBBY_SCENE
	driver.current_scene = func(): return driver.test_current
	driver.set("_mini_return_checkpoint", {"route": peer.mini_game_return_owner().descriptor()})
	driver.set("_restored_episode_shop_menu", peer.restored_episode_shop_menu())
	driver.set("_restored_episode_shop_choice", peer.restored_episode_shop_start_result())
	driver.set("_restored_entry_checkpoint", {"route": peer.restored_episode_entry(), "held": true})
	driver.scene_change = func(path: String, initialize: Callable):
		if path == driver.LOBBY_SCENE:
			return driver.test_current
		assert_str(path).is_equal(driver.RESTORED_AFTER_STORY_SCENE)
		var scene: Node = auto_free(load(path).instantiate())
		assert_object(scene.get_script()).is_same(RestoredAfterOwner)
		scene.set_script(FastAfter)
		assert_bool(initialize.call(scene)).is_true()
		driver.test_current = scene
		driver.opened += 1
		add_child(scene)
		return scene
	add_child(driver)
	return driver


func test_restored_post_shop_original_story_inherits_context_waits_for_guest_host_and_both_fades() -> void:
	var peers := await _after_peers(true, true)
	var original_context: Dictionary = peers[0].story_context()
	var epoch: int = peers[0].get("_pause").epoch
	var drivers := [_after_driver(peers[0]), _after_driver(peers[1], true)]
	await _until_comparison(func(): return drivers[0].opened == 1 and drivers[0].test_current.get("_page_ready"))
	var host: Node = drivers[0].test_current
	assert_bool(peers[0].restored_after_shop_story_for_view().context.warning_red).is_true()
	host._input(TyrianControls.key_event(KEY_SPACE))
	await _until_comparison(func(): return not peers[1].get("_restored_after_shop_story_early").is_empty())
	assert_object(peers[1].get("_restored_after_shop_story")).is_null()
	drivers[1].delayed = false
	await _until_comparison(func(): return drivers[1].opened == 1 and drivers[1].test_current.get("_page_ready"))
	var guest: Node = drivers[1].test_current
	assert_bool(peers[1].restored_after_shop_story_action("advance", 1, guest.get("_digest"))).is_false()
	await _until_comparison(
		func():
			return (
				host.get("_page") == 2
				and host.get("_page_ready")
				and guest.get("_page") == 2
				and guest.get("_page_ready")
			)
	)
	host._input(TyrianControls.key_event(KEY_SPACE))
	await _until_comparison(func(): return host.fading and guest.fading)
	host.finish_fade = true
	await get_tree().process_frame
	assert_dict(drivers[0].restored_after_shop_checkpoint()).is_empty()
	assert_dict(drivers[1].restored_after_shop_checkpoint()).is_empty()
	guest.finish_fade = true
	await _until_comparison(
		func():
			return (
				not drivers[0].restored_after_shop_checkpoint().is_empty()
				and not drivers[1].restored_after_shop_checkpoint().is_empty()
			)
	)
	var held: Dictionary = drivers[0].restored_after_shop_checkpoint()
	assert_dict(held).is_equal(drivers[1].restored_after_shop_checkpoint())
	assert_str(held.route.stage).is_equal("level")
	assert_dict(held.route.request).is_empty()
	assert_bool(held.route.story_receipt.initial.warning_red).is_true()
	assert_dict(peers[0].story_context()).is_equal(original_context)
	for i in 2:
		assert_int(drivers[i].opened).is_equal(1)
		assert_int(peers[i].get("_pause").epoch).is_equal(epoch)
		assert_object(peers[i].simulation_for_view()).is_null()
	peers[0].available = false
	assert_dict(drivers[0].restored_after_shop_checkpoint()).is_empty()
	await _clear_entry_drivers(drivers)


func test_restored_post_shop_without_screens_holds_native_destination_without_scene_or_request() -> void:
	var peers := await _after_peers(false)
	var choice: Dictionary = peers[0].restored_episode_shop_start_result()
	var drivers := [_after_driver(peers[0]), _after_driver(peers[1])]
	await _until_comparison(
		func():
			return (
				not drivers[0].restored_after_shop_checkpoint().is_empty()
				and not drivers[1].restored_after_shop_checkpoint().is_empty()
			)
	)
	var route: Dictionary = drivers[0].restored_after_shop_checkpoint().route
	assert_dict(route.script).is_equal(choice.script)
	assert_dict(route.settings).is_equal(choice.settings)
	assert_array(Array(route.carry)).is_equal(Array(choice.carry))
	assert_array(route.cash).is_equal(choice.cash)
	assert_dict(route.script_inputs).is_equal(choice.script_inputs)
	assert_dict(route.request).is_empty()
	for driver in drivers:
		assert_int(driver.opened).is_equal(0)
	await _clear_entry_drivers(drivers)


func test_restored_post_shop_data_blocks_unaccounted_effects_and_rehashed_source_changes() -> void:
	var peers := await _after_peers(false)
	var choice: Dictionary = peers[0].restored_episode_shop_start_result()
	var entry: Dictionary = peers[0].restored_episode_entry()
	for effect in ["autosave", "mini_game", "map", "songs", "stop", "nested_shop"]:
		var changed := choice.duplicate(true)
		match effect:
			"autosave":
				changed.script.autosave = true
			"mini_game":
				changed.script["mini_game"] = "galaga"
			"map":
				changed.script.map = PackedInt32Array([1, 7])
			"songs":
				changed.script.songs = PackedInt32Array([2])
			"stop":
				changed.kind = "episode_end"
				changed.script.stop = "episode_end"
			"nested_shop":
				changed.kind = "shop"
				changed.script.stop = "shop"
		_reseal(changed)
		var route := RestoredAfterData.derive(changed, entry)
		assert_str(route.stage).is_equal("blocked")
		assert_str(route.reason).is_not_empty()
		assert_dict(route.request).is_empty()
	for field in ["source_entry", "source_plan", "settings", "script_inputs", "domain", "cash", "source_campaign"]:
		var changed := choice.duplicate(true)
		match field:
			"settings":
				changed.settings.difficulty -= 1
			"script_inputs":
				changed.script_inputs.all_players_alive = not changed.script_inputs.all_players_alive
			"cash":
				changed.cash[0] = "0000000000000000"
			_:
				changed[field] = "ee".repeat(32)
		_reseal(changed)
		assert_dict(RestoredAfterData.derive(changed, entry)).is_empty()
	for peer in peers:
		peer.stop()


func test_restored_post_shop_early_controls_domain_duplicate_timeout_background_and_source() -> void:
	for mode in ["conflict", "timeout", "background", "source"]:
		var peers := await _after_peers()
		assert_bool(peers[0].prepare_restored_after_shop_story("ab".repeat(32))).is_true()
		var descriptor: Dictionary = peers[0].restored_after_shop_story_for_view()
		assert_bool(peers[0].restored_after_shop_story_action("ready", 1, descriptor.pages[0])).is_true()
		await _until_comparison(func(): return not peers[1].get("_restored_after_shop_story_early").is_empty())
		var first: Dictionary = peers[1].get("_restored_after_shop_story_early").duplicate(true)
		var packet: PackedByteArray = first.packet
		assert_dict(OrdinaryAfterWire.decode(packet, 1)).is_empty()
		(
			assert_dict(RestoredAfterWire.decode(OrdinaryAfterWire.encode(RestoredAfterWire.decode(packet, 1)), 1))
			. is_empty()
		)
		assert_dict(RestoredAfterWire.decode(packet.slice(0, 71), 1)).is_empty()
		assert_object(peers[1].get("_restored_after_shop_story")).is_null()
		assert_int(peers[0].get("_connection").transport.send_packet(packet)).is_equal(OK)
		await get_tree().process_frame
		await get_tree().process_frame
		assert_dict(peers[1].get("_restored_after_shop_story_early")).is_equal(first)
		match mode:
			"conflict":
				var message := RestoredAfterWire.decode(packet, 1)
				message.digest = "cd".repeat(32)
				(
					assert_int(peers[0].get("_connection").transport.send_packet(RestoredAfterWire.encode(message)))
					. is_equal(OK)
				)
				await _until_comparison(func(): return not peers[1].error.is_empty())
				assert_str(peers[1].error).is_equal("conflicting_early_restored_after_shop_story")
			"timeout":
				peers[1].get("_restored_after_shop_story_early").time = (
					Time.get_ticks_msec() - EntryPages.RENDER_TIMEOUT_MS
				)
				assert_bool(peers[1].prepare_restored_after_shop_story("ab".repeat(32))).is_false()
				assert_str(peers[1].error).is_equal("restored_after_shop_story_timeout")
			"background":
				assert_bool(peers[1].prepare_restored_after_shop_story("cd".repeat(32))).is_false()
				assert_str(peers[1].error).is_not_empty()
			"source":
				peers[1].available = false
				assert_bool(peers[1].prepare_restored_after_shop_story("ab".repeat(32))).is_false()
		assert_dict(peers[1].restored_after_shop_story_receipt()).is_empty()
		for peer in peers:
			peer.stop()
		await get_tree().process_frame


func test_restored_post_shop_missing_matched_start_cannot_prepare_or_accept_readiness() -> void:
	var peers := await _after_peers(true, false, false)
	for peer in peers:
		assert_dict(peer.restored_episode_after_shop()).is_empty()
		assert_bool(peer.prepare_restored_after_shop_story("ab".repeat(32))).is_false()
	var source: Dictionary = peers[0].supplied.ending
	var message := {
		"kind": InputWire.Kind.STORY_READY,
		"player": 1,
		"session": source.session,
		"epoch": source.epoch,
		"tick": source.tick,
		"sequence": (1 << 16) | 1,
		"digest": "ab".repeat(32)
	}
	assert_int(peers[0].get("_connection").transport.send_packet(RestoredAfterWire.encode(message))).is_equal(OK)
	await _until_comparison(func(): return not peers[1].error.is_empty())
	assert_str(peers[1].error).is_equal("restored_after_shop_story_context_mismatch")
	assert_object(peers[1].get("_restored_after_shop_story")).is_null()
	for peer in peers:
		peer.stop()


func test_restored_post_shop_stale_deferred_identity_and_replaced_scene_cannot_open_or_complete() -> void:
	var peers := await _after_peers()
	var driver := _after_driver(peers[0], true)
	var original: Node = driver.test_current
	var generation: int = driver.get("_progress_generation")
	for ids in [
		[peers[0].get_instance_id(), original.get_instance_id(), generation - 1],
		[peers[1].get_instance_id(), original.get_instance_id(), generation]
	]:
		driver._open_restored_after_shop(ids[0], ids[1], ids[2])
		assert_int(driver.opened).is_equal(0)
		assert_object(peers[0].get("_restored_after_shop_story")).is_null()
	driver.test_current = auto_free(HeldEnding.new())
	driver._open_restored_after_shop(peers[0].get_instance_id(), original.get_instance_id(), generation)
	assert_str(driver.last_player_exit).is_equal("restored_after_shop_scene_replaced")
	assert_int(driver.opened).is_equal(0)
	assert_dict(driver.restored_after_shop_checkpoint()).is_empty()
	peers[1].stop()
	await get_tree().process_frame


func _new_after_peer() -> Node:
	return AfterPeer.new()

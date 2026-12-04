## Controlled completed announcement contracts; real native plans and story flow.
extends "res://test/network_mini_game_transition_test.gd"

const RestoredEntry := preload("res://scripts/network_mini_game_episode_entry.gd")
const RestoredEntryWire := preload("res://scripts/network_mini_game_entry_story_protocol.gd")
const OrdinaryEntryWire := preload("res://scripts/network_entry_story_protocol.gd")
const RestoredEntryOwner := preload("res://scripts/network_mini_game_entry_story_owner.gd")
const AnnouncementData := preload("res://scripts/network_episode_announcement.gd")
const EntryPages := preload("res://scripts/network_story_pages.gd")


class EntryPeer:
	extends AnnouncementPeer
	var owned_plan := {}
	var announcement := {}

	# Explicit agreed-plan and both-finish announcement authority for this layer.
	func restored_agreed_next_episode() -> Dictionary:
		return owned_plan.duplicate(true) if running() and available else {}

	func restored_announcement_receipt() -> Dictionary:
		return announcement.duplicate(true) if running() and available else {}

	func _process(delta: float) -> void:
		super._process(delta)
		if running() and _restored_entry_story != null and not _restored_entry_story.poll():
			_fail(_restored_entry_story.error)
		if (
			running()
			and not _restored_entry_story_early.is_empty()
			and Time.get_ticks_msec() >= _restored_entry_story_early.time + EntryPages.RENDER_TIMEOUT_MS
		):
			_fail("restored_entry_story_timeout")


class FastEntry:
	extends "res://scripts/network_mini_game_entry_story_owner.gd"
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


func _entry_plan(source: Dictionary, kind := "shop", with_story := true) -> Dictionary:
	var reward := RestoredReward.build(source, -1)
	var plan := RestoredNext.new(Game.data_dir).build(source, reward, SEED)
	assert_dict(plan).is_not_empty()
	# Controlled script contract around an independently parsed native plan.
	plan.kind = kind
	plan.entry = {"stop": kind, "section": 1, "map": PackedInt32Array(), "screens": [], "autosave": false}
	if kind == "level":
		plan.entry["lvl_file_num"] = 1
		plan.entry["next_level"] = 2
	if with_story:
		plan.entry.screens = [
			{"directive": "]W  00[", "text": PackedStringArray(["FIRST"])},
			{"directive": "]W  10[", "text": PackedStringArray(["SECOND"])},
			{"directive": "]C", "text": PackedStringArray()}
		]
	_reseal(plan)
	return plan


func _announcement_for(plan: Dictionary) -> Dictionary:
	var descriptor := AnnouncementData.build(plan)
	return ReturnData.receipt(descriptor, ReturnData.final_context(descriptor.script, descriptor.context))


func test_restored_entry_keeps_native_values_and_requires_exact_both_finish_receipts() -> void:
	for source in [_reward_source(false), _reward_source(true)]:
		var reward := RestoredReward.build(source, 0 if source.ending.script.jump_back_to_episode1 else -1)
		var plan := RestoredNext.new(Game.data_dir).build(source, reward, SEED)
		var receipt := _announcement_for(plan)
		assert_dict(RestoredEntry.derive(plan, {})).is_empty()
		var route := RestoredEntry.derive(plan, receipt)
		assert_dict(route).is_not_empty()
		assert_dict(route.request).is_empty()
		assert_dict(route.settings).is_equal(plan.settings)
		assert_dict(route.script).is_equal(plan.entry)
		assert_dict(route.script_inputs).is_equal(plan.script_inputs)
		assert_dict(route.source_script_inputs).is_equal(plan.source_script_inputs)
		assert_array(Array(route.carry)).is_equal(Array(plan.carry))
		assert_dict(route.history).is_equal(plan.history)
		var changed := receipt.duplicate(true)
		changed.source = "ee".repeat(32)
		assert_dict(RestoredEntry.derive(plan, changed)).is_empty()
	var source := _reward_source()
	for kind in ["level", "shop"]:
		var plan := _entry_plan(source, kind)
		var receipt := _announcement_for(plan)
		var route := RestoredEntry.derive(plan, receipt, {}, {}, "ab".repeat(32))
		assert_str(route.stage).is_equal("story")
		var finish := ReturnData.receipt(route.story, ReturnData.final_context(plan.entry, route.story.context))
		var ready := RestoredEntry.derive(plan, receipt, finish, {}, "ab".repeat(32))
		assert_str(ready.stage).is_equal(kind)
		assert_dict(ready.request).is_empty()
		assert_bool(RestoredEntry.valid(ready, plan, receipt, finish, {}, "ab".repeat(32))).is_true()
		finish.context.warning_red = not finish.context.warning_red
		assert_dict(RestoredEntry.derive(plan, receipt, finish, {}, "ab".repeat(32))).is_empty()


func test_restored_entry_blocks_unaccounted_effects_and_rejects_ordinary_or_unsealed_plans() -> void:
	var source := _reward_source()
	for effect in ["autosave", "mini_game", "songs", "map", "bad_story"]:
		var plan := _entry_plan(source, "level", false)
		match effect:
			"autosave":
				plan.entry.autosave = true
			"mini_game":
				plan.entry["mini_game"] = "galaga"
			"songs":
				plan.entry["songs"] = PackedInt32Array([2])
			"map":
				plan.entry.map = PackedInt32Array([1, 7])
			"bad_story":
				plan.entry.screens = [{"directive": "]?", "text": PackedStringArray()}]
		_reseal(plan)
		var route := RestoredEntry.derive(plan, _announcement_for(plan))
		assert_str(route.stage).is_equal("blocked")
		assert_str(route.reason).is_not_empty()
		assert_dict(route.request).is_empty()
	var plan := _entry_plan(source)
	var receipt := _announcement_for(plan)
	plan.settings.difficulty += 1
	assert_dict(RestoredEntry.derive(plan, receipt)).is_empty()
	plan.erase("domain")
	_reseal(plan)
	assert_dict(RestoredEntry.derive(plan, _announcement_for(plan))).is_empty()


func _entry_peers(kind := "shop", with_story := true) -> Array:
	var source := _reward_source()
	var plan := _entry_plan(source, kind, with_story)
	var peers := [auto_free(EntryPeer.new()), auto_free(EntryPeer.new())]
	for i in 2:
		peers[i].role = i + 1
		peers[i].supplied = source.duplicate(true)
		peers[i].owned_plan = plan.duplicate(true)
		peers[i].announcement = _announcement_for(plan)
		peers[i].descriptor = {"session": source.ending.session, "epoch": source.ending.epoch}
		add_child(peers[i])
	assert_int(peers[0].get("_connection").transport.host(27830)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27830)).is_equal(OK)
	await _until_comparison(func(): return peers[0].running() and peers[1].running())
	return peers


func _entry_session(peer: Node, delayed := false) -> Node:
	var driver: Node = auto_free(TransitionSession.new())
	driver.backend = peer
	driver.delayed = delayed
	driver.platform_name = func(): return "Android"
	driver.test_current = auto_free(HeldEnding.new())
	driver.current_scene = func(): return driver.test_current
	driver.scene_change = func(path: String, initialize: Callable):
		if path == driver.LOBBY_SCENE:
			return driver.test_current
		assert_str(path).is_equal(driver.RESTORED_ENTRY_STORY_SCENE)
		var owner: Node = auto_free(load(path).instantiate())
		assert_object(owner.get_script()).is_same(RestoredEntryOwner)
		owner.set_script(FastEntry)
		assert_bool(initialize.call(owner)).is_true()
		driver.test_current = owner
		driver.opened += 1
		add_child(owner)
		return owner
	driver.get("_restored_transition").set("_plan", peer.owned_plan.duplicate(true))
	driver.continuing = true
	driver.set("_mini_return_checkpoint", {"route": peer.mini_game_return_owner().descriptor()})
	driver.set("_restored_announcement_scene", driver.test_current)
	driver.set(
		"_restored_announcement_checkpoint",
		{"plan": peer.owned_plan.duplicate(true), "receipt": peer.announcement.duplicate(true), "held": true}
	)
	add_child(driver)
	return driver


func _clear_entry_drivers(drivers: Array) -> void:
	for driver in drivers:
		var current: Node = driver.test_current
		driver.stop()
		if current.is_inside_tree():
			remove_child(current)
	await get_tree().process_frame
	await get_tree().process_frame


func test_restored_original_entry_story_waits_for_guest_host_advance_and_both_fades_then_holds_shop() -> void:
	var peers := await _entry_peers()
	var epoch: int = peers[0].get("_pause").epoch
	var drivers := [_entry_session(peers[0]), _entry_session(peers[1], true)]
	await _until_comparison(func(): return drivers[0].opened == 1 and drivers[0].test_current.get("_page_ready"))
	var host: Node = drivers[0].test_current
	host._input(TyrianControls.key_event(KEY_SPACE))
	await _until_comparison(func(): return not peers[1].get("_restored_entry_story_early").is_empty())
	assert_object(peers[1].get("_restored_entry_story")).is_null()
	assert_int(drivers[1].opened).is_equal(0)
	drivers[1].delayed = false
	await _until_comparison(func(): return drivers[1].opened == 1 and drivers[1].test_current.get("_page_ready"))
	var guest: Node = drivers[1].test_current
	assert_bool(peers[1].restored_entry_story_action("advance", 1, guest.get("_digest"))).is_false()
	for page in [2]:
		await _until_comparison(
			func():
				return (
					host.get("_page") == page
					and host.get("_page_ready")
					and guest.get("_page") == page
					and guest.get("_page_ready")
				)
		)
		host._input(TyrianControls.key_event(KEY_SPACE))
	await _until_comparison(func(): return host.fading and guest.fading)
	host.finish_fade = true
	await get_tree().process_frame
	assert_dict(drivers[0].restored_entry_checkpoint()).is_empty()
	assert_dict(drivers[1].restored_entry_checkpoint()).is_empty()
	guest.finish_fade = true
	await _until_comparison(
		func():
			return (
				not drivers[0].restored_entry_checkpoint().is_empty()
				and not drivers[1].restored_entry_checkpoint().is_empty()
			)
	)
	var held: Dictionary = drivers[0].restored_entry_checkpoint()
	assert_dict(held).is_equal(drivers[1].restored_entry_checkpoint())
	assert_str(held.route.stage).is_equal("shop")
	assert_dict(held.route.request).is_empty()
	for i in 2:
		assert_int(drivers[i].opened).is_equal(1)
		assert_int(peers[i].get("_pause").epoch).is_equal(epoch)
		assert_object(peers[i].simulation_for_view()).is_null()
	peers[0].available = false
	assert_dict(drivers[0].restored_entry_checkpoint()).is_empty()
	await _clear_entry_drivers(drivers)


func test_restored_entry_without_story_holds_exact_destination_without_scene_or_request() -> void:
	for kind in ["shop", "level"]:
		var peers := await _entry_peers(kind, false)
		var drivers := [_entry_session(peers[0]), _entry_session(peers[1])]
		await _until_comparison(
			func():
				return (
					not drivers[0].restored_entry_checkpoint().is_empty()
					and not drivers[1].restored_entry_checkpoint().is_empty()
				)
		)
		for driver in drivers:
			assert_int(driver.opened).is_equal(0)
			assert_str(driver.restored_entry_checkpoint().route.stage).is_equal(kind)
			assert_dict(driver.restored_entry_checkpoint().route.request).is_empty()
		assert_dict(drivers[0].restored_entry_checkpoint()).is_equal(drivers[1].restored_entry_checkpoint())
		await _clear_entry_drivers(drivers)


func test_restored_entry_early_readiness_is_bounded_and_conflicts_background_and_source_fail_closed() -> void:
	for mode in ["background", "timeout", "conflict", "source"]:
		var peers := await _entry_peers()
		assert_bool(peers[0].prepare_restored_entry_story("ab".repeat(32))).is_true()
		var descriptor: Dictionary = peers[0].restored_entry_story_for_view()
		assert_bool(peers[0].restored_entry_story_action("ready", 1, descriptor.pages[0])).is_true()
		await _until_comparison(func(): return not peers[1].get("_restored_entry_story_early").is_empty())
		assert_object(peers[1].get("_restored_entry_story")).is_null()
		var first: Dictionary = peers[1].get("_restored_entry_story_early").duplicate(true)
		var packet: PackedByteArray = first.packet
		assert_dict(OrdinaryEntryWire.decode(packet, 1)).is_empty()
		(
			assert_dict(RestoredEntryWire.decode(OrdinaryEntryWire.encode(RestoredEntryWire.decode(packet, 1)), 1))
			. is_empty()
		)
		assert_dict(RestoredEntryWire.decode(packet.slice(0, 71), 1)).is_empty()
		assert_int(peers[0].get("_connection").transport.send_packet(packet)).is_equal(OK)
		await get_tree().process_frame
		await get_tree().process_frame
		assert_dict(peers[1].get("_restored_entry_story_early")).is_equal(first)
		match mode:
			"conflict":
				var message := RestoredEntryWire.decode(packet, 1)
				message.digest = "cd".repeat(32)
				(
					assert_int(peers[0].get("_connection").transport.send_packet(RestoredEntryWire.encode(message)))
					. is_equal(OK)
				)
				await _until_comparison(func(): return not peers[1].error.is_empty())
				assert_str(peers[1].error).is_equal("conflicting_early_restored_entry_story")
			"timeout":
				peers[1].get("_restored_entry_story_early").time = Time.get_ticks_msec() - EntryPages.RENDER_TIMEOUT_MS
				assert_bool(peers[1].prepare_restored_entry_story("ab".repeat(32))).is_false()
				assert_str(peers[1].error).is_equal("restored_entry_story_timeout")
			"background":
				assert_bool(peers[1].prepare_restored_entry_story("cd".repeat(32))).is_false()
				assert_str(peers[1].error).is_not_empty()
			"source":
				peers[1].announcement = {}
				assert_bool(peers[1].prepare_restored_entry_story("ab".repeat(32))).is_false()
		assert_dict(peers[1].restored_entry_story_receipt()).is_empty()
		for peer in peers:
			peer.stop()
		await get_tree().process_frame


func test_restored_entry_premature_controls_and_source_loss_cannot_expose_or_finish_a_view() -> void:
	var peers := await _entry_peers()
	peers[1].announcement = {}
	assert_dict(peers[1].restored_episode_entry()).is_empty()
	assert_bool(peers[1].prepare_restored_entry_story("ab".repeat(32))).is_false()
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
	assert_int(peers[0].get("_connection").transport.send_packet(RestoredEntryWire.encode(message))).is_equal(OK)
	await _until_comparison(func(): return not peers[1].error.is_empty())
	assert_str(peers[1].error).is_equal("restored_entry_story_context_mismatch")
	assert_object(peers[1].get("_restored_entry_story")).is_null()
	for peer in peers:
		peer.stop()
	await get_tree().process_frame
	peers = await _entry_peers()
	assert_bool(peers[0].prepare_restored_entry_story("ab".repeat(32))).is_true()
	var descriptor: Dictionary = peers[0].restored_entry_story_for_view()
	peers[0].available = false
	assert_dict(peers[0].restored_entry_story_for_view()).is_empty()
	assert_bool(peers[0].restored_entry_story_action("ready", 1, descriptor.pages[0])).is_false()
	assert_bool(peers[0].restored_entry_story_complete()).is_false()
	assert_dict(peers[0].restored_entry_story_receipt()).is_empty()
	for peer in peers:
		peer.stop()


func test_restored_entry_deferred_identity_and_scene_replacement_cannot_open_story() -> void:
	var peers := await _entry_peers()
	var driver := _entry_session(peers[0], true)
	var original: Node = driver.test_current
	var generation: int = driver.get("_progress_generation")
	for ids in [
		[peers[0].get_instance_id(), original.get_instance_id(), generation - 1],
		[peers[1].get_instance_id(), original.get_instance_id(), generation],
		[peers[0].get_instance_id(), peers[1].get_instance_id(), generation]
	]:
		driver._route_restored_entry(ids[0], ids[1], ids[2])
		assert_int(driver.opened).is_equal(0)
		assert_bool(original.released).is_false()
		assert_object(peers[0].get("_restored_entry_story")).is_null()
	driver.test_current = auto_free(HeldEnding.new())
	driver._route_restored_entry(peers[0].get_instance_id(), original.get_instance_id(), generation)
	assert_str(driver.last_player_exit).is_equal("restored_entry_scene_replaced")
	assert_int(driver.opened).is_equal(0)
	assert_dict(driver.restored_entry_checkpoint()).is_empty()
	peers[1].stop()
	await get_tree().process_frame

## Production post-shop backend/owner; earned ending/scene/script prerequisites are fixtures.
extends "res://test/network_episode_shop_scene_test.gd"

const PostWire := preload("res://scripts/network_after_shop_story_protocol.gd")
const PostFlow := preload("res://scripts/network_after_shop_story_connection.gd")
const PostLedger := preload("res://scripts/network_episode_after_shop.gd")


class FastPostOwner:
	extends "res://scripts/network_after_shop_story_owner.gd"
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


func _post_setup() -> Array:
	var setup := await _shop_drivers(true)
	var peers: Array = setup[0]
	for peer in peers:
		assert_bool(peer.prepare_after_shop_story(1, "ab".repeat(32))).is_false()
		assert_dict(peer.next_episode_after_shop_request(1)).is_empty()
	assert_bool(setup[1][0].start_continuation_from_arcade()).is_true()
	setup[1][0]._move_progress_scene(Driver.LOBBY_SCENE)
	await _until(func(): return setup[1][0].episode_shop_checkpoint() and setup[1][1].episode_shop_checkpoint())
	return setup


func test_original_post_shop_pages_use_separate_sources_contexts_and_both_final_fades() -> void:
	var native: Node = ClassDB.instantiate("TyrianSim")
	_nodes.append(native)
	Mods.attach(native)
	(
		assert_bool(
			native.prepare_network_continuation(
				Game.data_dir, Fixture.configuration(), PackedInt32Array([3, 4, 5, 6, 1, 3, 2]), false
			)
		)
		. is_true()
	)
	var core: String = native.network_diagnostic_digest()
	var setup := await _post_setup()
	var peers: Array = setup[0]
	var drivers: Array = setup[1]
	var entry: Dictionary = peers[0].next_episode_entry(1)
	var owners := []
	for i in 2:
		var current: Array = setup[2][i]
		drivers[i].scene_change = func(path: String, prepare: Callable):
			assert_str(path).is_equal(Driver.AFTER_SHOP_STORY_SCENE)
			var owner := FastPostOwner.new()
			owner.scene_file_path = path
			_nodes.push_front(owner)
			assert_bool(prepare.call(owner)).is_true()
			current[0] = owner
			owners.append(owner)
			add_child(owner)
			return owner
		drivers[i]._process(0)
		await _until(func(): return owners.size() == i + 1 and owners[i].get("_page_ready"))
		if i == 0:
			owners[0]._input(Controls.key_event(KEY_SPACE))
			await _until(func(): return not peers[1].get("_after_shop_story_early").is_empty())
			assert_int(peers[0].after_shop_story_committed_page(1)).is_equal(0)
	await _until(
		func():
			return (
				owners[0].get("_page") == 2
				and owners[1].get("_page") == 2
				and owners[0].get("_page_ready")
				and owners[1].get("_page_ready")
			)
	)
	owners[1]._input(Controls.key_event(KEY_SPACE))
	await get_tree().process_frame
	assert_int(peers[0].after_shop_story_committed_page(1)).is_equal(1)
	owners[0]._input(Controls.key_event(KEY_SPACE))
	await _until(func(): return owners[0].fading and owners[1].fading)
	owners[0].finish_fade = true
	await get_tree().process_frame
	assert_dict(peers[0].next_episode_after_shop_request(1)).is_empty()
	owners[1].finish_fade = true
	await _until(func(): return peers[0].after_shop_story_complete(1) and peers[1].after_shop_story_complete(1))
	await _until(func(): return drivers[0].episode_shop_checkpoint() and drivers[1].episode_shop_checkpoint())
	assert_dict(peers[0].after_shop_story_receipt(1)).is_equal(peers[1].after_shop_story_receipt(1))
	assert_bool(peers[0].after_shop_story_receipt(1).initial.warning_red).is_true()
	assert_bool(peers[0].after_shop_story_receipt(1).context.warning_red).is_false()
	assert_bool(peers[0].story_context().warning_red).is_false()
	assert_dict(peers[0].next_episode_entry(1)).is_equal(entry)
	var request: Dictionary = peers[0].next_episode_after_shop_request(1)
	assert_bool(Next.valid_request(request)).is_true()
	assert_str(request.story_receipts.entry.source).is_equal(entry.source)
	assert_str(request.story_receipts.script.source).is_equal(peers[0].agreed_episode_shop_start(1).digest)
	assert_bool(request.story_receipts.entry.source != request.story_receipts.script.source).is_true()
	var prepared: Node = ClassDB.instantiate("TyrianSim")
	_nodes.append(prepared)
	Mods.attach(prepared)
	(
		assert_bool(
			prepared.prepare_network_continuation(
				Game.data_dir, request.configuration, request.carry, request.bonus_level
			)
		)
		. is_true()
	)
	assert_int(prepared.tick()).is_equal(0)
	assert_int(prepared.player_dict(0).cash).is_equal(-1)
	assert_int(prepared.player_dict(1).cash).is_equal(-9223372036854775807 - 1)
	for driver in drivers:
		assert_str(driver.last_player_exit).is_equal("episode_post_shop_story_agreed")
		assert_bool(driver.begin_after_shop_story()).is_false()
		# Recheck story scheduling without crossing this fixture's held native boundary.
		for attempt in 3:
			driver._queue_after_shop_story()
	await get_tree().process_frame
	assert_int(owners.size()).is_equal(2)
	assert_str(native.network_diagnostic_digest()).is_equal(core)


func test_early_post_shop_ready_conflict_timeout_background_and_source_fail_closed() -> void:
	for mode in ["conflict", "timeout", "background", "source"]:
		var setup := await _post_setup()
		var peers: Array = setup[0]
		assert_bool(peers[0].prepare_after_shop_story(1, "ab".repeat(32))).is_true()
		var descriptor: Dictionary = peers[0].after_shop_story_for_view(1)
		assert_bool(peers[0].mark_after_shop_story_ready(1, 1, descriptor.pages[0])).is_true()
		await _until(func(): return not peers[1].get("_after_shop_story_early").is_empty())
		var early: Dictionary = peers[1].get("_after_shop_story_early").duplicate(true)
		for duplicate in 3:
			peers[1]._receive_input(early.packet)
		assert_int(peers[1].get("_after_shop_story_early").time).is_equal(early.time)
		if mode == "conflict":
			var message := PostWire.decode(early.packet, 1)
			message.digest = "ff".repeat(32)
			peers[1]._receive_input(PostWire.encode(message))
		else:
			if mode == "timeout":
				peers[1].get("_after_shop_story_early").time = Time.get_ticks_msec() - Pages.RENDER_TIMEOUT_MS
			elif mode == "source":
				peers[1].entry_parser.after_shop.screens[0].text = PackedStringArray(["CHANGED"])
			(
				assert_bool(
					peers[1].prepare_after_shop_story(1, "cd".repeat(32) if mode == "background" else "ab".repeat(32))
				)
				. is_false()
			)
		assert_dict(peers[1].after_shop_story_receipt(1)).is_empty()
		for driver in setup[1]:
			driver.stop()


func test_post_shop_protocol_isolated_early_done_failed_send_and_release() -> void:
	var setup := await _post_setup()
	var peers: Array = setup[0]
	# The real owner captures its own frame below; this descriptor tests pure control data only.
	var descriptor: Dictionary = peers[0].next_episode_after_shop(1).story
	var flow := PostFlow.new()
	var context := {"session": "ab".repeat(16), "epoch": 2, "tick": 10, "decision": 1, "player": 1}
	assert_bool(flow.begin(context, descriptor)).is_true()
	assert_bool(flow.ready(1, descriptor.pages[0])).is_true()
	var message: Dictionary = flow.pages.take_messages()[0]
	var packet := PostWire.encode(message)
	assert_int(packet.size()).is_equal(72)
	assert_dict(PostWire.decode(packet, 1)).is_equal(message)
	assert_dict(PostWire.decode(packet, 2)).is_empty()
	assert_dict(EntryWire.decode(packet, 1)).is_empty()
	message.kind = StoryWire.Kind.STORY_DONE
	message.player = 2
	assert_bool(flow.receive(PostWire.encode(message))).is_false()
	assert_dict(flow.receipt()).is_empty()
	flow = PostFlow.new()
	assert_bool(flow.begin(context, descriptor)).is_true()
	assert_bool(flow.ready(1, descriptor.pages[0])).is_true()
	var transport := _transport()
	transport.failed = true
	assert_bool(flow.settle(transport)).is_false()
	assert_dict(flow.receipt()).is_empty()
	var owner := FastPostOwner.new()
	_nodes.push_front(owner)
	assert_bool(owner.bind(peers[0], 1)).is_true()
	var done := []
	owner.completed.connect(func(): done.append(true))
	add_child(owner)
	await _until(func(): return owner.get("_page_ready"))
	owner.release()
	owner.finished.emit(owner.get("_source"))
	peers[0].changed.emit()
	assert_array(done).is_empty()


func test_post_shop_ledger_retains_unsupported_effects_and_rejects_wrong_receipts() -> void:
	var setup := await _post_setup()
	var peers: Array = setup[0]
	var entry: Dictionary = peers[0].next_episode_entry(1)
	var original: Dictionary = peers[0].agreed_episode_shop_start(1)
	for reason in ["autosave", "mini_game", "unplayed_songs", "unsupported_stop", "nested_shop", "unapplied_map"]:
		var choice := original.duplicate(true)
		choice.script.screens = []
		match reason:
			"autosave":
				choice.script.autosave = true
			"mini_game":
				choice.script["mini_game"] = {}
			"unplayed_songs":
				choice.script["songs"] = PackedInt32Array([25])
			"unsupported_stop":
				choice.kind = "title"
				choice.script.stop = "title"
			"nested_shop":
				choice.kind = "shop"
				choice.script.stop = "shop"
			"unapplied_map":
				choice.script["map"] = PackedInt32Array([1, 7])
		choice.erase("digest")
		choice["digest"] = StoryData.digest(choice)
		var route := PostLedger.derive(choice, entry)
		assert_str(route.stage).is_equal("blocked")
		assert_str(route.reason).is_equal(reason)
		assert_dict(route.script).is_equal(choice.script)
		assert_dict(route.request).is_empty()
	assert_dict(PostLedger.derive(original, entry, entry.story_receipt)).is_empty()


func test_backend_load_manifest_waits_for_both_story_receipts_and_preserves_history() -> void:
	var setup := await _post_setup()
	var peers: Array = setup[0]
	var before: Dictionary = peers[0].episode_history()
	for peer in peers:
		assert_dict(peer.next_episode_load_manifest(1)).is_empty()
		assert_bool(peer.prepare_after_shop_story(1, "ab".repeat(32))).is_true()
	var descriptor: Dictionary = peers[0].after_shop_story_for_view(1)
	for page in range(1, descriptor.pages.size() + 1):
		for peer in peers:
			assert_bool(peer.mark_after_shop_story_ready(1, page, descriptor.pages[page - 1])).is_true()
		assert_bool(peers[0].request_after_shop_story_advance(1, page, descriptor.pages[page - 1])).is_true()
		await _until(
			func():
				return (
					peers[0].after_shop_story_committed_page(1) == page
					and peers[1].after_shop_story_committed_page(1) == page
				)
		)
	var final := StoryData.final_context(descriptor.script, descriptor.context)
	assert_bool(peers[0].mark_after_shop_story_finished(1, final)).is_true()
	assert_dict(peers[0].next_episode_load_manifest(1)).is_empty()
	assert_bool(peers[1].mark_after_shop_story_finished(1, final)).is_true()
	await _until(func(): return peers[0].after_shop_story_complete(1) and peers[1].after_shop_story_complete(1))
	var manifest: Dictionary = peers[0].next_episode_load_manifest(1)
	assert_dict(manifest).is_not_empty()
	assert_dict(peers[1].next_episode_load_manifest(1)).is_equal(manifest)
	assert_dict(manifest.request).is_equal(peers[0].next_episode_after_shop_request(1))
	assert_dict(manifest.previous_history).is_equal(before)
	assert_bool(manifest.history.repeated).is_true()
	assert_dict(peers[0].episode_history()).is_equal(before)
	manifest.history.initial_episode = 1
	manifest.request.configuration.loadout1[4] = 99
	assert_dict(peers[0].next_episode_load_manifest(1)).is_equal(peers[1].next_episode_load_manifest(1))
	peers[0].source[3].repeated = true
	assert_dict(peers[0].next_episode_load_manifest(1)).is_empty()

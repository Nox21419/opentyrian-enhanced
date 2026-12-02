## Production backend/owner with explicit eligible-ending and script-oracle fixtures.
extends "res://test/network_next_episode_test.gd"

const BackendFixture := preload("res://test/network_next_episode_agreement_test.gd")
const EligibleBackend := BackendFixture.EligibleBackend
const EntryOwner := preload("res://scripts/network_entry_story_owner.gd")
const EntryWire := preload("res://scripts/network_entry_story_protocol.gd")
const EntryFlow := preload("res://scripts/network_entry_story_connection.gd")
const Driver := preload("res://scripts/network_session.gd")
const Controls := preload("res://scripts/controls.gd")
const Pages := preload("res://scripts/network_story_pages.gd")
const StoryWire := preload("res://scripts/network_protocol.gd")


class ShopParser:
	extends RefCounted
	var response := {"stop": "shop", "section": 1, "map": PackedInt32Array([1, 7]), "screens": [], "autosave": false}
	var after_shop := {
		"stop": "level",
		"lvl_file_num": 1,
		"next_level": 2,
		"screens": [],
		"bonus": false,
		"normal_bonus": false,
		"autosave": false
	}

	func episode_available(_episode: int) -> bool:
		return true

	func run_script(
		_episode: int, section: int, _difficulty: int, _ship: int, _alive: bool, _cubes: int, _two: bool, _timed: int
	) -> Dictionary:
		return (response if section == 1 else after_shop).duplicate(true)


class FastOwner:
	extends "res://scripts/network_entry_story_owner.gd"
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


class Checkpoint:
	extends Node
	var released := false

	func release() -> void:
		released = true


func _until(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 5000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func _entry_pair(shop := false) -> Array:
	var source := _wrap_source()
	var peers := [EligibleBackend.new(), EligibleBackend.new()]
	for i in 2:
		peers[i].role = i + 1
		peers[i].source = source.duplicate(true)
		peers[i].outcome = _reward_for(source)
		var parser: RefCounted = ShopParser.new() if shop else ScriptFixture.new()
		parser.response.screens = [
			{"directive": "]W  00[", "text": PackedStringArray(["FIRST"])},
			{"directive": "]W  10[", "text": PackedStringArray(["SECOND"])},
			{"directive": "]C", "text": PackedStringArray()}
		]
		peers[i].entry_parser = parser
		_nodes.append(peers[i])
		add_child(peers[i])
	assert_int(peers[0]._connection.transport.host(27758)).is_equal(OK)
	assert_int(peers[1]._connection.transport.join("127.0.0.1", 27758)).is_equal(OK)
	await _until(func(): return peers[0].running() and peers[1].running())
	assert_bool(peers[0].prepare_next_episode(1)).is_true()
	await _until(
		func(): return not peers[0].agreed_next_episode(1).is_empty() and not peers[1].agreed_next_episode(1).is_empty()
	)
	var descriptor: Dictionary = peers[0].episode_announcement_descriptor(1)
	for peer in peers:
		assert_bool(peer.prepare_episode_announcement(1)).is_true()
		assert_bool(peer.announcement_action(1, "ready", 1, descriptor.pages[0])).is_true()
	assert_bool(peers[0].announcement_action(1, "advance", 1, descriptor.pages[0])).is_true()
	await _until(
		func(): return peers[0].announcement_committed_page(1) == 1 and peers[1].announcement_committed_page(1) == 1
	)
	for peer in peers:
		assert_bool(peer.announcement_action(1, "finish", 1, "", descriptor.context)).is_true()
	await _until(func(): return peers[0].announcement_complete(1) and peers[1].announcement_complete(1))
	return peers


func test_session_original_pages_staggered_readiness_host_input_and_both_final_fades() -> void:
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
	var peers := await _entry_pair()
	var owners := []
	var drivers := []
	for i in 2:
		var driver := Driver.new()
		_nodes.push_front(driver)
		add_child(driver)
		driver.set_process(false)
		driver.backend = peers[i]
		peers[i].changed.connect(driver._queue_progress)
		driver.continuing = true
		driver.platform_name = func(): return "Android"
		driver.set("_progress", Driver.Progress.ENDING_WAIT)
		driver.set("_story_sequence", 1)
		driver.set("_story_done", true)
		driver.last_player_exit = "episode_announcement_agreed"
		var old := Checkpoint.new()
		old.scene_file_path = Driver.ANNOUNCEMENT_SCENE
		_nodes.append(old)
		add_child(old)
		driver.set("_story_scene", old)
		var current := [old]
		driver.current_scene = func(): return current[0]
		driver.scene_change = func(path: String, prepare: Callable):
			assert_str(path).is_equal(Driver.ENTRY_STORY_SCENE)
			var owner := FastOwner.new()
			owner.scene_file_path = path
			_nodes.push_front(owner)
			assert_bool(prepare.call(owner)).is_true()
			current[0] = owner
			owners.append(owner)
			add_child(owner)
			return owner
		driver._process(0)
		await _until(func(): return owners.size() == i + 1 and owners[i].get("_page_ready"))
		assert_bool(old.released).is_true()
		drivers.append(driver)
		if i == 0:
			owners[0]._input(Controls.key_event(KEY_SPACE))
			await _until(func(): return not peers[1].get("_entry_story_early").is_empty())
			assert_int(peers[0].entry_story_committed_page(1)).is_equal(0)
	await _until(
		func(): return owners[0].get("_page") == 2 and owners[0].get("_page_ready") and owners[1].get("_page_ready")
	)
	owners[1]._input(Controls.key_event(KEY_SPACE))
	await get_tree().process_frame
	assert_int(peers[0].entry_story_committed_page(1)).is_equal(1)
	owners[0]._input(Controls.key_event(KEY_SPACE))
	await _until(func(): return owners[0].fading and owners[1].fading)
	assert_dict(peers[0].next_episode_entry_request(1)).is_empty()
	owners[0].finish_fade = true
	await get_tree().process_frame
	assert_bool(peers[0].entry_story_complete(1)).is_false()
	owners[1].finish_fade = true
	await _until(func(): return peers[0].entry_story_complete(1) and peers[1].entry_story_complete(1))
	await _until(func(): return drivers[0].ending_checkpoint() and drivers[1].ending_checkpoint())
	assert_dict(peers[0].entry_story_receipt(1)).is_equal(peers[1].entry_story_receipt(1))
	assert_dict(peers[0].entry_story_receipt(1)).is_not_empty()
	assert_bool(peers[0].story_context().warning_red).is_true()
	assert_bool(peers[0].entry_story_receipt(1).initial.warning_red).is_false()
	assert_str(peers[0].next_episode_entry(1).stage).is_equal("level")
	assert_bool(Next.valid_request(peers[0].next_episode_entry_request(1))).is_true()
	for driver in drivers:
		assert_str(driver.last_player_exit).is_equal("episode_entry_story_agreed")
		assert_bool(driver.begin_episode_entry_story()).is_false()
		# This fixture owns story flow only; full native auto-routing has its own suite.
		for attempt in 3:
			driver._queue_entry_story()
	await get_tree().process_frame
	assert_int(owners.size()).is_equal(2)
	assert_str(native.network_diagnostic_digest()).is_equal(core)


func test_early_ready_is_bounded_and_conflicting_duplicate_fails_closed() -> void:
	var peers := await _entry_pair()
	assert_bool(peers[0].prepare_entry_story(1, "ab".repeat(32))).is_true()
	var descriptor: Dictionary = peers[0].entry_story_for_view(1)
	assert_bool(peers[0].mark_entry_story_ready(1, 1, descriptor.pages[0])).is_true()
	await _until(func(): return not peers[1].get("_entry_story_early").is_empty())
	var early: Dictionary = peers[1].get("_entry_story_early").duplicate(true)
	for duplicate in 3:
		peers[1]._receive_input(early.packet)
	assert_int(peers[1].get("_entry_story_early").time).is_equal(early.time)
	var message := EntryWire.decode(early.packet, 1)
	message.digest = "ff".repeat(32)
	peers[1]._receive_input(EntryWire.encode(message))
	assert_bool(peers[1].running()).is_false()
	assert_str(peers[1].error).is_equal("conflicting_early_entry_story")
	assert_dict(peers[1].entry_story_receipt(1)).is_empty()


func test_background_mismatch_timeout_and_source_changes_cannot_issue_receipt() -> void:
	for mode in ["background", "timeout", "source"]:
		var peers := await _entry_pair()
		assert_bool(peers[0].prepare_entry_story(1, "ab".repeat(32))).is_true()
		var descriptor: Dictionary = peers[0].entry_story_for_view(1)
		assert_bool(peers[0].mark_entry_story_ready(1, 1, descriptor.pages[0])).is_true()
		await _until(func(): return not peers[1].get("_entry_story_early").is_empty())
		if mode == "timeout":
			peers[1].get("_entry_story_early").time = Time.get_ticks_msec() - Pages.RENDER_TIMEOUT_MS
		elif mode == "source":
			peers[1].entry_parser.response.screens[0].text = PackedStringArray(["CHANGED"])
		(
			assert_bool(peers[1].prepare_entry_story(1, "cd".repeat(32) if mode == "background" else "ab".repeat(32)))
			. is_false()
		)
		assert_dict(peers[1].entry_story_receipt(1)).is_empty()
		for peer in peers:
			peer.stop()


func test_entry_story_codec_and_early_done_cannot_commit_another_domain() -> void:
	var peers := await _entry_pair()
	assert_bool(peers[0].prepare_entry_story(1, "ab".repeat(32))).is_true()
	var descriptor: Dictionary = peers[0].entry_story_for_view(1)
	var flow := EntryFlow.new()
	(
		assert_bool(
			flow.begin({"session": "ab".repeat(16), "epoch": 2, "tick": 10, "decision": 1, "player": 1}, descriptor)
		)
		. is_true()
	)
	assert_bool(flow.ready(1, descriptor.pages[0])).is_true()
	var message: Dictionary = flow.pages.take_messages()[0]
	var packet := EntryWire.encode(message)
	assert_int(packet.size()).is_equal(72)
	assert_dict(EntryWire.decode(packet, 1)).is_equal(message)
	assert_dict(EntryWire.decode(packet, 2)).is_empty()
	assert_dict(EntryWire.decode(packet.slice(1), 1)).is_empty()
	assert_dict(EntryWire.decode(StoryWire.encode(message), 1)).is_empty()
	message.kind = StoryWire.Kind.STORY_DONE
	message.player = 2
	assert_bool(flow.receive(EntryWire.encode(message))).is_false()
	assert_dict(flow.receipt()).is_empty()
	var failed := _transport()
	failed.failed = true
	flow = EntryFlow.new()
	(
		assert_bool(
			flow.begin({"session": "ab".repeat(16), "epoch": 2, "tick": 10, "decision": 1, "player": 1}, descriptor)
		)
		. is_true()
	)
	assert_bool(flow.ready(1, descriptor.pages[0])).is_true()
	assert_bool(flow.settle(failed)).is_false()
	assert_str(flow.error).is_equal("entry_story_send_failed")
	assert_dict(flow.receipt()).is_empty()


func test_release_and_changed_source_cannot_report_completion() -> void:
	var peers := await _entry_pair()
	var owner := FastOwner.new()
	_nodes.push_front(owner)
	assert_bool(owner.bind(peers[0], 1)).is_true()
	var completed := []
	owner.completed.connect(func(): completed.append(true))
	add_child(owner)
	await _until(func(): return owner.get("_page_ready"))
	owner.release()
	owner.finished.emit(owner.get("_source"))
	peers[0].changed.emit()
	assert_array(completed).is_empty()
	var other := FastOwner.new()
	_nodes.push_front(other)
	assert_bool(other.bind(peers[0], 1)).is_true()
	var failed := []
	other.failed.connect(func(reason: String): failed.append(reason))
	add_child(other)
	await _until(func(): return other.get("_page_ready"))
	peers[0].entry_parser.response.screens[0].text = PackedStringArray(["CHANGED SOURCE"])
	other._sync()
	assert_array(failed).is_equal(["entry_story_source_changed"])
	assert_dict(peers[0].entry_story_receipt(1)).is_empty()
	assert_array(completed).is_empty()


func test_backend_shop_preview_requires_owned_entry_receipts_and_retains_sources() -> void:
	var peers := await _entry_pair(true)
	for peer in peers:
		assert_dict(peer.next_episode_shop_preview(1)).is_empty()
		assert_bool(peer.prepare_entry_story(1, "ab".repeat(32))).is_true()
	var descriptor: Dictionary = peers[0].entry_story_for_view(1)
	for page in range(1, descriptor.pages.size() + 1):
		for peer in peers:
			assert_bool(peer.mark_entry_story_ready(1, page, descriptor.pages[page - 1])).is_true()
		assert_bool(peers[0].request_entry_story_advance(1, page, descriptor.pages[page - 1])).is_true()
		await _until(
			func():
				return peers[0].entry_story_committed_page(1) == page and peers[1].entry_story_committed_page(1) == page
		)
	var final := StoryData.final_context(descriptor.script, descriptor.context)
	assert_bool(peers[0].mark_entry_story_finished(1, final)).is_true()
	assert_dict(peers[0].next_episode_shop_preview(1)).is_empty()
	assert_dict(peers[0].agreed_episode_shop_start(1)).is_empty()
	assert_bool(peers[1].mark_entry_story_finished(1, final)).is_true()
	await _until(func(): return peers[0].entry_story_complete(1) and peers[1].entry_story_complete(1))
	var choice: Dictionary = peers[0].next_episode_shop_preview(1)
	assert_dict(choice).is_not_empty()
	assert_dict(choice).is_equal(peers[1].next_episode_shop_preview(1))
	assert_int(choice.section).is_equal(7)
	assert_str(choice.source_entry).is_equal(peers[0].next_episode_entry(1).digest)
	assert_str(choice.settings.seed).is_equal(peers[0].agreed_next_episode(1).settings.seed)
	choice.settings.loadout1[4] = 99
	assert_int(peers[0].next_episode_shop_preview(1).settings.loadout1[4]).is_equal(1)
	assert_bool(peers[1].propose_episode_shop_start(1)).is_false()
	assert_bool(peers[0].prepare_episode_shop_start(1)).is_true()
	assert_dict(peers[0].agreed_episode_shop_start(1)).is_empty()
	assert_object(peers[1].get("_episode_shop")).is_null()
	assert_bool(peers[0].propose_episode_shop_start(1)).is_true()
	assert_bool(peers[0].propose_episode_shop_start(1)).is_true()
	await _until(
		func():
			return (
				not peers[0].agreed_episode_shop_start(1).is_empty()
				and not peers[1].agreed_episode_shop_start(1).is_empty()
			)
	)
	var agreed: Dictionary = peers[0].agreed_episode_shop_start(1)
	assert_dict(agreed).is_equal(peers[1].agreed_episode_shop_start(1))
	assert_str(agreed.source_entry).is_equal(choice.source_entry)
	assert_str(agreed.settings.seed).is_equal(choice.settings.seed)
	agreed.settings.loadout1[4] = 99
	assert_int(peers[0].agreed_episode_shop_start(1).settings.loadout1[4]).is_equal(1)
	peers[1].eligible = false
	assert_dict(peers[1].agreed_episode_shop_start(1)).is_empty()
	peers[1].eligible = true
	assert_dict(peers[1].agreed_episode_shop_start(1)).is_not_empty()
	peers[0].entry_parser.after_shop.next_level = 99
	assert_dict(peers[0].agreed_episode_shop_start(1)).is_empty()
	assert_str(peers[0].error).is_equal("episode_shop_source_changed")
	peers[0].eligible = false
	assert_dict(peers[0].next_episode_shop_preview(1)).is_empty()

	for peer in peers:
		peer.stop()
		assert_object(peer.get("_episode_shop")).is_null()

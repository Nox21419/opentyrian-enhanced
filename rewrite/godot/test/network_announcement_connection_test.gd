## Eligible-phase contract fixture. Real ENet/views, not earned-run evidence.
extends "res://test/network_episode_credits_test.gd"

const Adapter := preload("res://scripts/network_episode_announcement_connection.gd")
const AnnouncementWire := preload("res://scripts/network_announcement_protocol.gd")
const Lobby := preload("res://scripts/lan_lobby.gd")
const Driver := preload("res://scripts/network_session.gd")
const StoryWire := preload("res://scripts/network_protocol.gd")


class Backend:
	extends Node
	signal changed
	var role := 1
	var value := {}
	var alive := true
	var adapter := Adapter.new()
	var transport := Lobby.new()

	func _ready() -> void:
		add_child(transport)
		transport.packet_received.connect(_receive)
		transport.changed.connect(func(): changed.emit())

	func running() -> bool:
		return alive and transport.connected

	func player_for_view() -> int:
		return role

	func agreed_next_episode(_sequence: int) -> Dictionary:
		return {"digest": value.source} if not value.is_empty() else {}

	func episode_end_plan(_sequence: int) -> Dictionary:
		return {"digest": value.source, "presentation": ["announcement"]}

	func episode_announcement_descriptor(_sequence: int) -> Dictionary:
		return value.duplicate(true)

	func prepare_episode_announcement(_sequence: int) -> bool:
		if adapter.pages == null:
			if not adapter.begin(
				{"session": "ab".repeat(16), "epoch": 2, "tick": 10, "decision": 1, "player": role}, value
			):
				return false
		return _settle()

	func announcement_for_view(_sequence: int) -> Dictionary:
		return adapter.descriptor()

	func announcement_committed_page(_sequence: int) -> int:
		return adapter.pages.committed_page()

	func announcement_complete(_sequence: int) -> bool:
		return adapter.complete()

	func announcement_action(_sequence: int, action: String, page := 1, digest := "", context := {}) -> bool:
		var accepted := false
		match action:
			"ready":
				accepted = adapter.ready(page, digest)
			"advance":
				accepted = adapter.advance(page, digest)
			"finish":
				accepted = adapter.finish(context)
		return accepted and _settle()

	func _receive(packet: PackedByteArray) -> void:
		if adapter.pages == null:
			prepare_episode_announcement(1)
		if adapter.receive(packet):
			_settle()

	func _settle() -> bool:
		var ok := adapter.settle(transport)
		changed.emit()
		return ok

	func stop() -> void:
		alive = false
		transport.close()

	func _exit_tree() -> void:
		stop()


class FastOwner:
	extends "res://scripts/network_episode_announcement_owner.gd"
	var fading := false
	var finish_fade := false

	func fade_palette(_steps: int, first := 0, last := 255, _surf := VGA_SCREEN) -> void:
		vga.set_palette(first, last)

	func fade_black(_steps: int, _surf := VGA_SCREEN) -> void:
		fading = true
		while not finish_fade and _live():
			await get_tree().process_frame


class Checkpoint:
	extends Node
	var released := false

	func release() -> void:
		released = true


class FailedTransport:
	extends Node

	func send_packet(_packet: PackedByteArray) -> Error:
		return ERR_CONNECTION_ERROR


func _announcement_descriptor() -> Dictionary:
	# Presentation contract fixture only; backend source agreement is tested separately.
	var plan := {"settings": {"episode": 2}}
	plan["digest"] = StoryData.digest(plan)
	return preload("res://scripts/network_episode_announcement.gd").build(plan)


func _backend_pair() -> Array:
	var pair := [Backend.new(), Backend.new()]
	for i in 2:
		pair[i].role = i + 1
		pair[i].value = _announcement_descriptor()
		_nodes.append(pair[i])
		add_child(pair[i])
	assert_int(pair[0].transport.host(27755)).is_equal(OK)
	assert_int(pair[1].transport.join("127.0.0.1", 27755)).is_equal(OK)
	await _wait_for(func(): return pair[0].transport.connected and pair[1].transport.connected)
	return pair


func test_real_enet_owner_route_waits_for_guest_and_both_final_fades() -> void:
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
	var pair := await _backend_pair()
	var owners := []
	var drivers := []
	for i in 2:
		var driver := Driver.new()
		_nodes.push_front(driver)
		add_child(driver)
		driver.set_process(false)
		driver.backend = pair[i]
		pair[i].changed.connect(driver._queue_progress)
		driver.continuing = true
		driver.platform_name = func(): return "Android"
		var old := Checkpoint.new()
		_nodes.append(old)
		add_child(old)
		driver.set("_story_scene", old)
		driver.set("_story_sequence", 1)
		var current := [old]
		driver.current_scene = func(): return current[0]
		driver.scene_change = func(path: String, prepare: Callable):
			if path != Driver.ANNOUNCEMENT_SCENE:
				var replacement := Checkpoint.new()
				replacement.scene_file_path = path
				_nodes.push_front(replacement)
				current[0] = replacement
				add_child(replacement)
				return replacement
			var owner := FastOwner.new()
			owner.scene_file_path = path
			_nodes.push_front(owner)
			assert_bool(prepare.call(owner)).is_true()
			current[0] = owner
			owners.append(owner)
			add_child(owner)
			return owner
		driver.set("_progress", Driver.Progress.ENDING_WAIT)
		assert_bool(driver.begin_episode_announcement()).is_true()
		assert_bool(old.released).is_true()
		assert_str(current[0].scene_file_path).is_equal(Driver.ANNOUNCEMENT_SCENE)
		drivers.append(driver)
		await _wait_for(func(): return owners[i].get("_page_ready"))
		if i == 0:
			owners[0]._input(TyrianControls.key_event(KEY_SPACE))
			await get_tree().process_frame
			assert_int(pair[0].announcement_committed_page(1)).is_equal(0)
	await _wait_for(func(): return owners[0].fading and owners[1].fading)
	assert_bool(drivers[0].ending_checkpoint()).is_false()
	owners[0].finish_fade = true
	await get_tree().process_frame
	assert_bool(pair[0].announcement_complete(1)).is_false()
	owners[1].finish_fade = true
	await _wait_for(func(): return drivers[0].ending_checkpoint() and drivers[1].ending_checkpoint())
	for i in 2:
		assert_str(drivers[i].last_player_exit).is_equal("episode_announcement_agreed")
		assert_bool(drivers[i].begin_episode_announcement()).is_false()
		assert_bool(pair[i].adapter.receipt().is_empty()).is_false()
	assert_bool(pair[1].announcement_action(1, "advance", 1, pair[1].value.pages[0])).is_false()
	assert_bool(pair[1].announcement_complete(1)).is_true()
	assert_str(native.network_diagnostic_digest()).is_equal(core)
	var failures := []
	owners[0].failed.connect(func(reason: String): failures.append(reason))
	owners[0]._input(TyrianControls.key_event(KEY_ESCAPE))
	owners[0]._input(TyrianControls.key_event(KEY_ESCAPE))
	await _wait_for(func(): return not drivers[0].continuing and not drivers[1].continuing)
	assert_array(failures).is_equal(["left_announcement"])


func test_announcement_codec_has_separate_domain_and_rejects_truncation_or_wrong_sender() -> void:
	var flow := Adapter.new()
	(
		assert_bool(
			flow.begin(
				{"session": "ab".repeat(16), "epoch": 2, "tick": 10, "decision": 1, "player": 1},
				_announcement_descriptor()
			)
		)
		. is_true()
	)
	assert_bool(flow.ready(1, flow.descriptor().pages[0])).is_true()
	var message: Dictionary = flow.pages.take_messages()[0]
	var packet := AnnouncementWire.encode(message)
	assert_int(packet.size()).is_equal(72)
	assert_dict(AnnouncementWire.decode(packet, 1)).is_equal(message)
	assert_dict(AnnouncementWire.decode(packet, 2)).is_empty()
	assert_dict(AnnouncementWire.decode(packet.slice(1), 1)).is_empty()
	assert_dict(AnnouncementWire.decode(StoryWire.encode(message), 1)).is_empty()
	var malformed := packet.duplicate()
	malformed[0] = 0
	assert_dict(AnnouncementWire.decode(malformed, 1)).is_empty()


func test_owner_release_and_changed_source_cannot_report_success() -> void:
	var pair := await _backend_pair()
	var owner := FastOwner.new()
	_nodes.push_front(owner)
	assert_bool(owner.bind(pair[0], 1)).is_true()
	var completed := []
	owner.completed.connect(func(): completed.append(true))
	add_child(owner)
	await _wait_for(func(): return owner.get("_page_ready"))
	owner.release()
	owner.page_ready.emit(1, owner.page_digest(1))
	pair[0].changed.emit()
	await get_tree().process_frame
	assert_array(completed).is_empty()
	var other := FastOwner.new()
	_nodes.push_front(other)
	assert_bool(other.bind(pair[0], 1)).is_true()
	var failed := []
	other.failed.connect(func(reason: String): failed.append(reason))
	add_child(other)
	await _wait_for(func(): return other.get("_page_ready"))
	pair[0].value = {}
	pair[0].changed.emit()
	await _wait_for(func(): return failed.size() == 1)
	assert_str(failed[0]).is_equal("announcement_source_changed")


func test_stale_context_early_done_timeout_and_send_failure_fail_closed() -> void:
	var descriptor := _announcement_descriptor()
	var context := {"session": "ab".repeat(16), "epoch": 2, "tick": 10, "decision": 1, "player": 1}
	var owner := Adapter.new()
	assert_bool(owner.begin(context, descriptor)).is_true()
	assert_bool(owner.ready(1, descriptor.pages[0])).is_true()
	var message: Dictionary = owner.pages.take_messages()[0]
	message.player = 2
	message.epoch = 1
	assert_bool(owner.receive(AnnouncementWire.encode(message))).is_true()
	assert_int(owner.pages.committed_page()).is_equal(0)
	message.epoch = 2
	message.kind = StoryWire.Kind.STORY_DONE
	assert_bool(owner.receive(AnnouncementWire.encode(message))).is_false()
	assert_bool(owner.complete()).is_false()
	owner = Adapter.new()
	assert_bool(owner.begin(context, descriptor)).is_true()
	assert_bool(owner.ready(1, descriptor.pages[0])).is_true()
	owner.pages.set("_deadline", Time.get_ticks_msec())
	assert_bool(owner.poll()).is_false()
	owner = Adapter.new()
	assert_bool(owner.begin(context, descriptor)).is_true()
	assert_bool(owner.ready(1, descriptor.pages[0])).is_true()
	var transport := FailedTransport.new()
	_nodes.append(transport)
	assert_bool(owner.settle(transport)).is_false()
	assert_str(owner.error).is_equal("announcement_send_failed")
	assert_dict(owner.receipt()).is_empty()


func test_explicit_entry_and_focus_loss_preserve_checkpoint_ownership() -> void:
	var pair := await _backend_pair()
	var driver := Driver.new()
	_nodes.push_front(driver)
	add_child(driver)
	driver.set_process(false)
	driver.backend = pair[0]
	driver.continuing = true
	driver.platform_name = func(): return "Android"
	var old := Checkpoint.new()
	_nodes.append(old)
	add_child(old)
	var current := [old]
	driver.current_scene = func(): return current[0]
	driver.set("_story_scene", old)
	driver.set("_story_sequence", 1)
	var owners := []
	driver.scene_change = func(path: String, prepare: Callable):
		if path == Driver.ANNOUNCEMENT_SCENE:
			var owner := FastOwner.new()
			owner.scene_file_path = path
			_nodes.push_front(owner)
			assert_bool(prepare.call(owner)).is_true()
			owners.append(owner)
			current[0] = owner
			add_child(owner)
			return owner
		var replacement := Checkpoint.new()
		replacement.scene_file_path = path
		_nodes.push_front(replacement)
		current[0] = replacement
		add_child(replacement)
		return replacement
	assert_bool(driver.begin_episode_announcement()).is_false()
	assert_bool(old.released).is_false()
	driver.set("_progress", Driver.Progress.ENDING_WAIT)
	driver.platform_name = func(): return "Windows"
	assert_bool(driver.begin_episode_announcement()).is_false()
	driver.platform_name = func(): return "Android"
	var descriptor: Dictionary = pair[0].value
	pair[0].value = {}
	assert_bool(driver.begin_episode_announcement()).is_false()
	assert_bool(old.released).is_false()
	pair[0].value = descriptor
	assert_bool(driver.begin_episode_announcement()).is_true()
	await _wait_for(func(): return owners[0].get("_page_ready"))
	var owner: Node = owners[0]
	var identity := owner.get_instance_id()
	var generation: int = driver.get("_progress_generation")
	var retained: RefCounted = pair[0].adapter
	driver._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _wait_for(func(): return not driver.continuing)
	assert_str(driver.last_player_exit).is_equal("continuation_focus_lost")
	owner.finished.emit(owner.get("_source"))
	driver._story_completed(identity, generation)
	await get_tree().process_frame
	assert_bool(driver.continuing).is_false()
	assert_bool(driver.ending_checkpoint()).is_false()
	assert_bool(retained.complete()).is_false()

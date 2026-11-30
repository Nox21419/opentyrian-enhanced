extends "res://test/network_episode_end_test.gd"

const Credits := preload("res://scripts/network_episode_credits.gd")
const CreditsView := preload("res://scripts/network_episode_credits_view.gd")
const Pages := preload("res://scripts/network_story_pages.gd")
var _nodes: Array[Node] = []


class FastCredits:
	extends "res://scripts/network_episode_credits_view.gd"
	var pixels := {}
	var frames := 0
	var fading := false
	var hold_fade := false
	var released_fade := false

	func fade_palette(_steps: int, first := 0, last := 255, _surf := VGA_SCREEN) -> void:
		vga.set_palette(first, last)

	func fade_black(_steps: int, _surf := VGA_SCREEN) -> void:
		fading = true
		while hold_fade and not released_fade and _live():
			await get_tree().process_frame

	func present(surf := VGA_SCREEN) -> void:
		super.present(surf)
		if _page_ready and not fading:
			pixels[frames] = vga.indices(0)
			frames += 1


class OriginalReference:
	extends "res://scripts/story_screens.gd"
	var descriptor := {}
	var pixels := {}
	var frames := 0

	func _run() -> void:
		pass

	func fade_palette(_steps: int, first := 0, last := 255, _surf := VGA_SCREEN) -> void:
		vga.set_palette(first, last)

	func fade_black(_steps: int, _surf := VGA_SCREEN) -> void:
		pass

	func _credits_rng() -> RandomNumberGenerator:
		var rng := RandomNumberGenerator.new()
		rng.seed = descriptor.script.episode_credits.seed.hex_to_int()
		return rng

	func _credits_ships() -> Array:
		var ep: int = descriptor.script.episode_credits.episode
		return TyrianAssets.read_json("items.json")["episodes_1_3" if ep <= 3 else "episode_%d" % ep]["ships"]

	func _credits_ready() -> void:
		frames = 0
		pixels.clear()

	func _credits_should_stop() -> bool:
		return frames >= 66

	func _credits_capture_stop() -> bool:
		return false

	func present(surf := VGA_SCREEN) -> void:
		super.present(surf)
		pixels[frames] = vga.indices(0)
		frames += 1


class UnavailableCredits:
	extends FastCredits

	func _credits_available(_count: int, _lines: PackedStringArray) -> bool:
		return super._credits_available(0, PackedStringArray())


func after_test() -> void:
	for node in _nodes:
		if is_instance_valid(node):
			node.free()
	_nodes.clear()
	Music.release_streams()
	Sfx.release_streams()
	await get_tree().process_frame
	await get_tree().process_frame
	super.after_test()


func _credits_descriptor() -> Dictionary:
	for ep in [3, 4, 5]:
		var source := _ending_context(ep)
		var value := Credits.build(source[0], source[1], source[2], source[3], "ab".repeat(16))
		if not value.is_empty():
			return value
	assert_bool(false).override_failure_message("no original wrap credits found").is_true()
	return {}


func _wait_for(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 5000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func test_credits_condition_and_descriptors_cover_all_five_original_endings() -> void:
	for ep in range(1, 6):
		var source := _ending_context(ep)
		var value := Credits.build(source[0], source[1], source[2], source[3], "ab".repeat(16))
		assert_bool(value.is_empty()).is_equal(not (ep > 2 and source[2].script.jump_back_to_episode1))
		if not value.is_empty():
			assert_bool(Credits.valid(value)).is_true()
	var descriptor := _credits_descriptor()
	var changed := descriptor.duplicate(true)
	changed.script.episode_credits.episode = 1
	assert_bool(Credits.valid(changed)).is_false()
	changed = descriptor.duplicate(true)
	changed.source = "ff".repeat(32)
	assert_bool(Credits.valid(changed)).is_false()


func test_original_frames_match_seeded_network_scroll_without_guest_game_context() -> void:
	var descriptor := _credits_descriptor()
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
	var reference := OriginalReference.new()
	reference.descriptor = descriptor
	_nodes.append(reference)
	add_child(reference)
	await reference.play_credits()
	var view := FastCredits.new()
	_nodes.append(view)
	assert_bool(view.bind_credits(descriptor, 2, Game.data_dir)).is_true()
	add_child(view)
	await _wait_for(func(): return view.frames >= 66)
	# Include the first text entering the scroll, not only the opening artwork.
	for frame in 66:
		(
			assert_bool(view.pixels[frame] == reference.pixels[frame])
			. override_failure_message("credits frame %d" % frame)
			. is_true()
		)
	view.set("_active", false)
	assert_str(native.network_diagnostic_digest()).is_equal(core)


func test_host_skip_uses_both_ready_commit_and_both_final_fade_receipts() -> void:
	var descriptor := _credits_descriptor()
	var coordinators := [Pages.new(), Pages.new()]
	var views := []
	var finished := []
	var requests := []
	for i in 2:
		assert_bool(coordinators[i].configure("ab".repeat(16), 2, i + 1, 10, 1, descriptor)).is_true()
		var view := FastCredits.new()
		view.hold_fade = true
		_nodes.append(view)
		views.append(view)
		assert_bool(view.bind_credits(descriptor, i + 1, Game.data_dir)).is_true()
		view.page_ready.connect(func(page: int, digest: String): coordinators[i].ready(page, digest, 1))
		view.advance_requested.connect(
			func(page: int, digest: String):
				requests.append(i)
				coordinators[i].request_advance(page, digest, 2)
		)
		view.finished.connect(
			func(_source: String):
				finished.append(i)
				coordinators[i].finish(view.context_state(), 3)
		)
		add_child(view)
		await _wait_for(func(): return view.get("_page_ready"))
		if i == 0:
			view._input(TyrianControls.key_event(KEY_SPACE))
			await _wait_for(func(): return requests.size() == 1)
			assert_int(coordinators[0].committed_page()).is_equal(0)
	views[1]._input(TyrianControls.key_event(KEY_SPACE))
	await get_tree().process_frame
	assert_array(requests).is_equal([0])
	for _round in 4:
		for i in 2:
			for message in coordinators[i].take_messages():
				assert_bool(coordinators[1 - i].receive(message, 2)).is_true()
	for i in 2:
		assert_int(coordinators[i].committed_page()).is_equal(1)
		assert_bool(views[i].commit_page(1, views[i].page_digest(1))).is_true()
	await _wait_for(func(): return views[0].fading and views[1].fading)
	assert_array(finished).is_empty()
	views[0].released_fade = true
	await _wait_for(func(): return finished.size() == 1)
	assert_bool(coordinators[0].complete()).is_false()
	views[1].released_fade = true
	await _wait_for(func(): return finished.size() == 2)
	for i in 2:
		for message in coordinators[i].take_messages():
			assert_bool(coordinators[1 - i].receive(message, 3)).is_true()
	assert_bool(coordinators[0].complete() and coordinators[1].complete()).is_true()


func test_unavailable_assets_and_early_or_wrong_commits_never_report_finish() -> void:
	var descriptor := _credits_descriptor()
	var unavailable := UnavailableCredits.new()
	_nodes.append(unavailable)
	assert_bool(unavailable.bind_credits(descriptor, 1, Game.data_dir)).is_true()
	var finished := []
	unavailable.finished.connect(func(_source: String): finished.append(true))
	add_child(unavailable)
	await _wait_for(func(): return not unavailable.error.is_empty())
	assert_str(unavailable.error).is_equal("missing_credits_assets")
	assert_array(finished).is_empty()
	var early := FastCredits.new()
	_nodes.append(early)
	assert_bool(early.bind_credits(descriptor, 1, Game.data_dir)).is_true()
	assert_bool(early.commit_page(1, early.page_digest(1))).is_false()
	var wrong := FastCredits.new()
	_nodes.append(wrong)
	assert_bool(wrong.bind_credits(descriptor, 1, Game.data_dir)).is_true()
	add_child(wrong)
	await _wait_for(func(): return wrong.get("_page_ready"))
	assert_bool(wrong.commit_page(1, "ff".repeat(32))).is_false()
	assert_array(finished).is_empty()


func test_exit_during_final_fade_cancels_finish_and_stale_presentation() -> void:
	var view := FastCredits.new()
	view.hold_fade = true
	_nodes.append(view)
	assert_bool(view.bind_credits(_credits_descriptor(), 1, Game.data_dir)).is_true()
	var finished := []
	view.finished.connect(func(_source: String): finished.append(true))
	add_child(view)
	await _wait_for(func(): return view.get("_page_ready"))
	assert_bool(view.commit_page(1, view.page_digest(1))).is_true()
	await _wait_for(func(): return view.fading)
	remove_child(view)
	var pixels: PackedByteArray = view.vga.indices(0)
	view.released_fade = true
	view.present()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_array(finished).is_empty()
	assert_bool(view.vga.indices(0) == pixels).is_true()

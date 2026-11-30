extends GdUnitTestSuite

const TableView := preload("res://scripts/network_high_score_table_view.gd")
const Scores := preload("res://scripts/high_scores.gd")
const Story := preload("res://scripts/story_screens.gd")
var _nodes: Array[Node] = []
var _old_episode := 0
var _old_scores := []
var _old_red := false


class Backend:
	extends Node
	signal changed
	var role := 1
	var actions := []
	var red := false
	var stage := {
		"source": "ab".repeat(32),
		"digest": "cd".repeat(32),
		"phase": "table",
		"serial": 2,
		"text": "",
		"entry": {"source": "ab".repeat(32), "table": 11, "slot": 0},
		"rows":
		[
			{"score": 1200, "name": "HOST *", "difficulty": 2},
			{"score": 200, "name": "OLD", "difficulty": 1},
			{"score": 100, "name": "LAST", "difficulty": 1}
		]
	}

	func running() -> bool:
		return true

	func story_context() -> Dictionary:
		return {"warning_red": red}

	func player_for_view() -> int:
		return role

	func high_scores_for_view() -> Dictionary:
		return stage.duplicate(true)

	func high_score_action(action: String, serial: int, _name := "", _cancel := false) -> bool:
		actions.append([action, serial])
		return true

	func commit() -> void:
		stage.serial = 3
		stage.phase = "done"
		stage.digest = "ef".repeat(32)
		changed.emit()


class FastTable:
	extends "res://scripts/network_high_score_table_view.gd"

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame


class Reference:
	extends "res://scripts/story_screens.gd"
	var table_ready := false
	var leave := false

	func _run() -> void:
		await _show_table(11, 0, false)

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame

	func _wait_high_score_table() -> void:
		table_ready = true
		while not leave and is_inside_tree():
			await get_tree().process_frame


func before_test() -> void:
	assert_bool(ClassDB.class_call_static("TyrianVga", "load_assets", Game.data_dir)).is_true()
	_old_episode = Game.episode
	_old_scores = Scores.t2k_high_scores.duplicate(true)
	_old_red = Story.warning_red


func after_test() -> void:
	for node in _nodes:
		if is_instance_valid(node):
			node.free()
	_nodes.clear()
	Game.episode = _old_episode
	Scores.t2k_high_scores = _old_scores
	Story.warning_red = _old_red
	Music.release_streams()
	Sfx.release_streams()
	await get_tree().process_frame
	await get_tree().process_frame


func _wait(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 5000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func _backend(role := 1) -> Node:
	var backend := Backend.new()
	backend.role = role
	_nodes.append(backend)
	add_child(backend)
	return backend


func _view(backend: Node) -> Node:
	var view := FastTable.new()
	_nodes.push_front(view)
	assert_bool(view.bind(backend)).is_true()
	add_child(view)
	return view


func _press(view: Node) -> void:
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_SPACE
	view._input(key)


func test_original_host_table_pixels_owned_rows_and_final_fade() -> void:
	var backend := _backend()
	backend.red = true
	Game.episode = 1
	Scores.t2k_high_scores = []
	for i in 20:
		Scores.t2k_high_scores.append(backend.stage.rows.duplicate(true))
	Story.warning_red = true
	var reference := Reference.new()
	_nodes.append(reference)
	add_child(reference)
	await _wait(func(): return reference.table_ready)
	var expected: PackedByteArray = reference.vga.indices(0)
	var colors: PackedByteArray = reference.vga.palette_bytes()
	remove_child(reference)
	await get_tree().process_frame
	# Deliberately different local state must not affect the network table.
	Game.episode = 5
	Scores.t2k_high_scores = []
	Story.warning_red = false
	var view := _view(backend)
	await _wait(func(): return view.get("_table_ready"))
	assert_bool(view.vga.indices(0) == expected).is_true()
	assert_bool(view.vga.palette_bytes() == colors).is_true()
	view.vga.image(0).save_png(ProjectSettings.globalize_path("res://../../build/network-table-host.png"))
	assert_array(backend.actions).is_equal([["ready", 2]])
	_press(view)
	await _wait(func(): return backend.actions.size() == 2)
	assert_array(backend.actions.back()).is_equal(["advance", 2])
	var finished := []
	view.completed.connect(func(stage: Dictionary): finished.append(stage))
	backend.commit()
	assert_array(finished).is_empty()
	await _wait(func(): return finished.size() == 1)
	assert_bool(view.get("_active")).is_false()
	assert_array(Scores.t2k_high_scores).is_empty()
	assert_int(Game.episode).is_equal(5)


func test_guest_cannot_advance_and_release_preserves_replacement() -> void:
	var backend := _backend(2)
	var view := _view(backend)
	await _wait(func(): return view.get("_table_ready"))
	_press(view)
	await get_tree().process_frame
	assert_array(backend.actions).is_equal([["ready", 2]])
	view.vga.image(0).save_png(ProjectSettings.globalize_path("res://../../build/network-table-guest.png"))
	view.release()
	view.vga.clear(0, 17)
	var pixels: PackedByteArray = view.vga.indices(0)
	backend.commit()
	for i in 20:
		await get_tree().process_frame
	assert_bool(view.vga.indices(0) == pixels).is_true()
	assert_int(backend.changed.get_connections().size()).is_equal(0)


func test_release_during_entry_fade_cannot_draw_or_become_ready() -> void:
	var backend := _backend()
	var view := _view(backend)
	await get_tree().process_frame
	view.release()
	view.vga.clear(0, 17)
	var pixels: PackedByteArray = view.vga.indices(0)
	for i in 40:
		await get_tree().process_frame
	assert_bool(view.vga.indices(0) == pixels).is_true()
	assert_array(backend.actions).is_empty()


func test_release_during_glow_or_final_fade_never_completes_or_redraws() -> void:
	for final_fade in [false, true]:
		var backend := _backend()
		var view := _view(backend)
		var completed := []
		view.completed.connect(func(stage: Dictionary): completed.append(stage))
		if final_fade:
			await _wait(func(): return view.get("_table_ready"))
			backend.commit()
			await get_tree().process_frame
			await get_tree().process_frame
		else:
			await _wait(func(): return view.get("_frame_count_max") == 6)
		view.release()
		view.vga.clear(0, 17)
		var pixels: PackedByteArray = view.vga.indices(0)
		var palette: PackedByteArray = view.vga.palette_bytes()
		for i in 40:
			await get_tree().process_frame
		assert_bool(view.vga.indices(0) == pixels).is_true()
		assert_bool(view.vga.palette_bytes() == palette).is_true()
		assert_array(completed).is_empty()


func test_host_glow_skip_requests_advance_once_but_waits_for_backend_commit() -> void:
	var backend := _backend()
	var view := _view(backend)
	await _wait(func(): return view.get("_frame_count_max") == 6)
	_press(view)
	await _wait(func(): return backend.actions.size() == 2)
	assert_array(backend.actions).is_equal([["ready", 2], ["advance", 2]])
	assert_bool(view.get("_active")).is_true()
	_press(view)
	await get_tree().process_frame
	assert_int(backend.actions.size()).is_equal(2)
	view.release()

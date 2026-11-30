extends GdUnitTestSuite

const NameView := preload("res://scripts/network_high_score_name_view.gd")
var _nodes: Array[Node] = []


class Backend:
	extends Node
	signal changed
	var role := 1
	var alive := true
	var actions := []
	var stage := {
		"source": "ab".repeat(32),
		"digest": "cd".repeat(32),
		"phase": "name",
		"serial": 1,
		"text": "",
		"entry": {"source": "ab".repeat(32), "score": 1200, "player": 0, "mutators": 0}
	}

	func running() -> bool:
		return alive

	func player_for_view() -> int:
		return role

	func high_scores_for_view() -> Dictionary:
		return stage.duplicate(true)

	func high_score_action(action: String, serial: int, name := "", cancel := false) -> bool:
		actions.append([action, serial, name, cancel])
		if action == "edit":
			stage.text = name
		changed.emit()
		return true

	func commit_table() -> void:
		stage.phase = "table"
		stage.serial = 2
		changed.emit()


class FastName:
	extends "res://scripts/network_high_score_name_view.gd"

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame


class Reference:
	extends "res://scripts/story_screens.gd"
	var result := {}

	func _run() -> void:
		result = await _enter_name(1200, 0, true, false, 0, 1.0)

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame


func after_test() -> void:
	for node in _nodes:
		if is_instance_valid(node):
			node.free()
	_nodes.clear()
	Music.release_streams()
	Sfx.release_streams()
	await get_tree().process_frame
	await get_tree().process_frame


func _wait(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 5000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func _key(view: Node, code: int, unicode := 0) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.unicode = unicode
	event.pressed = true
	view._unhandled_input(event)


func _view(role: int) -> Array:
	var backend := Backend.new()
	backend.role = role
	_nodes.append(backend)
	add_child(backend)
	var view := FastName.new()
	_nodes.push_front(view)
	assert_bool(view.bind(backend)).is_true()
	add_child(view)
	await _wait(func(): return view.get("_name_ready"))
	return [view, backend]


func test_host_uses_original_pixels_and_input_and_waits_for_saved_table() -> void:
	var reference := Reference.new()
	_nodes.append(reference)
	add_child(reference)
	await _wait(func(): return reference.get("_name_ready"))
	var pixels: PackedByteArray = reference.vga.indices(0)
	_key(reference, KEY_ENTER)
	await _wait(func(): return not reference.result.is_empty())
	remove_child(reference)
	var pair := await _view(1)
	var view: Node = pair[0]
	var backend: Node = pair[1]
	assert_bool(view.vga.indices(0) == pixels).is_true()
	view.vga.image(0).save_png(ProjectSettings.globalize_path("res://../../build/network-name-host.png"))
	_key(view, KEY_A, 97)
	await _wait(func(): return backend.stage.text == "A")
	_key(view, KEY_ENTER)
	await _wait(func(): return backend.actions.any(func(action: Array): return action[0] == "submit"))
	assert_bool(view.get("_active")).is_true()
	assert_array(backend.actions.back()).is_equal(["submit", 1, "A", false])
	var completed := []
	view.completed.connect(func(table: Dictionary): completed.append(table))
	backend.commit_table()
	assert_int(completed.size()).is_equal(1)
	assert_bool(view.get("_active")).is_false()
	backend.changed.emit()
	assert_int(completed.size()).is_equal(1)


func test_guest_mirrors_host_text_and_ignores_name_input_without_keyboard() -> void:
	var reference := Reference.new()
	_nodes.append(reference)
	add_child(reference)
	await _wait(func(): return reference.get("_name_ready"))
	var expected: PackedByteArray = reference.vga.indices(0)
	_key(reference, KEY_ENTER)
	await _wait(func(): return not reference.result.is_empty())
	remove_child(reference)
	var pair := await _view(2)
	var view: Node = pair[0]
	var backend: Node = pair[1]
	var before: PackedByteArray = view.vga.indices(0)
	assert_bool(before.slice(0, 320 * 170) == expected.slice(0, 320 * 170)).is_true()
	var palette: PackedByteArray = view.vga.palette_bytes()
	_key(view, KEY_A, 97)
	_key(view, KEY_ENTER)
	await get_tree().process_frame
	assert_int(backend.actions.size()).is_equal(1)
	assert_str(backend.actions[0][0]).is_equal("ready")
	backend.stage.text = "HOST NAME"
	backend.changed.emit()
	assert_str(view.get("_name_text")).is_equal("HOST NAME")
	await get_tree().process_frame
	await get_tree().process_frame
	view.vga.image(0).save_png(ProjectSettings.globalize_path("res://../../build/network-name-guest.png"))
	assert_bool(view.vga.indices(0).slice(0, 320 * 50) == before.slice(0, 320 * 50)).is_true()
	assert_bool(view.vga.palette_bytes() == palette).is_true()
	assert_bool(view.get("_name_keyboard_requested")).is_false()
	backend.commit_table()
	await _wait(func(): return not view.get("name_entry"))
	assert_bool(view.get("name_entry")).is_false()
	assert_int(backend.actions.size()).is_equal(1)


func test_host_cancel_and_release_cancel_callbacks_and_preserve_replacement_frame() -> void:
	var pair := await _view(1)
	var view: Node = pair[0]
	var backend: Node = pair[1]
	_key(view, KEY_ESCAPE)
	await _wait(func(): return backend.actions.any(func(action: Array): return action[0] == "submit"))
	assert_bool(backend.actions.back()[3]).is_true()
	view.release()
	view.vga.clear(0, 17)
	var pixels: PackedByteArray = view.vga.indices(0)
	backend.commit_table()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_bool(view.vga.indices(0) == pixels).is_true()
	assert_int(backend.changed.get_connections().size()).is_equal(0)


func test_release_during_entry_fade_cannot_draw_or_report_ready_afterward() -> void:
	var backend := Backend.new()
	_nodes.append(backend)
	add_child(backend)
	var view := FastName.new()
	_nodes.push_front(view)
	assert_bool(view.bind(backend)).is_true()
	add_child(view)
	await get_tree().process_frame
	view.release()
	view.vga.clear(0, 17)
	var pixels: PackedByteArray = view.vga.indices(0)
	for i in 20:
		await get_tree().process_frame
	assert_bool(view.vga.indices(0) == pixels).is_true()
	assert_array(backend.actions).is_empty()

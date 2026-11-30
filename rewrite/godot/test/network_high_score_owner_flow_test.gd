extends GdUnitTestSuite

const Owner := preload("res://scripts/network_high_score_owner.gd")
var _nodes: Array[Node] = []


class Backend:
	extends Node
	signal changed
	var alive := true
	var done := false
	var actions := []
	var prepared := 0
	var effects_done := true
	var effects_prepared := 0
	var published := 0
	var publish_ok := true
	var effect_ending := "ab".repeat(32)
	var events := []
	var stage := {"source": "ab".repeat(32), "phase": "done", "serial": 1}

	func running() -> bool:
		return alive

	func story_complete(_decision: int) -> bool:
		return true

	func episode_end_plan(_decision: int) -> Dictionary:
		return {"digest": "ab".repeat(32)}

	func prepare_high_scores(_decision: int) -> bool:
		events.append("high_scores")
		prepared += 1
		return true

	func prepare_episode_effects(_decision: int) -> bool:
		effects_prepared += 1
		events.append("effects")
		return true

	func episode_effects_complete() -> bool:
		return effects_done

	func episode_effect_descriptor(_decision: int) -> Dictionary:
		return {"ending": effect_ending, "digest": "cd".repeat(32)}

	func episode_effect_receipt() -> Dictionary:
		return {"descriptor": "cd".repeat(32)}

	func publish_episode_effects(source: String) -> bool:
		if not publish_ok or not effects_done or source != "cd".repeat(32):
			return false
		if published == 0:
			published += 1
			events.append("publish")
		return true

	func high_scores_for_view() -> Dictionary:
		return stage.duplicate(true)

	func high_scores_complete() -> bool:
		return done

	func high_score_action(action: String, serial: int) -> bool:
		actions.append([action, serial])
		changed.emit()
		return true


class View:
	extends Node
	signal completed(stage: Dictionary)
	signal failed(reason: String)
	var released := false

	func bind(_backend: Node) -> bool:
		return true

	func release() -> void:
		released = true


class TestOwner:
	extends "res://scripts/network_high_score_owner.gd"

	func _make_view(_phase: String) -> Node:
		return View.new()


func after_test() -> void:
	for node in _nodes:
		if is_instance_valid(node):
			node.free()
	_nodes.clear()
	await get_tree().process_frame
	await get_tree().process_frame


func _wait(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 5000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func _backend() -> Node:
	var backend := Backend.new()
	_nodes.append(backend)
	add_child(backend)
	return backend


func test_done_waits_for_peer_and_back_leaves_retained_checkpoint_once() -> void:
	var backend := _backend()
	var owner := TestOwner.new()
	_nodes.push_front(owner)
	assert_bool(owner.bind(backend, 1)).is_true()
	var completed := []
	var failed := []
	owner.completed.connect(func(): completed.append(true))
	owner.failed.connect(func(reason: String): failed.append(reason))
	add_child(owner)
	await _wait(func(): return backend.actions.size() == 2)
	assert_array(backend.actions).is_equal([["ready", 1], ["finish", 1]])
	assert_array(completed).is_empty()
	var black := PackedByteArray()
	black.resize(320 * 200)
	assert_bool(owner.vga.indices(0) == black).is_true()
	assert_bool(owner.vga.image(0).get_pixel(0, 0) == Color.BLACK).is_true()
	backend.done = true
	backend.changed.emit()
	await _wait(func(): return completed.size() == 1)
	backend.changed.emit()
	await get_tree().process_frame
	assert_int(completed.size()).is_equal(1)
	owner._input(TyrianControls.key_event(KEY_ESCAPE))
	owner._input(TyrianControls.key_event(KEY_ESCAPE))
	assert_array(failed).is_equal(["left_ending"])
	assert_bool(backend.alive).is_true()


func test_child_completion_releases_before_next_stage_and_final_readiness() -> void:
	var backend := _backend()
	backend.stage.phase = "name"
	var owner := TestOwner.new()
	_nodes.push_front(owner)
	assert_bool(owner.bind(backend, 1)).is_true()
	add_child(owner)
	await _wait(func(): return is_instance_valid(owner.get("_view")))
	var first: Node = owner.get("_view")
	backend.stage.phase = "table"
	backend.stage.serial = 2
	backend.changed.emit()
	await get_tree().process_frame
	assert_object(owner.get("_view")).is_same(first)
	first.completed.emit(backend.stage)
	assert_bool(first.released).is_true()
	assert_object(owner.get("_view")).is_null()
	await _wait(func(): return is_instance_valid(owner.get("_view")))
	var second: Node = owner.get("_view")
	backend.stage.phase = "done"
	backend.stage.serial = 3
	backend.changed.emit()
	await get_tree().process_frame
	assert_array(backend.actions).is_empty()
	second.completed.emit(backend.stage)
	await _wait(func(): return backend.actions.size() == 2)
	assert_array(backend.actions).is_equal([["ready", 3], ["finish", 3]])


func test_release_before_start_and_stale_generation_cannot_prepare_or_draw() -> void:
	var backend := _backend()
	var owner: Node = load("res://scenes/network_high_score_owner.tscn").instantiate()
	_nodes.push_front(owner)
	assert_bool(owner.bind(backend, 1)).is_true()
	add_child(owner)
	owner.release()
	owner.vga.clear(0, 17)
	var pixels: PackedByteArray = owner.vga.indices(0)
	backend.changed.emit()
	owner._sync(0)
	await get_tree().process_frame
	assert_int(backend.prepared).is_equal(0)
	assert_array(backend.actions).is_empty()
	assert_bool(owner.vga.indices(0) == pixels).is_true()


func test_invalid_child_lineage_fails_once_without_progressing_or_signalling_done() -> void:
	var backend := _backend()
	backend.stage.phase = "name"
	var owner := TestOwner.new()
	_nodes.push_front(owner)
	assert_bool(owner.bind(backend, 1)).is_true()
	var failed := []
	owner.failed.connect(func(reason: String): failed.append(reason))
	add_child(owner)
	await _wait(func(): return is_instance_valid(owner.get("_view")))
	var view: Node = owner.get("_view")
	view.completed.emit({"source": "ab".repeat(32), "serial": 99})
	assert_array(failed).is_equal(["high_score_view_lineage_changed"])
	assert_bool(view.released).is_true()
	backend.changed.emit()
	await get_tree().process_frame
	assert_array(backend.actions).is_empty()
	assert_object(owner.get("_view")).is_null()


func test_black_wait_requires_effect_agreement_before_publication_and_scores() -> void:
	var backend := _backend()
	backend.effects_done = false
	var owner := TestOwner.new()
	_nodes.push_front(owner)
	assert_bool(owner.bind(backend, 1)).is_true()
	add_child(owner)
	await _wait(func(): return backend.effects_prepared == 1)
	assert_int(backend.prepared).is_equal(0)
	assert_int(backend.published).is_equal(0)
	assert_object(owner.get("_view")).is_null()
	var black := PackedByteArray()
	black.resize(320 * 200)
	assert_bool(owner.vga.indices(0) == black).is_true()
	backend.effects_done = true
	backend.changed.emit()
	await _wait(func(): return backend.prepared == 1)
	assert_array(backend.events).is_equal(["effects", "publish", "high_scores"])
	backend.changed.emit()
	await get_tree().process_frame
	assert_int(backend.published).is_equal(1)
	assert_int(backend.prepared).is_equal(1)


func test_wait_cancellation_and_reentry_cannot_publish_from_stale_owner() -> void:
	var backend := _backend()
	backend.effects_done = false
	var first := TestOwner.new()
	_nodes.push_front(first)
	assert_bool(first.bind(backend, 1)).is_true()
	add_child(first)
	await _wait(func(): return backend.effects_prepared == 1)
	var failures := []
	first.failed.connect(func(reason: String): failures.append(reason))
	first._input(TyrianControls.key_event(KEY_ESCAPE))
	first.release()
	backend.effects_done = true
	backend.changed.emit()
	first._sync(0)
	await get_tree().process_frame
	assert_array(failures).is_equal(["left_ending"])
	assert_int(backend.published).is_equal(0)
	var second := TestOwner.new()
	_nodes.push_front(second)
	assert_bool(second.bind(backend, 1)).is_true()
	add_child(second)
	await _wait(func(): return backend.prepared == 1)
	assert_int(backend.published).is_equal(1)


func test_wrong_effect_lineage_or_rejected_publication_never_opens_scores() -> void:
	for wrong_lineage in [true, false]:
		var backend := _backend()
		backend.effect_ending = "ff".repeat(32) if wrong_lineage else "ab".repeat(32)
		backend.publish_ok = wrong_lineage
		var owner := TestOwner.new()
		_nodes.push_front(owner)
		assert_bool(owner.bind(backend, 1)).is_true()
		var failures := []
		owner.failed.connect(func(reason: String): failures.append(reason))
		add_child(owner)
		await _wait(func(): return failures.size() == 1)
		assert_int(backend.prepared).is_equal(0)
		assert_int(backend.published).is_equal(0)


func test_recreated_owner_uses_backend_publication_receipt_without_duplicate_banners() -> void:
	var backend := _backend()
	var first := TestOwner.new()
	_nodes.push_front(first)
	assert_bool(first.bind(backend, 1)).is_true()
	add_child(first)
	await _wait(func(): return backend.prepared == 1)
	first.release()
	var second := TestOwner.new()
	_nodes.push_front(second)
	assert_bool(second.bind(backend, 1)).is_true()
	add_child(second)
	await _wait(func(): return backend.prepared == 2)
	assert_int(backend.published).is_equal(1)

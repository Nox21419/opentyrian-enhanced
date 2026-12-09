## Original renderer/input with real ENet; qualifying provenance remains controlled.
extends "res://test/network_mini_game_replay_high_score_connection_test.gd"

const ReplayOwner := preload("res://scripts/network_mini_game_replay_high_score_owner.gd")
const OriginalViews := preload("res://test/network_high_score_scene_connection_test.gd")
var _owners: Array[Node] = []


class HeldReplayTable:
	extends OriginalViews.FastTable
	var hold_final := false
	var final_entered := false

	func fade_black(steps: int, surf := VGA_SCREEN) -> void:
		if _table_ready:
			final_entered = true
			while hold_final and _live():
				await get_tree().process_frame
		await super.fade_black(steps, surf)


class FastReplayOwner:
	extends "res://scripts/network_mini_game_replay_high_score_owner.gd"

	func _make_view(phase: String) -> Node:
		if phase == "name":
			return OriginalViews.FastName.new()
		var view := HeldReplayTable.new()
		view.hold_final = _connection.player_for_view() == 2 and _connection.high_scores_for_view().serial == 4
		return view


func after_test() -> void:
	for owner in _owners:
		if is_instance_valid(owner):
			owner.release()
	_owners.clear()
	await get_tree().process_frame
	await get_tree().process_frame
	super.after_test()


func _scene_owner(peer: Node, fast := true) -> Node:
	var owner: Node = (
		FastReplayOwner.new()
		if fast
		else preload("res://scenes/network_mini_game_replay_high_score_owner.tscn").instantiate()
	)
	auto_free(owner)
	_owners.append(owner)
	assert_bool(owner.bind(peer, 1)).is_true()
	assert_bool(owner.bind(peer, 1)).is_false()
	add_child(owner)
	return owner


func _type_replay_name(view: Node, text: String) -> void:
	for character in text:
		var key := InputEventKey.new()
		key.pressed = true
		key.unicode = character.unicode_at(0)
		view._unhandled_input(key)
	view._unhandled_input(TyrianControls.key_event(KEY_ENTER))


func test_original_replay_names_tables_and_guest_final_fade_gate_owner_checkpoint() -> void:
	var peers := await _live_score_peers(true)
	var owners := [_scene_owner(peers[0]), _scene_owner(peers[1])]
	var failures := []
	var completed := []
	for i in 2:
		owners[i].failed.connect(func(reason: String): failures.append(reason))
		owners[i].completed.connect(func(): completed.append(true))
	var names := {}
	var tables := {}
	var held: Node
	var deadline := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < deadline and failures.is_empty():
		var view: Node = owners[0].get("_view")
		var stage: Dictionary = peers[0].replay_high_scores_for_view()
		if (
			is_instance_valid(view)
			and stage.get("phase") == "name"
			and view.get("_name_ready")
			and not names.has(stage.serial)
		):
			var text := "REPLAY %d" % stage.serial
			names[stage.serial] = text
			assert_bool(peers[1].replay_high_score_action("submit", stage.serial, "GUEST")).is_false()
			_type_replay_name(view, text)
		elif (
			is_instance_valid(view)
			and stage.get("phase") == "table"
			and view.get("_table_ready")
			and not tables.has(stage.serial)
		):
			tables[stage.serial] = true
			view._input(TyrianControls.key_event(KEY_SPACE))
		var guest: Node = owners[1].get("_view")
		if is_instance_valid(guest) and guest is HeldReplayTable and guest.hold_final and guest.final_entered:
			held = guest
			break
		await get_tree().process_frame
	assert_array(failures).is_empty()
	assert_object(held).is_not_null()
	if not is_instance_valid(held):
		return
	assert_array(completed).is_empty()
	for owner in owners:
		assert_dict(owner.checkpoint()).is_empty()
	held.hold_final = false
	await _profile_wait(func(): return completed.size() == 2 or not failures.is_empty())
	assert_array(failures).is_empty()
	assert_int(names.size()).is_equal(2)
	assert_int(tables.size()).is_equal(2)
	for i in 2:
		assert_dict(owners[i].checkpoint()).is_equal(peers[i].replay_high_score_checkpoint())
		var checkpoint: Dictionary = owners[i].checkpoint()
		checkpoint.context.clear()
		assert_dict(owners[i].checkpoint().context).is_not_empty()
	var bank: Array = peers[0].get("_replay_scores").profile.bank()
	assert_str(bank[17][0].name).is_equal(names[1])
	assert_str(bank[17][1].name).is_equal(names[3])
	assert_bool(FileAccess.file_exists(peers[1].score_path)).is_false()
	for owner in owners:
		owner.release()
		assert_dict(owner.checkpoint()).is_empty()
	for peer in peers:
		peer.stop()


func test_typed_original_owner_no_qualification_release_and_source_loss_guards() -> void:
	var peers := await _live_score_peers()
	var owners := [_scene_owner(peers[0], false), _scene_owner(peers[1], false)]
	await _profile_wait(func(): return not owners[0].checkpoint().is_empty() and not owners[1].checkpoint().is_empty())
	for i in 2:
		assert_dict(owners[i].checkpoint()).is_not_empty()
		assert_bool(FileAccess.file_exists(peers[i].score_path)).is_false()
	peers[0].inputs[0].clear()
	assert_dict(owners[0].checkpoint()).is_empty()
	var generation: int = owners[1].get("_generation")
	owners[1].release()
	owners[1]._sync(generation)
	assert_dict(owners[1].checkpoint()).is_empty()
	assert_bool(owners[1].bind(peers[1], 1)).is_false()
	for peer in peers:
		peer.stop()


func test_replay_owner_disconnect_releases_original_input_and_adapter_signal() -> void:
	var peers := await _live_score_peers(true)
	var owner := _scene_owner(peers[0])
	var failures := []
	owner.failed.connect(func(reason: String): failures.append(reason))
	await _profile_wait(func(): return is_instance_valid(owner.get("_view")) and owner.get("_view").get("_name_ready"))
	var view: Node = owner.get("_view")
	peers[0].stop()
	await _profile_wait(func(): return not failures.is_empty())
	assert_dict(owner.checkpoint()).is_empty()
	assert_bool(owner.get("_failed")).is_true()
	if is_instance_valid(view):
		assert_bool(view.get("name_entry")).is_false()
	owner.release()
	assert_bool(owner.get("_adapter").get("_released")).is_true()
	peers[1].stop()

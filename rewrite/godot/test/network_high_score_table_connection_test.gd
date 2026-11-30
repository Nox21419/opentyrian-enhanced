extends "res://test/network_high_score_name_connection_test.gd"


class TableView:
	extends "res://scripts/network_high_score_table_view.gd"

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame


func test_original_table_host_advance_waits_for_late_guest_and_both_final_fades() -> void:
	var peers := await _completed_name_pair()
	if peers.is_empty():
		return
	var core: String = peers[0].diagnostic_digest()
	var written := FileAccess.get_file_as_string(Scores.SCORES_PATH)
	var views := []
	var completed := []
	for i in 2:
		var view := TableView.new()
		_nodes.push_front(view)
		assert_bool(view.bind(peers[i])).is_true()
		view.completed.connect(func(stage: Dictionary): completed.append(stage))
		views.append(view)
		add_child(view)
		if i == 0:
			await _wait_decision(func(): return view.get("_table_ready"))
			var key := InputEventKey.new()
			key.pressed = true
			key.keycode = KEY_SPACE
			view._input(key)
			await _wait_decision(func(): return view.get("_advance_requested"))
			assert_str(peers[0].high_scores_for_view().phase).is_equal("table")
			assert_array(completed).is_empty()
	await _wait_decision(func(): return completed.size() == 2)
	assert_dict(completed[0]).is_equal(completed[1])
	assert_int(completed[0].serial).is_equal(3)
	assert_str(FileAccess.get_file_as_string(Scores.SCORES_PATH)).is_equal(written)
	for i in 2:
		assert_str(peers[i].error).is_empty()
		assert_str(peers[i].diagnostic_digest()).is_equal(core)
		assert_bool(views[i].get("_active")).is_false()
		views[i].release()

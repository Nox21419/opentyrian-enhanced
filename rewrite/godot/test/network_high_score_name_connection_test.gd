extends "res://test/network_high_score_connection_test.gd"


class NameView:
	extends "res://scripts/network_high_score_name_view.gd"

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame


func test_original_name_views_wait_for_late_guest_then_host_file_commit_over_enet() -> void:
	await _completed_name_pair()


func _completed_name_pair() -> Array:
	var bank := Scores.default_high_scores()
	for row in bank[11]:
		row.score = 0
	Scores.t2k_high_scores = bank
	Scores.save_scores()
	var original := FileAccess.get_file_as_string(Scores.SCORES_PATH)
	var peers := await _completed_score_pair()
	if peers.is_empty():
		return []
	var core: String = peers[0].diagnostic_digest()
	assert_bool(peers[0].prepare_high_scores(1)).is_true()
	var host := NameView.new()
	_nodes.push_front(host)
	assert_bool(host.bind(peers[0])).is_true()
	var finished := []
	host.completed.connect(func(table: Dictionary): finished.append(table))
	add_child(host)
	await _wait_decision(func(): return host.get("_name_ready"))
	var key := InputEventKey.new()
	key.pressed = true
	key.unicode = 97
	host._unhandled_input(key)
	await _wait_decision(func(): return peers[1].high_scores_for_view().get("text") == "A")
	key.unicode = 0
	key.keycode = KEY_ENTER
	host._unhandled_input(key)
	await _wait_decision(func(): return host.get("_submitted"))
	assert_str(FileAccess.get_file_as_string(Scores.SCORES_PATH)).is_equal(original)
	assert_array(finished).is_empty()
	var guest := NameView.new()
	_nodes.push_front(guest)
	assert_bool(guest.bind(peers[1])).is_true()
	guest.completed.connect(func(table: Dictionary): finished.append(table))
	add_child(guest)
	await _wait_decision(func(): return finished.size() == 2)
	assert_dict(finished[0]).is_equal(finished[1])
	var written: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Scores.SCORES_PATH))
	assert_str(written.tables[11][0].name).is_equal("A")
	assert_object(peers[1].get("_high_scores").profile).is_null()
	for peer in peers:
		assert_str(peer.error).is_empty()
		assert_str(peer.diagnostic_digest()).is_equal(core)
	host.release()
	guest.release()
	return peers

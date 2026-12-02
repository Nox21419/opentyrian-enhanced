## Real native views/ENet with explicit already-earned notification IDs.
extends "res://test/network_gameplay_connection_test.gd"


class ClockView:
	extends "res://scripts/network_level.gd"
	var now := 100
	var held_entry := false
	var composed: Image

	func _achievement_clock_ms() -> int:
		return now

	func entry_pending() -> bool:
		return held_entry or super.entry_pending()

	func _update_layers() -> void:
		super._update_layers()
		if _playfield_bg != null:
			composed = sim.playfield_background(Game.data_dir, _playfield_bg.get("_vga").palette_bytes())


var _metadata := []


func before_test() -> void:
	_metadata = [Game.level_name, Game.last_level_name, Game.ach_pending.duplicate()]
	Game.ach_pending.assign([4])


func after_test() -> void:
	await super.after_test()
	Game.level_name = _metadata[0]
	Game.last_level_name = _metadata[1]
	Game.ach_pending.assign(_metadata[2])


func _publish(peer: Node, ids: PackedInt32Array) -> bool:
	return peer._apply_episode_metadata({"level_name": "Finished", "last_level_name": "Finished", "banners": ids})


func _views(peers: Array) -> Array:
	var views := []
	for peer in peers:
		var view := ClockView.new()
		_nodes.push_front(view)
		assert_bool(view.bind(peer)).is_true()
		add_child(view)
		assert_bool(view.get("_presentation_ready")).is_true()
		views.append(view)
	return views


func _expected(view: Node, id: int) -> String:
	return TyrianText.L("ach_notify").replace("%s", TyrianText.L(view.ACHIEVEMENT_LIST[id][0]))


func _profile_state() -> Array:
	var path := UserData.path(CProfile.FILE_NAME)
	return [FileAccess.file_exists(path), FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""]


func test_existing_text_duration_and_peer_isolation_do_not_touch_local_queue_or_core() -> void:
	var peers := await _pair()
	assert_bool(_publish(peers[0], PackedInt32Array([0, 1, 2]))).is_true()
	assert_bool(_publish(peers[1], PackedInt32Array([3]))).is_true()
	var views := _views(peers)
	var profile := _profile_state()
	var core := [peers[0].diagnostic_digest(), peers[1].diagnostic_digest()]
	for view in views:
		view._ach_tick()
		assert_str(view.get("_banner_text")).is_empty()
	for peer in peers:
		assert_bool(peer.mark_view_ready()).is_true()
	await _wait(func(): return peers[0].views_ready() and peers[1].views_ready())
	for i in 2:
		views[i]._ach_tick()
		views[i]._refresh()
		assert_str(views[i].get("_banner_text")).is_equal(_expected(views[i], 0 if i == 0 else 3))
		assert_bool(views[i].get("_ach_active")).is_false()
		assert_bool(views[i].get("_hud_vga").banner_shown).is_true()
	assert_array(peers[0].get("_episode_notifications")).is_equal([1, 2])
	assert_array(peers[1].get("_episode_notifications")).is_empty()
	var host_image: Image = views[0].composed
	var guest_image: Image = views[1].composed
	assert_bool(host_image.get_data() == guest_image.get_data()).is_false()
	views[0].now = 3100
	views[0]._ach_tick()
	assert_str(views[0].get("_banner_text")).is_equal(_expected(views[0], 0))
	views[0].now = 3101
	views[0]._ach_tick()
	assert_str(views[0].get("_banner_text")).is_empty()
	assert_int(views[0].get("_ach_notify_id")).is_equal(1)
	assert_array(peers[0].get("_episode_notifications")).is_equal([2])
	views[0].now = 3102
	views[0]._ach_tick()
	views[0]._refresh()
	assert_str(views[0].get("_banner_text")).is_equal(_expected(views[0], 1))
	assert_str(views[1].get("_banner_text")).is_equal(_expected(views[1], 3))
	for i in 2:
		assert_str(peers[i].diagnostic_digest()).is_equal(core[i])
	assert_array(_profile_state()).is_equal(profile)
	assert_array(Game.ach_pending).is_equal([4])
	views[0]._detach()
	assert_str(views[0].get("_banner_text")).is_empty()
	assert_bool(views[0].get("_hud_vga").banner_shown).is_false()


func test_claim_requires_registered_current_view_role_ready_state_and_finished_fade() -> void:
	var peers := await _pair()
	assert_bool(_publish(peers[0], PackedInt32Array([0, 1]))).is_true()
	var views := _views(peers)
	assert_array(Array(peers[0].claim_episode_notification(views[0]))).is_empty()
	for peer in peers:
		assert_bool(peer.mark_view_ready()).is_true()
	await _wait(func(): return peers[0].views_ready() and peers[1].views_ready())
	assert_array(Array(peers[0].claim_episode_notification(views[1]))).is_empty()
	views[0].held_entry = true
	assert_array(Array(peers[0].claim_episode_notification(views[0]))).is_empty()
	views[0].held_entry = false
	views[0].player = 2
	assert_array(Array(peers[0].claim_episode_notification(views[0]))).is_empty()
	views[0].player = 1
	views[0].set("_presentation_ready", false)
	assert_array(Array(peers[0].claim_episode_notification(views[0]))).is_empty()
	views[0].set("_presentation_ready", true)
	peers[0].release_view_borrow(views[0])
	assert_array(Array(peers[0].claim_episode_notification(views[0]))).is_empty()
	assert_bool(peers[0].register_view_borrow(views[0])).is_true()
	assert_array(Array(peers[0].claim_episode_notification(views[0]))).is_equal([0])
	assert_array(Array(peers[0].claim_episode_notification(views[0]))).is_equal([1])
	assert_array(Array(peers[0].claim_episode_notification(views[0]))).is_empty()
	assert_array(Game.ach_pending).is_equal([4])


func test_invalid_publication_is_atomic_and_stop_failure_clear_session_only() -> void:
	var peers := await _pair()
	for invalid in [PackedInt32Array([-1]), PackedInt32Array([99999]), PackedInt32Array([0, 0])]:
		assert_bool(_publish(peers[0], invalid)).is_false()
		assert_array(peers[0].get("_episode_notifications")).is_empty()
	assert_bool(_publish(peers[0], PackedInt32Array([0, 1]))).is_true()
	assert_bool(_publish(peers[1], PackedInt32Array([2]))).is_true()
	peers[0].stop()
	assert_array(peers[0].get("_episode_notifications")).is_empty()
	peers[1]._fail("notification_test_failure")
	assert_array(peers[1].get("_episode_notifications")).is_empty()
	assert_array(Game.ach_pending).is_equal([4])

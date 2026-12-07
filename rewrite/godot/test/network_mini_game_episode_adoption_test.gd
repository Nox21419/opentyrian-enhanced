## Explicit adoption only; no scene routing. Native/source/receipt ownership is real.
extends "res://test/network_mini_game_episode_load_test.gd"

const Frames := preload("res://scripts/network_touch_inputs.gd")
const GameplayWire := preload("res://scripts/network_protocol.gd")


class RestoredAdoptPeer:
	extends AfterPeer

	func _gameplay_context() -> Dictionary:
		return _active_context.duplicate() if not _active_context.is_empty() else super._gameplay_context()

	func ticks_executed() -> int:
		return _runner.ticks_executed if not _active_context.is_empty() else super.ticks_executed()


func _new_after_peer() -> Node:
	return RestoredAdoptPeer.new()


func _adopt_pair() -> Array:
	var peers := await _after_peers(false)
	_attach_load_sources(peers)
	assert_bool(peers[0].adopt_restored_episode()).is_false()
	assert_bool(peers[0].offer_restored_episode_load()).is_true()
	await _until_load(
		func():
			return (
				peers[0].get("_restored_load_flow") != null
				and peers[1].get("_restored_load_flow") != null
				and peers[0].get("_restored_load_flow").complete()
				and peers[1].get("_restored_load_flow").complete()
			)
	)
	return peers


func test_restored_adoption_is_atomic_refuses_borrows_and_waits_for_both_views_before_identical_ticks() -> void:
	var peers := await _adopt_pair()
	var manifest: Dictionary = peers[0].restored_episode_load_manifest()
	var receipt: Dictionary = peers[0].restored_episode_load_receipt()
	var old := []
	var pending := []
	var borrows := []
	for peer in peers:
		old.append(peer.simulation_for_view())
		pending.append(peer.get("_restored_pending_level"))
		peer.get("_episode_notifications").assign([0, 1])
		var view: Node = auto_free(Node.new())
		add_child(view)
		borrows.append(view)
		assert_bool(peer.register_view_borrow(view)).is_true()
		assert_bool(peer.adopt_restored_episode()).is_false()
		assert_bool(is_instance_valid(old[-1])).is_true()
	peers[0].release_view_borrow(borrows[0])
	assert_bool(peers[0].adopt_restored_episode()).is_true()
	assert_bool(is_instance_valid(old[0])).is_false()
	assert_bool(is_instance_valid(old[1])).is_true()
	assert_bool(pending[0].prepare(peers[1].get("_preparation"), manifest)).is_false()
	assert_bool(pending[0].verify_preview()).is_true()
	assert_bool(peers[0].mark_view_ready()).is_true()
	await _until_load(func(): return peers[1].get("_restored_pending_view_ready"))
	assert_bool(peers[1].adopt_restored_episode()).is_false()
	peers[1].release_view_borrow(borrows[1])
	assert_bool(peers[1].adopt_restored_episode()).is_true()
	for i in 2:
		var peer: Node = peers[i]
		assert_int(peer.ticks_executed()).is_equal(0)
		assert_int(peer.get("_pause").epoch).is_equal(receipt.next_epoch)
		assert_dict(peer.configuration()).is_equal(manifest.request.configuration)
		assert_dict(peer.episode_history()).is_equal(manifest.history)
		assert_dict(peer.story_context()).is_equal(manifest.request.presentation)
		assert_array(peer.get("_episode_notifications")).is_equal([0, 1])
		assert_object(peer.get("_episode_observer")).is_not_null()
		assert_str(peer.episode_observer_error()).is_empty()
		assert_dict(peer.restored_episode_adoption_receipt()).is_equal(receipt)
		assert_bool(peer.adopt_restored_episode()).is_false()
		assert_bool(peer.advance()).is_false()
		assert_object(peer.get("_restored_pending_level")).is_null()
		assert_object(peer.get("_restored_load_flow")).is_null()
		assert_bool(pending[i].verify_preview()).is_true()
		# Consumed pending APIs must not free the now-active native.
		assert_dict(pending[i].diagnostic()).is_empty()
		assert_bool(pending[i].consume(manifest)).is_false()
		assert_bool(pending[i].verify_preview()).is_true()
	assert_bool(peers[1].get("_view_remote")).is_true()
	assert_bool(peers[1].mark_view_ready()).is_true()
	await _until_load(func(): return peers[0].views_ready() and peers[1].views_ready())
	var deadline := Time.get_ticks_msec() + 10000
	while peers[0].ticks_executed() < 20 and Time.get_ticks_msec() < deadline:
		for i in 2:
			if peers[i].needs_local_input():
				var frame := Frames.neutral_frame(i + 1, peers[i].configuration())
				frame.mouse_mask = 16
				frame.mouse_dx = 2 if i == 0 else -2
				assert_bool(peers[i].capture_local(frame)).is_true()
		for peer in peers:
			if peer.ticks_executed() < 20:
				peer.advance()
		await get_tree().process_frame
	await _until_load(
		func():
			if peers[1].ticks_executed() < 20:
				peers[1].advance()
			return peers[1].ticks_executed() == 20
	)
	assert_int(peers[0].ticks_executed()).is_equal(20)
	assert_str(peers[0].diagnostic_digest()).is_equal(peers[1].diagnostic_digest())
	for peer in peers:
		assert_str(peer.episode_observer_error()).is_empty()
		peer.stop()


func test_restored_adoption_refuses_changed_target_and_invalid_future_ready_without_a_swap() -> void:
	var peers := await _adopt_pair()
	var target: Node = peers[0].get("_restored_pending_level").get("_preview")
	var source: Node = peers[0].simulation_for_view()
	target.step(0, 0)
	assert_bool(peers[0].adopt_restored_episode()).is_false()
	assert_bool(is_instance_valid(target)).is_false()
	assert_object(peers[0].simulation_for_view()).is_same(source)
	var receipt: Dictionary = peers[1].restored_episode_load_receipt()
	var message := {
		"kind": GameplayWire.Kind.READY,
		"session": receipt.session,
		"epoch": receipt.next_epoch,
		"player": 1,
		"tick": 1,
		"sequence": 1,
		"digest": "aa".repeat(32)
	}
	peers[1]._stage_restored_episode_view_ready(GameplayWire.encode(message))
	assert_str(peers[1].error).is_equal("invalid_restored_episode_view_ready")
	assert_object(peers[1].get("_restored_pending_level")).is_null()
	for peer in peers:
		peer.stop()

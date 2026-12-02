## Earned ending is supplied; agreement, adoption, readiness and ticks are real.
extends "res://test/network_episode_load_connection_test.gd"

const InputPolicy := preload("res://scripts/network_touch_inputs.gd")
const LoadCodec := preload("res://scripts/network_episode_load_protocol.gd")
const Wire := preload("res://scripts/network_protocol.gd")


class AdoptPeer:
	extends LoadPeer

	func _gameplay_context() -> Dictionary:
		return _active_context.duplicate() if not _active_context.is_empty() else super._gameplay_context()

	func ticks_executed() -> int:
		return _runner.ticks_executed if not _active_context.is_empty() else super.ticks_executed()


func _new_load_peer() -> Node:
	return AdoptPeer.new()


func _agreed_pair() -> Array:
	var peers := await _load_pair()
	assert_bool(peers[0].adopt_next_episode(1)).is_false()
	assert_bool(peers[0].offer_next_episode_load(1)).is_true()
	await _until_load(
		func():
			return (
				peers[0].get("_episode_load_agreement") != null
				and peers[1].get("_episode_load_agreement") != null
				and peers[0].get("_episode_load_agreement").complete()
				and peers[1].get("_episode_load_agreement").complete()
			)
	)
	return peers


func test_adoption_replaces_episode_context_once_and_holds_inputs_for_both_new_views() -> void:
	var peers := await _agreed_pair()
	var manifest: Dictionary = peers[0].supplied.duplicate(true)
	var receipt: Dictionary = peers[0].next_episode_load_receipt(1)
	for peer in peers:
		peer.get("_episode_notifications").assign([0, 1])
	var old := []
	var observers := []
	var borrows := []
	for peer in peers:
		old.append(peer.simulation_for_view())
		observers.append(peer.get("_episode_observer"))
		var view := Node.new()
		_nodes.push_front(view)
		add_child(view)
		borrows.append(view)
		assert_bool(peer.register_view_borrow(view)).is_true()
		assert_bool(peer.adopt_next_episode(1)).is_false()
		assert_bool(is_instance_valid(old[-1])).is_true()
	peers[0].release_view_borrow(borrows[0])
	assert_bool(peers[0].adopt_next_episode(1)).is_true()
	assert_bool(is_instance_valid(old[0])).is_false()
	assert_bool(is_instance_valid(old[1])).is_true()
	assert_bool(peers[0].mark_view_ready()).is_true()
	await _until_load(func(): return peers[1].get("_pending_episode_view_ready"))
	assert_bool(peers[1].adopt_next_episode(1)).is_false()
	peers[1].release_view_borrow(borrows[1])
	assert_bool(peers[1].adopt_next_episode(1)).is_true()
	assert_bool(is_instance_valid(old[1])).is_false()
	for i in 2:
		var peer: Node = peers[i]
		assert_int(peer.ticks_executed()).is_equal(0)
		assert_int(peer.get("_pause").epoch).is_equal(3)
		assert_dict(peer.configuration()).is_equal(manifest.request.configuration)
		assert_dict(peer.episode_history()).is_equal(manifest.history)
		assert_array(peer.get("_episode_notifications")).is_equal([0, 1])
		assert_bool(peer.get("_episode_observer") == observers[i]).is_false()
		assert_str(peer.episode_observer_error()).is_empty()
		assert_dict(peer.episode_adoption_receipt()).is_equal(receipt)
		assert_bool(peer.adopt_next_episode(1)).is_false()
		assert_bool(peer.advance()).is_false()
		assert_bool(peer.capture_local(InputPolicy.neutral_frame(i + 1, peer.configuration()))).is_false()
		assert_object(peer.get("_pending_episode")).is_null()
		assert_object(peer.get("_episode_load_agreement")).is_null()
	assert_bool(peers[1].get("_view_remote")).is_true()
	assert_bool(peers[1].mark_view_ready()).is_true()
	await _until_load(func(): return peers[0].views_ready() and peers[1].views_ready())
	var deadline := Time.get_ticks_msec() + 10000
	while peers[0].ticks_executed() < 20 and Time.get_ticks_msec() < deadline:
		for i in 2:
			if peers[i].needs_local_input():
				var frame := InputPolicy.neutral_frame(i + 1, peers[i].configuration())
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
	var stale := {
		"kind": "release",
		"player": 1,
		"session": receipt.session,
		"epoch": receipt.epoch,
		"tick": receipt.tick,
		"decision": 1,
		"manifest": receipt.manifest,
		"diagnostic": receipt.diagnostic
	}
	peers[1]._receive_input(LoadCodec.encode(stale))
	assert_bool(peers[1].running()).is_true()
	assert_object(peers[1].get("_pending_episode")).is_null()
	assert_dict(peers[1].episode_history()).is_equal(manifest.history)


func test_changed_pending_state_cannot_adopt_or_change_history() -> void:
	var peers := await _agreed_pair()
	var history: Dictionary = peers[0].episode_history()
	var pending: Node = peers[0].get("_pending_episode").get("_preview")
	pending.step(0, 0)
	assert_bool(peers[0].adopt_next_episode(1)).is_false()
	assert_dict(peers[0].episode_adoption_receipt()).is_empty()
	assert_bool(is_instance_valid(pending)).is_false()
	assert_bool(peers[0].get("_episode_history") == history).is_false()  # Failure clears session history.
	assert_dict(peers[0].get("_active_context")).is_empty()
	peers[1].stop()


func test_future_ready_requires_completed_agreement_and_exact_target_configuration() -> void:
	for mode in ["premature", "digest"]:
		var peers: Array = await _load_pair() if mode == "premature" else await _agreed_pair()
		if mode == "premature":
			assert_bool(peers[1]._begin_episode_load(1)).is_true()
		var native: Node = peers[1].get("_pending_episode").get("_preview")
		var config: Dictionary = peers[1].get("_pending_episode").configuration()
		var packet := Wire.encode(
			{
				"kind": Wire.Kind.READY,
				"session": "ab".repeat(16),
				"epoch": 3,
				"player": 1,
				"tick": 0,
				"sequence": 1,
				"digest": Next.configuration_digest(config) if mode == "premature" else "ff".repeat(32)
			}
		)
		peers[1]._receive_input(packet)
		assert_str(peers[1].error).is_equal(
			"episode_view_before_agreement" if mode == "premature" else "invalid_episode_view_ready"
		)
		assert_dict(peers[1].episode_adoption_receipt()).is_empty()
		assert_dict(peers[1].get("_active_context")).is_empty()
		assert_bool(peers[1].get("_pending_episode_view_ready")).is_false()
		assert_bool(is_instance_valid(native)).is_false()
		peers[0].stop()

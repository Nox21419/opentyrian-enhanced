## Real ENet and native files, supplied verified ending and observation inputs.
extends "res://test/network_mini_game_replay_high_score_session_test.gd"


func _completion_sessions() -> Array:
	var drivers := []
	for i in 2:
		var peer: Node = auto_free(_new_replay_profile_peer())
		peer.role = i + 1
		peer.inputs = _replay_effect_inputs()
		peer.profile_path = _replay_profile_path()
		peer.score_path = peer.profile_path + ".scores"
		_profile_paths.append(peer.score_path)
		add_child(peer)
		drivers.append(_score_session(peer))
	assert_int(drivers[0].backend.get("_connection").transport.host(27829)).is_equal(OK)
	assert_int(drivers[1].backend.get("_connection").transport.join("127.0.0.1", 27829)).is_equal(OK)
	await _profile_wait(func(): return drivers[0].backend.running() and drivers[1].backend.running())
	return drivers


func test_delayed_guest_comparison_write_and_publication_gate_automatic_original_scores() -> void:
	var drivers := await _completion_sessions()
	var host: Node = drivers[0]
	var guest: Node = drivers[1]
	var peers := [host.backend, guest.backend]
	host.set_process(true)
	await _profile_wait(func(): return not peers[1].get("_replay_effect_early").is_empty())
	guest._queue_replay_transition()
	await _profile_wait(func(): return not peers[1].get("_replay_profile_early").is_empty())
	for peer in peers:
		assert_bool(FileAccess.file_exists(peer.profile_path)).is_false()
	guest._queue_replay_transition()
	await _profile_wait(
		func(): return peers[1].get("_replay_profile") != null and peers[1].get("_replay_profile").flow.remote_published
	)
	assert_int(host.score_entries).is_zero()
	assert_dict(guest.restored_replay_completion_checkpoint()).is_empty()
	assert_dict(host.restored_replay_completion_checkpoint()).is_not_empty()
	var hashes := []
	for peer in peers:
		assert_bool(peer.replay_episode_profile_complete()).is_true()
		hashes.append(FileAccess.get_sha256(peer.profile_path))
	host.set_process(false)
	guest._queue_replay_transition()
	await _profile_wait(func(): return host._replay_transition() == "scores" and guest._replay_transition() == "scores")
	for driver in drivers:
		driver._queue_replay_transition()
		driver._queue_replay_transition()
	await _profile_wait(
		func():
			return (
				not host.get("_replay_score_checkpoint").is_empty()
				and not guest.get("_replay_score_checkpoint").is_empty()
			)
	)
	for i in 2:
		assert_int(drivers[i].score_entries).is_equal(1)
		assert_dict(drivers[i].replay_session_high_score_checkpoint()).is_not_empty()
		assert_str(FileAccess.get_sha256(peers[i].profile_path)).is_equal(hashes[i])
		assert_bool(FileAccess.file_exists(peers[i].score_path)).is_false()


func test_ending_replacement_before_deferred_comparison_opens_no_writer() -> void:
	var drivers := await _completion_sessions()
	for driver in drivers:
		driver._queue_replay_transition()
		driver.test_current = auto_free(Node.new())
	await get_tree().process_frame
	for driver in drivers:
		assert_object(driver.backend.get("_replay_effect_agreement")).is_null()
		assert_bool(FileAccess.file_exists(driver.backend.profile_path)).is_false()


func _published_pair() -> Array:
	var pair := [_profile_side(), _profile_side(2)]
	_pump_replay_profiles(pair)
	for side in pair:
		assert_bool(side[0].announce_publication(side[2])).is_false()
		assert_bool(side[0].publish(side[1].source.descriptor.digest, func(_bundle): return true)).is_true()
	return pair


func test_publication_sender_receipt_duplicate_and_timeout() -> void:
	var pair := _published_pair()
	var sender: RefCounted = pair[0][0]
	var receiver: RefCounted = pair[1][0]
	assert_bool(sender.announce_publication(pair[0][2])).is_true()
	assert_bool(sender.announce_publication(pair[0][2])).is_true()
	assert_int(pair[0][2].packets.size()).is_equal(1)
	var packet: PackedByteArray = pair[0][2].packets[0]
	assert_dict(ProfileWire.decode(packet, 2)).is_empty()
	var message := ProfileWire.decode(packet, 1)
	assert_str(message.kind).is_equal("published")
	var now := Time.get_ticks_msec()
	assert_bool(receiver.flow.receive(message, now)).is_true()
	assert_bool(receiver.flow.receive(message, now + 29999)).is_true()
	assert_bool(receiver.flow.poll(now + 30000)).is_false()
	assert_str(receiver.flow.error).is_equal("replay_publication_timeout")


func test_premature_or_conflicting_publication_and_failed_send_cannot_unlock_scores() -> void:
	var pair := _published_pair()
	var sender: RefCounted = pair[0][0]
	var receiver: RefCounted = pair[1][0]
	pair[0][2].fail_at = pair[0][2].calls + 1
	assert_bool(sender.announce_publication(pair[0][2])).is_false()
	assert_bool(sender.flow.publication_sent).is_false()
	var message := _profile_ready(pair[0][1].source.descriptor, 1)
	message.kind = "published"
	message.receipt = "ab".repeat(32)
	assert_bool(receiver.receive(message)).is_false()
	assert_str(receiver.error).is_equal("invalid_replay_publication_receipt")
	var early := _profile_side(2)
	assert_bool(early[0].receive(message)).is_false()
	assert_bool(FileAccess.file_exists(early[3])).is_false()


func test_both_running_sessions_reach_scores_without_manual_stage_calls() -> void:
	var drivers := await _completion_sessions()
	for driver in drivers:
		driver.changed.connect(_hold_at_scores.bind(driver))
		driver.set_process(true)
	var deadline := Time.get_ticks_msec() + 60000
	while Time.get_ticks_msec() < deadline:
		if (
			not drivers[0].get("_replay_score_checkpoint").is_empty()
			and not drivers[1].get("_replay_score_checkpoint").is_empty()
		):
			break
		if not drivers[0].continuing or not drivers[1].continuing:
			break
		await get_tree().process_frame
	for driver in drivers:
		assert_int(driver.score_entries).is_equal(1)
		assert_dict(driver.replay_session_high_score_checkpoint()).is_not_empty()
		assert_bool(FileAccess.file_exists(driver.backend.profile_path)).is_true()


func _hold_at_scores(driver: Node) -> void:
	if driver.score_entries > 0:
		driver.set_process(false)

## Real ENet/native preparation; prior campaign/terminal boundaries are fixtures.
extends "res://test/network_mini_game_replay_connection_test.gd"

const PreparedControl := preload("res://scripts/network_mini_game_replay_load_protocol.gd")


func _agreed_replay_backends() -> Array:
	var pair := await _replay_backend_pair()
	for peer in pair[0]:
		peer.changed.connect(
			func():
				if not peer.error.is_empty():
					print("REPLAY LOAD ERROR ", peer.error)
		)
	assert_bool(pair[0][0].propose_restored_replay(0)).is_true()
	assert_bool(pair[0][1].prepare_restored_replay(0)).is_true()
	await _until_mini(
		func():
			return (
				not pair[0][0].restored_replay_checkpoint().is_empty()
				and not pair[0][1].restored_replay_checkpoint().is_empty()
			)
	)
	return pair


func test_real_enet_native_replay_comparison_waits_for_explicit_guest_seed_without_adoption() -> void:
	var pair := await _agreed_replay_backends()
	var peers: Array = pair[0]
	var epoch: int = peers[0].get("_pause").epoch
	var source: Node = peers[0].get("_preparation").get("_preview")
	var before: String = source.network_diagnostic_digest()
	assert_bool(peers[1].propose_restored_replay_load("0000000000000049")).is_false()
	assert_object(peers[1].get("_replay_prepared")).is_null()
	assert_bool(peers[0].propose_restored_replay_load("0000000000000049")).is_true()
	await _until_mini(
		func(): return not is_instance_valid(peers[1]) or not peers[1].get("_replay_load_early").is_empty()
	)
	assert_bool(is_instance_valid(peers[1])).is_true()
	if not is_instance_valid(peers[1]):
		return
	assert_object(peers[1].get("_replay_prepared")).is_null()
	assert_dict(peers[0].restored_replay_prepared_checkpoint()).is_empty()
	assert_bool(peers[1].prepare_restored_replay_level("bad")).is_false()
	assert_object(peers[1].get("_replay_prepared")).is_null()
	assert_bool(peers[1].prepare_restored_replay_level("0000000000000049")).is_true()
	await _until_mini(func(): return _load_finished_or_failed(peers))
	for peer in peers:
		assert_bool(is_instance_valid(peer) and peer.get("_replay_load") != null).is_true()
		if not is_instance_valid(peer) or peer.get("_replay_load") == null:
			return
	var first: Dictionary = peers[0].restored_replay_prepared_checkpoint()
	assert_dict(first).is_not_empty()
	assert_dict(first).is_equal(peers[1].restored_replay_prepared_checkpoint())
	assert_str(source.network_diagnostic_digest()).is_equal(before)
	for peer in peers:
		assert_int(peer.get("_pause").epoch).is_equal(epoch)
		assert_object(peer.simulation_for_view()).is_null()
		assert_bool(peer.advance()).is_false()
		assert_bool(peer.prepare_restored_replay_level("0000000000000050")).is_false()
		assert_bool(peer.restored_replay_prepared_checkpoint().agreement.has("next_epoch")).is_false()
		assert_int(peer.get("_replay_prepared").get("_preview").tick()).is_equal(0)
	var target: Node = peers[0].get("_replay_prepared").get("_preview")
	target.step(0, 0)
	assert_dict(peers[0].restored_replay_prepared_checkpoint()).is_empty()
	assert_bool(is_instance_valid(target)).is_false()
	var other: Node = peers[1].get("_replay_prepared").get("_preview")
	_clear_screen_pair(pair)
	assert_bool(is_instance_valid(other)).is_false()


func test_preparation_early_controls_timeout_and_malformed_controls_release_owned_native() -> void:
	var pair := await _agreed_replay_backends()
	var peers: Array = pair[0]
	assert_bool(peers[0].propose_restored_replay_load("0000000000000049")).is_true()
	await _until_mini(
		func(): return not is_instance_valid(peers[1]) or not peers[1].get("_replay_load_early").is_empty()
	)
	assert_bool(is_instance_valid(peers[1])).is_true()
	if not is_instance_valid(peers[1]):
		return
	var original: PackedByteArray = peers[1].get("_replay_load_early")
	var message := PreparedControl.decode(original, 1)
	message.session = "ff".repeat(16)
	peers[1]._receive_input(PreparedControl.encode(message))
	message.session = peers[0]._gameplay_context().session
	message.epoch -= 1
	peers[1]._receive_input(PreparedControl.encode(message))
	assert_str(peers[1].error).is_empty()
	assert_bool(peers[1].get("_replay_load_early") == original).is_true()
	peers[1].set("_replay_load_deadline", 0)
	peers[1]._poll_replay_preparation()
	assert_str(peers[1].error).is_equal("replay_preparation_early_timeout")
	assert_bool(peers[1].get("_replay_load_early").is_empty()).is_true()
	var target: Node = peers[0].get("_replay_prepared").get("_preview")
	peers[0]._receive_input(PreparedControl.MAGIC.to_utf8_buffer())
	assert_str(peers[0].error).is_equal("invalid_replay_preparation_packet")
	assert_bool(is_instance_valid(target)).is_false()
	_clear_screen_pair(pair)


func _load_finished_or_failed(peers: Array) -> bool:
	for peer in peers:
		if not is_instance_valid(peer) or peer.get("_replay_load") == null:
			return true
	return (
		peers[0].get("_replay_load").get("_exchange").complete()
		and peers[1].get("_replay_load").get("_exchange").complete()
	)

## Real ENet/native return, controlled prior campaign/terminal clock boundaries.
extends "res://test/network_mini_game_campaign_connection_test.gd"

const ReplayControl := preload("res://scripts/network_mini_game_replay_protocol.gd")


func _replay_backend_pair() -> Array:
	var pair := await _screen_pair(false, true)
	await _until_mini(
		func():
			return (
				not pair[2][0].mini_game_return_checkpoint().is_empty()
				and not pair[2][1].mini_game_return_checkpoint().is_empty()
			)
	)
	for i in 2:
		assert_bool(pair[2][i].apply_mini_game_campaign()).is_true()
	return pair


func test_real_enet_replay_requires_both_local_selections_and_retains_saved_checkpoint() -> void:
	var pair := await _replay_backend_pair()
	var peers: Array = pair[0]
	var epoch: int = peers[0].get("_pause").epoch
	var saved: Dictionary = peers[0].mini_game_campaign_state()
	assert_bool(peers[0].propose_restored_replay(0)).is_true()
	await _until_mini(
		func():
			return (
				not is_instance_valid(peers[1])
				or not peers[1].running()
				or (peers[1].get("_replay_early") is PackedByteArray and not peers[1].get("_replay_early").is_empty())
			)
	)
	assert_dict(peers[0].restored_replay_checkpoint()).is_empty()
	assert_object(peers[1].get("_replay_flow")).is_null()
	assert_bool(peers[1].propose_restored_shop_start()).is_false()
	assert_bool(peers[1].prepare_restored_replay(0)).is_true()
	await _until_mini(
		func():
			return (
				not peers[0].restored_replay_checkpoint().is_empty()
				and not peers[1].restored_replay_checkpoint().is_empty()
			)
	)
	assert_dict(peers[0].restored_replay_checkpoint()).is_equal(peers[1].restored_replay_checkpoint())
	for peer in peers:
		var checkpoint: Dictionary = peer.restored_replay_checkpoint()
		assert_dict(checkpoint.campaign).is_equal(saved)
		assert_bool(checkpoint.agreement.has("next_epoch")).is_false()
		assert_int(peer.get("_pause").epoch).is_equal(epoch)
		assert_object(peer.simulation_for_view()).is_null()
		assert_bool(peer.advance()).is_false()
		assert_bool(peer.propose_restored_shop_start()).is_false()
		assert_bool(peer.prepare_restored_replay(1)).is_false()
	var native: Node = peers[0].get("_preparation").get("_preview")
	native.step(0, 0)
	assert_dict(peers[0].restored_replay_checkpoint()).is_empty()
	assert_str(peers[0].error).is_equal("mini_game_restore_source_changed")
	_clear_screen_pair(pair)


func test_replay_controls_ignore_old_or_foreign_context_and_bound_early_wait() -> void:
	var pair := await _replay_backend_pair()
	var peers: Array = pair[0]
	assert_bool(peers[0].propose_restored_replay(0)).is_true()
	await _until_mini(
		func():
			return (
				not is_instance_valid(peers[1])
				or not peers[1].running()
				or (peers[1].get("_replay_early") is PackedByteArray and not peers[1].get("_replay_early").is_empty())
			)
	)
	var original: PackedByteArray = peers[1].get("_replay_early")
	var message := ReplayControl.decode(original, 1)
	message.session = "ff".repeat(16)
	peers[1]._receive_input(ReplayControl.encode(message))
	message.session = peers[0]._gameplay_context().session
	message.epoch -= 1
	peers[1]._receive_input(ReplayControl.encode(message))
	assert_str(peers[1].error).is_empty()
	assert_bool(peers[1].get("_replay_early") == original).is_true()
	peers[1].set("_replay_deadline", 0)
	peers[1]._poll_restored_replay()
	assert_str(peers[1].error).is_equal("restored_replay_early_timeout")
	assert_object(peers[1].get("_replay_flow")).is_null()
	assert_bool(peers[1].get("_replay_early").is_empty()).is_true()
	_clear_screen_pair(pair)


func test_default_start_excludes_replay_and_malformed_replay_fails_closed() -> void:
	var pair := await _replay_backend_pair()
	assert_bool(pair[0][0].propose_restored_shop_start()).is_true()
	assert_bool(pair[0][0].prepare_restored_replay(0)).is_false()
	var packet := ReplayControl.MAGIC.to_utf8_buffer()
	pair[0][1]._receive_input(packet)
	assert_str(pair[0][1].error).is_equal("invalid_restored_replay_packet")
	assert_dict(pair[0][1].restored_replay_checkpoint()).is_empty()
	_clear_screen_pair(pair)

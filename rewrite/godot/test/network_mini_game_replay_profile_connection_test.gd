## Real ENet/backend writes to isolated files; observation/ending contracts are controlled.
extends "res://test/network_mini_game_replay_profile_executor_test.gd"


class ProfilePeer:
	extends "res://test/network_mini_game_replay_effect_connection_test.gd".EffectPeer
	var profile_path := ""

	func _replay_episode_profile_path() -> String:
		return profile_path

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_replay_profile()


func _new_replay_profile_peer() -> Node:
	return ProfilePeer.new()


func _profile_wait(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 10000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func _replay_profile_peers() -> Array:
	var peers := []
	for i in 2:
		var peer: Node = auto_free(_new_replay_profile_peer())
		peer.role = i + 1
		peer.inputs = _replay_effect_inputs()
		peer.profile_path = _replay_profile_path()
		add_child(peer)
		peers.append(peer)
	assert_int(peers[0].get("_connection").transport.host(27825)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27825)).is_equal(OK)
	await _profile_wait(func(): return peers[0].running() and peers[1].running())
	assert_bool(peers[0].prepare_replay_episode_profile()).is_false()
	assert_bool(peers[0].propose_replay_episode_effect_comparison()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_effect_early").is_empty())
	assert_bool(peers[1].prepare_replay_episode_effect_comparison()).is_true()
	await _profile_wait(
		func():
			return (
				not peers[0].replay_episode_effect_comparison_receipt().is_empty()
				and not peers[1].replay_episode_effect_comparison_receipt().is_empty()
			)
	)
	return peers


func test_enet_profiles_stage_ready_without_writes_then_explicitly_apply_and_ack_each_local_file() -> void:
	var peers := await _replay_profile_peers()
	assert_bool(peers[0].prepare_replay_episode_profile()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_profile_early").is_empty())
	for peer in peers:
		assert_bool(FileAccess.file_exists(peer.profile_path)).is_false()
		assert_dict(peer.replay_episode_profile_receipt()).is_empty()
	assert_object(peers[1].get("_replay_profile")).is_null()
	assert_bool(peers[1].prepare_replay_episode_profile()).is_true()
	await _profile_wait(
		func(): return peers[0].replay_episode_profile_complete() and peers[1].replay_episode_profile_complete()
	)
	for i in 2:
		var receipt: Dictionary = peers[i].replay_episode_profile_receipt()
		assert_int(receipt.player).is_equal(i + 1)
		assert_str(receipt.profile.profile).is_equal(FileAccess.get_sha256(peers[i].profile_path))
		var written := FileAccess.get_sha256(peers[i].profile_path)
		assert_bool(peers[i].prepare_replay_episode_profile()).is_true()
		assert_str(FileAccess.get_sha256(peers[i].profile_path)).is_equal(written)
		assert_int(peers[i].get("_pause").epoch).is_equal(4)
	peers[0].inputs[0].clear()
	assert_dict(peers[0].replay_episode_profile_receipt()).is_empty()
	for peer in peers:
		peer.stop()


func test_enet_early_profile_ready_timeout_cannot_create_guest_file() -> void:
	var peers := await _replay_profile_peers()
	assert_bool(peers[0].prepare_replay_episode_profile()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_profile_early").is_empty())
	peers[1].set("_replay_profile_deadline", 0)
	peers[1]._poll_replay_profile()
	assert_str(peers[1].error).is_equal("replay_profile_early_timeout")
	assert_bool(FileAccess.file_exists(peers[1].profile_path)).is_false()
	assert_dict(peers[1].replay_episode_profile_receipt()).is_empty()
	for peer in peers:
		peer.stop()

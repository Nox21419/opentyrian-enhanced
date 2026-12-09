## Current typed held scene and ENet; prior application/observer authority is controlled.
extends "res://test/network_mini_game_replay_next_episode_session_test.gd"


class SessionSeedPeer:
	extends SessionRewardPeer
	var seed_draws := 0

	func _replay_episode_seed() -> PackedByteArray:
		seed_draws += 1
		return NEXT_EPISODE_SEED.hex_decode()

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_replay_next_episode()


func _new_replay_profile_peer() -> Node:
	return SessionSeedPeer.new()


func _session_seed_pair() -> Array:
	var pair := await _reward_session_pair()
	for driver in pair[1]:
		assert_bool(driver.prepare_replay_session_next_episode()).is_false()
		assert_dict(driver.replay_session_next_episode_checkpoint()).is_empty()
		assert_bool(driver.begin_replay_post_scores()).is_true()
		assert_bool(driver.prepare_replay_session_reward()).is_true()
	await _wait_session_rewards(pair[1])
	return pair


func _wait_session_plans(drivers: Array) -> void:
	# Allow expensive independent validators to finish between transport frames.
	# This does not extend the production agreement deadline.
	var deadline := Time.get_ticks_msec() + 120000
	while Time.get_ticks_msec() < deadline:
		if (
			not drivers[0].get("_replay_next_checkpoint").is_empty()
			and not drivers[1].get("_replay_next_checkpoint").is_empty()
		):
			break
		await get_tree().process_frame
	for driver in drivers:
		assert_dict(driver.get("_replay_next_checkpoint")).is_not_empty()


func test_session_plan_requires_held_reward_and_explicit_guest_without_scene_or_state_application() -> void:
	var pair := await _session_seed_pair()
	var peers: Array = pair[0]
	var drivers: Array = pair[1]
	var scenes := [drivers[0].test_current, drivers[1].test_current]
	var generations := [drivers[0].get("_progress_generation"), drivers[1].get("_progress_generation")]
	var files := [
		_preview_file_hash(peers[0].profile_path),
		_preview_file_hash(peers[0].score_path),
		_preview_file_hash(peers[1].profile_path),
		_preview_file_hash(peers[1].score_path)
	]
	var metadata := [Game.level_name, Game.last_level_name, Game.ach_pending.duplicate()]
	seed(193447)
	var expected_random := randi()
	seed(193447)
	assert_bool(drivers[0].prepare_replay_session_next_episode()).is_true()
	assert_int(randi()).is_equal(expected_random)
	await _profile_wait(func(): return not peers[1].get("_replay_next_early").is_empty())
	assert_dict(drivers[1].get("_replay_next_binding")).is_empty()
	assert_dict(drivers[0].get("_replay_next_checkpoint")).is_empty()
	assert_int(peers[0].seed_draws).is_equal(1)
	assert_bool(drivers[1].prepare_replay_session_next_episode()).is_true()
	await _wait_session_plans(drivers)
	var plans := []
	for i in 2:
		var receipt: Dictionary = drivers[i].replay_session_next_episode_checkpoint()
		if receipt.is_empty():
			return
		assert_bool(receipt.held).is_true()
		assert_str(receipt.reward).is_equal(drivers[i].replay_session_reward_checkpoint().digest)
		assert_str(receipt.plan.settings.seed).is_equal(NEXT_EPISODE_SEED)
		assert_dict(receipt.plan).is_equal(peers[i].replay_next_episode_result())
		plans.append(receipt.plan.duplicate(true))
		receipt.plan.settings.clear()
		assert_dict(drivers[i].replay_session_next_episode_checkpoint().plan.settings).is_not_empty()
		assert_bool(drivers[i].prepare_replay_session_next_episode()).is_true()
		assert_object(drivers[i].test_current).is_same(scenes[i])
		assert_int(drivers[i].get("_progress_generation")).is_equal(generations[i])
		assert_str(drivers[i].last_player_exit).is_equal("replay_next_episode_agreed")
		assert_dict(peers[i].get("_mini_campaign_state")).is_empty()
	assert_dict(plans[0]).is_equal(plans[1])
	assert_int(peers[0].seed_draws).is_equal(1)
	assert_int(peers[1].seed_draws).is_equal(0)
	assert_array([Game.level_name, Game.last_level_name, Game.ach_pending]).is_equal(metadata)
	(
		assert_array(
			[
				_preview_file_hash(peers[0].profile_path),
				_preview_file_hash(peers[0].score_path),
				_preview_file_hash(peers[1].profile_path),
				_preview_file_hash(peers[1].score_path)
			]
		)
		. is_equal(files)
	)


func test_session_plan_guards_scene_backend_generation_source_callbacks_platform_and_stop() -> void:
	var pair := await _session_seed_pair()
	var peers: Array = pair[0]
	var drivers: Array = pair[1]
	drivers[0].platform_name = func(): return "Windows"
	assert_bool(drivers[0].prepare_replay_session_next_episode()).is_false()
	assert_int(peers[0].seed_draws).is_equal(0)
	drivers[0].platform_name = func(): return "Android"
	for driver in drivers:
		assert_bool(driver.prepare_replay_session_next_episode()).is_true()
	await _wait_session_plans(drivers)
	var binding: Dictionary = drivers[0].get("_replay_next_binding").duplicate(true)
	var receipt: Dictionary = drivers[0].replay_session_next_episode_checkpoint()
	assert_dict(receipt).is_not_empty()
	if receipt.is_empty():
		return
	drivers[0]._refresh_replay_session_next_episode(binding.backend + 1, binding.scene, binding.generation)
	drivers[0]._refresh_replay_session_next_episode(binding.backend, binding.scene + 1, binding.generation)
	drivers[0]._refresh_replay_session_next_episode(binding.backend, binding.scene, binding.generation - 1)
	assert_dict(drivers[0].replay_session_next_episode_checkpoint()).is_equal(receipt)
	var scene: Node = drivers[0].test_current
	drivers[0].test_current = auto_free(Node2D.new())
	assert_dict(drivers[0].replay_session_next_episode_checkpoint()).is_empty()
	assert_bool(drivers[0].prepare_replay_session_next_episode()).is_false()
	drivers[0].test_current = scene
	drivers[0].set("_progress_generation", binding.generation + 1)
	assert_dict(drivers[0].replay_session_next_episode_checkpoint()).is_empty()
	drivers[0].set("_progress_generation", binding.generation)
	drivers[0].backend = peers[1]
	assert_dict(drivers[0].replay_session_next_episode_checkpoint()).is_empty()
	drivers[0].backend = peers[0]
	peers[0].different_local_receipt = true
	assert_dict(drivers[0].replay_session_next_episode_checkpoint()).is_empty()
	assert_bool(drivers[0].prepare_replay_session_next_episode()).is_false()
	peers[0].different_local_receipt = false
	assert_dict(drivers[0].replay_session_next_episode_checkpoint()).is_equal(receipt)
	peers[0].reward_available = false
	assert_dict(drivers[0].replay_session_next_episode_checkpoint()).is_empty()
	for driver in drivers:
		driver.stop()
		assert_dict(driver.get("_replay_next_binding")).is_empty()
		assert_dict(driver.get("_replay_next_checkpoint")).is_empty()
		assert_bool(driver.get("_replay_next_observation_queued")).is_false()
	drivers[0]._refresh_replay_session_next_episode(binding.backend, binding.scene, binding.generation)
	assert_dict(drivers[0].replay_session_next_episode_checkpoint()).is_empty()

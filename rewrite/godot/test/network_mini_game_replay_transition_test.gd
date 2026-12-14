extends "res://test/network_mini_game_replay_next_episode_binding_test.gd"


func test_automatic_score_to_plan_waits_for_guest_and_draws_once() -> void:
	var pair := await _reward_session_pair()
	var drivers: Array = pair[1]
	for driver in drivers:
		assert_str(driver._replay_transition()).is_equal("post")
		driver._queue_replay_transition()
		driver._queue_replay_transition()
	await get_tree().process_frame
	for driver in drivers:
		assert_str(driver._replay_transition()).is_equal("reward")
	drivers[0]._queue_replay_transition()
	await _profile_wait(func(): return not pair[0][1].get("_replay_reward_early").is_empty())
	assert_str(drivers[0]._replay_transition()).is_empty()
	assert_dict(drivers[1].get("_replay_reward_binding")).is_empty()
	drivers[1]._queue_replay_transition()
	await _wait_session_rewards(drivers)
	for driver in drivers:
		assert_str(driver._replay_transition()).is_equal("plan")
		driver._queue_replay_transition()
		driver._queue_replay_transition()
	await _wait_session_plans(drivers)
	for i in 2:
		assert_str(drivers[i]._replay_transition()).is_equal("announce")
		assert_int(pair[0][i].seed_draws).is_equal(1 - i)
		assert_int(pair[0][i].reward_draws).is_zero()
		assert_dict(drivers[i].replay_session_next_episode_checkpoint()).is_not_empty()


func test_queued_transition_rechecks_selection_platform_and_active_view() -> void:
	var pair := await _reward_session_pair()
	var driver: Node = pair[1][0]
	driver._queue_replay_transition()
	driver.selecting_options = true
	await get_tree().process_frame
	assert_dict(driver.get("_replay_post_route")).is_empty()
	driver.selecting_options = false
	driver._queue_replay_transition()
	driver.platform_name = func(): return "Windows"
	await get_tree().process_frame
	assert_dict(driver.get("_replay_post_route")).is_empty()
	driver.platform_name = func(): return "Android"
	driver._queue_replay_transition()
	driver.test_current = auto_free(Node.new())
	await get_tree().process_frame
	assert_dict(driver.get("_replay_post_route")).is_empty()

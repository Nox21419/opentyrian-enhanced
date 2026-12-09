## Read-only preview through actual ENet/session/typed held views; application authority is controlled.
extends "res://test/network_mini_game_replay_reward_session_test.gd"

const NEXT_EPISODE_SEED := "1234567890abcdef"


func _preview_file_hash(path: String) -> String:
	return FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "missing"


func test_session_next_episode_preview_requires_current_held_reward_and_does_not_apply_or_route() -> void:
	var pair := await _reward_session_pair()
	var peers: Array = pair[0]
	var drivers: Array = pair[1]
	for i in 2:
		assert_dict(peers[i].replay_next_episode_plan(NEXT_EPISODE_SEED)).is_empty()
		assert_dict(drivers[i].replay_session_next_episode_preview(NEXT_EPISODE_SEED)).is_empty()
		assert_bool(drivers[i].begin_replay_post_scores()).is_true()
		assert_bool(drivers[i].prepare_replay_session_reward()).is_true()
	await _wait_session_rewards(drivers)
	var plans := []
	for i in 2:
		var scene: Node = drivers[i].test_current
		var generation: int = drivers[i].get("_progress_generation")
		var files := [_preview_file_hash(peers[i].profile_path), _preview_file_hash(peers[i].score_path)]
		var receipt: Dictionary = drivers[i].replay_session_reward_checkpoint()
		var before := [Game.level_name, Game.last_level_name, Game.ach_pending.duplicate()]
		seed(190735)
		var expected_random := randi()
		seed(190735)
		var plan: Dictionary = drivers[i].replay_session_next_episode_preview(NEXT_EPISODE_SEED)
		assert_int(randi()).is_equal(expected_random)
		assert_dict(plan).is_not_empty()
		assert_str(plan.reward).is_equal(receipt.outcome.digest)
		assert_str(plan.prerequisite).is_equal(receipt.shared)
		assert_str(plan.settings.seed).is_equal(NEXT_EPISODE_SEED)
		plans.append(plan.duplicate(true))
		plan.settings.cash1 = "0000000000000000"
		assert_dict(drivers[i].replay_session_next_episode_preview(NEXT_EPISODE_SEED)).is_equal(plans[i])
		assert_object(drivers[i].test_current).is_same(scene)
		assert_int(drivers[i].get("_progress_generation")).is_equal(generation)
		assert_str(drivers[i].last_player_exit).is_equal("replay_reward_agreed")
		assert_int(peers[i].reward_draws).is_equal(0)
		assert_dict(peers[i].get("_mini_campaign_state")).is_empty()
		assert_array([_preview_file_hash(peers[i].profile_path), _preview_file_hash(peers[i].score_path)]).is_equal(
			files
		)
		assert_array([Game.level_name, Game.last_level_name, Game.ach_pending]).is_equal(before)
		assert_dict(drivers[i].replay_session_next_episode_preview("invalid")).is_empty()
	assert_dict(plans[0]).is_equal(plans[1])
	var scene: Node = drivers[0].test_current
	drivers[0].test_current = auto_free(Node2D.new())
	assert_dict(drivers[0].replay_session_next_episode_preview(NEXT_EPISODE_SEED)).is_empty()
	drivers[0].test_current = scene
	peers[0].reward_available = false
	assert_dict(drivers[0].replay_session_next_episode_preview(NEXT_EPISODE_SEED)).is_empty()
	assert_dict(peers[0].replay_next_episode_plan(NEXT_EPISODE_SEED)).is_empty()

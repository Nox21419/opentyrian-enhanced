## Actual session/scene/ENet reward binding; replay application ownership is controlled.
extends "res://test/network_mini_game_replay_credits_session_test.gd"

const RewardModel := preload("res://scripts/network_mini_game_replay_reward.gd")


class SessionRewardPeer:
	extends SessionCreditsPeer
	var reward_available := true
	var different_local_receipt := false
	var reward_draws := 0

	func replay_reward_context() -> Dictionary:
		if not running() or not reward_available:
			return {}
		var owned := replay_high_score_inputs()
		var completion := replay_high_score_checkpoint()
		var route := replay_post_score_route()
		if owned.is_empty() or completion.is_empty() or route.is_empty():
			return {}
		var credits := replay_credits_receipt() if route.credits_required else {}
		if different_local_receipt:
			owned.publication.receipt.profile.profile = "ef".repeat(32)
			owned.publication.erase("digest")
			owned.publication["digest"] = RewardModel.Data.digest(owned.publication)
			completion.publication = owned.publication.digest
			completion.erase("digest")
			completion["digest"] = RewardModel.Data.digest(completion)
		return RewardModel.context(inputs[2], owned, completion, credits)

	func _replay_reward_entropy() -> PackedByteArray:
		reward_draws += 1
		return PackedByteArray([0])

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_replay_reward()


func _new_replay_profile_peer() -> Node:
	return SessionRewardPeer.new()


## Retain native saved cash/history; only the wrap presentation/provenance is synthetic.
func _qualifying_score_inputs(inputs: Dictionary) -> Dictionary:
	var result := inputs.duplicate(true)
	var plan: Dictionary = result.ending.ending
	_reseal_score(plan)
	var script := ReplayScores.RestoredEnding.presentation(plan)
	var descriptor := ReplayScores.Data.prepare(script, plan.digest, {}, "43".repeat(32))
	result.ending.presentation = descriptor
	result.ending.receipt = ReplayScores.Data.receipt(
		descriptor, ReplayScores.Data.final_context(script, descriptor.context)
	)
	_reseal_score(result.ending)
	var effect: Dictionary = result.publication.descriptor
	effect.ending = plan.digest
	effect.ending_checkpoint = result.ending.digest
	effect.presentation = result.ending.receipt.digest
	_reseal_score(effect)
	var comparison: Dictionary = result.publication.comparison
	comparison.ending = plan.digest
	comparison.inputs = effect.digest
	comparison.manifest = effect.digest
	comparison.diagnostic = effect.presentation
	_reseal_score(comparison)
	result.publication.receipt.descriptor = effect.digest
	_reseal_score(result.publication)
	return result


func _reward_session_pair(wrap := false) -> Array:
	var peers := await _completed_credits_pair(wrap)
	var drivers := [_credits_session(peers[0]), _credits_session(peers[1])]
	await _wait_session_scores(drivers)
	return [peers, drivers]


func _wait_session_rewards(drivers: Array) -> void:
	await _profile_wait(
		func():
			return (
				not drivers[0].replay_session_reward_checkpoint().is_empty()
				and not drivers[1].replay_session_reward_checkpoint().is_empty()
			)
	)


func test_no_wrap_session_reward_requires_exact_post_score_binding_and_explicit_guest_prepare() -> void:
	var pair := await _reward_session_pair()
	var peers: Array = pair[0]
	var drivers: Array = pair[1]
	for driver in drivers:
		assert_bool(driver.prepare_replay_session_reward()).is_false()
		assert_dict(driver.get("_replay_reward_binding")).is_empty()
		assert_bool(driver.begin_replay_post_scores()).is_true()
	peers[0].different_local_receipt = true
	assert_bool(RewardModel.valid_context(peers[0].replay_reward_context())).is_true()
	assert_bool(drivers[0].prepare_replay_session_reward()).is_false()
	assert_object(peers[0].get("_replay_reward")).is_null()
	peers[0].different_local_receipt = false
	assert_bool(drivers[0].prepare_replay_session_reward()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_reward_early").is_empty())
	assert_dict(drivers[1].get("_replay_reward_binding")).is_empty()
	assert_object(peers[1].get("_replay_reward")).is_null()
	assert_bool(drivers[1].prepare_replay_session_reward()).is_true()
	await _wait_session_rewards(drivers)
	for i in 2:
		assert_int(peers[i].reward_draws).is_equal(0)
		assert_int(drivers[i].credits_entries).is_equal(0)
		var checkpoint: Dictionary = drivers[i].replay_session_reward_checkpoint()
		assert_int(checkpoint.outcome.roll).is_equal(-1)
		assert_dict(checkpoint.outcome).is_equal(peers[i].replay_episode_reward_result())
		assert_bool(checkpoint.held).is_true()
		assert_dict(peers[i].get("_mini_campaign_state")).is_empty()
		checkpoint.outcome.loadout[4] = 99
		assert_int(drivers[i].replay_session_reward_checkpoint().outcome.loadout[4]).is_not_equal(99)
		assert_bool(drivers[i].prepare_replay_session_reward()).is_true()
		assert_str(drivers[i].last_player_exit).is_equal("replay_reward_agreed")


func test_wrap_session_reward_waits_for_both_original_credits_fades_then_draws_only_once() -> void:
	var pair := await _reward_session_pair(true)
	var peers: Array = pair[0]
	var drivers: Array = pair[1]
	for driver in drivers:
		assert_bool(driver.begin_replay_post_scores()).is_true()
	var host: Node = drivers[0].test_current
	var guest: Node = drivers[1].test_current
	await _profile_wait(func(): return host.get("_page_ready") and guest.get("_page_ready"))
	host._input(TyrianControls.key_event(KEY_SPACE))
	await _profile_wait(func(): return guest.fading and host.get("_finished_here"))
	for i in 2:
		assert_bool(drivers[i].prepare_replay_session_reward()).is_false()
		assert_int(peers[i].reward_draws).is_equal(0)
		assert_object(peers[i].get("_replay_reward")).is_null()
	guest.hold_final = false
	await _profile_wait(
		func():
			return (
				not drivers[0].replay_session_post_score_checkpoint().is_empty()
				and not drivers[1].replay_session_post_score_checkpoint().is_empty()
			)
	)
	var before := [Game.level_name, Game.last_level_name, Game.ach_pending.duplicate()]
	seed(52391)
	var expected := randi()
	seed(52391)
	for driver in drivers:
		assert_bool(driver.prepare_replay_session_reward()).is_true()
	assert_int(randi()).is_equal(expected)
	await _wait_session_rewards(drivers)
	for i in 2:
		assert_bool(drivers[i].prepare_replay_session_reward()).is_true()
		assert_bool(drivers[i].replay_session_reward_checkpoint().outcome.won).is_true()
		assert_dict(peers[i].get("_mini_campaign_state")).is_empty()
		var scene: Node = drivers[i].test_current
		drivers[i]._replay_credits_finished(scene.get_instance_id(), drivers[i].get("_progress_generation"))
		assert_str(drivers[i].last_player_exit).is_equal("replay_reward_agreed")
	assert_int(peers[0].reward_draws).is_equal(1)
	assert_int(peers[1].reward_draws).is_equal(0)
	assert_array([Game.level_name, Game.last_level_name, Game.ach_pending]).is_equal(before)


func test_session_reward_observation_guards_scene_backend_generation_source_and_stop() -> void:
	var pair := await _reward_session_pair()
	var peers: Array = pair[0]
	var drivers: Array = pair[1]
	for driver in drivers:
		assert_bool(driver.begin_replay_post_scores()).is_true()
		assert_bool(driver.prepare_replay_session_reward()).is_true()
	await _wait_session_rewards(drivers)
	var binding: Dictionary = drivers[0].get("_replay_reward_binding").duplicate(true)
	var checkpoint: Dictionary = drivers[0].replay_session_reward_checkpoint()
	drivers[0]._refresh_replay_session_reward(binding.backend + 1, binding.scene, binding.generation)
	drivers[0]._refresh_replay_session_reward(binding.backend, binding.scene + 1, binding.generation)
	drivers[0]._refresh_replay_session_reward(binding.backend, binding.scene, binding.generation - 1)
	assert_dict(drivers[0].replay_session_reward_checkpoint()).is_equal(checkpoint)
	var scene: Node = drivers[0].test_current
	drivers[0].test_current = auto_free(Node2D.new())
	assert_dict(drivers[0].replay_session_reward_checkpoint()).is_empty()
	assert_bool(drivers[0].prepare_replay_session_reward()).is_false()
	drivers[0].test_current = scene
	peers[0].reward_available = false
	assert_dict(drivers[0].replay_session_reward_checkpoint()).is_empty()
	for driver in drivers:
		driver.stop()
		assert_dict(driver.get("_replay_reward_binding")).is_empty()
		assert_dict(driver.get("_replay_reward_checkpoint")).is_empty()
		assert_bool(driver.get("_replay_reward_observation_queued")).is_false()
	drivers[0]._refresh_replay_session_reward(binding.backend, binding.scene, binding.generation)
	assert_dict(drivers[0].replay_session_reward_checkpoint()).is_empty()

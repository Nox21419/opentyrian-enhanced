## Typed scene/ENet routing; prior score completion and wrap provenance are controlled.
extends "res://test/network_mini_game_replay_credits_scene_test.gd"

const Session := preload("res://scripts/network_session.gd")
var _credit_drivers: Array[Node] = []


class SessionCreditsPeer:
	extends CreditsPeer

	func restored_replay_route_current(_route: Dictionary) -> bool:
		return not restored_replay_episode_effect_descriptor().is_empty()


class CreditsSession:
	extends "res://scripts/network_session.gd"
	var test_current: Node
	var credits_entries := 0
	var fail_credits_scene := false


func _new_replay_profile_peer() -> Node:
	return SessionCreditsPeer.new()


func after_test() -> void:
	for driver in _credit_drivers:
		if is_instance_valid(driver):
			driver.stop()
	_credit_drivers.clear()
	await super.after_test()


func _change_session_credits_scene(path: String, initialize: Callable, driver: Node) -> Node:
	if path == Session.REPLAY_CREDITS_SCENE and driver.fail_credits_scene:
		return null
	var scene: Node = load(path).instantiate() if path == Session.REPLAY_CREDITS_SCENE else Node2D.new()
	if path == Session.REPLAY_CREDITS_SCENE and driver.backend.player_for_view() == 2:
		scene.set_script(HeldReplayCredits)
		scene.hold_final = true
	auto_free(scene)
	if initialize.is_valid() and not initialize.call(scene):
		scene.free()
		return null
	if is_instance_valid(driver.test_current) and driver.test_current.is_inside_tree():
		remove_child(driver.test_current)
	driver.test_current = scene
	if path == Session.REPLAY_CREDITS_SCENE:
		driver.credits_entries += 1
	add_child(scene)
	return scene


func _credits_session(peer: Node) -> Node:
	var driver: Node = auto_free(CreditsSession.new())
	add_child(driver)
	driver.set_process(false)
	_credit_drivers.append(driver)
	driver.backend = peer
	driver.continuing = true
	driver.platform_name = func(): return "Android"
	driver.current_scene = func(): return driver.test_current
	driver.scene_change = _change_session_credits_scene.bind(driver)
	var inputs: Dictionary = peer.replay_high_score_inputs()
	driver.set("_replay_score_entry", inputs.duplicate(true))
	driver.set("_replay_score_backend", peer.get_instance_id())
	driver.set("_replay_ending_source", inputs.ending.ending.digest)
	var score: Node = auto_free(load(Session.REPLAY_HIGH_SCORE_SCENE).instantiate())
	assert_bool(score.bind(peer, 1)).is_true()
	driver.test_current = score
	driver.set("_replay_high_score_scene", score)
	score.completed.connect(
		driver._replay_high_scores_finished.bind(score.get_instance_id(), driver.get("_progress_generation"))
	)
	score.failed.connect(
		driver._replay_high_score_failed.bind(score.get_instance_id(), driver.get("_progress_generation"))
	)
	peer.changed.connect(driver._backend_changed)
	add_child(score)
	return driver


func _wait_session_scores(drivers: Array) -> void:
	await _profile_wait(
		func():
			return (
				not drivers[0].replay_session_high_score_checkpoint().is_empty()
				and not drivers[1].replay_session_high_score_checkpoint().is_empty()
			)
	)


func test_no_credits_session_keeps_exact_score_scene_and_holds_copied_route_without_credits_owner() -> void:
	var peers := await _completed_credits_pair(false)
	var drivers := [_credits_session(peers[0]), _credits_session(peers[1])]
	for driver in drivers:
		assert_bool(driver.begin_replay_post_scores()).is_false()
	await _wait_session_scores(drivers)
	for i in 2:
		var score: Node = drivers[i].test_current
		drivers[i].platform_name = func(): return "Windows"
		assert_bool(drivers[i].begin_replay_post_scores()).is_false()
		drivers[i].platform_name = func(): return "Android"
		assert_bool(drivers[i].begin_replay_post_scores()).is_true()
		assert_bool(drivers[i].begin_replay_post_scores()).is_true()
		assert_object(drivers[i].test_current).is_same(score)
		assert_int(drivers[i].credits_entries).is_equal(0)
		assert_object(drivers[i].get("_replay_credits_scene")).is_null()
		assert_object(peers[i].get("_replay_credits")).is_null()
		var checkpoint: Dictionary = drivers[i].replay_session_post_score_checkpoint()
		assert_bool(checkpoint.route.credits_required).is_false()
		assert_dict(checkpoint.credits_scene).is_empty()
		assert_dict(checkpoint.high_scores).is_equal(peers[i].replay_high_score_checkpoint())
		checkpoint.route.clear()
		assert_dict(drivers[i].replay_session_post_score_checkpoint().route).is_not_empty()
		assert_bool(drivers[i].begin_replay_high_scores()).is_false()
		assert_bool(drivers[i].begin_restored_replay_ending()).is_false()
		drivers[i]._replay_high_scores_finished(score.get_instance_id(), drivers[i].get("_progress_generation"))
		assert_str(drivers[i].last_player_exit).is_equal("replay_post_scores_agreed")
		drivers[i]._process(0.0)
		assert_str(drivers[i].last_player_exit).is_equal("replay_post_scores_agreed")
	peers[0].inputs[0].clear()
	assert_dict(drivers[0].replay_session_post_score_checkpoint()).is_empty()


func test_session_credits_slow_guest_final_fade_and_stale_callbacks_require_owned_scene_receipt() -> void:
	var peers := await _completed_credits_pair()
	var drivers := [_credits_session(peers[0]), _credits_session(peers[1])]
	await _wait_session_scores(drivers)
	assert_bool(drivers[0].begin_replay_post_scores()).is_true()
	assert_bool(drivers[0].begin_replay_post_scores()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_credits_early").is_empty())
	assert_int(drivers[0].credits_entries).is_equal(1)
	assert_int(drivers[1].credits_entries).is_equal(0)
	assert_dict(drivers[0].replay_session_post_score_checkpoint()).is_empty()
	assert_bool(drivers[1].begin_replay_post_scores()).is_true()
	var host: Node = drivers[0].test_current
	var guest: Node = drivers[1].test_current
	await _profile_wait(func(): return host.get("_page_ready") and guest.get("_page_ready"))
	host._input(TyrianControls.key_event(KEY_SPACE))
	await _profile_wait(func(): return guest.fading and host.get("_finished_here"))
	for driver in drivers:
		assert_dict(driver.replay_session_post_score_checkpoint()).is_empty()
	guest.hold_final = false
	await _profile_wait(
		func():
			return (
				not drivers[0].replay_session_post_score_checkpoint().is_empty()
				and not drivers[1].replay_session_post_score_checkpoint().is_empty()
			)
	)
	for i in 2:
		assert_int(drivers[i].credits_entries).is_equal(1)
		assert_str(drivers[i].last_player_exit).is_equal("replay_post_scores_agreed")
		assert_object(drivers[i].get("_replay_high_score_scene")).is_null()
		var checkpoint: Dictionary = drivers[i].replay_session_post_score_checkpoint()
		assert_dict(checkpoint.credits_scene).is_equal(drivers[i].test_current.checkpoint())
		checkpoint.credits_scene.clear()
		assert_dict(drivers[i].replay_session_post_score_checkpoint().credits_scene).is_not_empty()
		assert_bool(drivers[i].begin_replay_post_scores()).is_true()
		drivers[i]._process(0.0)
	var identity: int = host.get_instance_id()
	var generation: int = drivers[0].get("_progress_generation")
	var backend_id: int = peers[0].get_instance_id()
	drivers[0]._replay_credits_finished(identity, generation - 1)
	drivers[0]._end_replay_credits("STALE", identity, generation - 1, backend_id)
	drivers[0]._end_replay_credits("WRONG BACKEND", identity, generation, backend_id + 1)
	assert_str(drivers[0].last_player_exit).is_equal("replay_post_scores_agreed")
	var replacement: Node = auto_free(Node2D.new())
	drivers[0].test_current = replacement
	drivers[0]._end_replay_credits("REPLACED", identity, generation, backend_id)
	assert_dict(drivers[0].replay_session_post_score_checkpoint()).is_empty()
	assert_bool(drivers[0].begin_replay_post_scores()).is_false()
	assert_str(drivers[0].last_player_exit).is_equal("replay_post_scores_agreed")
	drivers[0].test_current = host


func test_session_credits_scene_creation_failure_cleans_retained_route_and_authority() -> void:
	var peers := await _completed_credits_pair()
	var drivers := [_credits_session(peers[0]), _credits_session(peers[1])]
	await _wait_session_scores(drivers)
	drivers[0].fail_credits_scene = true
	assert_bool(drivers[0].begin_replay_post_scores()).is_false()
	assert_bool(drivers[0].continuing).is_false()
	assert_str(drivers[0].last_player_exit).is_equal("replay_credits_scene_failed")
	assert_object(drivers[0].get("_replay_credits_scene")).is_null()
	assert_dict(drivers[0].get("_replay_post_route")).is_empty()
	assert_dict(drivers[0].replay_session_post_score_checkpoint()).is_empty()


func test_session_back_from_completed_credits_stops_both_peers_and_clears_post_score_receipt() -> void:
	var peers := await _completed_credits_pair()
	var drivers := [_credits_session(peers[0]), _credits_session(peers[1])]
	await _wait_session_scores(drivers)
	for driver in drivers:
		assert_bool(driver.begin_replay_post_scores()).is_true()
	var host: Node = drivers[0].test_current
	var guest: Node = drivers[1].test_current
	await _profile_wait(func(): return host.get("_page_ready") and guest.get("_page_ready"))
	host._input(TyrianControls.key_event(KEY_SPACE))
	await _profile_wait(func(): return guest.fading)
	guest.hold_final = false
	await _profile_wait(
		func():
			return (
				not drivers[0].replay_session_post_score_checkpoint().is_empty()
				and not drivers[1].replay_session_post_score_checkpoint().is_empty()
			)
	)
	for driver in drivers:
		driver.set_process(true)
	host._input(TyrianControls.key_event(KEY_ESCAPE))
	await _profile_wait(func(): return not drivers[0].continuing and not drivers[1].continuing)
	for driver in drivers:
		assert_object(driver.backend).is_null()
		assert_object(driver.get("_replay_credits_scene")).is_null()
		assert_dict(driver.get("_replay_post_route")).is_empty()
		assert_dict(driver.get("_replay_post_checkpoint")).is_empty()
		assert_dict(driver.replay_session_post_score_checkpoint()).is_empty()

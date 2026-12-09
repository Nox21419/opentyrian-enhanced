## Actual typed score scene/backend ENet; completed-ending session authority is controlled.
extends "res://test/network_mini_game_replay_high_score_scene_test.gd"

const ReplaySession := preload("res://scripts/network_session.gd")
var _drivers: Array[Node] = []


class SessionPeer:
	extends LiveScorePeer

	func restored_replay_route_current(_route: Dictionary) -> bool:
		return not restored_replay_episode_effect_descriptor().is_empty()


class ScoreSession:
	extends "res://scripts/network_session.gd"
	var test_current: Node
	var fail_score_scene := false
	var score_entries := 0


func _new_replay_profile_peer() -> Node:
	return SessionPeer.new()


func after_test() -> void:
	for driver in _drivers:
		if is_instance_valid(driver):
			driver.stop()
	_drivers.clear()
	await super.after_test()


func _change_score_session_scene(path: String, initialize: Callable, driver: Node) -> Node:
	if path == ReplaySession.REPLAY_HIGH_SCORE_SCENE and driver.fail_score_scene:
		return null
	var scene: Node = load(path).instantiate() if path == ReplaySession.REPLAY_HIGH_SCORE_SCENE else Node2D.new()
	auto_free(scene)
	if initialize.is_valid() and not initialize.call(scene):
		scene.free()
		return null
	if is_instance_valid(driver.test_current) and driver.test_current.is_inside_tree():
		remove_child(driver.test_current)
	driver.test_current = scene
	if path == ReplaySession.REPLAY_HIGH_SCORE_SCENE:
		driver.score_entries += 1
	add_child(scene)
	return scene


func _score_session(peer: Node) -> Node:
	var driver: Node = auto_free(ScoreSession.new())
	driver.set_process(false)
	add_child(driver)
	driver.set_process(false)
	_drivers.append(driver)
	var ending: Node = auto_free(HeldEnding.new())
	add_child(ending)
	driver.test_current = ending
	driver.backend = peer
	driver.continuing = true
	driver.platform_name = func(): return "Android"
	driver.current_scene = func(): return driver.test_current
	driver.scene_change = _change_score_session_scene.bind(driver)
	driver.set("_replay_ending_scene", ending)
	driver.set("_replay_ending_source", peer.inputs[1].ending.digest)
	driver.set("_replay_ending_backend", peer.get_instance_id())
	driver.set("_replay_ending_checkpoint", peer.inputs[1].duplicate(true))
	peer.changed.connect(driver._backend_changed)
	return driver


func test_explicit_android_session_requires_publication_and_owns_exact_typed_score_scene_once() -> void:
	var peers := await _live_score_peers()
	var drivers := [_score_session(peers[0]), _score_session(peers[1])]
	for driver in drivers:
		assert_bool(driver.begin_replay_high_scores()).is_false()
		assert_int(driver.score_entries).is_equal(0)
		assert_bool(driver.publish_replay_completion_metadata()).is_true()
	assert_bool(drivers[0].begin_replay_high_scores()).is_true()
	assert_bool(drivers[0].begin_replay_high_scores()).is_true()
	await _profile_wait(
		func():
			return (
				not is_instance_valid(peers[1])
				or not peers[1].running()
				or peers[1].get("_replay_score_controls").size() == 2
			)
	)
	if not is_instance_valid(peers[1]):
		assert_bool(false).is_true()
		return
	assert_str(peers[1].error).is_empty()
	assert_int(drivers[0].score_entries).is_equal(1)
	assert_int(drivers[1].score_entries).is_equal(0)
	assert_dict(drivers[0].replay_session_high_score_checkpoint()).is_empty()
	assert_bool(drivers[1].begin_replay_high_scores()).is_true()
	await _profile_wait(
		func():
			return (
				not drivers[0].replay_session_high_score_checkpoint().is_empty()
				and not drivers[1].replay_session_high_score_checkpoint().is_empty()
			)
	)
	for i in 2:
		assert_int(drivers[i].score_entries).is_equal(1)
		assert_str(drivers[i].last_player_exit).is_equal("replay_high_scores_agreed")
		assert_object(drivers[i].get("_replay_ending_scene")).is_null()
		assert_dict(drivers[i].replay_session_high_score_checkpoint()).is_equal(peers[i].replay_high_score_checkpoint())
		var checkpoint: Dictionary = drivers[i].replay_session_high_score_checkpoint()
		checkpoint.context.clear()
		assert_dict(drivers[i].replay_session_high_score_checkpoint().context).is_not_empty()
		assert_bool(FileAccess.file_exists(peers[i].score_path)).is_false()
		assert_bool(drivers[i].begin_replay_high_scores()).is_true()
		assert_int(drivers[i].score_entries).is_equal(1)
		assert_bool(drivers[i].begin_restored_replay_ending()).is_false()
		# Exercise process priority without entering ordinary/restored routing.
		drivers[i]._process(0.0)
		assert_str(drivers[i].last_player_exit).is_equal("replay_high_scores_agreed")
	var scene: Node = drivers[0].test_current
	var generation: int = drivers[0].get("_progress_generation")
	var identity: int = peers[0].get_instance_id()
	drivers[0]._replay_high_scores_finished(scene.get_instance_id(), generation - 1)
	drivers[0]._end_replay_high_scores("STALE", scene.get_instance_id(), generation - 1, identity)
	drivers[0]._end_replay_high_scores("WRONG BACKEND", scene.get_instance_id(), generation, identity + 1)
	assert_str(drivers[0].last_player_exit).is_equal("replay_high_scores_agreed")
	var replacement: Node = auto_free(Node2D.new())
	drivers[0].test_current = replacement
	drivers[0]._end_replay_high_scores("REPLACED SCENE", scene.get_instance_id(), generation, identity)
	assert_str(drivers[0].last_player_exit).is_equal("replay_high_scores_agreed")
	assert_dict(drivers[0].replay_session_high_score_checkpoint()).is_empty()
	assert_bool(drivers[0].begin_replay_high_scores()).is_false()
	drivers[0].test_current = scene
	peers[0].inputs[0].clear()
	assert_dict(drivers[0].replay_session_high_score_checkpoint()).is_empty()
	for driver in drivers:
		driver.stop()
		assert_object(driver.get("_replay_high_score_scene")).is_null()
		assert_dict(driver.get("_replay_score_entry")).is_empty()
		assert_dict(driver.get("_replay_score_checkpoint")).is_empty()


func test_score_session_scene_creation_failure_cleans_progress_without_score_authority() -> void:
	var peers := await _live_score_peers()
	var driver := _score_session(peers[0])
	assert_bool(driver.publish_replay_completion_metadata()).is_true()
	driver.fail_score_scene = true
	assert_bool(driver.begin_replay_high_scores()).is_false()
	assert_str(driver.last_player_exit).is_equal("replay_high_score_scene_failed")
	assert_bool(driver.continuing).is_false()
	assert_object(driver.get("_replay_high_score_scene")).is_null()
	assert_dict(driver.replay_session_high_score_checkpoint()).is_empty()
	assert_dict(driver.get("_replay_score_entry")).is_empty()
	if is_instance_valid(peers[1]):
		peers[1].stop()


func test_session_back_from_held_scores_stops_both_peers_and_clears_receipts() -> void:
	var peers := await _live_score_peers()
	var drivers := [_score_session(peers[0]), _score_session(peers[1])]
	for driver in drivers:
		assert_bool(driver.publish_replay_completion_metadata()).is_true()
		assert_bool(driver.begin_replay_high_scores()).is_true()
	await _profile_wait(
		func():
			return (
				not drivers[0].replay_session_high_score_checkpoint().is_empty()
				and not drivers[1].replay_session_high_score_checkpoint().is_empty()
			)
	)
	var scene: Node = drivers[0].test_current
	var identity := scene.get_instance_id()
	var generation: int = drivers[0].get("_progress_generation")
	for driver in drivers:
		driver.set_process(true)
	scene._input(TyrianControls.key_event(KEY_ESCAPE))
	await _profile_wait(func(): return not drivers[0].continuing and not drivers[1].continuing)
	for driver in drivers:
		assert_object(driver.backend).is_null()
		assert_object(driver.get("_replay_high_score_scene")).is_null()
		assert_dict(driver.replay_session_high_score_checkpoint()).is_empty()
		assert_dict(driver.get("_replay_score_entry")).is_empty()
	drivers[0]._replay_high_scores_finished(identity, generation)
	assert_dict(drivers[0].replay_session_high_score_checkpoint()).is_empty()

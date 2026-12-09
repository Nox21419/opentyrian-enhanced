## Original scrolling/render/input over real ENet; replay wrap authority is controlled.
extends "res://test/network_mini_game_replay_credits_test.gd"

const ReplayCreditsOwner := preload("res://scripts/network_mini_game_replay_credits_owner.gd")
const CREDIT_SCENE := preload("res://scenes/network_mini_game_replay_credits_owner.tscn")
var _credit_scenes: Array[Node] = []


class HeldReplayCredits:
	extends "res://scripts/network_mini_game_replay_credits_owner.gd"
	var hold_final := false
	var fading := false

	func fade_black(steps: int, surf := VGA_SCREEN) -> void:
		fading = true
		while hold_final and _live():
			await get_tree().process_frame
		await super.fade_black(steps, surf)


func after_test() -> void:
	for scene in _credit_scenes:
		if is_instance_valid(scene):
			scene.release()
	_credit_scenes.clear()
	await get_tree().process_frame
	await get_tree().process_frame
	super.after_test()


func _replay_credit_scene(peer: Node, hold := false) -> Node:
	var scene: Node = CREDIT_SCENE.instantiate()
	assert_object(scene.get_script()).is_same(ReplayCreditsOwner)
	if hold:
		scene.set_script(HeldReplayCredits)
		scene.hold_final = true
	auto_free(scene)
	_credit_scenes.append(scene)
	assert_bool(scene.bind(peer, 1)).is_true()
	assert_bool(scene.bind(peer, 1)).is_false()
	add_child(scene)
	return scene


func test_original_replay_credits_host_skip_and_both_final_fades_gate_scene_receipts() -> void:
	var peers := await _completed_credits_pair()
	var hashes := []
	for peer in peers:
		hashes.append([FileAccess.get_sha256(peer.profile_path), FileAccess.get_sha256(peer.score_path)])
	var host := _replay_credit_scene(peers[0])
	await _profile_wait(func(): return host.get("_page_ready"))
	await _profile_wait(func(): return not peers[1].get("_replay_credits_early").is_empty())
	var guest := _replay_credit_scene(peers[1], true)
	var completed := []
	var failures := []
	for scene in [host, guest]:
		scene.completed.connect(func(): completed.append(true))
		scene.failed.connect(func(reason: String): failures.append(reason))
	await _profile_wait(func(): return guest.get("_page_ready"))
	guest._input(TyrianControls.key_event(KEY_SPACE))
	await get_tree().process_frame
	assert_bool(guest.get("_requested")).is_false()
	assert_int(peers[0].replay_credits_committed_page()).is_equal(0)
	host._input(TyrianControls.key_event(KEY_SPACE))
	await _profile_wait(func(): return guest.fading or not failures.is_empty())
	await _profile_wait(func(): return host.get("_finished_here") or not failures.is_empty())
	assert_array(failures).is_empty()
	assert_array(completed).is_empty()
	assert_dict(host.checkpoint()).is_empty()
	assert_dict(guest.checkpoint()).is_empty()
	guest.hold_final = false
	await _profile_wait(func(): return completed.size() == 2 or not failures.is_empty())
	assert_array(failures).is_empty()
	for i in 2:
		var scene: Node = [host, guest][i]
		var checkpoint: Dictionary = scene.checkpoint()
		assert_dict(checkpoint).is_not_empty()
		assert_dict(checkpoint.credits).is_equal(peers[i].replay_credits_receipt())
		assert_str(checkpoint.route).is_equal(peers[i].replay_post_score_route().digest)
		checkpoint.credits.context.clear()
		assert_dict(scene.checkpoint().credits.context).is_not_empty()
		assert_str(FileAccess.get_sha256(peers[i].profile_path)).is_equal(hashes[i][0])
		assert_str(FileAccess.get_sha256(peers[i].score_path)).is_equal(hashes[i][1])
		scene.release()
		assert_dict(scene.checkpoint()).is_empty()
		assert_bool(scene.bind(peers[i], 1)).is_false()
	for peer in peers:
		peer.stop()


func test_replay_credit_release_during_final_fade_cannot_complete_or_accept_stale_sync() -> void:
	var peers := await _completed_credits_pair()
	var host := _replay_credit_scene(peers[0])
	var guest := _replay_credit_scene(peers[1], true)
	var completed := []
	guest.completed.connect(func(): completed.append(true))
	await _profile_wait(func(): return host.get("_page_ready") and guest.get("_page_ready"))
	host._input(TyrianControls.key_event(KEY_SPACE))
	await _profile_wait(func(): return guest.fading and host.get("_finished_here"))
	guest.release()
	guest.hold_final = false
	guest._sync()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_array(completed).is_empty()
	assert_dict(guest.checkpoint()).is_empty()
	assert_dict(host.checkpoint()).is_empty()
	assert_dict(peers[0].replay_credits_receipt()).is_empty()
	assert_bool(guest.get("_active")).is_false()
	for peer in peers:
		peer.stop()


func test_replay_credits_scene_rejects_noneligible_route_and_revokes_on_source_loss() -> void:
	var peers := await _completed_credits_pair(false)
	var denied: Node = auto_free(CREDIT_SCENE.instantiate())
	assert_bool(denied.bind(peers[0], 1)).is_false()
	for peer in peers:
		peer.stop()
	peers = await _completed_credits_pair()
	var scene := _replay_credit_scene(peers[0])
	var failures := []
	scene.failed.connect(func(reason: String): failures.append(reason))
	await _profile_wait(func(): return scene.get("_page_ready"))
	peers[0].inputs[0].clear()
	scene._sync()
	assert_array(failures).is_equal(["credits_session_closed"])
	assert_bool(peers[0].running()).is_false()
	assert_dict(scene.checkpoint()).is_empty()
	scene._sync()
	assert_int(failures.size()).is_equal(1)
	for peer in peers:
		peer.stop()


func test_replay_credits_disconnect_clears_input_and_cannot_report_completion() -> void:
	var peers := await _completed_credits_pair()
	var scene := _replay_credit_scene(peers[0])
	var failures := []
	var completed := []
	scene.failed.connect(func(reason: String): failures.append(reason))
	scene.completed.connect(func(): completed.append(true))
	await _profile_wait(func(): return scene.get("_page_ready"))
	peers[0].stop()
	scene._sync()
	assert_array(failures).is_equal(["credits_session_closed"])
	assert_array(completed).is_empty()
	assert_dict(scene.checkpoint()).is_empty()
	assert_bool(scene.get("_active")).is_false()
	scene.release()
	scene._sync()
	assert_int(failures.size()).is_equal(1)
	peers[1].stop()

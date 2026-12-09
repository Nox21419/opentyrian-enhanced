## Actual ENet/startup/backend routing; original observation authority is controlled.
extends "res://test/network_mini_game_replay_high_score_flow_test.gd"


class LiveScorePeer:
	extends PublicationPeer
	var score_path := ""
	var score_contract := {}

	func _replay_high_score_path() -> String:
		return score_path

	func replay_high_score_inputs() -> Dictionary:
		var current := super.replay_high_score_inputs()
		return score_contract.duplicate(true) if not current.is_empty() and not score_contract.is_empty() else current

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_replay_high_scores()


func _new_replay_profile_peer() -> Node:
	return LiveScorePeer.new()


func _live_score_peers(qualifying := false, publish := true) -> Array:
	var peers := await _replay_profile_peers()
	for peer in peers:
		peer.score_path = _replay_profile_path() + ".scores"
		_profile_paths.append(peer.score_path)
		assert_bool(peer.prepare_replay_high_scores()).is_false()
	assert_bool(peers[0].prepare_replay_episode_profile()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_profile_early").is_empty())
	assert_bool(peers[1].prepare_replay_episode_profile()).is_true()
	await _profile_wait(
		func(): return peers[0].replay_episode_profile_complete() and peers[1].replay_episode_profile_complete()
	)
	for peer in peers:
		assert_bool(peer.prepare_replay_high_scores()).is_false()
		if publish:
			assert_bool(peer.publish_replay_episode_profile(peer.replay_episode_profile_receipt().descriptor)).is_true()
		if qualifying:
			peer.score_contract = _qualifying_score_inputs(peer.replay_high_score_inputs())
	return peers


func test_enet_slow_guest_open_waits_for_explicit_prepare_and_both_finishes() -> void:
	var peers := await _live_score_peers()
	assert_bool(peers[0].prepare_replay_high_scores()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_score_early").is_empty())
	var early: PackedByteArray = peers[1].get("_replay_score_early").duplicate()
	var deadline: int = peers[1].get("_replay_score_deadline")
	peers[1]._receive_replay_high_scores(early)
	assert_int(peers[1].get("_replay_score_deadline")).is_equal(deadline)
	assert_object(peers[1].get("_replay_scores")).is_null()
	assert_dict(peers[1].replay_high_scores_for_view()).is_empty()
	assert_bool(FileAccess.file_exists(peers[1].score_path)).is_false()
	assert_bool(peers[1].prepare_replay_high_scores()).is_true()
	assert_dict(peers[0].replay_high_scores_for_view()).is_equal(peers[1].replay_high_scores_for_view())
	for peer in peers:
		assert_bool(peer.replay_high_score_action("ready", 1)).is_true()
		assert_bool(peer.replay_high_score_action("edit", 1, "INVALID")).is_false()
	assert_bool(peers[0].replay_high_score_action("finish", 1)).is_true()
	await _profile_wait(func(): return peers[1].get("_replay_scores").flow.get("_remote_done"))
	assert_dict(peers[0].replay_high_score_checkpoint()).is_empty()
	assert_bool(peers[1].replay_high_score_action("finish", 1)).is_true()
	await _profile_wait(func(): return not peers[0].replay_high_score_checkpoint().is_empty())
	for peer in peers:
		assert_dict(peer.replay_high_score_checkpoint()).is_not_empty()
		var checkpoint: Dictionary = peer.replay_high_score_checkpoint()
		checkpoint.context.clear()
		assert_dict(peer.replay_high_score_checkpoint().context).is_not_empty()
		assert_bool(FileAccess.file_exists(peer.score_path)).is_false()
		assert_bool(peer.prepare_replay_high_scores()).is_true()
	peers[0].inputs[0].clear()
	assert_dict(peers[0].replay_high_score_checkpoint()).is_empty()
	assert_dict(peers[0].replay_high_scores_for_view()).is_empty()
	assert_bool(peers[0].replay_high_score_action("finish", 1)).is_false()
	for peer in peers:
		peer.stop()
		assert_object(peer.get("_replay_scores")).is_null()
		assert_bool(peer.get("_replay_score_early").is_empty()).is_true()


func test_enet_early_open_timeout_never_creates_guest_owner_or_file() -> void:
	var peers := await _live_score_peers()
	assert_bool(peers[0].prepare_replay_high_scores()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_score_early").is_empty())
	peers[1].set("_replay_score_deadline", 0)
	peers[1]._poll_replay_high_scores()
	assert_str(peers[1].error).is_equal("replay_high_score_early_timeout")
	assert_bool(FileAccess.file_exists(peers[1].score_path)).is_false()
	assert_dict(peers[1].replay_high_score_checkpoint()).is_empty()
	for peer in peers:
		peer.stop()


func test_enet_qualifying_host_names_persist_after_guest_ready_with_no_guest_writer() -> void:
	var peers := await _live_score_peers(true)
	for peer in peers:
		assert_bool(peer.prepare_replay_high_scores()).is_true()
	await _profile_wait(func(): return not peers[1].replay_high_scores_for_view().is_empty())
	var names := 0
	while peers[0].replay_high_scores_for_view().phase != "done":
		var stage: Dictionary = peers[0].replay_high_scores_for_view()
		assert_bool(peers[0].replay_high_score_action("ready", stage.serial)).is_true()
		var prior := (
			FileAccess.get_sha256(peers[0].score_path) if FileAccess.file_exists(peers[0].score_path) else "missing"
		)
		if stage.phase == "name":
			assert_bool(peers[1].replay_high_score_action("submit", stage.serial, "GUEST")).is_false()
			assert_bool(peers[0].replay_high_score_action("submit", stage.serial, "LIVE %d" % names)).is_true()
			var held := (
				FileAccess.get_sha256(peers[0].score_path) if FileAccess.file_exists(peers[0].score_path) else "missing"
			)
			assert_str(held).is_equal(prior)
			names += 1
		else:
			assert_bool(peers[0].replay_high_score_action("advance", stage.serial)).is_true()
		assert_bool(peers[1].replay_high_score_action("ready", stage.serial)).is_true()
		await _profile_wait(
			func():
				return (
					peers[0].replay_high_scores_for_view().serial > stage.serial
					and peers[1].replay_high_scores_for_view().serial > stage.serial
				)
		)
	assert_int(names).is_equal(2)
	assert_bool(FileAccess.file_exists(peers[0].score_path)).is_true()
	assert_bool(FileAccess.file_exists(peers[1].score_path)).is_false()
	assert_object(peers[1].get("_replay_scores").profile).is_null()
	var bank: Array = peers[0].get("_replay_scores").profile.bank()
	assert_str(bank[17][0].name).is_equal("LIVE 0")
	for peer in peers:
		peer.stop()


func test_enet_open_cannot_publish_guest_effects_or_prepare_unpublished_owner() -> void:
	var peers := await _live_score_peers(false, false)
	assert_bool(peers[0].publish_replay_episode_profile(peers[0].replay_episode_profile_receipt().descriptor)).is_true()
	assert_bool(peers[0].prepare_replay_high_scores()).is_true()
	await _profile_wait(func(): return not peers[1].error.is_empty())
	assert_str(peers[1].error).is_equal("replay_high_score_before_publication")
	assert_object(peers[1].get("_replay_scores")).is_null()
	assert_bool(FileAccess.file_exists(peers[1].score_path)).is_false()
	for peer in peers:
		peer.stop()


func test_early_replay_open_ignores_stale_context_and_rejects_changed_current_stage() -> void:
	var peers := await _live_score_peers()
	assert_bool(peers[0].prepare_replay_high_scores()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_score_early").is_empty())
	var early: PackedByteArray = peers[1].get("_replay_score_early").duplicate()
	var message := ReplayScoreWire.decode(early, 1)
	message.epoch -= 1
	peers[1]._receive_replay_high_scores(ReplayScoreWire.encode(message))
	assert_str(peers[1].error).is_empty()
	assert_bool(peers[1].get("_replay_score_early") == early).is_true()
	message = ReplayScoreWire.decode(early, 1)
	message.digest = "00".repeat(32)
	peers[1]._receive_replay_high_scores(ReplayScoreWire.encode(message))
	assert_str(peers[1].error).is_equal("mismatched_early_replay_high_score")
	assert_object(peers[1].get("_replay_scores")).is_null()
	for peer in peers:
		peer.stop()


func test_early_replay_control_queue_is_bounded_and_duplicates_do_not_extend_deadline() -> void:
	var peers := await _live_score_peers(true)
	assert_bool(peers[0].prepare_replay_high_scores()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_score_early").is_empty())
	var open: PackedByteArray = peers[1].get("_replay_score_early").duplicate()
	var message := ReplayScoreWire.decode(open, 1)
	message.kind = "edit"
	var deadline: int = peers[1].get("_replay_score_deadline")
	for index in 64:
		message.payload = [index + 1, "EDIT %d" % index]
		var packet := ReplayScoreWire.encode(message)
		peers[1]._receive_replay_high_scores(packet)
		assert_str(peers[1].error).is_empty()
		peers[1]._receive_replay_high_scores(packet)
		assert_int(peers[1].get("_replay_score_controls").size()).is_equal(index + 1)
		assert_int(peers[1].get("_replay_score_deadline")).is_equal(deadline)
	message.payload = [65, "OVER LIMIT"]
	peers[1]._receive_replay_high_scores(ReplayScoreWire.encode(message))
	assert_str(peers[1].error).is_equal("replay_high_score_early_control_limit")
	assert_object(peers[1].get("_replay_scores")).is_null()
	assert_bool(FileAccess.file_exists(peers[1].score_path)).is_false()
	for peer in peers:
		peer.stop()
		assert_array(peer.get("_replay_score_controls")).is_empty()
		assert_dict(peer.get("_replay_score_early_inputs")).is_empty()

## Real isolated profile receipts; controlled ending/run ownership, no earned campaign claim.
extends "res://test/network_mini_game_replay_profile_connection_test.gd"

var _metadata := []


class PublicationPeer:
	extends ProfilePeer

	func restored_replay_ending_checkpoint() -> Dictionary:
		return inputs[1].duplicate(true) if not restored_replay_episode_effect_descriptor().is_empty() else {}


class HeldEnding:
	extends Node2D

	func release() -> void:
		pass


func _new_replay_profile_peer() -> Node:
	return PublicationPeer.new()


func before_test() -> void:
	super.before_test()
	_metadata = [Game.level_name, Game.last_level_name, Game.ach_pending.duplicate()]


func after_test() -> void:
	Game.level_name = _metadata[0]
	Game.last_level_name = _metadata[1]
	Game.ach_pending.assign(_metadata[2])
	super.after_test()


func test_executor_retries_copied_delivery_and_revokes_checkpoint() -> void:
	var pair := [_profile_side(), _profile_side(2)]
	var executor: RefCounted = pair[0][0]
	var source: String = pair[0][1].source.descriptor.digest
	var deliveries := []
	var reject := func(bundle: Dictionary):
		deliveries.append(bundle.duplicate(true))
		bundle.banners.clear()
		return false
	assert_bool(executor.publish(source, reject)).is_false()
	assert_dict(executor.publication_checkpoint()).is_empty()
	_pump_replay_profiles(pair)
	assert_bool(executor.publish("00".repeat(32), reject)).is_false()
	assert_bool(executor.publish(source, reject)).is_false()
	assert_dict(executor.publication_checkpoint()).is_empty()
	var accept := func(bundle: Dictionary):
		deliveries.append(bundle.duplicate(true))
		return true
	assert_bool(executor.publish(source, accept)).is_true()
	assert_dict(deliveries[0]).is_equal(deliveries[1])
	var checkpoint: Dictionary = executor.publication_checkpoint()
	assert_bool(checkpoint.published).is_true()
	checkpoint.receipt.clear()
	assert_dict(executor.publication_checkpoint().receipt).is_not_empty()
	assert_bool(executor.publish(source, accept)).is_true()
	assert_int(deliveries.size()).is_equal(2)
	var output := FileAccess.open(pair[0][3], FileAccess.WRITE)
	output.store_string("changed externally")
	output.close()
	assert_dict(executor.publication_checkpoint()).is_empty()
	pair[0][1].alive = false
	assert_dict(executor.publication_checkpoint()).is_empty()
	assert_bool(executor.publish(source, accept)).is_false()
	assert_bool(FileAccess.file_exists(pair[0][3])).is_true()


func test_enet_publication_is_local_once_and_session_receipt_is_owned() -> void:
	var peers := await _replay_profile_peers()
	var host: Node = peers[0]
	var source: String = host.restored_replay_episode_effect_descriptor().digest
	var session := preload("res://scripts/network_session.gd").new()
	auto_free(session)
	session.set_process(false)
	add_child(session)
	var scene: Node2D = auto_free(HeldEnding.new())
	session.backend = host
	session.platform_name = func(): return "Android"
	session.current_scene = func(): return scene
	session.set("_replay_ending_scene", scene)
	session.set("_replay_ending_backend", host.get_instance_id())
	session.set("_replay_ending_source", host.inputs[1].ending.digest)
	session.set("_replay_ending_checkpoint", host.inputs[1].duplicate(true))
	assert_bool(session.publish_replay_completion_metadata()).is_false()
	assert_bool(host.publish_replay_episode_profile(source)).is_false()
	assert_dict(host.replay_episode_publication_checkpoint()).is_empty()
	assert_bool(host.prepare_replay_episode_profile()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_profile_early").is_empty())
	assert_bool(host.publish_replay_episode_profile(source)).is_false()
	assert_bool(peers[1].prepare_replay_episode_profile()).is_true()
	await _profile_wait(
		func(): return host.replay_episode_profile_complete() and peers[1].replay_episode_profile_complete()
	)
	var hashes := [FileAccess.get_sha256(host.profile_path), FileAccess.get_sha256(peers[1].profile_path)]
	assert_bool(host.publish_replay_episode_profile("00".repeat(32))).is_false()
	assert_bool(session.publish_replay_completion_metadata()).is_true()
	assert_str(Game.level_name).is_equal("Completed")
	assert_str(Game.last_level_name).is_equal("Completed")
	assert_array(Game.ach_pending).is_equal(_metadata[2])
	assert_array(host.get("_episode_notifications")).is_equal(
		Array(host.replay_episode_profile_receipt().profile.unlocked)
	)
	assert_array(peers[1].get("_episode_notifications")).is_empty()
	assert_array(Array(host.claim_episode_notification(scene))).is_empty()
	var checkpoint: Dictionary = session.restored_replay_completion_checkpoint()
	assert_dict(checkpoint).is_not_empty()
	checkpoint.receipt.clear()
	assert_dict(session.restored_replay_completion_checkpoint().receipt).is_not_empty()
	assert_bool(peers[1].publish_replay_episode_profile(source)).is_true()
	assert_array(peers[1].get("_episode_notifications")).is_equal(
		Array(peers[1].replay_episode_profile_receipt().profile.unlocked)
	)
	host.get("_episode_notifications").clear()
	Game.level_name = "Later level"
	assert_bool(session.publish_replay_completion_metadata()).is_true()
	assert_str(Game.level_name).is_equal("Later level")
	assert_array(host.get("_episode_notifications")).is_empty()
	for i in 2:
		assert_str(FileAccess.get_sha256(peers[i].profile_path)).is_equal(hashes[i])
	session.set("_replay_ending_backend", host.get_instance_id() + 1)
	assert_bool(session.publish_replay_completion_metadata()).is_false()
	assert_dict(session.restored_replay_completion_checkpoint()).is_empty()
	session.set("_replay_ending_backend", host.get_instance_id())
	session.current_scene = func(): return null
	assert_dict(session.restored_replay_completion_checkpoint()).is_empty()
	assert_bool(session.publish_replay_completion_metadata()).is_false()
	session.current_scene = func(): return scene
	host.inputs[0].clear()
	assert_dict(host.replay_episode_publication_checkpoint()).is_empty()
	assert_dict(session.restored_replay_completion_checkpoint()).is_empty()
	assert_bool(host.publish_replay_episode_profile(source)).is_false()
	session.backend = null
	for peer in peers:
		peer.stop()

## Contract fixtures with real profile writes; these do not prove run observation.
extends "res://test/network_episode_effects_test.gd"

const Executor := preload("res://scripts/network_episode_effect_executor.gd")
var _owned: Array[Node] = []
var _paths: Array[String] = []


class SessionFixture:
	extends Node
	var descriptor := {}
	var player := 1
	var alive := true
	var calls := 0
	var invalidate_at := 0

	func running() -> bool:
		return alive

	func player_for_view() -> int:
		return player

	func story_complete(_sequence: int) -> bool:
		return true

	func episode_effect_descriptor(_sequence: int) -> Dictionary:
		calls += 1
		return {} if calls == invalidate_at else descriptor.duplicate(true)


class TransportFixture:
	extends Node
	var packets: Array[PackedByteArray] = []
	var calls := 0
	var fail_at := 0

	func send_packet(packet: PackedByteArray) -> Error:
		calls += 1
		if calls == fail_at:
			return ERR_CONNECTION_ERROR
		packets.append(packet)
		return OK


func before_test() -> void:
	super.before_test()
	_reset_effect_tracker()


func after_test() -> void:
	for node in _owned:
		if is_instance_valid(node):
			node.free()
	_owned.clear()
	for path in _paths:
		DirAccess.remove_absolute(path)
	_paths.clear()
	_reset_effect_tracker()
	super.after_test()


func _reset_effect_tracker() -> void:
	var native: Node = ClassDB.instantiate("TyrianSim")
	native.ach_tracker_reset()
	native.free()


func _path() -> String:
	var path := ProjectSettings.globalize_path("user://effect-executor-%d.dat" % _paths.size())
	DirAccess.remove_absolute(path)
	_paths.append(path)
	return path


func _executor(player := 1, path := "") -> Array:
	var session := SessionFixture.new()
	session.player = player
	session.descriptor = _descriptor()
	var transport := TransportFixture.new()
	_owned.append_array([session, transport])
	var executor := Executor.new()
	var target := _path() if path.is_empty() else path
	assert_bool(executor.begin(session, session.descriptor, target)).is_true()
	return [executor, session, transport, target]


func _ready_message(source: Dictionary, player: int) -> Dictionary:
	return {
		"kind": "ready",
		"player": player,
		"session": source.session,
		"epoch": source.epoch,
		"tick": source.tick,
		"decision": source.decision,
		"descriptor": source.digest,
		"receipt": ""
	}


func _pump_executors(pair: Array) -> void:
	for _frame in 12:
		for i in 2:
			assert_bool(pair[i][0].settle(pair[i][2])).is_true()
			var transport: TransportFixture = pair[i][2]
			var packets := transport.packets.duplicate()
			transport.packets.clear()
			for packet in packets:
				assert_bool(pair[1 - i][0].receive(EffectWire.decode(packet, i + 1))).is_true()
		if pair[0][0].complete() and pair[1][0].complete():
			return
	assert_bool(false).override_failure_message("executor receipt barrier did not finish").is_true()


func test_real_profile_writes_wait_for_ready_and_own_one_time_banner_claims() -> void:
	var pair := [_executor(), _executor(2)]
	for side in pair:
		assert_bool(side[0].settle(side[2])).is_true()
		assert_bool(FileAccess.file_exists(side[3])).is_false()
		assert_dict(side[0].receipt()).is_empty()
	_pump_executors(pair)
	for side in pair:
		assert_bool(FileAccess.file_exists(side[3])).is_true()
		var receipt: Dictionary = side[0].receipt()
		assert_str(receipt.profile.profile).is_equal(FileAccess.get_sha256(side[3]))
		assert_str(receipt.profile.level_name).is_equal("Completed")
		assert_bool(side[0].claim_banners("ff".repeat(32)).is_empty()).is_true()
		var ids: PackedInt32Array = side[0].claim_banners(receipt.descriptor)
		assert_int(ids.size()).is_greater(0)
		assert_bool(side[0].claim_banners(receipt.descriptor).is_empty()).is_true()
		receipt.profile.unlocked.clear()
		assert_int(side[0].receipt().profile.unlocked.size()).is_greater(0)


func test_changed_session_before_commit_or_freed_owner_cannot_write() -> void:
	var side := _executor()
	side[1].invalidate_at = 3  # Begin, settle, then the immediate pre-commit recheck.
	assert_bool(side[0].receive(_ready_message(side[1].descriptor, 2))).is_true()
	assert_bool(side[0].settle(side[2])).is_false()
	assert_str(side[0].error).is_equal("changed_episode_effect_owner")
	assert_bool(FileAccess.file_exists(side[3])).is_false()
	side = _executor()
	side[1].free()
	assert_bool(side[0].settle(side[2])).is_false()
	assert_bool(FileAccess.file_exists(side[3])).is_false()


func test_send_failure_before_or_after_commit_cannot_expose_agreement() -> void:
	for fail_at in [1, 2]:
		var side := _executor()
		side[2].fail_at = fail_at
		assert_bool(side[0].receive(_ready_message(side[1].descriptor, 2))).is_true()
		assert_bool(side[0].settle(side[2])).is_false()
		assert_str(side[0].error).is_equal("episode_effect_send_failed")
		assert_bool(FileAccess.file_exists(side[3])).is_equal(fail_at == 2)
		assert_dict(side[0].receipt()).is_empty()
		assert_bool(side[0].claim_banners(side[1].descriptor.digest).is_empty()).is_true()


func test_profile_write_failure_cannot_publish_an_applied_packet() -> void:
	var missing := _path() + ".missing/episode.dat"
	var side := _executor(1, missing)
	assert_bool(side[0].receive(_ready_message(side[1].descriptor, 2))).is_true()
	assert_bool(side[0].settle(side[2])).is_false()
	assert_str(side[0].error).is_equal("profile_temporary_failed")
	assert_bool(FileAccess.file_exists(missing)).is_false()
	assert_int(side[2].packets.size()).is_equal(1)  # Only READY, before the write.
	assert_dict(side[0].receipt()).is_empty()


func test_changed_committed_profile_invalidates_receipt_and_banner_claim() -> void:
	var pair := [_executor(), _executor(2)]
	_pump_executors(pair)
	var source: String = pair[0][0].receipt().descriptor
	var file := FileAccess.open(pair[0][3], FileAccess.WRITE)
	file.store_buffer(PackedByteArray([1, 2, 3]))
	file.close()
	assert_bool(pair[0][0].complete()).is_false()
	assert_dict(pair[0][0].receipt()).is_empty()
	assert_bool(pair[0][0].claim_banners(source).is_empty()).is_true()
	assert_bool(pair[0][0].settle(pair[0][2])).is_false()
	assert_str(pair[0][0].error).is_equal("changed_episode_effect_profile")


func test_unsaved_local_progress_survives_executor_write_and_ordinary_save() -> void:
	var side := _executor()
	TyrianVga.ach_ensure(side[3])
	var local_ids: PackedInt32Array = TyrianVga.ach_unlock_by_name(side[3], "ARCADE_ENTRY")
	assert_int(local_ids.size()).is_equal(1)
	var native: Node = ClassDB.instantiate("TyrianSim")
	_owned.append(native)
	native.ach_count_game_start()
	var before: Dictionary = native.ach_stats()
	assert_bool(side[0].receive(_ready_message(side[1].descriptor, 2))).is_true()
	assert_bool(side[0].settle(side[2])).is_true()
	assert_bool(side[0].complete()).is_false()  # Still waiting for the peer receipt.
	assert_int(TyrianVga.achievements_unlocked_from_dat(side[3])[local_ids[0]]).is_equal(1)
	var written := FileAccess.get_sha256(side[3])
	assert_bool(TyrianVga.ach_save_current(side[3])).is_true()
	assert_str(FileAccess.get_sha256(side[3])).is_equal(written)
	assert_dict(native.ach_stats()).is_equal(before)


func test_corrupt_profile_is_not_repaired_by_the_executor() -> void:
	var side := _executor()
	var file := FileAccess.open(side[3], FileAccess.WRITE)
	file.store_buffer(PackedByteArray([1, 2, 3]))
	file.close()
	assert_bool(side[0].receive(_ready_message(side[1].descriptor, 2))).is_true()
	assert_bool(side[0].settle(side[2])).is_false()
	assert_str(side[0].error).is_equal("invalid_profile")
	assert_array(Array(FileAccess.get_file_as_bytes(side[3]))).is_equal([1, 2, 3])
	assert_int(side[2].packets.size()).is_equal(1)


func test_deadline_poll_does_not_hash_owner_or_write_and_still_times_out() -> void:
	var side := _executor()
	var calls: int = side[1].calls
	assert_bool(side[0].poll()).is_true()
	assert_int(side[1].calls).is_equal(calls)
	assert_bool(FileAccess.file_exists(side[3])).is_false()
	side[0].flow.set("_deadline", Time.get_ticks_msec())
	assert_bool(side[0].poll()).is_false()
	assert_str(side[0].error).is_equal("episode_effect_timeout")
	assert_bool(FileAccess.file_exists(side[3])).is_false()


func test_publication_retries_owned_bundle_and_updates_game_exactly_once() -> void:
	var pair := [_executor(), _executor(2)]
	_pump_executors(pair)
	var executor: RefCounted = pair[0][0]
	var source: String = executor.receipt().descriptor
	var rejected := []
	var reject := func(bundle: Dictionary):
		rejected.append(bundle)
		return false
	assert_bool(executor.publish(source, reject)).is_false()
	assert_int(rejected.size()).is_equal(1)
	var saved := [Game.level_name, Game.last_level_name, Game.ach_pending.duplicate()]
	var backend := preload("res://scripts/network_gameplay_connection.gd").new()
	_owned.append(backend)
	add_child(backend)
	assert_bool(executor.publish(source, backend._apply_episode_metadata)).is_true()
	var pending := Game.ach_pending.duplicate()
	assert_str(Game.level_name).is_equal("Completed")
	assert_str(Game.last_level_name).is_equal("Completed")
	assert_array(pending).is_equal(saved[2])
	assert_array(backend.get("_episode_notifications")).is_equal(Array(rejected[0].banners))
	assert_bool(executor.publish(source, backend._apply_episode_metadata)).is_true()
	assert_array(Game.ach_pending).is_equal(pending)
	assert_array(backend.get("_episode_notifications")).is_equal(Array(rejected[0].banners))
	assert_bool(executor.published()).is_true()
	Game.level_name = saved[0]
	Game.last_level_name = saved[1]
	Game.ach_pending.assign(saved[2])

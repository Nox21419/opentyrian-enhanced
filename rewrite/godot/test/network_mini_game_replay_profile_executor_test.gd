## Controlled current replay contracts; real isolated native profile/cache transactions.
extends "res://test/network_mini_game_replay_effect_agreement_test.gd"

const ProfileExecutor := preload("res://scripts/network_mini_game_replay_profile_executor.gd")
const ProfileWire := preload("res://scripts/network_mini_game_replay_profile_wire.gd")
const PreviousProfileWire := preload("res://scripts/network_mini_game_effect_receipt_wire.gd")
var _profile_paths: Array[String] = []


class ProfileOwner:
	extends Node
	var source := {}
	var player := 1
	var alive := true
	var calls := 0
	var invalidate_at := 0

	func running() -> bool:
		return alive

	func player_for_view() -> int:
		return player

	func replay_episode_effect_application_source() -> Dictionary:
		calls += 1
		return {} if calls == invalidate_at else source.duplicate(true)


class ProfilePackets:
	extends ReplayTransport
	var calls := 0
	var fail_at := 0

	func send_packet(packet: PackedByteArray) -> int:
		calls += 1
		return ERR_CONNECTION_ERROR if calls == fail_at else super.send_packet(packet)


func before_test() -> void:
	super.before_test()
	_reset_replay_profile_cache()


func after_test() -> void:
	_reset_replay_profile_cache()
	for path in _profile_paths:
		DirAccess.remove_absolute(path)
	_profile_paths.clear()
	super.after_test()


func _reset_replay_profile_cache() -> void:
	var native: Node = ClassDB.instantiate("TyrianSim")
	native.ach_tracker_reset()
	native.free()


func _replay_profile_path() -> String:
	var path := ProjectSettings.globalize_path("user://replay-profile-%d.dat" % _profile_paths.size())
	DirAccess.remove_absolute(path)
	_profile_paths.append(path)
	return path


func _agreed_replay_profile_source() -> Dictionary:
	var pair := [_effect_peer(1), _effect_peer(2)]
	assert_bool(pair[0][0].offer()).is_true()
	for turn in 5:
		var sender: Array = pair[turn % 2]
		assert_bool(sender[0].settle(sender[2])).is_true()
		assert_bool(pair[1 - turn % 2][0].receive(sender[2].packets[0])).is_true()
		sender[2].packets.clear()
	return {"descriptor": pair[0][3].call(), "comparison": pair[0][0].receipt()}


func _profile_side(player := 1, path := "") -> Array:
	var owner: Node = auto_free(ProfileOwner.new())
	owner.source = _agreed_replay_profile_source()
	owner.player = player
	var transport: Node = auto_free(ProfilePackets.new())
	var target: String = _replay_profile_path() if path.is_empty() else path
	var executor := ProfileExecutor.new()
	assert_bool(executor.begin(owner, owner.source.descriptor, target)).is_true()
	return [executor, owner, transport, target]


func _profile_ready(descriptor: Dictionary, player: int) -> Dictionary:
	return {
		"kind": "ready",
		"player": player,
		"session": descriptor.session,
		"epoch": descriptor.epoch,
		"tick": descriptor.tick,
		"decision": 1,
		"descriptor": descriptor.digest,
		"receipt": ""
	}


func _pump_replay_profiles(pair: Array) -> void:
	for _turn in 12:
		for i in 2:
			assert_bool(pair[i][0].settle(pair[i][2])).is_true()
			var packets: Array = pair[i][2].packets.duplicate()
			pair[i][2].packets.clear()
			for packet in packets:
				assert_bool(pair[1 - i][0].receive(ProfileWire.decode(packet, i + 1))).is_true()
		if pair[0][0].complete() and pair[1][0].complete():
			return
	assert_bool(false).override_failure_message("replay profile receipt barrier did not complete").is_true()


func test_profiles_wait_for_both_ready_and_ack_with_idempotent_local_receipts() -> void:
	var pair := [_profile_side(), _profile_side(2)]
	for side in pair:
		assert_bool(side[0].settle(side[2])).is_true()
		assert_bool(FileAccess.file_exists(side[3])).is_false()
		assert_dict(side[0].receipt()).is_empty()
	_pump_replay_profiles(pair)
	for side in pair:
		var receipt: Dictionary = side[0].receipt()
		assert_str(receipt.profile.profile).is_equal(FileAccess.get_sha256(side[3]))
		assert_str(receipt.profile.level_name).is_equal("Completed")
		var written := FileAccess.get_sha256(side[3])
		assert_bool(side[0].settle(side[2])).is_true()
		assert_str(FileAccess.get_sha256(side[3])).is_equal(written)
		assert_bool(receipt.profile.unlocked.size() > 0).is_true()
		assert_str(receipt.descriptor).is_equal(side[1].source.descriptor.digest)


func test_comparison_changes_and_precommit_source_loss_cannot_open_or_write_profile() -> void:
	var side := _profile_side()
	for field in [
		"manifest", "diagnostic", "ending", "application", "campaign_checkpoint", "session", "epoch", "tick", "domain"
	]:
		var original: Dictionary = side[1].source.comparison.duplicate(true)
		side[1].source.comparison[field] = 99 if field in ["epoch", "tick"] else "ee".repeat(32)
		_seal_replay_effect(side[1].source.comparison)
		assert_bool(ProfileExecutor.new().begin(side[1], side[1].source.descriptor, side[3])).is_false()
		side[1].source.comparison = original
	assert_bool(side[0].receive(_profile_ready(side[1].source.descriptor, 2))).is_true()
	side[1].invalidate_at = side[1].calls + 2
	assert_bool(side[0].settle(side[2])).is_false()
	assert_bool(FileAccess.file_exists(side[3])).is_false()


func test_unsaved_cache_survives_replay_application_and_ordinary_save() -> void:
	var side := _profile_side()
	TyrianVga.ach_ensure(side[3])
	var unlocked: PackedInt32Array = TyrianVga.ach_unlock_by_name(side[3], "ARCADE_ENTRY")
	assert_int(unlocked.size()).is_equal(1)
	var native: Node = auto_free(ClassDB.instantiate("TyrianSim"))
	native.ach_count_game_start()
	var before: Dictionary = native.ach_stats()
	assert_bool(side[0].receive(_profile_ready(side[1].source.descriptor, 2))).is_true()
	assert_bool(side[0].settle(side[2])).is_true()
	assert_int(TyrianVga.achievements_unlocked_from_dat(side[3])[unlocked[0]]).is_equal(1)
	var written := FileAccess.get_sha256(side[3])
	assert_bool(TyrianVga.ach_save_current(side[3])).is_true()
	assert_str(FileAccess.get_sha256(side[3])).is_equal(written)
	assert_dict(native.ach_stats()).is_equal(before)
	assert_dict(side[0].receipt()).is_empty()  # Local write alone is not the peer ACK barrier.


func test_disk_send_failure_and_post_write_source_revocation_do_not_expose_completion() -> void:
	for fail_at in [1, 2]:
		var side := _profile_side()
		side[2].fail_at = fail_at
		assert_bool(side[0].receive(_profile_ready(side[1].source.descriptor, 2))).is_true()
		assert_bool(side[0].settle(side[2])).is_false()
		assert_bool(FileAccess.file_exists(side[3])).is_equal(fail_at == 2)
		assert_dict(side[0].receipt()).is_empty()
	var missing := _profile_side(1, _replay_profile_path() + ".missing/profile.dat")
	assert_bool(missing[0].receive(_profile_ready(missing[1].source.descriptor, 2))).is_true()
	assert_bool(missing[0].settle(missing[2])).is_false()
	assert_str(missing[0].error).is_equal("profile_temporary_failed")
	var corrupt := _profile_side()
	var file := FileAccess.open(corrupt[3], FileAccess.WRITE)
	file.store_buffer(PackedByteArray([1, 2, 3]))
	file.close()
	assert_bool(corrupt[0].receive(_profile_ready(corrupt[1].source.descriptor, 2))).is_true()
	assert_bool(corrupt[0].settle(corrupt[2])).is_false()
	assert_str(corrupt[0].error).is_equal("invalid_profile")
	assert_bool(FileAccess.get_file_as_bytes(corrupt[3]) == PackedByteArray([1, 2, 3])).is_true()
	var pair := [_profile_side(), _profile_side(2)]
	_pump_replay_profiles(pair)
	var written := FileAccess.get_sha256(pair[0][3])
	pair[0][1].source.comparison.clear()
	assert_dict(pair[0][0].receipt()).is_empty()
	assert_str(FileAccess.get_sha256(pair[0][3])).is_equal(written)


func test_profile_wire_rejects_previous_domains_wrong_sender_and_nonempty_ready_receipt() -> void:
	var side := _profile_side()
	var packet := ProfileWire.encode(_profile_ready(side[1].source.descriptor, 2))
	assert_int(packet.size()).is_equal(96)
	assert_dict(ProfileWire.decode(packet, 2)).is_not_empty()
	assert_dict(ProfileWire.decode(packet, 1)).is_empty()
	assert_dict(PreviousProfileWire.decode(packet, 2)).is_empty()
	packet[64] = 1
	assert_dict(ProfileWire.decode(packet, 2)).is_empty()

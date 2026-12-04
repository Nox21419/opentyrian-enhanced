## Controlled run contracts; real isolated profile writes and ENet receipt routing.
extends "res://test/network_mini_game_effect_agreement_test.gd"

const RestoredExecutor := preload("res://scripts/network_mini_game_effect_executor.gd")
const ReceiptWire := preload("res://scripts/network_mini_game_effect_receipt_wire.gd")
const OrdinaryWire := preload("res://scripts/network_episode_effect_wire.gd")
var _profile_paths: Array[String] = []


class SessionContract:
	extends Node
	var descriptor := {}
	var comparison := {}
	var player := 1
	var alive := true
	var calls := 0
	var invalidate_at := 0

	func running() -> bool:
		return alive

	func player_for_view() -> int:
		return player

	func restored_episode_effect_descriptor() -> Dictionary:
		calls += 1
		return {} if calls == invalidate_at else descriptor.duplicate(true)

	func restored_episode_effect_comparison_receipt() -> Dictionary:
		return comparison.duplicate(true)


class SendContract:
	extends Packets
	var calls := 0
	var fail_at := 0

	func send_packet(packet: PackedByteArray) -> Error:
		calls += 1
		return ERR_CONNECTION_ERROR if calls == fail_at else super.send_packet(packet)


class EffectPeer:
	extends Peer
	var path := ""

	func _restored_episode_profile_path() -> String:
		return path

	func _process(delta: float) -> void:
		super._process(delta)
		if running() and _restored_episode_effects != null and not _restored_episode_effects.poll():
			_fail(_restored_episode_effects.error)


func before_test() -> void:
	super.before_test()
	_reset_profile_tracker()


func after_test() -> void:
	_reset_profile_tracker()
	for path in _profile_paths:
		DirAccess.remove_absolute(path)
	_profile_paths.clear()
	super.after_test()


func _reset_profile_tracker() -> void:
	var native: Node = ClassDB.instantiate("TyrianSim")
	native.ach_tracker_reset()
	native.free()


func _profile_path() -> String:
	var path := ProjectSettings.globalize_path("user://restored-effects-%d.dat" % _profile_paths.size())
	DirAccess.remove_absolute(path)
	_profile_paths.append(path)
	return path


func _agreed_inputs() -> Array:
	var pair := _comparisons()
	assert_bool(pair[0][0].offer()).is_true()
	for i in 5:
		_transfer_comparison(pair, i % 2)
	return [pair[2], pair[0][0].receipt()]


func _effect_side(player := 1, path := "") -> Array:
	var inputs := _agreed_inputs()
	var owner: Node = auto_free(SessionContract.new())
	owner.descriptor = inputs[0]
	owner.comparison = inputs[1]
	owner.player = player
	var transport: Node = auto_free(SendContract.new())
	var executor := RestoredExecutor.new()
	var target := _profile_path() if path.is_empty() else path
	assert_bool(executor.begin(owner, owner.descriptor, target)).is_true()
	return [executor, owner, transport, target]


func _receipt_ready(descriptor: Dictionary, player: int) -> Dictionary:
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


func _pump_effects(pair: Array) -> void:
	for _frame in 12:
		for i in 2:
			assert_bool(pair[i][0].settle(pair[i][2])).is_true()
			var packets: Array = pair[i][2].packets.duplicate()
			pair[i][2].packets.clear()
			for packet in packets:
				assert_bool(pair[1 - i][0].receive(ReceiptWire.decode(packet, i + 1))).is_true()
		if pair[0][0].complete() and pair[1][0].complete():
			return
	assert_bool(false).override_failure_message("restored profile receipt barrier did not finish").is_true()


func test_restored_profiles_wait_for_both_ready_and_publish_owned_bundle_once() -> void:
	var pair := [_effect_side(), _effect_side(2)]
	for side in pair:
		assert_bool(side[0].settle(side[2])).is_true()
		assert_bool(FileAccess.file_exists(side[3])).is_false()
		assert_dict(side[0].receipt()).is_empty()
	_pump_effects(pair)
	for side in pair:
		var receipt: Dictionary = side[0].receipt()
		assert_str(receipt.profile.profile).is_equal(FileAccess.get_sha256(side[3]))
		assert_str(receipt.profile.level_name).is_equal("Completed")
		var bundles := []
		var reject := func(bundle: Dictionary):
			bundles.append(bundle)
			return false
		assert_bool(side[0].publish(receipt.descriptor, reject)).is_false()
		var accepted := []
		var accept := func(bundle: Dictionary):
			accepted.append(bundle)
			return true
		assert_bool(side[0].publish(receipt.descriptor, accept)).is_true()
		assert_bool(side[0].publish(receipt.descriptor, accept)).is_true()
		assert_int(accepted.size()).is_equal(1)
		assert_dict(accepted[0]).is_equal(bundles[0])
		assert_int(accepted[0].banners.size()).is_greater(0)
		assert_bool(side[0].claim_banners(receipt.descriptor).is_empty()).is_true()
		assert_bool(side[0].published()).is_true()


func test_missing_or_changed_comparison_and_precommit_source_loss_cannot_write() -> void:
	var side := _effect_side()
	var candidate := RestoredExecutor.new()
	side[1].comparison.clear()
	assert_bool(candidate.begin(side[1], side[1].descriptor, side[3])).is_false()
	assert_bool(side[0].settle(side[2])).is_false()
	assert_bool(FileAccess.file_exists(side[3])).is_false()
	side = _effect_side()
	side[1].invalidate_at = 3  # begin, settle, immediate pre-commit recheck
	# Receive also validates the owner, so keep that explicit check separate.
	assert_bool(side[0].receive(_receipt_ready(side[1].descriptor, 2))).is_true()
	side[1].invalidate_at = side[1].calls + 2
	assert_bool(side[0].settle(side[2])).is_false()
	assert_bool(FileAccess.file_exists(side[3])).is_false()


func test_write_and_send_failures_cannot_expose_restored_effect_completion() -> void:
	for fail_at in [1, 2]:
		var side := _effect_side()
		side[2].fail_at = fail_at
		assert_bool(side[0].receive(_receipt_ready(side[1].descriptor, 2))).is_true()
		assert_bool(side[0].settle(side[2])).is_false()
		assert_bool(FileAccess.file_exists(side[3])).is_equal(fail_at == 2)
		assert_dict(side[0].receipt()).is_empty()
		assert_bool(side[0].claim_banners(side[1].descriptor.digest).is_empty()).is_true()
	var side := _effect_side(1, _profile_path() + ".missing/episode.dat")
	assert_bool(side[0].receive(_receipt_ready(side[1].descriptor, 2))).is_true()
	assert_bool(side[0].settle(side[2])).is_false()
	assert_str(side[0].error).is_equal("profile_temporary_failed")
	assert_int(side[2].packets.size()).is_equal(1)


func test_rehashed_wrong_comparisons_and_lost_completed_ownership_cannot_publish() -> void:
	for field in ["session", "epoch", "tick", "decision", "manifest", "diagnostic", "domain", "held"]:
		var side := _effect_side()
		var changed: Dictionary = side[1].comparison.duplicate(true)
		if changed[field] is bool:
			changed[field] = false
		elif changed[field] is int:
			changed[field] += 1
		else:
			changed[field] = "ee".repeat(16 if field == "session" else 32)
		_reseal(changed)
		side[1].comparison = changed
		assert_bool(RestoredExecutor.new().begin(side[1], side[1].descriptor, side[3])).is_false()
		assert_bool(FileAccess.file_exists(side[3])).is_false()
	var pair := [_effect_side(), _effect_side(2)]
	_pump_effects(pair)
	var written := FileAccess.get_sha256(pair[0][3])
	pair[0][1].comparison.clear()
	assert_dict(pair[0][0].receipt()).is_empty()
	assert_bool(pair[0][0].claim_banners(pair[0][1].descriptor.digest).is_empty()).is_true()
	assert_bool(pair[0][0].settle(pair[0][2])).is_false()
	assert_str(FileAccess.get_sha256(pair[0][3])).is_equal(written)


func test_corrupt_or_changed_profiles_are_not_repaired_or_published() -> void:
	var side := _effect_side()
	var file := FileAccess.open(side[3], FileAccess.WRITE)
	file.store_buffer(PackedByteArray([1, 2, 3]))
	file.close()
	assert_bool(side[0].receive(_receipt_ready(side[1].descriptor, 2))).is_true()
	assert_bool(side[0].settle(side[2])).is_false()
	assert_str(side[0].error).is_equal("invalid_profile")
	assert_bool(FileAccess.get_file_as_bytes(side[3]) == PackedByteArray([1, 2, 3])).is_true()
	var pair := [_effect_side(), _effect_side(2)]
	_pump_effects(pair)
	file = FileAccess.open(pair[0][3], FileAccess.WRITE)
	file.store_buffer(PackedByteArray([1, 2, 3]))
	file.close()
	assert_dict(pair[0][0].receipt()).is_empty()
	assert_bool(pair[0][0].claim_banners(pair[0][1].descriptor.digest).is_empty()).is_true()
	assert_bool(pair[0][0].settle(pair[0][2])).is_false()


func test_restored_executor_preserves_unsaved_local_cache_and_ordinary_save() -> void:
	var side := _effect_side()
	TyrianVga.ach_ensure(side[3])
	var local: PackedInt32Array = TyrianVga.ach_unlock_by_name(side[3], "ARCADE_ENTRY")
	assert_int(local.size()).is_equal(1)
	var native: Node = auto_free(ClassDB.instantiate("TyrianSim"))
	native.ach_count_game_start()
	var before: Dictionary = native.ach_stats()
	assert_bool(side[0].receive(_receipt_ready(side[1].descriptor, 2))).is_true()
	assert_bool(side[0].settle(side[2])).is_true()
	assert_int(TyrianVga.achievements_unlocked_from_dat(side[3])[local[0]]).is_equal(1)
	var written := FileAccess.get_sha256(side[3])
	assert_bool(TyrianVga.ach_save_current(side[3])).is_true()
	assert_str(FileAccess.get_sha256(side[3])).is_equal(written)
	assert_dict(native.ach_stats()).is_equal(before)


func test_restored_receipt_wire_rejects_ordinary_domain_and_nonempty_ready_digest() -> void:
	var side := _effect_side()
	var message := _receipt_ready(side[1].descriptor, 2)
	var packet := ReceiptWire.encode(message)
	assert_int(packet.size()).is_equal(96)
	assert_dict(ReceiptWire.decode(packet, 2)).is_equal(message)
	assert_dict(OrdinaryWire.decode(packet, 2)).is_empty()
	assert_dict(ReceiptWire.decode(OrdinaryWire.encode(message), 2)).is_empty()
	packet[64] = 1
	assert_dict(ReceiptWire.decode(packet, 2)).is_empty()
	message.decision = 2
	assert_bool(ReceiptWire.encode(message).is_empty()).is_true()


func _profile_peers() -> Array:
	var descriptor := _effect_build(_effect_inputs())
	var peers := [auto_free(EffectPeer.new()), auto_free(EffectPeer.new())]
	for i in 2:
		peers[i].role = i + 1
		peers[i].descriptor = descriptor.duplicate(true)
		peers[i].path = _profile_path()
		add_child(peers[i])
	assert_int(peers[0].get("_connection").transport.host(27824)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27824)).is_equal(OK)
	await _until_comparison(func(): return peers[0].running() and peers[1].running())
	for peer in peers:
		assert_bool(peer.prepare_restored_episode_effects()).is_false()
		assert_bool(peer.prepare_restored_episode_effect_comparison()).is_true()
	assert_bool(peers[0].propose_restored_episode_effect_comparison()).is_true()
	await _until_comparison(
		func():
			return (
				not peers[0].restored_episode_effect_comparison_receipt().is_empty()
				and not peers[1].restored_episode_effect_comparison_receipt().is_empty()
			)
	)
	return peers


func test_real_enet_restored_profile_receipts_and_metadata_publication_are_one_time() -> void:
	var peers := await _profile_peers()
	# Seed only guest's profile; its real receipt/source and newly unlocked IDs differ.
	var writer: RefCounted = ClassDB.instantiate("TyrianNetworkEpisodeProfile")
	assert_bool(writer.prepare(peers[1].path, peers[1].descriptor.run)).is_true()
	assert_bool(writer.commit()).is_true()
	var seeded := FileAccess.get_sha256(peers[1].path)
	_reset_profile_tracker()
	for peer in peers:
		assert_bool(peer.prepare_restored_episode_effects()).is_true()
	await _until_comparison(
		func(): return peers[0].restored_episode_effects_complete() and peers[1].restored_episode_effects_complete()
	)
	var first: Dictionary = peers[0].restored_episode_effect_receipt()
	var second: Dictionary = peers[1].restored_episode_effect_receipt()
	assert_str(first.profile.source).is_equal("missing")
	assert_str(second.profile.source).is_not_equal("missing")
	assert_int(first.profile.unlocked.size()).is_greater(0)
	assert_bool(second.profile.unlocked.is_empty()).is_true()
	assert_str(FileAccess.get_sha256(peers[1].path)).is_equal(seeded)
	var saved := [Game.level_name, Game.last_level_name, Game.ach_pending.duplicate()]
	for peer in peers:
		assert_bool(peer.publish_restored_episode_effects(peer.descriptor.digest)).is_true()
		var pending: Array = peer.get("_episode_notifications").duplicate()
		assert_bool(peer.publish_restored_episode_effects(peer.descriptor.digest)).is_true()
		assert_array(peer.get("_episode_notifications")).is_equal(pending)
		assert_bool(peer.restored_episode_effects_published()).is_true()
	assert_str(Game.level_name).is_equal("Completed")
	assert_str(Game.last_level_name).is_equal("Completed")
	assert_array(Game.ach_pending).is_equal(saved[2])
	Game.level_name = saved[0]
	Game.last_level_name = saved[1]
	for peer in peers:
		peer.stop()
		assert_dict(peer.restored_episode_effect_receipt()).is_empty()


func test_real_enet_restored_effects_refuse_incoming_ready_before_explicit_preparation() -> void:
	var peers := await _profile_peers()
	assert_bool(peers[0].prepare_restored_episode_effects()).is_true()
	await _until_comparison(func(): return not peers[1].error.is_empty())
	assert_str(peers[1].error).is_equal("restored_episode_effects_before_preparation")
	for peer in peers:
		assert_bool(FileAccess.file_exists(peer.path)).is_false()
		peer.stop()

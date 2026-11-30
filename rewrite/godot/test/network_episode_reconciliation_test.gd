extends "res://test/network_episode_profile_test.gd"


func test_reconciliation_preserves_unsaved_unlocks_counters_and_runtime_state() -> void:
	_baseline()
	var native: Node = ClassDB.instantiate("TyrianSim")
	native.ach_count_game_start()
	native.ach_run_start()
	var before: Dictionary = native.ach_stats()
	var local_ids: PackedInt32Array = TyrianVga.ach_unlock_by_name(_path, "ARCADE_ENTRY")
	assert_int(local_ids.size()).is_equal(1)
	var transaction := _transaction()
	assert_bool(transaction.prepare_reconciled(_path, _context())).is_true()
	assert_bool(transaction.commit()).is_true()
	assert_dict(native.ach_stats()).is_equal(before)
	var receipt: Dictionary = transaction.receipt()
	assert_bool(receipt.unlocked.has(local_ids[0])).is_false()
	assert_int(TyrianVga.achievements_unlocked_from_dat(_path)[local_ids[0]]).is_equal(1)
	assert_bool(TyrianVga.ach_save_current(_path)).is_true()
	assert_str(FileAccess.get_sha256(_path)).is_equal(receipt.profile)
	_reset()
	TyrianVga.ach_ensure(_path)
	assert_int(native.ach_stats().game_played).is_equal(before.game_played)
	assert_int(TyrianVga.ach_unlock_by_name(_path, "ARCADE_ENTRY").size()).is_equal(0)
	native.free()


func test_missing_profile_origin_can_preserve_unsaved_progress_without_preflush() -> void:
	TyrianVga.ach_ensure(_path)
	assert_int(TyrianVga.ach_unlock_by_name(_path, "ARCADE_ENTRY").size()).is_equal(1)
	var transaction := _transaction()
	assert_bool(transaction.prepare_reconciled(_path, _context())).is_true()
	assert_bool(FileAccess.file_exists(_path)).is_false()
	assert_bool(transaction.commit()).is_true()
	assert_str(transaction.receipt().source).is_equal("missing")
	assert_bool(TyrianVga.ach_save_current(_path)).is_true()
	var second := _transaction()
	assert_bool(second.prepare_reconciled(_path, _context())).is_true()
	assert_bool(second.commit()).is_true()
	assert_int(second.receipt().unlocked.size()).is_equal(0)


func test_reset_recreated_identical_cache_invalidates_prepared_writer() -> void:
	_baseline()
	var before := FileAccess.get_sha256(_path)
	var transaction := _transaction()
	assert_bool(transaction.prepare_reconciled(_path, _context())).is_true()
	_reset()
	TyrianVga.ach_ensure(_path)
	assert_bool(transaction.commit()).is_false()
	assert_str(transaction.get_error()).is_equal("changed_profile_cache")
	assert_str(FileAccess.get_sha256(_path)).is_equal(before)


func test_foreign_or_tool_origin_cannot_authorize_reconciliation() -> void:
	_baseline()
	var before := FileAccess.get_sha256(_path)
	var other := _path + ".other"
	DirAccess.remove_absolute(other)
	var file := FileAccess.open(other, FileAccess.WRITE)
	file.store_buffer(FileAccess.get_file_as_bytes(_path))
	file.close()
	var transaction := _transaction()
	assert_bool(transaction.prepare_reconciled(other, _context())).is_false()
	assert_str(transaction.get_error()).is_equal("changed_profile_cache_origin")
	DirAccess.remove_absolute(other)
	_reset()
	TyrianVga.ach_ensure("")
	transaction = _transaction()
	assert_bool(transaction.prepare_reconciled(_path, _context())).is_false()
	assert_str(transaction.get_error()).is_equal("changed_profile_cache_origin")
	assert_str(FileAccess.get_sha256(_path)).is_equal(before)


func test_external_disk_change_and_later_cache_mutation_are_rejected() -> void:
	_baseline()
	var old := FileAccess.get_file_as_bytes(_path)
	_write(PackedByteArray([1, 2, 3]))
	var transaction := _transaction()
	assert_bool(transaction.prepare_reconciled(_path, _context())).is_false()
	_write(old)
	assert_int(TyrianVga.ach_unlock_by_name(_path, "ARCADE_ENTRY").size()).is_equal(1)
	transaction = _transaction()
	assert_bool(transaction.prepare_reconciled(_path, _context())).is_true()
	var native: Node = ClassDB.instantiate("TyrianSim")
	native.ach_count_game_start()
	native.free()
	assert_bool(transaction.commit()).is_false()
	assert_str(transaction.get_error()).is_equal("changed_profile_cache")
	assert_array(Array(FileAccess.get_file_as_bytes(_path))).is_equal(Array(old))


func test_valid_external_profile_change_is_not_merged() -> void:
	_baseline()
	var other := _path + ".other"
	var native: Node = ClassDB.instantiate("TyrianSim")
	native.ach_count_game_start()
	native.free()
	assert_bool(TyrianVga.ach_save_current(other)).is_true()
	var changed := FileAccess.get_file_as_bytes(other)
	DirAccess.remove_absolute(other)
	_reset()
	TyrianVga.ach_ensure(_path)
	_write(changed)
	var transaction := _transaction()
	assert_bool(transaction.prepare_reconciled(_path, _context())).is_false()
	assert_str(transaction.get_error()).is_equal("changed_profile_cache_origin")
	assert_array(Array(FileAccess.get_file_as_bytes(_path))).is_equal(Array(changed))


func test_write_failure_keeps_unsaved_cache_and_has_no_receipt() -> void:
	var missing := _path + ".missing/episode.dat"
	TyrianVga.ach_ensure(missing)
	assert_int(TyrianVga.ach_unlock_by_name(missing, "ARCADE_ENTRY").size()).is_equal(1)
	var transaction := _transaction()
	assert_bool(transaction.prepare_reconciled(missing, _context())).is_true()
	assert_bool(transaction.commit()).is_false()
	assert_str(transaction.get_error()).is_equal("profile_temporary_failed")
	assert_dict(transaction.receipt()).is_empty()
	assert_int(TyrianVga.ach_unlock_by_name(missing, "ARCADE_ENTRY").size()).is_equal(0)
	assert_bool(FileAccess.file_exists(missing)).is_false()

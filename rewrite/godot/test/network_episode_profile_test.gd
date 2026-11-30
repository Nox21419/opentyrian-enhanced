extends GdUnitTestSuite

var _path := ""


func before_test() -> void:
	_path = ProjectSettings.globalize_path("user://network_episode_profile_test.dat")
	DirAccess.remove_absolute(_path)
	_reset()


func after_test() -> void:
	DirAccess.remove_absolute(_path)
	_reset()


func _reset() -> void:
	var native: Node = ClassDB.instantiate("TyrianSim")
	native.ach_tracker_reset()
	native.free()


func _context() -> Dictionary:
	return {"finished_episode": 1, "started_episode": 1, "deaths": 0, "mutators": 0, "had_mutator": false}


func _transaction() -> RefCounted:
	return ClassDB.instantiate("TyrianNetworkEpisodeProfile")


func _write(bytes: PackedByteArray) -> void:
	var file := FileAccess.open(_path, FileAccess.WRITE)
	assert_object(file).is_not_null()
	file.store_buffer(bytes)
	file.close()


func _baseline() -> void:
	TyrianVga.ach_ensure(_path)
	assert_bool(TyrianVga.ach_save_current(_path)).is_true()


func test_missing_profile_commits_once_without_creating_a_global_tracker() -> void:
	var transaction := _transaction()
	assert_bool(transaction.prepare(_path, _context())).is_true()
	assert_bool(FileAccess.file_exists(_path)).is_false()
	assert_dict(transaction.receipt()).is_empty()
	assert_bool(transaction.commit()).is_true()
	var receipt: Dictionary = transaction.receipt()
	assert_str(receipt.source).is_equal("missing")
	assert_str(receipt.profile).is_equal(FileAccess.get_sha256(_path))
	assert_str(receipt.level_name).is_equal("Completed")
	assert_str(receipt.last_level_name).is_equal("Completed")
	assert_int(receipt.unlocked.size()).is_greater(0)
	assert_bool(transaction.commit()).is_true()
	assert_dict(transaction.receipt()).is_equal(receipt)
	assert_bool(TyrianVga.ach_save_current(_path)).is_false()
	var repeated := _transaction()
	assert_bool(repeated.prepare(_path, _context())).is_true()
	assert_bool(repeated.commit()).is_true()
	assert_int(repeated.receipt().unlocked.size()).is_equal(0)
	assert_str(FileAccess.get_sha256(_path)).is_equal(receipt.profile)


func test_existing_cache_is_refreshed_so_ordinary_quit_cannot_erase_awards() -> void:
	_baseline()
	var transaction := _transaction()
	assert_bool(transaction.prepare(_path, _context())).is_true()
	assert_bool(transaction.commit()).is_true()
	var receipt: Dictionary = transaction.receipt()
	assert_bool(TyrianVga.ach_save_current(_path)).is_true()
	assert_str(FileAccess.get_sha256(_path)).is_equal(receipt.profile)
	# A retry must not replace newer legitimate cached work.
	assert_int(TyrianVga.ach_unlock_by_name(_path, "ARCADE_ENTRY").size()).is_equal(1)
	assert_bool(transaction.commit()).is_true()
	assert_int(TyrianVga.ach_unlock_by_name(_path, "ARCADE_ENTRY").size()).is_equal(0)


func test_unsaved_and_changed_cache_cannot_be_overwritten() -> void:
	_baseline()
	var before := FileAccess.get_sha256(_path)
	var prepared := _transaction()
	assert_bool(prepared.prepare(_path, _context())).is_true()
	assert_int(TyrianVga.ach_unlock_by_name(_path, "ARCADE_ENTRY").size()).is_equal(1)
	assert_bool(prepared.commit()).is_false()
	assert_str(prepared.get_error()).is_equal("changed_profile_cache")
	assert_dict(prepared.receipt()).is_empty()
	var unsaved := _transaction()
	assert_bool(unsaved.prepare(_path, _context())).is_false()
	assert_str(unsaved.get_error()).is_equal("unsaved_profile_cache")
	assert_str(FileAccess.get_sha256(_path)).is_equal(before)
	assert_int(TyrianVga.ach_unlock_by_name(_path, "ARCADE_ENTRY").size()).is_equal(0)


func test_source_and_committed_output_conflicts_cannot_publish_receipts() -> void:
	var transaction := _transaction()
	assert_bool(transaction.prepare(_path, _context())).is_true()
	_write(PackedByteArray([1, 2, 3]))
	var changed := FileAccess.get_file_as_bytes(_path)
	assert_bool(transaction.commit()).is_false()
	assert_str(transaction.get_error()).is_equal("changed_profile_source")
	assert_dict(transaction.receipt()).is_empty()
	assert_array(Array(FileAccess.get_file_as_bytes(_path))).is_equal(Array(changed))
	DirAccess.remove_absolute(_path)
	transaction = _transaction()
	assert_bool(transaction.prepare(_path, _context())).is_true()
	assert_bool(transaction.commit()).is_true()
	_write(changed)
	assert_dict(transaction.receipt()).is_empty()
	assert_bool(transaction.commit()).is_false()
	assert_str(transaction.get_error()).is_equal("changed_committed_profile")


func test_corrupt_profile_and_invalid_context_never_write() -> void:
	_write(PackedByteArray([0, 1, 2]))
	var transaction := _transaction()
	assert_bool(transaction.prepare(_path, _context())).is_false()
	assert_str(transaction.get_error()).is_equal("invalid_profile")
	assert_int(FileAccess.get_file_as_bytes(_path).size()).is_equal(3)
	DirAccess.remove_absolute(_path)
	for value in [-1, 4294967296, 1.5, "0", null]:
		var context := _context()
		context.deaths = value
		transaction = _transaction()
		assert_bool(transaction.prepare(_path, context)).is_false()
		assert_bool(FileAccess.file_exists(_path)).is_false()
	transaction = _transaction()
	assert_bool(transaction.prepare("relative.dat", _context())).is_false()
	assert_str(transaction.get_error()).is_equal("invalid_profile_path")


func test_missing_parent_write_failure_has_no_receipt_or_profile() -> void:
	var transaction := _transaction()
	var missing_parent := _path + ".missing/episode.dat"
	assert_bool(transaction.prepare(missing_parent, _context())).is_true()
	assert_bool(transaction.commit()).is_false()
	assert_str(transaction.get_error()).is_equal("profile_temporary_failed")
	assert_dict(transaction.receipt()).is_empty()
	assert_bool(FileAccess.file_exists(missing_parent)).is_false()

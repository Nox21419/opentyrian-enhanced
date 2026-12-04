extends GdUnitTestSuite

const Setup := preload("res://test/fixtures/network_setup.gd")
var _natives: Array[Node] = []


func after_test() -> void:
	for native in _natives:
		native.free()
	_natives.clear()


func _native(bonus := true) -> Node:
	var native: Node = ClassDB.instantiate("TyrianSim")
	_natives.append(native)
	Mods.attach(native)
	(
		assert_bool(
			native.prepare_network_continuation(
				Game.data_dir, Setup.configuration(), PackedInt32Array([3, 4, 5, 6, 1, 3, 2]), bonus
			)
		)
		. is_true()
	)
	return native


func test_observation_seals_original_bonus_completion_without_changing_native() -> void:
	var native := _native()
	var observer: RefCounted = ClassDB.instantiate("TyrianNetworkEpisodeObserver")
	assert_bool(observer.begin_level(native)).is_true()
	assert_dict(observer.context(native)).is_empty()
	while not native.level_ended() and native.tick() < 20000:
		native.step(0, 0)
		var before: String = native.network_diagnostic_digest()
		assert_bool(observer.observe_tick(native)).is_true()
		assert_str(native.network_diagnostic_digest()).is_equal(before)
	assert_bool(native.level_ended()).is_true()
	var final_core: String = native.network_diagnostic_digest()
	assert_bool(observer.finish_level(native)).is_true()
	assert_bool(observer.finish_level(native)).is_true()
	var context: Dictionary = observer.context(native)
	assert_int(context.get("finished_episode", 0)).is_equal(1)
	assert_int(context.get("started_episode", 0)).is_equal(1)
	assert_int(context.get("completed_levels", 0)).is_equal(1)
	assert_int(context.get("tick", 0)).is_equal(native.tick())
	assert_str(context.get("core", "")).is_equal(final_core)
	assert_str(native.network_diagnostic_digest()).is_equal(final_core)
	assert_str(observer.get_error()).is_empty()
	# A retained final native may no longer authorize context after mutation.
	native.set_analog(17, 0, 0, 0)
	assert_str(native.network_diagnostic_digest()).is_not_equal(final_core)
	assert_dict(observer.context(native)).is_empty()
	assert_str(observer.get_error()).is_equal("episode_observer_final_state_changed")


func test_duplicate_missing_and_foreign_observations_fail_closed() -> void:
	for fault in ["duplicate", "gap", "foreign", "late_start", "early_finish"]:
		var native := _native()
		var observer: RefCounted = ClassDB.instantiate("TyrianNetworkEpisodeObserver")
		if fault == "late_start":
			native.step(0, 0)
			assert_bool(observer.begin_level(native)).is_false()
		else:
			assert_bool(observer.begin_level(native)).is_true()
			match fault:
				"duplicate":
					native.step(0, 0)
					assert_bool(observer.observe_tick(native)).is_true()
					assert_bool(observer.observe_tick(native)).is_false()
				"gap":
					native.step(0, 0)
					native.step(0, 0)
					assert_bool(observer.observe_tick(native)).is_false()
				"foreign":
					assert_bool(observer.observe_tick(_native())).is_false()
				"early_finish":
					assert_bool(observer.finish_level(native)).is_false()
		assert_str(observer.get_error()).is_not_empty()
		assert_dict(observer.context(native)).is_empty()


func test_restored_effect_validation_keeps_real_observed_source_separate_from_temporary_native() -> void:
	const Model := preload("res://scripts/network_mini_game_effects.gd")
	const ResultType := preload("res://scripts/network_level_result.gd")
	const Data := preload("res://scripts/network_story_script.gd")
	const Cursor := preload("res://scripts/network_campaign_cursor.gd")
	var source := _native()
	var temporary := _native()
	var observer: RefCounted = ClassDB.instantiate("TyrianNetworkEpisodeObserver")
	assert_bool(observer.begin_level(source)).is_true()
	while not source.level_ended() and source.tick() < 20000:
		source.step(0, 0)
		assert_bool(observer.observe_tick(source)).is_true()
	assert_bool(source.level_ended()).is_true()
	assert_bool(observer.finish_level(source)).is_true()
	var result := ResultType.new()
	assert_bool(result.capture(source, Setup.configuration(), "SOURCE", source.tick())).is_true()
	var record := result.record()
	# Local source-snapshot fixture only, not an owned campaign route/checkpoint.
	var saved := {
		"configuration": Setup.configuration(),
		"source_configuration": record.config,
		"source_result": record.digest,
		"stats": record.stats.duplicate(true),
		"episode": 1,
		"difficulty": 2,
		"cash": [Cursor.unsigned_cash(record.stats.cash), Cursor.unsigned_cash(record.stats.cash2)]
	}
	saved["digest"] = Data.digest(saved)
	var core: String = source.network_diagnostic_digest()
	var run: Dictionary = observer.context(source)
	run["source_result"] = record.digest
	run["source_configuration"] = record.config
	assert_bool(Model.source_valid(saved, record)).is_true()
	assert_bool(Model.run_matches(saved, record, run)).is_true()
	for _tick in 32:
		temporary.step(0, 0)
	assert_dict(observer.context(temporary)).is_empty()
	assert_bool(Model.run_matches(saved, record, run)).is_true()
	assert_dict(observer.context(source)).is_equal(_run_without_source(run))
	assert_str(source.network_diagnostic_digest()).is_equal(core)
	var changed := run.duplicate(true)
	changed.tick = temporary.tick()
	assert_bool(Model.run_matches(saved, record, changed)).is_false()
	source.set_analog(17, 0, 0, 0)
	assert_dict(observer.context(source)).is_empty()
	assert_str(observer.get_error()).is_equal("episode_observer_final_state_changed")


func _run_without_source(run: Dictionary) -> Dictionary:
	var context := run.duplicate(true)
	context.erase("source_result")
	context.erase("source_configuration")
	return context

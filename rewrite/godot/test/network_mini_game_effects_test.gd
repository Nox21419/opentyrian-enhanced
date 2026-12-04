## Controlled descriptor inputs; backend must supply actual observed history.
extends "res://test/network_mini_game_ending_test.gd"

const RestoredEffects := preload("res://scripts/network_mini_game_effects.gd")
const OrdinaryEffects := preload("res://scripts/network_episode_effects.gd")


func _effect_inputs(post_shop := false) -> Array:
	var parts := _ending_fixture(post_shop)
	var saved: Dictionary = parts[0][0].descriptor()
	var record := _record(saved.configuration, saved.stats, [-1, -9223372036854775807 - 1])
	assert_str(record.digest).is_equal(saved.source_result)
	var plan := _ending_plan(parts)
	var script := RestoredEnding.presentation(plan)
	var view := ReturnData.prepare(script, plan.digest, {}, "43".repeat(32))
	var receipt := ReturnData.receipt(view, ReturnData.final_context(script, view.context))
	var run := {
		"finished_episode": saved.episode,
		"started_episode": saved.episode,
		"mutators": saved.configuration.mutators,
		"had_mutator": saved.configuration.mutators != 0,
		"deaths": 3,
		"completed_levels": 7,
		"tick": record.tick,
		"core": record.core,
		"source_result": record.digest,
		"source_configuration": record.config
	}
	return [plan, receipt, saved, record, run]


func _effect_build(inputs: Array) -> Dictionary:
	return RestoredEffects.build(inputs[0], inputs[1], inputs[2], inputs[3], inputs[4])


func _reseal(value: Dictionary) -> void:
	value.erase("digest")
	value["digest"] = ReturnData.digest(value)


func test_restored_completion_inputs_bind_direct_and_shop_sources_without_effects_or_aliases() -> void:
	for post_shop in [false, true]:
		var inputs := _effect_inputs(post_shop)
		seed(1783)
		var expected_random := randi()
		seed(1783)
		var descriptor := _effect_build(inputs)
		assert_int(randi()).is_equal(expected_random)
		assert_bool(RestoredEffects.valid(descriptor)).is_true()
		assert_bool(OrdinaryEffects.valid(descriptor)).is_false()
		assert_str(descriptor.ending).is_equal(inputs[0].digest)
		assert_str(descriptor.presentation).is_equal(inputs[1].digest)
		assert_str(descriptor.checkpoint).is_equal(inputs[2].digest)
		assert_dict(descriptor.run).is_equal(inputs[4])
		descriptor.run.deaths = 0
		assert_int(_effect_build(inputs).run.deaths).is_equal(3)
		assert_bool(inputs[0].effects.applied).is_false()


func test_observed_source_tick_stays_distinct_from_restored_terminal_transaction_tick() -> void:
	var inputs := _effect_inputs()
	# Pure local descriptor fixture: a valid local hash is not backend authority.
	inputs[0].tick = 91
	_reseal(inputs[0])
	var script := RestoredEnding.presentation(inputs[0])
	var view := ReturnData.prepare(script, inputs[0].digest, {}, "43".repeat(32))
	inputs[1] = ReturnData.receipt(view, ReturnData.final_context(script, view.context))
	var descriptor := _effect_build(inputs)
	assert_bool(RestoredEffects.valid(descriptor)).is_true()
	assert_int(descriptor.tick).is_equal(91)
	assert_int(descriptor.run.tick).is_equal(47)
	assert_bool(OrdinaryEffects.valid(descriptor)).is_false()


func test_omitted_wrong_or_malformed_run_history_cannot_describe_effects() -> void:
	var inputs := _effect_inputs()
	for field in inputs[4].keys():
		var changed := inputs.duplicate(true)
		changed[4].erase(field)
		assert_dict(_effect_build(changed)).is_empty()
	for field in [
		"source_result",
		"source_configuration",
		"core",
		"tick",
		"finished_episode",
		"mutators",
		"deaths",
		"completed_levels",
		"had_mutator"
	]:
		var changed := inputs.duplicate(true)
		match field:
			"source_result", "source_configuration", "core":
				changed[4][field] = "ee".repeat(32)
			"had_mutator":
				changed[4][field] = not changed[4][field]
			"deaths":
				changed[4][field] = -1
			"completed_levels":
				changed[4][field] = 0
			_:
				changed[4][field] += 1
		assert_dict(_effect_build(changed)).is_empty()


func test_rehashed_wrong_ending_receipt_checkpoint_and_source_records_cannot_match() -> void:
	var inputs := _effect_inputs()
	for target in [0, 1, 2, 3]:
		var changed := inputs.duplicate(true)
		match target:
			0:
				changed[0].cash[0] = "0000000000000000"
			1:
				changed[1].background = "ee".repeat(32)
			2:
				changed[2].stats.cash = 0
			3:
				changed[3].tick += 1
		_reseal(changed[target])
		assert_dict(_effect_build(changed)).is_empty()
	for field in ["checkpoint", "history", "carry", "settings", "effects"]:
		var changed := inputs.duplicate(true)
		changed[0][field] = "ee".repeat(32) if field == "checkpoint" else {}
		_reseal(changed[0])
		assert_dict(_effect_build(changed)).is_empty()

## Structural run/fade fixtures with native-derived original sources, not writer authority.
extends "res://test/network_mini_game_replay_ending_test.gd"

const ReplayEffectInputs := preload("res://scripts/network_mini_game_replay_effects.gd")
const RestoredEffectInputs := preload("res://scripts/network_mini_game_effects.gd")
const OrdinaryEffectInputs := preload("res://scripts/network_episode_effects.gd")


func _replay_effect_inputs(direct := false, ep := 4, shop := 39, section := 40) -> Array:
	var parts := _owned_replay_ending(direct, ep, shop, section, 91)
	var owner: RefCounted = parts[0]
	var application: Dictionary = parts[1][2].duplicate(true)
	var saved: Dictionary = _restore_source(ep, shop, section, false)[0].descriptor()
	var record := _record(saved.configuration, saved.stats, [-1, -9223372036854775807 - 1])
	assert_str(saved.source_result).is_equal(record.digest)
	var descriptor: Dictionary = owner.presentation({}, "43".repeat(32))
	var checkpoint := {
		"domain": "restored_replay_ending_checkpoint",
		"ending": owner.descriptor(),
		"presentation": descriptor,
		"receipt": ReturnData.receipt(descriptor, ReturnData.final_context(descriptor.script, descriptor.context)),
		"held": true
	}
	checkpoint["digest"] = ReturnData.digest(checkpoint)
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
	return [owner, checkpoint, application, saved, record, run]


func _replay_effect_build(parts: Array) -> Dictionary:
	return ReplayEffectInputs.build(parts[0], parts[1], parts[2], parts[3], parts[4], parts[5])


func _seal_replay_effect(value: Dictionary) -> void:
	value.erase("digest")
	value["digest"] = ReturnData.digest(value)


func test_direct_and_three_post_shop_effect_inputs_bind_original_observation_without_rng_or_aliases() -> void:
	for path in [[true, 4, 39, 40], [false, 1, 40, 41], [false, 4, 44, 45], [false, 4, 39, 40]]:
		var parts := _replay_effect_inputs(path[0], path[1], path[2], path[3])
		seed(1783)
		var expected := randi()
		seed(1783)
		var result := _replay_effect_build(parts)
		assert_int(randi()).is_equal(expected)
		assert_bool(ReplayEffectInputs.valid(result)).is_true()
		assert_bool(RestoredEffectInputs.valid(result)).is_false()
		assert_bool(OrdinaryEffectInputs.valid(result)).is_false()
		if result.is_empty():
			return
		assert_int(result.tick).is_equal(91)
		assert_int(result.run.tick).is_equal(47)
		assert_str(result.campaign_checkpoint).is_equal(parts[3].digest)
		assert_str(result.replay_checkpoint).is_equal(parts[2].retained.digest)
		assert_str(result.ending_checkpoint).is_equal(parts[1].digest)
		assert_str(result.application).is_equal(parts[2].digest)
		result.run.deaths = 0
		assert_int(_replay_effect_build(parts).run.deaths).is_equal(3)
		assert_bool(parts[0].descriptor().effects.applied).is_false()


func test_changed_or_missing_run_and_resealed_source_application_receipt_cannot_authorize_inputs() -> void:
	var parts := _replay_effect_inputs()
	for field in parts[5]:
		var changed: Array = parts.duplicate(true)
		changed[5].erase(field)
		assert_dict(_replay_effect_build(changed)).is_empty()
	for field in [
		"core", "source_result", "source_configuration", "tick", "finished_episode", "completed_levels", "deaths"
	]:
		var changed: Array = parts.duplicate(true)
		changed[5][field] = "ee".repeat(32) if field in ["core", "source_result", "source_configuration"] else -1
		assert_dict(_replay_effect_build(changed)).is_empty()
	for target in [1, 2, 3, 4]:
		var changed: Array = parts.duplicate(true)
		match target:
			1:
				changed[1].receipt.background = "ee".repeat(32)
				_seal_replay_effect(changed[1].receipt)
			2:
				changed[2].state.cash.clear()
			3:
				changed[3].source_result = "ee".repeat(32)
			4:
				changed[4].tick = 99
		_seal_replay_effect(changed[target])
		assert_dict(_replay_effect_build(changed)).is_empty()
	var missing_history: Array = parts.duplicate(true)
	missing_history[3].erase("history")
	_seal_replay_effect(missing_history[3])
	assert_dict(_replay_effect_build(missing_history)).is_empty()
	parts[0].clear()
	assert_dict(_replay_effect_build(parts)).is_empty()

## Inherits native entry/checkpoint fixtures and Game/save mutation sentinels.
extends "res://test/network_mini_game_entry_test.gd"

const Terminal := preload("res://scripts/network_mini_game_result.gd")
const Restore := preload("res://scripts/network_mini_game_restore.gd")


class TerminalSimulation:
	extends FinishedSimulation
	var drift := false

	func campaign_carry() -> PackedInt32Array:
		return PackedInt32Array([-9, -8, 101, 102, 0, 12, 13])

	func level_stats() -> Dictionary:
		if drift:
			ticks += 1
		return values


func _restore_source(ep := 4, shop := 39, section := 40, alive := true, abandoned := false) -> Array:
	var source := _entry_source(ep, shop)
	var entry := Entry.new()
	assert_bool(entry.capture(source[0], source[1], source[2], section)).is_true()
	var native: Node = auto_free(TerminalSimulation.new())
	native.values.merge(
		{"all_players_alive": alive, "any_player_alive": alive, "cube_max": 2, "bonus_level": false}, true
	)
	var result := Terminal.new()
	assert_bool(result.capture(native, entry, 47, abandoned)).is_true()
	return [source[1], entry, result, native]


func _restore(owner: RefCounted, source: Array, agreed := "") -> bool:
	return owner.capture(source[0], source[1], source[2], source[2].record().digest if agreed.is_empty() else agreed)


func test_alive_time_war_keeps_temporary_debrief_and_restores_complete_checkpoint() -> void:
	var source := _restore_source()
	var owner := Restore.new()
	assert_bool(_restore(owner, source)).is_true()
	var descriptor := owner.descriptor()
	var saved: Dictionary = source[0].descriptor()
	assert_str(descriptor.kind).is_equal("next_section_with_checkpoint")
	assert_int(descriptor.target_section).is_equal(source[1].descriptor().script.next_level)
	assert_bool(descriptor.show_statistics).is_true()
	assert_bool(descriptor.held).is_true()
	assert_dict(descriptor.debrief).is_equal(source[2].record().stats)
	assert_array(descriptor.restore.cash).is_equal(["ffffffffffffffff", "8000000000000000"])
	assert_int(descriptor.debrief.cash2).is_equal(4294967296)
	assert_array(Array(descriptor.restore.carry)).is_equal(Array(saved.stats.carry))
	assert_bool(descriptor.restore.carry == descriptor.debrief.carry).is_false()
	assert_array(Array(descriptor.restore.loadout)).is_equal(Array(saved.stats.loadout))
	assert_array(Array(descriptor.restore.loadout2)).is_equal(Array(saved.stats.loadout2))
	assert_dict(descriptor.restore.history).is_equal(saved.history)
	assert_int(descriptor.restore.difficulty).is_equal(saved.difficulty)
	assert_dict(descriptor.restore.source_configuration).is_equal(saved.configuration)
	assert_bool(_restore(owner, source)).is_true()
	assert_dict(owner.descriptor()).is_equal(descriptor)


func test_death_and_abandonment_return_to_saved_shop_without_statistics() -> void:
	for route in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		for abandoned in [false, true]:
			var source := _restore_source(route[0], route[1], route[2], abandoned, abandoned)
			var owner := Restore.new()
			assert_bool(_restore(owner, source)).is_true()
			assert_str(owner.descriptor().kind).is_equal("return_to_checkpoint")
			assert_int(owner.descriptor().target_section).is_equal(source[0].descriptor().restore_section)
			assert_bool(owner.descriptor().show_statistics).is_false()
			assert_dict(owner.descriptor().debrief).is_empty()
			assert_dict(owner.descriptor().terminal).is_equal(source[2].record())


func test_mixed_survivors_alive_galaga_and_bonus_routes_remain_held_out() -> void:
	var alive_galaga := _restore_source(1, 40, 41)
	assert_bool(_restore(Restore.new(), alive_galaga)).is_false()
	for change in ["mixed", "bonus"]:
		var source := _restore_source()
		if change == "mixed":
			source[3].values.all_players_alive = false
		else:
			source[3].values.bonus_level = true
		var result := Terminal.new()
		assert_bool(result.capture(source[3], source[1], 47)).is_true()
		source[2] = result
		var owner := Restore.new()
		assert_bool(_restore(owner, source)).is_false()
		assert_dict(owner.descriptor()).is_empty()


func test_wrong_lineage_agreement_and_changed_capture_poison_ownership() -> void:
	var source := _restore_source()
	assert_bool(_restore(Restore.new(), source, "ee".repeat(32))).is_false()
	var other := _restore_source(1, 40, 41, false)
	assert_bool(_restore(Restore.new(), [other[0], source[1], source[2]])).is_false()
	assert_bool(_restore(Restore.new(), [source[0], source[1], other[2]])).is_false()
	var owner := Restore.new()
	assert_bool(_restore(owner, source)).is_true()
	assert_bool(_restore(owner, other)).is_false()
	assert_str(owner.error).is_equal("conflicting_mini_game_restore")
	assert_dict(owner.descriptor()).is_empty()
	assert_bool(_restore(owner, source)).is_false()


func test_copies_and_rng_are_isolated_from_descriptor_and_source_owners() -> void:
	var source := _restore_source()
	var saved: Dictionary = source[0].descriptor()
	var record: Dictionary = source[2].record()
	var owner := Restore.new()
	seed(5731)
	var expected := randi()
	seed(5731)
	assert_bool(_restore(owner, source)).is_true()
	assert_int(randi()).is_equal(expected)
	var descriptor := owner.descriptor()
	var digest: String = descriptor.digest
	descriptor.restore.loadout2[0] = 99
	descriptor.restore.carry[0] = 99
	descriptor.restore.cash[1] = "0000000000000000"
	descriptor.restore.history.repeated = false
	descriptor.debrief.cash = 0
	assert_str(owner.descriptor().digest).is_equal(digest)
	assert_dict(source[0].descriptor()).is_equal(saved)
	assert_dict(source[2].record()).is_equal(record)
	source[3].values.loadout[0] = 99
	assert_dict(source[2].record()).is_equal(record)
	assert_dict(owner.descriptor().debrief).is_equal(record.stats)


func test_terminal_capture_checks_boundary_drift_schema_and_repeat_identity() -> void:
	var source := _restore_source()
	assert_bool(source[2].capture(source[3], source[1], 47)).is_true()
	var record: Dictionary = source[2].record()
	record.stats.carry[0] = 999
	assert_int(source[2].record().stats.carry[0]).is_equal(-9)
	for change in ["ended", "tick", "drift", "flags", "loadout", "cubes", "cash"]:
		var native: Node = auto_free(TerminalSimulation.new())
		native.values.merge({"cube_max": 2, "all_players_alive": true, "any_player_alive": true}, true)
		match change:
			"ended":
				native.ended = false
			"tick":
				native.ticks = 48
			"drift":
				native.drift = true
			"flags":
				native.values.any_player_alive = false
			"loadout":
				native.values.loadout2 = PackedInt32Array()
			"cubes":
				native.values.cube_max = 256
			"cash":
				native.cash[1] = 1.5
		var result := Terminal.new()
		assert_bool(result.capture(native, source[1], 47)).is_false()
		assert_dict(result.record()).is_empty()
	source[3].cash[1] = 7
	assert_bool(source[2].capture(source[3], source[1], 47)).is_false()
	assert_str(source[2].error).is_equal("conflicting_mini_game_result")
	assert_dict(source[2].record()).is_empty()

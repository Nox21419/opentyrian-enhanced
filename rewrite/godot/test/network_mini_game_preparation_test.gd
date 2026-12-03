## Owned content/native preparation with explicit earned-checkpoint fixtures.
extends "res://test/network_mini_game_inputs_test.gd"

const OwnedMini := preload("res://scripts/network_mini_game_preparation.gd")
const SourcePreparation := preload("res://scripts/network_preparation.gd")


func _bound_source(ep := 1, shop := 40, section := 41) -> Array:
	var owners := _entry_source(ep, shop)
	var entry := Entry.new()
	assert_bool(entry.capture(owners[0], owners[1], owners[2], section)).is_true()
	var settings: Dictionary = owners[1].descriptor().configuration
	return [owners[1], entry, MiniInputs.build(entry, settings.input_delay, settings.dedicated_special)]


func _source_preparation(checkpoint: RefCounted) -> RefCounted:
	var source := SourcePreparation.new()
	var config: Dictionary = checkpoint.descriptor().configuration
	assert_bool(source.capture(Game.data_dir, PackedStringArray(), {}, config.episode)).is_true()
	assert_bool(source.validate(config)).is_true()
	assert_bool(source.prepare_preview()).is_true()
	return source


func test_intent_derives_all_three_native_requests_and_keeps_checkpoint_cash_external() -> void:
	for route in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		var owners := _bound_source(route[0], route[1], route[2])
		var saved: Dictionary = owners[0].descriptor()
		var model := OwnedMini.intent(owners[0], owners[1], owners[2], "ffffffffffffffff")
		assert_dict(model).is_not_empty()
		assert_int(model.request.size()).is_equal(13)
		assert_str(model.profile.digest).is_equal(owners[2].digest)
		assert_str(model.request.seed).is_equal("ffffffffffffffff")
		assert_int(model.request.difficulty).is_equal(saved.difficulty)
		assert_int(model.request.ship).is_equal(saved.stats.loadout[0])
		assert_bool(model.request.all_players_alive).is_equal(saved.stats.all_players_alive)
		assert_int(model.request.cube_max).is_equal(saved.stats.cube_max)
		assert_bool(model.request.has("carry")).is_false()
		assert_bool(model.request.has("cash1")).is_false()
		assert_array(saved.cash).is_equal(["ffffffffffffffff", "8000000000000000"])
		var native := _node()
		assert_bool(native.prepare_network_mini_game(Game.data_dir, model.request, model.script)).is_true()
		assert_int(native.loadout()[10]).is_equal(0)
		model.profile.ending = 2
		model.script.mini_game.loadout[0] = 99
		assert_dict(OwnedMini.intent(owners[0], owners[1], owners[2], "ffffffffffffffff")).is_not_empty()


func test_bad_seed_policy_settings_and_checkpoint_lineage_are_rejected() -> void:
	var owners := _bound_source()
	for seed in ["", "FFFFFFFFFFFFFFFF", "not_a_seed", "000000000000000g"]:
		assert_dict(OwnedMini.intent(owners[0], owners[1], owners[2], seed)).is_empty()
	var other := _bound_source(4, 44, 45)
	assert_dict(OwnedMini.intent(other[0], owners[1], owners[2], "0000000000000049")).is_empty()
	var changed := MiniInputs.build(owners[1], 0, false)
	assert_bool(MiniInputs.valid(changed)).is_true()
	assert_dict(OwnedMini.intent(owners[0], owners[1], changed, "0000000000000049")).is_empty()
	changed = owners[2].duplicate(true)
	changed.ending = 2
	assert_dict(OwnedMini.intent(owners[0], owners[1], changed, "0000000000000049")).is_empty()


func test_independent_native_preparations_bind_profile_seed_identity_and_preserve_source() -> void:
	var owners := _bound_source()
	var source := _source_preparation(owners[0])
	var old: Node = source.get("_preview")
	var before: String = old.network_diagnostic_digest()
	var first := OwnedMini.new()
	var second := OwnedMini.new()
	assert_bool(first.prepare(source, owners[0], owners[1], owners[2], "0000000000000049")).is_true()
	assert_bool(second.prepare(source, owners[0], owners[1], owners[2], "0000000000000049")).is_true()
	assert_dict(first.descriptor()).is_equal(second.descriptor())
	assert_str(first.descriptor().source_diagnostic).is_equal(before)
	assert_dict(first.descriptor().identity).is_equal(source.identity())
	assert_bool(first.descriptor().held).is_true()
	assert_bool(first.descriptor().has("next_epoch")).is_false()
	assert_bool(first.prepare(source, owners[0], owners[1], owners[2], "0000000000000049")).is_true()
	var descriptor := first.descriptor()
	descriptor.intent.profile.ending = 2
	assert_int(first.descriptor().intent.profile.ending).is_equal(1)
	var stale: Node = first.get("_preview")
	stale.step(0, 0)
	assert_bool(first.verify()).is_false()
	assert_bool(is_instance_valid(stale)).is_false()
	assert_dict(first.descriptor()).is_empty()
	assert_bool(second.verify()).is_true()
	assert_str(old.network_diagnostic_digest()).is_equal(before)
	assert_bool(second.prepare(source, owners[0], owners[1], owners[2], "0000000000000050")).is_false()
	assert_str(second.error).is_equal("conflicting_mini_game_preparation")
	assert_bool(is_instance_valid(old)).is_true()
	first.clear()
	second.clear()
	var released := OwnedMini.new()
	assert_bool(released.prepare(source, owners[0], owners[1], owners[2], "0000000000000049")).is_true()
	var released_node: Node = released.get("_preview")
	released = null
	assert_bool(is_instance_valid(released_node)).is_false()
	assert_bool(is_instance_valid(old)).is_true()
	source.clear()


func test_source_change_and_owner_revocation_clear_only_owned_target() -> void:
	var owners := _bound_source(4, 39, 40)
	var source := _source_preparation(owners[0])
	var old: Node = source.get("_preview")
	var target := OwnedMini.new()
	assert_bool(target.prepare(source, owners[0], owners[1], owners[2], "0000000000000049")).is_true()
	var native: Node = target.get("_preview")
	old.step(0, 0)
	assert_bool(target.verify()).is_false()
	assert_bool(is_instance_valid(native)).is_false()
	assert_bool(is_instance_valid(old)).is_true()
	target.clear()
	assert_bool(target.prepare(source, owners[0], owners[1], owners[2], "0000000000000049")).is_true()
	native = target.get("_preview")
	owners[1].call("_fail", "revoked_fixture")
	assert_bool(target.verify()).is_false()
	assert_bool(is_instance_valid(native)).is_false()
	assert_bool(is_instance_valid(old)).is_true()
	target.clear()
	source.clear()

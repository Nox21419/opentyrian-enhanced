## Earned-ending ownership is supplied; content, source and target nodes are native.
extends "res://test/network_episode_load_test.gd"

const Preparation := preload("res://scripts/network_preparation.gd")
var _contexts: Array[RefCounted] = []
var _mod_root := ""


class PreparedBackend:
	extends "res://scripts/network_gameplay_connection.gd"
	var supplied := {}

	func next_episode_load_manifest(sequence: int) -> Dictionary:
		return supplied.duplicate(true) if sequence == 1 else {}


func after_test() -> void:
	for context in _contexts:
		context.clear()
	_contexts.clear()
	if not _mod_root.is_empty():
		DirAccess.remove_absolute(_mod_root.path_join("sample/notes.txt"))
		DirAccess.remove_absolute(_mod_root.path_join("sample/mod.json"))
		DirAccess.remove_absolute(_mod_root.path_join("sample"))
		DirAccess.remove_absolute(_mod_root)
		_mod_root = ""
	await super.after_test()


func _prepared_source(dirs := PackedStringArray(), enabled := {}) -> Array:
	var source := _wrap_source()
	var old := Preparation.new()
	_contexts.append(old)
	assert_bool(old.capture(Game.data_dir, dirs, enabled, source[0].episode)).is_true()
	assert_bool(old.validate(source[0])).is_true()
	assert_bool(old.prepare_preview()).is_true()
	var plan := _entry_plan(ScriptFixture.new())
	var entry := Entry.derive(plan, _announcement_receipt(plan))
	var manifest := Load.build(plan, entry, {}, entry.request, source[3], source[1])
	# Controlled earned-ending boundary: bind its core to this real source node.
	# This is no claim that an episode was naturally completed at tick zero.
	manifest.source_core = old.preview_digest()
	manifest = _sealed(manifest)
	assert_bool(Load.valid_manifest(manifest)).is_true()
	return [old, manifest]


func test_manifest_schema_is_strict_and_does_not_authorize_native_adoption() -> void:
	var owned := _prepared_source()
	for field in ["format_version", "history", "reset_episode_observer", "source_core", "request", "unknown"]:
		var changed: Dictionary = owned[1].duplicate(true)
		match field:
			"format_version":
				changed[field] = 1.0
			"history":
				changed[field] = []
			"reset_episode_observer":
				changed[field] = false
			"source_core":
				changed[field] = "bad"
			"request":
				changed[field] = {}
			_:
				changed[field] = true
		changed = _sealed(changed)
		assert_bool(Load.valid_manifest(changed)).is_false()
		assert_object(owned[0].fork_episode(changed)).is_null()
	assert_bool(owned[0].verify_preview()).is_true()


func test_target_recaptures_episode_content_and_matches_independent_pristine_native_state() -> void:
	var owned := _prepared_source()
	var old: RefCounted = owned[0]
	var manifest: Dictionary = owned[1].duplicate(true)
	var source_node: Node = old.get("_preview")
	var source_core: String = source_node.network_diagnostic_digest()
	var pending: RefCounted = old.fork_episode(manifest)
	assert_object(pending).is_not_null()
	_contexts.append(pending)
	assert_int(pending.get("_episode")).is_equal(manifest.request.configuration.episode)
	assert_int(pending.get("_episode")).is_not_equal(old.get("_episode"))
	var independent := Preparation.new()
	_contexts.append(independent)
	(
		assert_bool(independent.capture(Game.data_dir, PackedStringArray(), {}, manifest.request.configuration.episode))
		. is_true()
	)
	assert_bool(independent._accept_continuation(manifest.request)).is_true()
	assert_bool(independent.prepare_preview()).is_true()
	var diagnostic: Dictionary = pending.episode_load_diagnostic()
	assert_dict(diagnostic).is_not_empty()
	assert_dict(diagnostic.identity).is_equal(independent.identity())
	assert_str(diagnostic.state).is_equal(independent.preview_digest())
	assert_str(diagnostic.manifest).is_equal(manifest.digest)
	var native: Node = pending.get("_preview")
	assert_int(native.tick()).is_equal(0)
	assert_int(native.player_dict(0).cash).is_equal(-1)
	assert_int(native.player_dict(1).cash).is_equal(-9223372036854775807 - 1)
	assert_array(Array(native.campaign_carry())).is_equal(Array(manifest.request.carry))
	manifest.history.initial_episode = 1
	diagnostic.identity.content = "ff".repeat(32)
	assert_dict(pending.episode_load_diagnostic()).is_not_equal(diagnostic)
	assert_dict(pending.get("_episode_manifest")).is_equal(owned[1])
	assert_bool(old.get("_preview") == source_node).is_true()
	assert_str(source_node.network_diagnostic_digest()).is_equal(source_core)
	assert_bool(old.verify_preview()).is_true()


func test_wrong_source_or_changed_source_state_cannot_prepare_target() -> void:
	var owned := _prepared_source()
	for field in ["source_core", "source_configuration"]:
		var changed: Dictionary = owned[1].duplicate(true)
		changed[field] = "ff".repeat(32)
		changed = _sealed(changed)
		assert_object(owned[0].fork_episode(changed)).is_null()
	assert_bool(owned[0].verify_preview()).is_true()
	var native: Node = owned[0].get("_preview")
	native.step(0, 0)
	var core: String = native.network_diagnostic_digest()
	assert_object(owned[0].fork_episode(owned[1])).is_null()
	assert_bool(is_instance_valid(native)).is_true()
	assert_str(native.network_diagnostic_digest()).is_equal(core)


func test_pending_state_change_and_clear_release_only_the_pending_native() -> void:
	var owned := _prepared_source()
	var pending: RefCounted = owned[0].fork_episode(owned[1])
	_contexts.append(pending)
	var native: Node = pending.get("_preview")
	native.step(0, 0)
	assert_dict(pending.episode_load_diagnostic()).is_empty()
	assert_str(pending.error).is_equal("preview_state_changed")
	assert_bool(is_instance_valid(native)).is_false()
	assert_bool(owned[0].verify_preview()).is_true()

	pending = owned[0].fork_episode(owned[1])
	_contexts.append(pending)
	native = pending.get("_preview")
	pending.clear()
	assert_bool(is_instance_valid(native)).is_false()
	assert_dict(pending.episode_load_diagnostic()).is_empty()
	assert_bool(owned[0].verify_preview()).is_true()


func test_changed_target_content_invalidates_pending_diagnostic_without_touching_source_core() -> void:
	_mod_root = ProjectSettings.globalize_path("user://episode-preparation-mods")
	DirAccess.make_dir_recursive_absolute(_mod_root.path_join("sample"))
	var path := _mod_root.path_join("sample/mod.json")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"format_version": 1, "name": "Preparation fixture", "enabled": false}))
	file.close()
	var owned := _prepared_source(PackedStringArray([_mod_root]), {"sample": true})
	var source: Node = owned[0].get("_preview")
	var core: String = source.network_diagnostic_digest()
	var pending: RefCounted = owned[0].fork_episode(owned[1])
	_contexts.append(pending)
	assert_dict(pending.episode_load_diagnostic()).is_not_empty()
	var native: Node = pending.get("_preview")
	file = FileAccess.open(_mod_root.path_join("sample/notes.txt"), FileAccess.WRITE)
	file.store_string("changed enabled content after preparation")
	file.close()
	assert_dict(pending.episode_load_diagnostic()).is_empty()
	assert_str(pending.error).is_equal("content_changed")
	assert_bool(is_instance_valid(native)).is_false()
	assert_bool(is_instance_valid(source)).is_true()
	assert_str(source.network_diagnostic_digest()).is_equal(core)


func test_backend_pending_preparation_rechecks_source_and_discards_without_adoption() -> void:
	var owned := _prepared_source()
	var backend := PreparedBackend.new()
	_nodes.push_front(backend)
	add_child(backend)
	backend.set_process(false)
	backend.set("_preparation", owned[0])
	backend.supplied = owned[1].duplicate(true)
	backend.set("_episode_history", owned[1].previous_history.duplicate(true))
	assert_bool(backend.prepare_next_episode_level(1)).is_true()
	var pending: RefCounted = backend.get("_pending_episode")
	var native: Node = pending.get("_preview")
	var diagnostic: Dictionary = backend.next_episode_level_diagnostic(1)
	assert_bool(backend.prepare_next_episode_level(1)).is_true()
	assert_bool(backend.get("_pending_episode") == pending).is_true()
	assert_dict(backend.next_episode_level_diagnostic(1)).is_equal(diagnostic)
	assert_dict(backend.get("_episode_history")).is_equal(owned[1].previous_history)
	assert_object(backend.get("_episode_observer")).is_null()
	assert_int(backend.get("_runner").ticks_executed).is_equal(0)
	backend.supplied = {}
	assert_dict(backend.next_episode_level_diagnostic(1)).is_empty()
	assert_bool(is_instance_valid(native)).is_false()
	assert_str(backend.next_episode_level_error()).is_equal("episode_preparation_source_changed")
	assert_bool(owned[0].verify_preview()).is_true()
	backend.supplied = owned[1].duplicate(true)
	assert_bool(backend.prepare_next_episode_level(1)).is_true()
	native = backend.get("_pending_episode").get("_preview")
	backend.discard_next_episode_level()
	assert_bool(is_instance_valid(native)).is_false()
	assert_str(backend.next_episode_level_error()).is_empty()
	assert_bool(owned[0].verify_preview()).is_true()
	assert_bool(backend.prepare_next_episode_level(1)).is_true()
	native = backend.get("_pending_episode").get("_preview")
	backend.stop()
	assert_bool(is_instance_valid(native)).is_false()
	assert_dict(backend.get("_episode_history")).is_empty()

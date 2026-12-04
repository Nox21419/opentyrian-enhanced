## Automatic backend orchestration only; original ending remains black and held.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Executor := preload("res://scripts/network_mini_game_effect_executor.gd")
const TIMEOUT_MS := 90000
var error := ""
var _owner: WeakRef
var _descriptor := {}
var _comparison := {}
var _profile := {}
var _deadline := 0
var _comparison_requested := false
var _effects_requested := false
var _checkpoint := {}


func advance(backend: Node, ending: String, now: int) -> bool:
	if not error.is_empty():
		return false
	if not is_instance_valid(backend) or not backend.running() or now < 0 or not Config.hex_string(ending, 64):
		return _fail("invalid_restored_effect_handoff")
	if _owner != null and _owner.get_ref() != backend:
		return _fail("restored_effect_backend_changed")
	var descriptor: Dictionary = backend.restored_episode_effect_descriptor()
	if descriptor.is_empty() or descriptor.get("ending") != ending:
		return _fail("restored_effect_inputs_unavailable")
	if _owner == null:
		_owner = weakref(backend)
		_descriptor = descriptor.duplicate(true)
		_deadline = now + TIMEOUT_MS
	if descriptor != _descriptor:
		return _fail("restored_effect_handoff_source_changed")
	if _checkpoint.is_empty() and now >= _deadline:
		return _fail("restored_effect_handoff_timeout")
	if not _comparison_requested:
		_comparison_requested = true
		if not backend.prepare_restored_episode_effect_comparison():
			return _fail("restored_effect_comparison_preparation_failed")
		if backend.player_for_view() == 1 and not backend.propose_restored_episode_effect_comparison():
			return _fail("restored_effect_comparison_offer_failed")
	var comparison: Dictionary = backend.restored_episode_effect_comparison_receipt()
	if comparison.is_empty():
		return false if _comparison.is_empty() else _fail("restored_effect_handoff_comparison_changed")
	if (
		not Executor.comparison_matches(comparison, _descriptor)
		or (not _comparison.is_empty() and comparison != _comparison)
	):
		return _fail("restored_effect_handoff_comparison_changed")
	_comparison = comparison.duplicate(true)
	if not _effects_requested:
		_effects_requested = true
		if not backend.prepare_restored_episode_effects():
			return _fail("restored_effect_preparation_failed")
	if not backend.restored_episode_effects_complete():
		return false if _profile.is_empty() else _fail("restored_effect_handoff_profile_changed")
	var profile: Dictionary = backend.restored_episode_effect_receipt()
	if profile.get("descriptor") != _descriptor.digest or profile.get("player") != backend.player_for_view():
		return _fail("restored_effect_handoff_profile_changed")
	if not _profile.is_empty() and profile != _profile:
		return _fail("restored_effect_handoff_profile_changed")
	_profile = profile.duplicate(true)
	if _checkpoint.is_empty():
		if not backend.publish_restored_episode_effects(_descriptor.digest):
			return _fail("restored_effect_handoff_publication_failed")
		_checkpoint = {
			"ending": ending,
			"descriptor": _descriptor.digest,
			"comparison": _comparison.duplicate(true),
			"profile": _profile.duplicate(true),
			"held": true,
			"effects_applied": true,
			"published": true
		}
		_checkpoint["digest"] = Data.digest(_checkpoint)
	return backend.restored_episode_effects_published() or _fail("restored_effect_handoff_publication_changed")


func checkpoint() -> Dictionary:
	return _checkpoint.duplicate(true) if error.is_empty() else {}


func _fail(reason: String) -> bool:
	error = reason
	return false

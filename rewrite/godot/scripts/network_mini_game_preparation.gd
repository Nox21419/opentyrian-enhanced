## Owned detached original-mode preparation. No peer/epoch/runner/scene adoption.
extends RefCounted

const Preparation := preload("res://scripts/network_preparation.gd")
const Checkpoint := preload("res://scripts/network_campaign_checkpoint.gd")
const Entry := preload("res://scripts/network_mini_game_entry.gd")
const Inputs := preload("res://scripts/network_mini_game_inputs.gd")
const Config := preload("res://scripts/network_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _source: Preparation
var _checkpoint: Checkpoint
var _entry: Entry
var _context: Preparation
var _preview: Node
var _intent := {}
var _descriptor := {}
var _consumed := false


static func intent(checkpoint: Checkpoint, entry: Entry, profile: Dictionary, seed: String) -> Dictionary:
	if checkpoint == null or entry == null or not Config.hex_string(seed, 16) or not Inputs.valid_for(profile, entry):
		return {}
	var saved := checkpoint.descriptor()
	var starting := entry.descriptor()
	if saved.is_empty() or starting.is_empty() or starting.checkpoint != saved.digest:
		return {}
	for field in ["source_proposal", "source_configuration", "source_result", "episode"]:
		if saved[field] != starting[field]:
			return {}
	var settings: Dictionary = saved.configuration
	if profile != Inputs.build(entry, settings.input_delay, settings.dedicated_special):
		return {}
	var request := {
		"episode": saved.episode,
		"section": starting.section,
		"initial_difficulty": saved.initial_difficulty,
		"difficulty": saved.difficulty,
		"ship": saved.stats.loadout[0],
		"all_players_alive": saved.stats.all_players_alive,
		"cube_max": saved.stats.cube_max,
		"seed": seed,
		"processor_type": settings.processor_type,
		"explosion_style": settings.explosion_style,
		"hitstop": settings.hitstop,
		"particles": settings.particles,
		"screenshake": settings.screenshake
	}
	var result := {
		"format_version": 1,
		"checkpoint": saved.digest,
		"entry": starting.digest,
		"profile": profile.duplicate(true),
		"request": request,
		"script": starting.script.duplicate(true),
		"held": true
	}
	result["digest"] = Data.digest(result)
	return result if not result.digest.is_empty() else {}


func prepare(source: Preparation, checkpoint: Checkpoint, entry: Entry, profile: Dictionary, seed: String) -> bool:
	if _consumed:
		return false
	if not error.is_empty():
		return false
	var candidate := intent(checkpoint, entry, profile, seed)
	if candidate.is_empty() or source == null:
		return _fail("invalid_mini_game_preparation")
	if not _descriptor.is_empty():
		return verify() if candidate == _intent and source == _source else _fail("conflicting_mini_game_preparation")
	var saved := checkpoint.descriptor()
	var old: Node = source.get("_preview")
	if source.configuration() != saved.configuration or not is_instance_valid(old) or not source.verify_current():
		return _fail("invalid_mini_game_source")
	var before: String = old.network_diagnostic_digest()
	if not Config.hex_string(before, 64):
		return _fail("invalid_mini_game_source_diagnostic")
	_source = source
	_checkpoint = checkpoint
	_entry = entry
	_intent = candidate.duplicate(true)
	_context = Preparation.new()
	if not _context.capture(source.get("_data_dir"), source.get("_dirs"), source.get("_enabled"), saved.episode):
		return _fail(_context.error)
	if _context.identity() != source.identity():
		return _fail("mini_game_content_identity_changed")
	_preview = ClassDB.instantiate("TyrianSim")
	if not _context.get("_content").attach(_preview):
		return _fail("mini_game_content_attach_failed")
	if not _preview.prepare_network_mini_game(source.get("_data_dir"), _intent.request, _intent.script):
		return _fail("mini_game_native_preparation_failed")
	var diagnostic: String = _preview.network_diagnostic_digest()
	if _preview.tick() != 0 or not Config.hex_string(diagnostic, 64):
		return _fail("invalid_mini_game_preview")
	_descriptor = {
		"format_version": 1,
		"intent": _intent.duplicate(true),
		"identity": _context.identity(),
		"source_diagnostic": before,
		"diagnostic": diagnostic,
		"held": true
	}
	_descriptor["digest"] = Data.digest(_descriptor)
	if _descriptor.digest.is_empty():
		return _fail("unhashable_mini_game_preparation")
	return verify()


func descriptor() -> Dictionary:
	return _descriptor.duplicate(true) if error.is_empty() else {}


## Cheap ownership/state check, not a fresh filesystem/content verification.
func current() -> bool:
	if _consumed:
		return false
	if not error.is_empty() or _descriptor.is_empty() or _source == null or _context == null:
		return false
	if intent(_checkpoint, _entry, _intent.profile, _intent.request.seed) != _intent:
		return _fail("mini_game_preparation_owner_changed")
	if _source.identity() != _descriptor.identity or _context.identity() != _descriptor.identity:
		return _fail("mini_game_preparation_content_changed")
	var old: Node = _source.get("_preview")
	if (
		_source.configuration() != _checkpoint.descriptor().configuration
		or not is_instance_valid(old)
		or old.network_diagnostic_digest() != _descriptor.source_diagnostic
	):
		return _fail("mini_game_preparation_source_changed")
	if (
		not is_instance_valid(_preview)
		or _preview.tick() != 0
		or _preview.network_diagnostic_digest() != _descriptor.diagnostic
	):
		return _fail("mini_game_preparation_preview_changed")
	return true


## Explicit expensive content/native check; descriptor access alone is not Ready.
func verify() -> bool:
	if not current():
		return false
	if not _source.verify_current() or not _context.verify_current():
		return _fail("mini_game_preparation_content_changed")
	return current()


func clear() -> void:
	_release()
	_source = null
	_checkpoint = null
	_entry = null
	_intent.clear()
	_descriptor.clear()
	error = ""
	_consumed = false


## Explicit ownership transition. The owner still frees its node on clear/exit.
func consume(expected: Dictionary) -> bool:
	if _consumed or expected != _descriptor or not verify():
		return false
	_consumed = true
	return true


func _notification(what: int) -> void:
	# RefCounted PREDELETE may run after script method dispatch is unavailable.
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_preview):
		_preview.free()


func _release() -> void:
	if is_instance_valid(_preview):
		_preview.free()
	_preview = null
	if _context != null:
		_context.clear()
	_context = null


func _fail(reason: String) -> bool:
	_release()
	_descriptor.clear()
	error = reason
	return false

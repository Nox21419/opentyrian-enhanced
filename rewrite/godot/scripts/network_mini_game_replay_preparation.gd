## Detached native replay target. Current checkpoint callback grants no adoption.
extends RefCounted

const Preparation := preload("res://scripts/network_preparation.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Config := preload("res://scripts/network_configuration.gd")
const LevelConfig := preload("res://scripts/network_level_configuration.gd")
const Inputs := preload("res://scripts/network_mini_game_inputs.gd")
var error := ""
var _source: Preparation
var _context: Preparation
var _preview: Node
var _provider: Callable
var _current_provider: Callable
var _checkpoint := {}
var _descriptor := {}
var _consumed := false


func prepare(source: Preparation, provider: Callable, seed: String, current_provider := Callable()) -> bool:
	if _consumed or not error.is_empty() or not _descriptor.is_empty():
		return false
	if source == null or not provider.is_valid() or not Config.hex_string(seed, 16):
		return _fail("invalid_replay_preparation")
	var saved: Dictionary = provider.call()
	if saved.get("domain") != "restored_replay_checkpoint" or saved.get("held") != true:
		return _fail("replay_preparation_before_checkpoint")
	var state: Dictionary = saved.campaign
	var inputs: Dictionary = saved.intent.script_inputs
	var settings: Dictionary = state.settings
	if (
		source.configuration().get("episode") != settings.episode
		or source.configuration().get("level_file") != state.source_level_file
		or not source.verify_current()
	):
		return _fail("invalid_replay_source")
	var old: Node = source.get("_preview")
	if not is_instance_valid(old):
		return _fail("missing_replay_source_native")
	var before: String = old.network_diagnostic_digest()
	var galaga: bool = saved.intent.script.mini_game.modes[1] == 1
	var profile := {
		"format_version": 1,
		"entry": saved.intent.digest,
		"galaga": galaga,
		"input_delay": settings.input_delay,
		"dedicated_special": settings.dedicated_special and not galaga,
		"primary": 1,
		"companion": 2 if galaga else 0,
		"ending": 1,
		"held": true
	}
	profile["digest"] = Data.digest(profile)
	if not Inputs.valid(profile) or not Config.hex_string(before, 64):
		return _fail("invalid_replay_profile")
	var request := {
		"episode": inputs.episode,
		"section": inputs.section,
		"initial_difficulty": inputs.initial_difficulty,
		"difficulty": settings.difficulty,
		"ship": inputs.ship,
		"all_players_alive": inputs.all_players_alive,
		"cube_max": inputs.cube_max,
		"seed": seed,
		"processor_type": settings.processor_type,
		"explosion_style": settings.explosion_style,
		"hitstop": settings.hitstop,
		"particles": settings.particles,
		"screenshake": settings.screenshake
	}
	_source = source
	_provider = provider
	_current_provider = current_provider if current_provider.is_valid() else provider
	_checkpoint = saved.duplicate(true)
	_context = Preparation.new()
	if not _context.capture(source.get("_data_dir"), source.get("_dirs"), source.get("_enabled"), settings.episode):
		return _fail(_context.error)
	if _context.identity() != source.identity():
		return _fail("replay_content_identity_changed")
	_preview = ClassDB.instantiate("TyrianSim")
	if (
		not _context.get("_content").attach(_preview)
		or not _preview.prepare_network_mini_game(source.get("_data_dir"), request, saved.intent.script)
	):
		return _fail("replay_native_preparation_failed")
	_descriptor = {
		"domain": "restored_replay_preparation",
		"checkpoint": saved.digest,
		"agreement": saved.agreement.duplicate(true),
		"profile": profile,
		"request": request,
		"script": saved.intent.script.duplicate(true),
		"identity": _context.identity(),
		"source_configuration": LevelConfig.digest(source.configuration()),
		"source_diagnostic": before,
		"diagnostic": _preview.network_diagnostic_digest(),
		"held": true
	}
	_descriptor["digest"] = Data.digest(_descriptor)
	return verify()


func descriptor() -> Dictionary:
	return _descriptor.duplicate(true) if error.is_empty() else {}


func current() -> bool:
	if _consumed or not error.is_empty() or _descriptor.is_empty():
		return false
	var expected := _checkpoint.duplicate(true)
	if not _current_provider.is_valid():
		return _fail("replay_checkpoint_changed")
	var checkpoint: Dictionary = _current_provider.call()
	if _descriptor.is_empty() or _source == null or _context == null or checkpoint != expected:
		return _fail("replay_checkpoint_changed")
	if (
		_source.identity() != _descriptor.identity
		or _context.identity() != _descriptor.identity
		or LevelConfig.digest(_source.configuration()) != _descriptor.source_configuration
	):
		return _fail("replay_source_changed")
	var old: Node = _source.get("_preview")
	if not is_instance_valid(old) or old.network_diagnostic_digest() != _descriptor.source_diagnostic:
		return _fail("replay_source_changed")
	if (
		not is_instance_valid(_preview)
		or _preview.tick() != 0
		or _preview.network_diagnostic_digest() != _descriptor.diagnostic
		or not Config.hex_string(_descriptor.diagnostic, 64)
	):
		return _fail("replay_target_changed")
	return true


func verify() -> bool:
	if not current():
		return false
	var expected := _checkpoint.duplicate(true)
	if not _provider.is_valid():
		return _fail("replay_checkpoint_changed")
	var checkpoint: Dictionary = _provider.call()
	if _descriptor.is_empty() or _source == null or _context == null or checkpoint != expected:
		return _fail("replay_checkpoint_changed")
	if not _source.verify_current() or not _context.verify_current():
		return _fail("replay_content_changed")
	return current()


## Caller must own the completed handoff; this method alone grants no flight.
func consume(expected: Dictionary) -> bool:
	if _consumed or expected != _descriptor or not verify():
		return false
	_consumed = true
	_source = null
	_provider = Callable()
	_current_provider = Callable()
	return true


func clear() -> void:
	_release()
	_source = null
	_provider = Callable()
	_current_provider = Callable()
	_checkpoint.clear()
	_descriptor.clear()
	error = ""
	_consumed = false


func _notification(what: int) -> void:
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

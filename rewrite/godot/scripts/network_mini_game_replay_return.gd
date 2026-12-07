## Local replay terminal/return policy only. No peer, flight or restore authority.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const Terminal := preload("res://scripts/network_mini_game_result.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Wire := preload("res://scripts/network_protocol.gd")
var error := ""
var _campaign: RefCounted
var _provider: Callable
var _native: WeakRef
var _checkpoint := {}
var _descriptor := {}


func _init(data_dir: String) -> void:
	if ClassDB.class_exists("TyrianCampaign"):
		_campaign = ClassDB.instantiate("TyrianCampaign")
		_campaign.load(data_dir)


func capture(provider: Callable, native: Node, presented_tick: int, abandoned := false) -> bool:
	if not error.is_empty():
		return false
	if _campaign == null or not provider.is_valid() or not is_instance_valid(native):
		return _fail("invalid_replay_return_context")
	var saved: Dictionary = provider.call()
	if saved.get("domain") != "restored_replay_checkpoint" or saved.get("held") != true or not _sealed(saved):
		return _fail("invalid_replay_return_checkpoint")
	if not is_instance_valid(native):
		return _fail("invalid_replay_return_context")
	if (
		not Config.integer(presented_tick, 1, Wire.MAX_TICK)
		or not native.level_ended()
		or native.tick() != presented_tick
	):
		return _fail("replay_terminal_not_final")
	var before: String = native.network_diagnostic_digest()
	var stats: Dictionary = native.level_stats().duplicate(true)
	stats["cash"] = native.player_dict(0).get("cash")
	stats["cash2"] = native.player_dict(1).get("cash")
	stats["carry"] = native.campaign_carry()
	if not Config.hex_string(before, 64) or not Terminal._valid_stats(stats):
		return _fail("invalid_replay_terminal_stats")
	if native.tick() != presented_tick or native.network_diagnostic_digest() != before:
		return _fail("replay_terminal_read_changed_native")
	if stats.all_players_alive != stats.any_player_alive or stats.bonus_level:
		return _fail("unsupported_replay_exit")
	var state: Dictionary = saved.campaign
	var entry: Dictionary = saved.intent
	var returning: bool = abandoned or not stats.any_player_alive
	if (
		not returning
		and (state.settings.episode != 4 or entry.selection.section != 40 or entry.script.mini_game.modes[1] != 0)
	):
		return _fail("unsupported_replay_completion")
	var inputs: Dictionary = state.script_inputs.duplicate(true)
	inputs.section = state.script.section if returning else entry.script.next_level
	inputs.all_players_alive = true if abandoned else stats.all_players_alive
	inputs.cube_max = state.script_inputs.cube_max if returning else stats.cube_max
	var script: Dictionary = _campaign.run_script(
		inputs.episode,
		inputs.section,
		inputs.initial_difficulty,
		inputs.ship,
		inputs.all_players_alive,
		inputs.cube_max,
		inputs.two_player_or_action,
		inputs.timed
	)
	if script.get("stop") not in ["shop", "level", "episode_end"] or script.has("mini_game"):
		return _fail("unsupported_replay_return_stop")
	var terminal := {
		"domain": "restored_replay_terminal",
		"checkpoint": saved.digest,
		"entry": entry.digest,
		"tick": presented_tick,
		"core": before,
		"stats": stats,
		"abandoned": abandoned
	}
	terminal["digest"] = Data.digest(terminal)
	var debrief := {} if returning else stats.duplicate(true)
	if not returning:
		debrief["level_name"] = entry.script.get("level_name", "")
	var descriptor := {
		"domain": "restored_replay_return",
		"checkpoint": saved.digest,
		"terminal": terminal,
		"campaign": state.duplicate(true),
		"kind": "return_to_checkpoint" if returning else "next_section_with_checkpoint",
		"script_inputs": inputs,
		"script": script,
		"show_statistics": not returning,
		"debrief": debrief,
		"held": true
	}
	descriptor["digest"] = Data.digest(descriptor)
	if provider.call() != saved or native.tick() != presented_tick or native.network_diagnostic_digest() != before:
		return _fail("replay_return_source_changed")
	if not _descriptor.is_empty() and (_native.get_ref() != native or descriptor != _descriptor):
		return _fail("conflicting_replay_return")
	_provider = provider
	_native = weakref(native)
	_checkpoint = saved.duplicate(true)
	_descriptor = descriptor
	return true


func descriptor() -> Dictionary:
	if not error.is_empty() or _descriptor.is_empty():
		return {}
	var expected := _checkpoint.duplicate(true)
	if not _provider.is_valid() or _provider.call() != expected:
		_fail("replay_return_checkpoint_changed")
		return {}
	if _descriptor.is_empty() or _native == null:
		return {}
	var native: Node = _native.get_ref()
	if (
		not is_instance_valid(native)
		or not native.level_ended()
		or native.tick() != _descriptor.terminal.tick
		or native.network_diagnostic_digest() != _descriptor.terminal.core
	):
		_fail("replay_return_native_changed")
		return {}
	return _descriptor.duplicate(true)


static func _sealed(value: Dictionary) -> bool:
	var body := value.duplicate(true)
	var digest: Variant = body.get("digest")
	body.erase("digest")
	return Config.hex_string(digest, 64) and Data.digest(body) == digest


func _fail(reason: String) -> bool:
	error = reason
	_descriptor.clear()
	_checkpoint.clear()
	_provider = Callable()
	_native = null
	return false

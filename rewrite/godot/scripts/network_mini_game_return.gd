## Owned return route from a compared checkpoint policy. No load or apply.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const Rules := preload("res://scripts/network_initial_configuration.gd")
const Restore := preload("res://scripts/network_mini_game_restore.gd")
const Checkpoint := preload("res://scripts/network_campaign_checkpoint.gd")
const Entry := preload("res://scripts/network_mini_game_entry.gd")
const Terminal := preload("res://scripts/network_mini_game_result.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _rules: RefCounted
var _descriptor := {}


func _init(data_dir: String) -> void:
	_rules = Rules.new(data_dir)


func capture(
	checkpoint: Checkpoint,
	entry: Entry,
	result: Terminal,
	comparison: Dictionary,
	terminal_receipt: Dictionary,
	handoff: String
) -> bool:
	if not error.is_empty():
		return false
	if checkpoint == null or entry == null or result == null or not Config.hex_string(handoff, 64):
		return _fail("invalid_mini_game_return_owners")
	var terminal := result.record()
	var policy := Restore.new()
	if terminal.is_empty() or not policy.capture(checkpoint, entry, result, terminal.get("digest", "")):
		return _fail("invalid_mini_game_return_policy")
	var held := policy.descriptor()
	if not _valid_comparison(comparison, terminal_receipt, held, handoff):
		return _fail("invalid_mini_game_return_comparison")
	var saved := checkpoint.descriptor()
	var returning: bool = held.kind == "return_to_checkpoint"
	var inputs := {
		"episode": saved.episode,
		"section": held.target_section,
		"initial_difficulty": saved.initial_difficulty,
		"ship": saved.stats.loadout[0],
		"all_players_alive": true if terminal.abandoned else terminal.stats.all_players_alive,
		"cube_max": saved.stats.cube_max if returning else terminal.stats.cube_max,
		"two_player_or_action": true,
		"timed": 0
	}
	var campaign: RefCounted = _rules.get("_campaign")
	if campaign == null:
		return _fail("mini_game_return_campaign_unavailable")
	var script: Dictionary = campaign.run_script(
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
		return _fail("unsupported_mini_game_return_stop")
	var debrief: Dictionary = held.debrief.duplicate(true)
	if held.show_statistics:
		debrief["level_name"] = entry.descriptor().script.get("level_name", "")
	var descriptor := {
		"format_version": 1,
		"comparison": comparison.duplicate(true),
		"policy": held,
		"script_inputs": inputs,
		"script": script.duplicate(true),
		"restore": held.restore.duplicate(true),
		"debrief": debrief,
		"show_statistics": held.show_statistics,
		"held": true
	}
	descriptor["digest"] = Data.digest(descriptor)
	if descriptor.digest.is_empty():
		return _fail("unhashable_mini_game_return")
	if not _descriptor.is_empty() and _descriptor != descriptor:
		return _fail("conflicting_mini_game_return")
	_descriptor = descriptor
	return true


static func _sealed(value: Dictionary) -> bool:
	var body := value.duplicate(true)
	var digest: Variant = body.get("digest")
	body.erase("digest")
	return Config.hex_string(digest, 64) and Data.digest(body) == digest


static func _valid_comparison(
	comparison: Dictionary, terminal: Dictionary, policy: Dictionary, handoff: String
) -> bool:
	if comparison.size() != 8 or terminal.size() != 7 or not _sealed(comparison) or not _sealed(terminal):
		return false
	if (
		comparison.get("held") != true
		or comparison.get("decision") != 1
		or not Config.hex_string(comparison.get("session"), 32)
		or not Config.integer(comparison.get("epoch"), 1, 0xffffffff)
		or not Config.integer(terminal.get("epoch"), 1, 0xffffffff)
		or terminal.epoch >= comparison.epoch
		or terminal.get("stage") != 3
		or terminal.get("session") != comparison.session
		or terminal.get("identity") != policy.result
		or terminal.get("parent") != policy.entry
		or comparison.get("diagnostic") != policy.result
		or comparison.get("tick") != policy.terminal.tick
		or terminal.get("tick") != comparison.tick
	):
		return false
	var candidate := {"restore": policy, "terminal": terminal, "handoff": handoff, "epoch": comparison.epoch}
	return comparison.get("manifest") == Data.digest(candidate)


func descriptor() -> Dictionary:
	return _descriptor.duplicate(true) if error.is_empty() else {}


func _fail(reason: String) -> bool:
	error = reason
	_descriptor.clear()
	return false

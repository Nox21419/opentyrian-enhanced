## Approved checkpoint restore policy as held data; never applies restoration.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const Checkpoint := preload("res://scripts/network_campaign_checkpoint.gd")
const Entry := preload("res://scripts/network_mini_game_entry.gd")
const Terminal := preload("res://scripts/network_mini_game_result.gd")
const StoryData := preload("res://scripts/network_story_script.gd")
var error := ""
var _descriptor := {}


func capture(checkpoint: Checkpoint, entry: Entry, result: Terminal, agreed_result: String) -> bool:
	if not error.is_empty():
		return false
	if checkpoint == null or entry == null or result == null or not Config.hex_string(agreed_result, 64):
		return _fail("invalid_mini_game_restore_context")
	var saved := checkpoint.descriptor()
	var starting := entry.descriptor()
	var terminal := result.record()
	if saved.is_empty() or starting.is_empty() or terminal.is_empty():
		return _fail("missing_mini_game_restore_evidence")
	if starting.checkpoint != saved.digest or starting.episode != saved.episode:
		return _fail("mismatched_mini_game_checkpoint")
	for field in ["source_proposal", "source_configuration", "source_result"]:
		if starting[field] != saved[field]:
			return _fail("mismatched_mini_game_source")
	if terminal.entry != starting.digest or terminal.digest != agreed_result:
		return _fail("mismatched_mini_game_terminal")
	var stats: Dictionary = terminal.stats
	if stats.all_players_alive != stats.any_player_alive or stats.bonus_level:
		return _fail("unsupported_mini_game_exit")
	var returning: bool = terminal.abandoned or not stats.any_player_alive
	if not returning and (starting.episode != 4 or starting.section != 40 or starting.script.mini_game.modes[1] != 0):
		return _fail("unsupported_mini_game_completion")
	var descriptor := {
		"format_version": 1,
		"checkpoint": saved.digest,
		"entry": starting.digest,
		"result": agreed_result,
		"kind": "return_to_checkpoint" if returning else "next_section_with_checkpoint",
		"target_section": saved.restore_section if returning else starting.script.next_level,
		"show_statistics": not returning,
		"debrief": {} if returning else stats.duplicate(true),
		"terminal": terminal.duplicate(true),
		"restore":
		{
			"episode": saved.episode,
			"initial_difficulty": saved.initial_difficulty,
			"difficulty": saved.difficulty,
			"history": saved.history.duplicate(true),
			"source_configuration": saved.configuration.duplicate(true),
			"loadout": saved.stats.loadout.duplicate(),
			"loadout2": saved.stats.loadout2.duplicate(),
			"cash": saved.cash.duplicate(),
			"carry": saved.stats.carry.duplicate()
		},
		"held": true
	}
	descriptor["digest"] = StoryData.digest(descriptor)
	if descriptor.digest.is_empty():
		return _fail("unhashable_mini_game_restore")
	if not _descriptor.is_empty() and _descriptor != descriptor:
		return _fail("conflicting_mini_game_restore")
	_descriptor = descriptor.duplicate(true)
	return true


func descriptor() -> Dictionary:
	return _descriptor.duplicate(true) if error.is_empty() else {}


func _fail(reason: String) -> bool:
	error = reason
	_descriptor.clear()
	return false

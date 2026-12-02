## Detached original mini-game entry description. Held; no loading or input rights.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const Cursor := preload("res://scripts/network_campaign_cursor.gd")
const Checkpoint := preload("res://scripts/network_campaign_checkpoint.gd")
const StoryData := preload("res://scripts/network_story_script.gd")
var error := ""
var _descriptor := {}


func capture(cursor: Cursor, checkpoint: Checkpoint, agreed_checkpoint: String, section: int) -> bool:
	if not error.is_empty():
		return false
	if cursor == null or checkpoint == null or not Config.hex_string(agreed_checkpoint, 64):
		return _fail("invalid_mini_game_context")
	var saved := checkpoint.descriptor()
	if saved.is_empty() or saved.get("digest") != agreed_checkpoint:
		return _fail("invalid_mini_game_checkpoint")
	var script := cursor.preview_shop_destination(saved.source_proposal, section)
	if not _valid_script(script, saved.initial_difficulty):
		return _fail("invalid_mini_game_destination")
	var descriptor := {
		"format_version": 1,
		"checkpoint": agreed_checkpoint,
		"source_proposal": saved.source_proposal,
		"source_configuration": saved.source_configuration,
		"source_result": saved.source_result,
		"episode": saved.episode,
		"section": section,
		"script": script.duplicate(true),
		"held": true
	}
	descriptor["digest"] = StoryData.digest(descriptor)
	if descriptor.digest.is_empty():
		return _fail("unhashable_mini_game_entry")
	if not _descriptor.is_empty() and _descriptor != descriptor:
		return _fail("conflicting_mini_game_entry")
	_descriptor = descriptor.duplicate(true)
	return true


func descriptor() -> Dictionary:
	return _descriptor.duplicate(true) if error.is_empty() else {}


static func _valid_script(script: Dictionary, initial_difficulty: int) -> bool:
	if script.get("stop") != "level" or not Config.integer(script.get("lvl_file_num"), 1, 65535):
		return false
	if not Config.integer(script.get("next_level"), 1, 65535):
		return false
	for field in ["bonus", "normal_bonus", "autosave"]:
		if not script.get(field) is bool or script[field]:
			return false
	var mini: Variant = script.get("mini_game")
	if (
		not mini is Dictionary
		or mini.size() != 4
		or not Config.integer(mini.get("initial_difficulty"), 1, 8)
		or mini.initial_difficulty != initial_difficulty
	):
		return false
	var modes: Variant = mini.get("modes")
	if not modes is PackedInt32Array or modes.size() != 10 or modes[1] not in [0, 1]:
		return false
	if modes != PackedInt32Array([0, modes[1], 1, 0, 1, 0, 0, 0, 0, 0]):
		return false
	for pair in [["loadout", 11], ["loadout2", 10 if modes[1] == 1 else 0]]:
		var equipment: Variant = mini.get(pair[0])
		if not equipment is PackedInt32Array or equipment.size() != pair[1]:
			return false
		for value in equipment:
			if not Config.integer(value, 0, 255):
				return false
	return mini.loadout[10] == 0 and not StoryData.digest(script).is_empty()


func _fail(reason: String) -> bool:
	error = reason
	_descriptor.clear()
	return false

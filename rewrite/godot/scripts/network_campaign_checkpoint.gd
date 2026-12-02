## Detached autosave ownership only. No disk writes, native loading or restore.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const LevelConfig := preload("res://scripts/network_level_configuration.gd")
const Cursor := preload("res://scripts/network_campaign_cursor.gd")
const Ending := preload("res://scripts/network_episode_end.gd")
const StoryData := preload("res://scripts/network_story_script.gd")
var error := ""
var _descriptor := {}


## The caller owns the cursor and supplies its independently agreed digest/history.
## A valid local hash alone grants no network agreement or activation permission.
func capture(
	cursor: Cursor, config: Dictionary, record: Dictionary, history: Dictionary, agreed_proposal: String
) -> bool:
	if not error.is_empty():
		return false
	if cursor == null or not LevelConfig.valid(config) or not Ending._history_valid(history):
		return _fail("invalid_checkpoint_context")
	if not Config.hex_string(agreed_proposal, 64):
		return _fail("invalid_checkpoint_agreement")
	var proposal := cursor.completed(record)
	if (
		proposal.is_empty()
		or proposal.get("digest") != agreed_proposal
		or proposal.source_configuration != LevelConfig.digest(config)
		or proposal.source_result != record.get("digest")
		or proposal.episode != config.episode
		or proposal.initial_difficulty != config.initial_difficulty
		or proposal.kind != "shop"
	):
		return _fail("invalid_checkpoint_source")
	var script: Dictionary = proposal.script
	if (
		script.get("stop") != "shop"
		or not script.get("autosave") is bool
		or not script.autosave
		or script.has("mini_game")
		or not Config.integer(script.get("save_level"), 1, 65535)
		or not Config.integer(script.get("section"), 1, 65535)
	):
		return _fail("invalid_checkpoint_shop")
	var descriptor := {
		"format_version": 1,
		"source_configuration": proposal.source_configuration,
		"source_result": proposal.source_result,
		"source_proposal": agreed_proposal,
		"configuration": config.duplicate(true),
		"episode": config.episode,
		"initial_difficulty": config.initial_difficulty,
		"difficulty": proposal.network_difficulty,
		"restore_section": script.save_level,
		"history": history.duplicate(true),
		"stats": record.stats.duplicate(true),
		"cash": [Cursor.unsigned_cash(record.stats.cash), Cursor.unsigned_cash(record.stats.cash2)],
		"script": script.duplicate(true),
		"applied": false
	}
	descriptor["digest"] = StoryData.digest(descriptor)
	if descriptor.digest.is_empty():
		return _fail("unhashable_checkpoint")
	if not _descriptor.is_empty() and _descriptor != descriptor:
		return _fail("conflicting_checkpoint")
	_descriptor = descriptor.duplicate(true)
	return true


func descriptor() -> Dictionary:
	return _descriptor.duplicate(true) if error.is_empty() else {}


func _fail(reason: String) -> bool:
	error = reason
	_descriptor.clear()
	return false

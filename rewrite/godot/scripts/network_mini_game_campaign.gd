## Exact saved campaign values for an owned return route; no native/scene writes.
extends RefCounted

const Route := preload("res://scripts/network_mini_game_return.gd")
const Checkpoint := preload("res://scripts/network_campaign_checkpoint.gd")
const LevelConfig := preload("res://scripts/network_level_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")


static func build(route: Route, checkpoint: Checkpoint) -> Dictionary:
	if route == null or checkpoint == null:
		return {}
	var owned := route.descriptor()
	var saved := checkpoint.descriptor()
	if owned.is_empty() or saved.is_empty() or owned.policy.checkpoint != saved.digest:
		return {}
	var restored: Dictionary = owned.restore
	var expected := {
		"episode": saved.episode,
		"initial_difficulty": saved.initial_difficulty,
		"difficulty": saved.difficulty,
		"history": saved.history,
		"source_configuration": saved.configuration,
		"loadout": saved.stats.loadout,
		"loadout2": saved.stats.loadout2,
		"cash": saved.cash,
		"carry": saved.stats.carry
	}
	if restored != expected:
		return {}
	var settings: Dictionary = saved.configuration.duplicate(true)
	settings.difficulty = saved.difficulty
	settings.loadout1 = Array(saved.stats.loadout.slice(0, 10))
	settings.loadout2 = Array(saved.stats.loadout2.slice(0, 10))
	settings.cash1 = saved.cash[0]
	settings.cash2 = saved.cash[1]
	if not LevelConfig.valid(settings):
		return {}
	var state := {
		"format_version": 1,
		"route": owned.digest,
		"checkpoint": saved.digest,
		"comparison": owned.comparison.digest,
		"terminal": owned.policy.result,
		"input_epoch": owned.comparison.epoch,
		"settings": settings,
		"source_level_file": settings.level_file,
		"loadout": restored.loadout.duplicate(),
		"loadout2": restored.loadout2.duplicate(),
		"cash": restored.cash.duplicate(),
		"carry": restored.carry.duplicate(),
		"history": restored.history.duplicate(true),
		"script_inputs": owned.script_inputs.duplicate(true),
		"script": owned.script.duplicate(true),
		"debrief": owned.debrief.duplicate(true),
		"applied": true,
		"route_pending": true
	}
	state["digest"] = Data.digest(state)
	return state if not state.digest.is_empty() else {}

## Read-only replay completion provenance. No peer/profile/effect authority.
extends RefCounted

const EndingOwner := preload("res://scripts/network_mini_game_replay_ending.gd")
const OriginalEnding := preload("res://scripts/network_mini_game_ending.gd")
const Route := preload("res://scripts/network_mini_game_replay_route.gd")
const Original := preload("res://scripts/network_mini_game_effects.gd")
const Ordinary := preload("res://scripts/network_episode_effects.gd")
const Config := preload("res://scripts/network_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")


static func build(
	owner: EndingOwner,
	checkpoint: Dictionary,
	application: Dictionary,
	saved: Dictionary,
	record: Dictionary,
	run: Dictionary
) -> Dictionary:
	if owner == null:
		return {}
	var plan := owner.descriptor()
	var result := build_verified_snapshot(plan, checkpoint, application, saved, record, run)
	return result if owner.descriptor() == plan else {}


## Structural derivation only. Backend must own and revalidate these snapshots.
static func build_verified_snapshot(
	plan: Dictionary,
	checkpoint: Dictionary,
	application: Dictionary,
	saved: Dictionary,
	record: Dictionary,
	run: Dictionary
) -> Dictionary:
	if (
		not Original._sealed(plan)
		or plan.get("domain") != "restored_replay_ending"
		or not plan.get("effects") is Dictionary
		or not Route._valid_application(application)
		or not Original.source_valid(saved, record)
		or not Original.run_matches(saved, record, run)
	):
		return {}
	if not saved.get("history") is Dictionary:
		return {}
	if plan.is_empty() or not _checkpoint_valid(checkpoint, plan):
		return {}
	var prior: Dictionary = application.retained.campaign
	var state: Dictionary = application.state
	var settings: Dictionary = saved.configuration.duplicate(true)
	settings.difficulty = saved.difficulty
	settings.loadout1 = Array(saved.stats.loadout.slice(0, 10))
	settings.loadout2 = Array(saved.stats.loadout2.slice(0, 10))
	settings.cash1 = saved.cash[0]
	settings.cash2 = saved.cash[1]
	if (
		prior.get("checkpoint") != saved.digest
		or prior.get("settings") != settings
		or prior.get("cash") != saved.cash
		or prior.get("loadout") != saved.stats.loadout
		or prior.get("loadout2") != saved.stats.loadout2
		or prior.get("carry") != saved.stats.carry
		or prior.get("history") != saved.history
		or prior.get("source_level_file") != saved.configuration.level_file
		or plan.get("source_application") != application.digest
		or plan.get("session") != application.screens.terminal.flight.session
		or plan.get("epoch") != application.screens.terminal.flight.epoch
		or plan.get("tick") != application.screens.terminal.route.terminal.tick
		or plan.get("source_campaign") != state.digest
		or plan.get("checkpoint") != application.retained.digest
		or plan.get("terminal") != state.terminal
		or plan.get("source_restore") != state.route
		or plan.get("episode") != saved.episode
		or plan.get("settings") != settings
		or plan.get("cash") != saved.cash
		or plan.get("carry") != saved.stats.carry
		or plan.get("history") != saved.history
		or plan.get("effects", {}).get("applied") != false
	):
		return {}
	var result := {
		"format_version": 1,
		"domain": "replay_episode_effect_inputs",
		"session": plan.session,
		"epoch": plan.epoch,
		"tick": plan.tick,
		"decision": 1,
		"ending": plan.digest,
		"presentation": checkpoint.receipt.digest,
		"application": application.digest,
		"replay_checkpoint": application.retained.digest,
		"campaign_checkpoint": saved.digest,
		"ending_checkpoint": checkpoint.digest,
		"run": run.duplicate(true)
	}
	result["digest"] = Data.digest(result)
	return result if valid(result) else {}


static func _checkpoint_valid(checkpoint: Dictionary, plan: Dictionary) -> bool:
	if (
		checkpoint.size() != 6
		or checkpoint.get("domain") != "restored_replay_ending_checkpoint"
		or not Original._sealed(checkpoint)
		or checkpoint.get("held") != true
		or checkpoint.get("ending") != plan
		or not checkpoint.get("presentation") is Dictionary
		or not checkpoint.get("receipt") is Dictionary
	):
		return false
	var descriptor: Dictionary = checkpoint.presentation
	var script := OriginalEnding.presentation(plan)
	return (
		not script.is_empty()
		and Data.valid(descriptor)
		and descriptor.source == plan.digest
		and descriptor.script == script
		and checkpoint.receipt == Data.receipt(descriptor, Data.final_context(script, descriptor.context))
	)


static func valid(value: Dictionary) -> bool:
	if (
		value.size() != 14
		or value.get("format_version") != 1
		or value.get("domain") != "replay_episode_effect_inputs"
		or not Config.hex_string(value.get("session"), 32)
		or not Config.integer(value.get("epoch"), 1, 0xffffffff)
		or not Config.integer(value.get("tick"), 1, 0xffffffff)
		or value.get("decision") != 1
		or not value.get("run") is Dictionary
		or not Ordinary._run_valid(value.run)
	):
		return false
	for field in [
		"ending", "presentation", "application", "replay_checkpoint", "campaign_checkpoint", "ending_checkpoint"
	]:
		if not Config.hex_string(value.get(field), 64):
			return false
	return Original._sealed(value)

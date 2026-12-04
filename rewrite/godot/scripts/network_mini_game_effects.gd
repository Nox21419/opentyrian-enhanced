## Read-only restored completion inputs. A digest grants no peer/write authority.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const LevelConfig := preload("res://scripts/network_level_configuration.gd")
const Ending := preload("res://scripts/network_mini_game_ending.gd")
const Effects := preload("res://scripts/network_episode_effects.gd")
const Data := preload("res://scripts/network_story_script.gd")


## Local owners must rebuild the ending and obtain run from the retained observer.
static func build(
	plan: Dictionary, receipt: Dictionary, saved: Dictionary, record: Dictionary, run: Dictionary
) -> Dictionary:
	if not _sealed(plan) or not source_valid(saved, record) or not Effects._run_valid(run):
		return {}
	if not plan.get("effects") is Dictionary or not plan.get("settings") is Dictionary:
		return {}
	var settings: Dictionary = saved.configuration.duplicate(true)
	settings.difficulty = saved.difficulty
	settings.loadout1 = Array(saved.stats.loadout.slice(0, 10))
	settings.loadout2 = Array(saved.stats.loadout2.slice(0, 10))
	settings.cash1 = saved.cash[0]
	settings.cash2 = saved.cash[1]
	var script := Ending.presentation(plan)
	if script.is_empty() or not Data.valid_receipt(receipt, script, plan.digest):
		return {}
	if (
		plan.get("checkpoint") != saved.digest
		or plan.get("episode") != saved.episode
		or plan.get("history") != saved.history
		or plan.get("cash") != saved.cash
		or plan.get("carry") != saved.stats.carry
		or plan.settings != settings
		or plan.get("effects", {}).get("applied") != false
		or not run_matches(saved, record, run)
	):
		return {}
	var descriptor := {
		"format_version": 1,
		"domain": "restored_episode_effect_inputs",
		"session": plan.session,
		"epoch": plan.epoch,
		"tick": plan.tick,
		"decision": 1,
		"ending": plan.digest,
		"presentation": receipt.digest,
		"checkpoint": saved.digest,
		"run": run.duplicate(true)
	}
	descriptor["digest"] = Data.digest(descriptor)
	return descriptor if valid(descriptor) else {}


static func source_valid(saved: Dictionary, record: Dictionary) -> bool:
	return (
		_sealed(saved)
		and _sealed(record)
		and saved.get("configuration") is Dictionary
		and LevelConfig.valid(saved.configuration)
		and saved.get("source_configuration") == LevelConfig.digest(saved.configuration)
		and saved.get("source_configuration") == record.get("config")
		and saved.get("source_result") == record.digest
		and saved.get("stats") is Dictionary
		and saved.stats == record.get("stats")
		and saved.stats.get("loadout") is PackedInt32Array
		and saved.stats.get("loadout2") is PackedInt32Array
		and saved.stats.get("carry") is PackedInt32Array
		and Config.integer(saved.get("difficulty"), 1, 10)
		and saved.get("cash") is Array
		and saved.cash.size() == 2
		and Config.hex_string(saved.cash[0], 16)
		and Config.hex_string(saved.cash[1], 16)
		and saved.get("episode") == saved.configuration.episode
	)


static func run_matches(saved: Dictionary, record: Dictionary, run: Dictionary) -> bool:
	return (
		Effects._run_valid(run)
		and run.source_result == record.get("digest")
		and run.source_configuration == record.get("config")
		and run.core == record.get("core")
		and run.tick == record.get("tick")
		and run.finished_episode == saved.get("episode")
		and run.mutators == saved.get("configuration", {}).get("mutators")
	)


## Structural validation only; source lineage still requires build/local owners.
static func valid(value: Dictionary) -> bool:
	if (
		value.size() != 11
		or value.get("format_version") != 1
		or value.get("domain") != "restored_episode_effect_inputs"
		or not Config.hex_string(value.get("session"), 32)
		or not Config.integer(value.get("epoch"), 1, 0xffffffff)
		or not Config.integer(value.get("tick"), 1, 0xffffffff)
		or value.get("decision") != 1
		or not value.get("run") is Dictionary
		or not Effects._run_valid(value.run)
	):
		return false
	for field in ["ending", "presentation", "checkpoint"]:
		if not Config.hex_string(value.get(field), 64):
			return false
	return _sealed(value)


static func _sealed(value: Dictionary) -> bool:
	var body := value.duplicate(true)
	var digest: Variant = body.get("digest")
	body.erase("digest")
	return Config.hex_string(digest, 64) and Data.digest(body) == digest

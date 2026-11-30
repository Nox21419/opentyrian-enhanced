## Immutable episode-effect inputs; neither persistence nor observation itself.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const Ending := preload("res://scripts/network_episode_end.gd")
const Data := preload("res://scripts/network_story_script.gd")


static func build(
	config: Dictionary,
	record: Dictionary,
	proposal: Dictionary,
	history: Dictionary,
	session: String,
	epoch: int,
	run: Dictionary
) -> Dictionary:
	var ending := Ending.build(config, record, proposal, history)
	if ending.is_empty() or not _run_valid(run):
		return {}
	if (
		run.source_result != record.digest
		or run.source_configuration != record.config
		or run.tick != record.tick
		or run.core != record.core
		or run.finished_episode != config.episode
		or run.mutators != config.mutators
	):
		return {}
	var result := {
		"format_version": 1,
		"session": session,
		"epoch": epoch,
		"tick": record.tick,
		"decision": proposal.sequence,
		"ending": ending.digest,
		"run": run.duplicate(true)
	}
	result["digest"] = Data.digest(result)
	return result if valid(result) else {}


static func valid(value: Dictionary) -> bool:
	if (
		value.size() != 8
		or value.get("format_version") != 1
		or not Config.hex_string(value.get("session"), 32)
		or not Config.integer(value.get("epoch"), 1, 0xffffffff)
		or not Config.integer(value.get("tick"), 1, 0xffffffff)
		or not Config.integer(value.get("decision"), 1, 2)
		or not Config.hex_string(value.get("ending"), 64)
		or not value.get("run") is Dictionary
		or not _run_valid(value.run)
		or value.run.tick != value.tick
		or not Config.hex_string(value.get("digest"), 64)
	):
		return false
	var body := value.duplicate(true)
	body.erase("digest")
	return Data.digest(body) == value.digest


static func _run_valid(run: Dictionary) -> bool:
	if run.size() != 10:
		return false
	for field in ["core", "source_result", "source_configuration"]:
		if not Config.hex_string(run.get(field), 64):
			return false
	return (
		Config.integer(run.get("finished_episode"), 1, 5)
		and run.get("started_episode") == run.finished_episode
		and Config.integer(run.get("started_episode"), 1, 5)
		and Config.integer(run.get("mutators"), 0, 255)
		and Config.integer(run.get("deaths"), 0, 0xffffffff)
		and Config.integer(run.get("completed_levels"), 1, 0xffffffff)
		and Config.integer(run.get("tick"), 1, 0xffffffff)
		and run.get("had_mutator") is bool
		and run.had_mutator == (run.mutators != 0)
	)

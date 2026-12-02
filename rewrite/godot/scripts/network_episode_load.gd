## Detached load intent. Caller independently owns plan, entry, choice and request.
## A sealed manifest is data, never transport/native adoption authorization.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Ending := preload("res://scripts/network_episode_end.gd")
const Shop := preload("res://scripts/network_episode_shop.gd")
const NextEpisode := preload("res://scripts/network_next_episode.gd")
const Next := preload("res://scripts/network_next_level.gd")


static func build(
	plan: Dictionary,
	entry: Dictionary,
	choice: Dictionary,
	request: Dictionary,
	history: Dictionary,
	record: Dictionary
) -> Dictionary:
	if not Ending._history_valid(history) or not Shop._sealed(plan) or not Shop._sealed(entry):
		return {}
	if plan.get("previous_history") != history or not Ending._history_valid(plan.get("history", {})):
		return {}
	if plan.history.initial_episode != history.initial_episode or (history.repeated and not plan.history.repeated):
		return {}
	if not Next.valid_request(request) or entry.get("source") != plan.digest:
		return {}
	if entry.get("history") != plan.history or entry.get("settings") != plan.get("settings"):
		return {}
	if entry.get("carry") != plan.get("carry") or entry.get("script") != plan.get("entry"):
		return {}
	if not Shop._sealed(record) or record.get("digest") != plan.get("source_result"):
		return {}
	if record.get("config") != plan.get("source_configuration") or not record.get("core") is String:
		return {}
	if not Config.hex_string(record.core, 64):
		return {}
	var settings: Dictionary = request.configuration.duplicate(true)
	settings.erase("level_file")
	if settings != plan.settings or request.carry != plan.carry:
		return {}
	var source: String = plan.digest
	if entry.get("stage") == "level":
		if (
			not choice.is_empty()
			or entry.get("request") != request
			or NextEpisode.level_request(plan, request.get("story_receipts", {})) != request
		):
			return {}
	elif entry.get("stage") == "shop":
		if not Shop._sealed(choice) or choice.get("source_plan") != plan.digest:
			return {}
		if choice.get("history") != plan.history or choice.get("settings") != plan.settings:
			return {}
		if choice.get("carry") != plan.carry:
			return {}
		var receipt: Dictionary = request.get("story_receipts", {}).get("script", {})
		if Shop.level_request(choice, entry, receipt) != request:
			return {}
		source = choice.digest
	else:
		return {}
	if (
		request.source_configuration != plan.get("source_configuration")
		or request.source_result != plan.get("source_result")
	):
		return {}
	if request.source_proposal != source or request.sequence != plan.get("sequence"):
		return {}
	var manifest := {
		"format_version": 1,
		"source_configuration": request.source_configuration,
		"source_result": request.source_result,
		"source_core": record.core,
		"source_plan": plan.digest,
		"source_entry": entry.digest,
		"source_choice": choice.get("digest", ""),
		"request": request.duplicate(true),
		"previous_history": history.duplicate(true),
		"history": plan.history.duplicate(true),
		"reset_episode_observer": true
	}
	manifest["digest"] = Data.digest(manifest)
	return manifest if not manifest.digest.is_empty() else {}


## Shape/integrity only. Does not independently validate earned source ownership.
static func valid_manifest(value: Dictionary) -> bool:
	var fields := [
		"format_version",
		"source_configuration",
		"source_result",
		"source_core",
		"source_plan",
		"source_entry",
		"source_choice",
		"request",
		"previous_history",
		"history",
		"reset_episode_observer",
		"digest"
	]
	if value.size() != fields.size():
		return false
	for field in fields:
		if not value.has(field):
			return false
	if (
		not value.format_version is int
		or value.format_version != 1
		or not value.reset_episode_observer is bool
		or value.reset_episode_observer != true
	):
		return false
	for field in ["source_configuration", "source_result", "source_core", "source_plan", "source_entry", "digest"]:
		if not Config.hex_string(value[field], 64):
			return false
	if value.source_choice != "" and not Config.hex_string(value.source_choice, 64):
		return false
	if not value.request is Dictionary or not Next.valid_request(value.request):
		return false
	for field in ["previous_history", "history"]:
		if not value[field] is Dictionary or not Ending._history_valid(value[field]):
			return false
	if (
		value.history.initial_episode != value.previous_history.initial_episode
		or (value.previous_history.repeated and not value.history.repeated)
	):
		return false
	if (
		value.request.source_configuration != value.source_configuration
		or value.request.source_result != value.source_result
	):
		return false
	var source: String = value.source_choice if value.source_choice != "" else value.source_plan
	return value.request.source_proposal == source and Shop._sealed(value)

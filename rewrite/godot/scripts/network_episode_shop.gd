## Original Arcade Start preview only. Caller owns plan/entry/result agreement.
## No RNG, purchases, Game/native mutation, transport or adoption permission.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Next := preload("res://scripts/network_next_level.gd")
const Entry := preload("res://scripts/network_episode_entry.gd")
var _campaign: RefCounted


func _init(data_dir: String, campaign: RefCounted = null) -> void:
	_campaign = campaign
	if _campaign == null and ClassDB.class_exists("TyrianCampaign"):
		_campaign = ClassDB.instantiate("TyrianCampaign")
		_campaign.load(data_dir)


func build(plan: Dictionary, route: Dictionary, record: Dictionary) -> Dictionary:
	if _campaign == null or not _sources_valid(plan, route, record):
		return {}
	var map: Variant = plan.entry.get("map", PackedInt32Array())
	if not map is PackedInt32Array or map.size() % 2 != 0:
		return {}
	var section := 0
	if map.is_empty():
		if not Config.integer(plan.entry.get("section"), 1, 65534):
			return {}
		section = plan.entry.section + 1
	else:
		for index in range(1, map.size(), 2):
			if not Config.integer(map[index], 1, 65535):
				return {}
		section = map[-1]
	var script: Dictionary = (
		_campaign
		. run_script(
			plan.settings.episode,
			section,
			plan.settings.initial_difficulty,
			plan.settings.loadout1[0],
			record.stats.all_players_alive,
			record.stats.cube_max,
			true,
			0
		)
		. duplicate(true)
	)
	if script.get("stop") not in ["level", "shop", "episode_end", "title", "eof"]:
		return {}
	var choice := {
		"format_version": 1,
		"action": "arcade_start",
		"source_plan": plan.digest,
		"source_entry": route.digest,
		"source_configuration": record.config,
		"source_result": record.digest,
		"ending": plan.ending,
		"reward": plan.reward,
		"sequence": plan.sequence,
		"section": section,
		"settings": plan.settings.duplicate(true),
		"carry": plan.carry.duplicate(),
		"history": plan.history.duplicate(true),
		"entry": plan.entry.duplicate(true),
		"script": script,
		"kind": script.stop
	}
	choice["digest"] = Data.digest(choice)
	return choice if not choice.digest.is_empty() else {}


func valid(choice: Dictionary, plan: Dictionary, route: Dictionary, record: Dictionary) -> bool:
	var expected := build(plan, route, record)
	return not expected.is_empty() and choice == expected


static func _sealed(value: Dictionary) -> bool:
	var body := value.duplicate(true)
	body.erase("digest")
	return Config.hex_string(value.get("digest"), 64) and Data.digest(body) == value.digest


static func _sources_valid(plan: Dictionary, route: Dictionary, record: Dictionary) -> bool:
	if not _sealed(plan) or not _sealed(route) or not _sealed(record):
		return false
	if route.get("stage") != "shop" or route.get("kind") != "shop" or plan.get("kind") != "shop":
		return false
	if route.get("source") != plan.digest or route.get("script") != plan.get("entry"):
		return false
	if (
		route.get("settings") != plan.get("settings")
		or route.get("carry") != plan.get("carry")
		or route.get("history") != plan.get("history")
	):
		return false
	if (
		record.size() != 5
		or plan.get("source_result") != record.digest
		or plan.get("source_configuration") != record.get("config")
	):
		return false
	if (
		not record.get("stats") is Dictionary
		or not record.stats.get("all_players_alive") is bool
		or not Config.integer(record.stats.get("cube_max"), 0, 255)
	):
		return false
	if (
		not plan.get("settings") is Dictionary
		or not plan.get("entry") is Dictionary
		or not route.get("request") is Dictionary
		or not route.request.is_empty()
	):
		return false
	if (
		not Config.integer(plan.get("sequence"), 1, 2)
		or not Data.valid_script(plan.entry)
		or not Entry._music_accounted(plan.entry)
	):
		return false
	if (
		not Config.hex_string(plan.get("ending"), 64)
		or not Config.hex_string(plan.get("reward"), 64)
		or not plan.get("carry") is PackedInt32Array
		or plan.carry.size() != 7
		or not plan.get("history") is Dictionary
	):
		return false
	if not _entry_accounted(route, plan.entry, plan.digest):
		return false
	# Reuse the maintained level-settings grammar without choosing a level.
	var settings: Dictionary = plan.settings.duplicate(true)
	settings["level_file"] = 1
	return Next.valid_configuration(settings) and plan.entry.stop == "shop"


static func _entry_accounted(route: Dictionary, script: Dictionary, source: String) -> bool:
	if script.screens.is_empty():
		return route.get("story_receipt") == {} and route.get("story") == {}
	var descriptor: Variant = route.get("story")
	return (
		descriptor is Dictionary
		and Data.valid(descriptor)
		and descriptor.source == source
		and descriptor.script == script
		and route.get("story_receipt") == Data.receipt(descriptor, Data.final_context(script, descriptor.context))
	)


## Data projection only. Independently agree/validate choice before any loading.
static func level_request(choice: Dictionary, route: Dictionary, story_receipt: Dictionary = {}) -> Dictionary:
	if (
		not _sealed(choice)
		or not _sealed(route)
		or choice.get("kind") != "level"
		or choice.get("source_entry") != route.digest
	):
		return {}
	if (
		choice.get("source_plan") != route.get("source")
		or choice.get("entry") != route.get("script")
		or route.get("stage") != "shop"
	):
		return {}
	if (
		choice.get("format_version") != 1
		or choice.get("action") != "arcade_start"
		or not choice.get("entry") is Dictionary
		or not choice.get("settings") is Dictionary
	):
		return {}
	if not Data.valid_script(choice.entry):
		return {}
	var script: Variant = choice.get("script")
	if not script is Dictionary or not Data.valid_script(script) or not Entry._music_accounted(script):
		return {}
	if script.has("map") and (not script.map is PackedInt32Array or not script.map.is_empty()):
		return {}
	var settings: Dictionary = choice.get("settings", {}).duplicate(true)
	settings["level_file"] = script.get("lvl_file_num")
	var receipts := {}
	if not choice.entry.screens.is_empty():
		if not _entry_accounted(route, choice.entry, choice.source_plan):
			return {}
		receipts["entry"] = route.story_receipt.duplicate(true)
	if not story_receipt.is_empty():
		receipts["script"] = story_receipt.duplicate(true)
	var request := {
		"configuration": settings,
		"carry": choice.get("carry"),
		"bonus_level": script.get("bonus", false) or script.get("normal_bonus", false),
		"source_configuration": choice.get("source_configuration"),
		"source_result": choice.get("source_result"),
		"source_proposal": choice.digest,
		"parent": choice.source_plan,
		"sequence": choice.get("sequence"),
		"script": script.duplicate(true),
		"entry": choice.entry.duplicate(true)
	}
	if not receipts.is_empty():
		request["story_receipts"] = receipts
	request["digest"] = Data.digest(request)
	return request if Next.valid_request(request) else {}

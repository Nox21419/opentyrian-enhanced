## Restored load intent only. Local ownership must be independently revalidated.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const LevelConfig := preload("res://scripts/network_level_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Shop := preload("res://scripts/network_episode_shop.gd")
const MusicEntry := preload("res://scripts/network_episode_entry.gd")
const Entry := preload("res://scripts/network_mini_game_episode_entry.gd")
const After := preload("res://scripts/network_mini_game_episode_after_shop.gd")
const Reward := preload("res://scripts/network_mini_game_reward.gd")
const Announcement := preload("res://scripts/network_episode_announcement.gd")
const Next := preload("res://scripts/network_next_level.gd")
const Ending := preload("res://scripts/network_episode_end.gd")
const Startup := preload("res://scripts/network_startup_protocol.gd")
const FIELDS := [
	"domain",
	"source_identity",
	"source_configuration",
	"prerequisite",
	"source_campaign",
	"source_plan",
	"source_entry",
	"source_choice",
	"source_after",
	"request",
	"previous_history",
	"history",
	"reset_episode_observer",
	"digest"
]


static func build(
	source: Dictionary,
	reward: Dictionary,
	plan: Dictionary,
	entry: Dictionary,
	choice: Dictionary,
	after: Dictionary,
	anchor: Dictionary,
	context := {}
) -> Dictionary:
	if (
		not Reward.valid(reward, source)
		or not Shop._sealed(plan)
		or plan.get("domain") != "restored_next_episode"
		or plan.get("reward") != reward.digest
		or plan.get("prerequisite") != source.digest
		or plan.get("source_campaign") != source.campaign.digest
		or plan.get("ending") != source.ending.digest
	):
		return {}
	var expected_settings: Dictionary = source.campaign.settings.duplicate(true)
	expected_settings.episode = reward.next_episode
	expected_settings.seed = plan.get("settings", {}).get("seed", "")
	expected_settings.loadout1 = Array(reward.loadout.slice(0, 10))
	expected_settings.loadout2 = Array(reward.loadout2.slice(0, 10))
	expected_settings.cash1 = reward.cash[0]
	expected_settings.cash2 = reward.cash[1]
	expected_settings.erase("level_file")
	var history := {
		"initial_episode": source.campaign.history.initial_episode,
		"repeated": source.campaign.history.repeated or reward.wrap
	}
	var expected_inputs := {
		"episode": reward.next_episode,
		"section": 1,
		"initial_difficulty": expected_settings.initial_difficulty,
		"ship": reward.loadout[0],
		"all_players_alive": source.campaign.script_inputs.all_players_alive,
		"cube_max": source.campaign.script_inputs.cube_max,
		"two_player_or_action": true,
		"timed": 0
	}
	if (
		plan.get("settings") != expected_settings
		or plan.get("carry") != reward.carry
		or plan.get("previous_history") != source.campaign.history
		or plan.get("history") != history
		or plan.get("script_inputs") != expected_inputs
		or plan.get("source_script_inputs") != source.campaign.script_inputs
	):
		return {}
	var descriptor := Announcement.build(plan)
	if descriptor.is_empty():
		return {}
	var announcement := Data.receipt(descriptor, Data.final_context(descriptor.script, descriptor.context))
	var story: Dictionary = entry.get("story", {})
	if not Entry.valid(
		entry, plan, announcement, entry.get("story_receipt", {}), story.get("context", {}), story.get("background", "")
	):
		return {}
	if entry.stage == "shop":
		var after_story: Dictionary = after.get("story", {})
		var expected := After.derive(
			choice,
			entry,
			after.get("story_receipt", {}),
			after_story.get("context", {}),
			after_story.get("background", "")
		)
		if (
			expected.is_empty()
			or expected != after
			or after.get("stage") != "level"
			or choice.get("reward") != reward.digest
		):
			return {}
	elif entry.stage != "level" or not choice.is_empty() or not after.is_empty():
		return {}
	return _build_intent(
		plan,
		entry,
		choice,
		after,
		reward,
		anchor,
		context,
		{
			"previous_history": source.campaign.history,
			"prerequisite": source.digest,
			"source_campaign": source.campaign.digest,
			"manifest_domain": "restored_episode_load",
			"request_domain": "restored_episode_request"
		}
	)


## Caller has independently validated source/native routes; shared data construction only.
static func _build_intent(
	plan: Dictionary,
	entry: Dictionary,
	choice: Dictionary,
	after: Dictionary,
	reward: Dictionary,
	anchor: Dictionary,
	context: Dictionary,
	metadata: Dictionary
) -> Dictionary:
	var has_shop: bool = entry.stage == "shop"
	var route: Dictionary = after if has_shop else entry
	var script_source: String = choice.digest if has_shop else plan.digest
	var parent: String = plan.digest if has_shop else ""
	var entry_script: Dictionary = entry.script.duplicate(true) if has_shop else {}
	var inputs: Dictionary = choice.script_inputs if has_shop else plan.script_inputs
	var script: Dictionary = route.script
	var settings: Dictionary = plan.settings.duplicate(true)
	settings["level_file"] = script.get("lvl_file_num")
	var receipts := {}
	if not script.screens.is_empty():
		receipts["script"] = route.story_receipt.duplicate(true)
	if not entry_script.is_empty() and not entry_script.screens.is_empty():
		receipts["entry"] = entry.story_receipt.duplicate(true)
	var presentation: Dictionary = route.get("story_receipt", {}).get(
		"context", entry.get("story_receipt", {}).get("context", context)
	)
	var request := {
		"domain": metadata.request_domain,
		"configuration": settings,
		"carry": plan.carry.duplicate(),
		"bonus_level": script.get("bonus", false) or script.get("normal_bonus", false),
		"source": script_source,
		"parent": parent,
		"script": script.duplicate(true),
		"entry": entry_script,
		"story_receipts": receipts,
		"script_inputs": inputs.duplicate(true),
		"loadout": reward.loadout.duplicate(),
		"loadout2": reward.loadout2.duplicate(),
		"cash": reward.cash.duplicate(),
		"presentation":
		{
			"warning_red": presentation.get("warning_red", false),
			"use_last_bank": presentation.get("use_last_bank", false)
		}
	}
	request["digest"] = Data.digest(request)
	var manifest := {
		"domain": metadata.manifest_domain,
		"source_identity": anchor.get("identity", {}).duplicate(true),
		"source_configuration": anchor.get("configuration", ""),
		"prerequisite": metadata.prerequisite,
		"source_campaign": metadata.source_campaign,
		"source_plan": plan.digest,
		"source_entry": entry.digest,
		"source_choice": choice.get("digest", ""),
		"source_after": after.get("digest", ""),
		"request": request,
		"previous_history": metadata.previous_history.duplicate(true),
		"history": plan.history.duplicate(true),
		"reset_episode_observer": true
	}
	manifest["digest"] = Data.digest(manifest)
	return manifest if _valid_manifest(manifest, metadata.manifest_domain, metadata.request_domain) else {}


static func valid_manifest(value: Dictionary) -> bool:
	return _valid_manifest(value, "restored_episode_load", "restored_episode_request")


static func _valid_manifest(value: Dictionary, manifest_domain: String, request_domain: String) -> bool:
	if (
		value.size() != FIELDS.size()
		or value.get("domain") != manifest_domain
		or value.get("reset_episode_observer") != true
	):
		return false
	for field in FIELDS:
		if not value.has(field):
			return false
	for field in ["source_configuration", "prerequisite", "source_campaign", "source_plan", "source_entry"]:
		if not Config.hex_string(value[field], 64):
			return false
	if not Startup.valid_identity(value.source_identity) or not Shop._sealed(value):
		return false
	if (
		not value.source_choice is String
		or not value.source_after is String
		or (value.source_choice.is_empty() != value.source_after.is_empty())
	):
		return false
	if (
		not value.source_choice.is_empty()
		and (not Config.hex_string(value.source_choice, 64) or not Config.hex_string(value.source_after, 64))
	):
		return false
	for field in ["previous_history", "history"]:
		if not value[field] is Dictionary or not Ending._history_valid(value[field]):
			return false
	if (
		value.history.initial_episode != value.previous_history.initial_episode
		or (value.previous_history.repeated and not value.history.repeated)
	):
		return false
	if not _valid_request(value.get("request"), request_domain):
		return false
	return (
		value.request.source == (value.source_plan if value.source_choice.is_empty() else value.source_choice)
		and value.request.parent == ("" if value.source_choice.is_empty() else value.source_plan)
	)


static func valid_request(request: Variant) -> bool:
	return _valid_request(request, "restored_episode_request")


static func _valid_request(request: Variant, request_domain: String) -> bool:
	if (
		not request is Dictionary
		or request.size() != 15
		or request.get("domain") != request_domain
		or not Shop._sealed(request)
		or not LevelConfig.valid(request.get("configuration"))
	):
		return false
	if (
		not Config.hex_string(request.get("source"), 64)
		or not request.get("parent") is String
		or (request.parent != "" and not Config.hex_string(request.parent, 64))
	):
		return false
	if (
		not request.get("script") is Dictionary
		or not request.get("entry") is Dictionary
		or not request.get("script_inputs") is Dictionary
		or not Data.valid_context(request.get("presentation"))
	):
		return false
	var script: Dictionary = request.script
	if (
		script.get("stop") != "level"
		or script.get("lvl_file_num") != request.configuration.level_file
		or not Data.valid_script(script)
		or not MusicEntry._music_accounted(script)
	):
		return false
	if script.has("map") and (not script.map is PackedInt32Array or not script.map.is_empty()):
		return false
	if (
		not request.get("bonus_level") is bool
		or not script.get("bonus", false) is bool
		or not script.get("normal_bonus", false) is bool
		or request.bonus_level != (script.get("bonus", false) or script.get("normal_bonus", false))
	):
		return false
	if not Next._accounted(script, request.entry, request.get("story_receipts"), request.source, request.parent):
		return false
	var carry: Variant = request.get("carry")
	if (
		not carry is PackedInt32Array
		or carry.size() != 7
		or not Config.integer(carry[4], 0, 1)
		or not Config.integer(carry[5], 0, 255)
		or not Config.integer(carry[6], 0, 255)
	):
		return false
	for pair in [["loadout", "loadout1"], ["loadout2", "loadout2"]]:
		if (
			not request.get(pair[0]) is PackedInt32Array
			or request[pair[0]].size() != 11
			or Array(request[pair[0]].slice(0, 10)) != request.configuration[pair[1]]
		):
			return false
	if request.get("cash") != [request.configuration.cash1, request.configuration.cash2]:
		return false
	var inputs: Dictionary = request.script_inputs
	return (
		inputs.size() == 8
		and inputs.get("episode") == request.configuration.episode
		and Config.integer(inputs.get("section"), 1, 65535)
		and inputs.get("initial_difficulty") == request.configuration.initial_difficulty
		and inputs.get("ship") == request.loadout[0]
		and inputs.get("all_players_alive") is bool
		and Config.integer(inputs.get("cube_max"), 0, 255)
		and inputs.get("two_player_or_action") == true
		and inputs.get("timed") == 0
	)

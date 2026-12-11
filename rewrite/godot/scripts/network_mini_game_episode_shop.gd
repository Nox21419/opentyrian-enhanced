## Restored next-episode shop data; no ordinary result, writer or loader authority.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const LevelConfig := preload("res://scripts/network_level_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Reward := preload("res://scripts/network_mini_game_reward.gd")
const Entry := preload("res://scripts/network_mini_game_episode_entry.gd")
const Announcement := preload("res://scripts/network_episode_announcement.gd")
var _campaign: RefCounted


func _init(data_dir: String, campaign: RefCounted = null) -> void:
	_campaign = campaign
	if _campaign == null:
		_campaign = ClassDB.instantiate("TyrianCampaign")
		_campaign.load(data_dir)


static func menu(source: Dictionary, reward: Dictionary, plan: Dictionary, route: Dictionary) -> Dictionary:
	if (
		not Reward.valid(reward, source)
		or plan.get("reward") != reward.digest
		or plan.get("prerequisite") != source.digest
		or plan.get("domain") != "restored_next_episode"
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
	var expected_history := {
		"initial_episode": source.campaign.history.initial_episode,
		"repeated": source.campaign.history.repeated or reward.wrap
	}
	if (
		plan.get("settings") != expected_settings
		or plan.get("history") != expected_history
		or plan.get("ending") != source.ending.digest
		or plan.get("source_campaign") != source.campaign.digest
	):
		return {}
	var announcement := Announcement.build(plan)
	if announcement.is_empty():
		return {}
	var receipt := Data.receipt(announcement, Data.final_context(announcement.script, announcement.context))
	var story: Dictionary = route.get("story", {})
	if (
		not Entry.valid(
			route, plan, receipt, route.get("story_receipt", {}), story.get("context", {}), story.get("background", "")
		)
		or route.stage != "shop"
		or plan.kind != "shop"
	):
		return {}
	var settings: Dictionary = plan.settings.duplicate(true)
	settings["level_file"] = 1
	if (
		not LevelConfig.valid(settings)
		or plan.carry != reward.carry
		or settings.loadout1 != Array(reward.loadout.slice(0, 10))
		or settings.loadout2 != Array(reward.loadout2.slice(0, 10))
		or settings.cash1 != reward.cash[0]
		or settings.cash2 != reward.cash[1]
		or settings.episode != reward.next_episode
	):
		return {}
	var inputs: Dictionary = plan.script_inputs
	if (
		(
			inputs
			!= {
				"episode": settings.episode,
				"section": 1,
				"initial_difficulty": settings.initial_difficulty,
				"ship": reward.loadout[0],
				"all_players_alive": source.campaign.script_inputs.all_players_alive,
				"cube_max": source.campaign.script_inputs.cube_max,
				"two_player_or_action": true,
				"timed": 0
			}
		)
		or plan.source_script_inputs != source.campaign.script_inputs
	):
		return {}
	return _menu_data(plan, route, reward, source.digest, "restored_episode_shop")


static func _menu_data(
	plan: Dictionary, route: Dictionary, reward: Dictionary, prerequisite: String, domain: String
) -> Dictionary:
	var script: Dictionary = plan.entry
	var map: Variant = script.get("map", PackedInt32Array())
	if not Config.integer(script.get("section"), 1, 65534) or not map is PackedInt32Array or map.size() % 2 != 0:
		return {}
	for index in range(1, map.size(), 2):
		if not Config.integer(map[index], 1, 65535):
			return {}
	var result := {
		"domain": domain,
		"source_plan": plan.digest,
		"source_entry": route.digest,
		"source_campaign": plan.source_campaign,
		"prerequisite": prerequisite,
		"reward": reward.digest,
		"episode": plan.settings.episode,
		"script": script.duplicate(true),
		"settings": plan.settings.duplicate(true),
		"loadout": reward.loadout.duplicate(),
		"loadout2": reward.loadout2.duplicate(),
		"cash": reward.cash.duplicate(),
		"carry": plan.carry.duplicate(),
		"history": plan.history.duplicate(true),
		"script_inputs": plan.script_inputs.duplicate(true),
		"held": true
	}
	result["digest"] = Data.digest(result)
	return result


func start(
	source: Dictionary, reward: Dictionary, plan: Dictionary, route: Dictionary, owned_menu: Dictionary
) -> Dictionary:
	var expected := menu(source, reward, plan, route)
	if _campaign == null or expected.is_empty() or expected != owned_menu:
		return {}
	return _start_data(plan, route, expected, reward, source.digest, "restored_episode_shop_start")


func _start_data(
	plan: Dictionary, route: Dictionary, expected: Dictionary, reward: Dictionary, prerequisite: String, domain: String
) -> Dictionary:
	var map: PackedInt32Array = expected.script.get("map", PackedInt32Array())
	var section: int = expected.script.section + 1 if map.is_empty() else map[-1]
	var inputs: Dictionary = plan.script_inputs.duplicate(true)
	inputs.section = section
	var script: Dictionary = (
		_campaign
		. run_script(
			inputs.episode,
			section,
			inputs.initial_difficulty,
			inputs.ship,
			inputs.all_players_alive,
			inputs.cube_max,
			true,
			0
		)
		. duplicate(true)
	)
	if script.get("stop") not in ["level", "shop", "episode_end", "title", "eof"] or script.has("mini_game"):
		return {}
	var choice := {
		"format_version": 1,
		"domain": domain,
		"action": "arcade_start",
		"sequence": 1,
		"source_plan": plan.digest,
		"source_entry": route.digest,
		"source_campaign": plan.source_campaign,
		"prerequisite": prerequisite,
		"menu": expected.digest,
		"reward": reward.digest,
		"section": section,
		"script_inputs": inputs,
		"entry": plan.entry.duplicate(true),
		"script": script,
		"kind": script.stop,
		"settings": plan.settings.duplicate(true),
		"loadout": reward.loadout.duplicate(),
		"loadout2": reward.loadout2.duplicate(),
		"cash": reward.cash.duplicate(),
		"carry": plan.carry.duplicate(),
		"history": plan.history.duplicate(true),
		"held": true
	}
	choice["digest"] = Data.digest(choice)
	return choice

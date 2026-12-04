## Native section-one projection from saved state and an agreed restored reward.
extends RefCounted

const Reward := preload("res://scripts/network_mini_game_reward.gd")
const Config := preload("res://scripts/network_configuration.gd")
const LevelConfig := preload("res://scripts/network_level_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")
var _campaign: RefCounted


func _init(data_dir: String, campaign: RefCounted = null) -> void:
	_campaign = campaign
	if _campaign == null:
		_campaign = ClassDB.instantiate("TyrianCampaign")
		_campaign.load(data_dir)


func build(source: Dictionary, reward: Dictionary, seed: String) -> Dictionary:
	if not Config.hex_string(seed, 16) or not Reward.valid(reward, source) or _campaign == null:
		return {}
	var state: Dictionary = source.campaign
	var inputs: Dictionary = state.script_inputs
	if not _campaign.episode_available(reward.next_episode):
		return {}
	var entry_inputs := {
		"episode": reward.next_episode,
		"section": 1,
		"initial_difficulty": state.settings.initial_difficulty,
		"ship": reward.loadout[0],
		"all_players_alive": inputs.all_players_alive,
		"cube_max": inputs.cube_max,
		"two_player_or_action": true,
		"timed": 0
	}
	var entry: Dictionary = (
		_campaign
		. run_script(
			reward.next_episode,
			1,
			state.settings.initial_difficulty,
			reward.loadout[0],
			inputs.all_players_alive,
			inputs.cube_max,
			true,
			0
		)
		. duplicate(true)
	)
	if entry.get("stop") not in ["shop", "level"] or entry.has("mini_game"):
		return {}
	entry["start_section"] = 1
	var settings: Dictionary = state.settings.duplicate(true)
	settings.episode = reward.next_episode
	settings.seed = seed
	settings.loadout1 = Array(reward.loadout.slice(0, 10))
	settings.loadout2 = Array(reward.loadout2.slice(0, 10))
	settings.cash1 = reward.cash[0]
	settings.cash2 = reward.cash[1]
	if not LevelConfig.valid(settings):
		return {}
	settings.erase("level_file")
	var plan := {
		"format_version": 1,
		"domain": "restored_next_episode",
		"ending": source.ending.digest,
		"prerequisite": source.digest,
		"source_campaign": state.digest,
		"checkpoint": state.checkpoint,
		"reward": reward.digest,
		"sequence": 1,
		"previous_history": state.history.duplicate(true),
		"history":
		{"initial_episode": state.history.initial_episode, "repeated": state.history.repeated or reward.wrap},
		"settings": settings,
		"carry": reward.carry.duplicate(),
		"source_script_inputs": inputs.duplicate(true),
		"script_inputs": entry_inputs,
		"entry": entry,
		"kind": entry.stop
	}
	plan["digest"] = Data.digest(plan)
	return plan


func valid(plan: Dictionary, source: Dictionary, reward: Dictionary) -> bool:
	if not plan.get("settings") is Dictionary:
		return false
	var expected := build(source, reward, plan.settings.get("seed", ""))
	return not expected.is_empty() and expected == plan

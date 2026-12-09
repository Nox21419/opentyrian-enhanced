## Detached native projection; no seed choice, state mutation, scene or load authority.
extends RefCounted

const ReplayReward := preload("res://scripts/network_mini_game_replay_reward.gd")
const OriginalReward := preload("res://scripts/network_mini_game_reward.gd")
const OriginalNext := preload("res://scripts/network_mini_game_next_episode.gd")
const Config := preload("res://scripts/network_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")
var _original: RefCounted


func _init(data_dir: String, campaign: RefCounted = null) -> void:
	_original = OriginalNext.new(data_dir, campaign)


func build(source: Dictionary, reward: Dictionary, seed: String) -> Dictionary:
	if not Config.hex_string(seed, 16) or not ReplayReward.valid(reward, source):
		return {}
	var canonical := OriginalReward.build(source.original, reward.roll)
	var plan: Dictionary = _original.build(source.original, canonical, seed)
	if plan.is_empty():
		return {}
	plan.erase("digest")
	plan.domain = "replay_next_episode"
	plan.prerequisite = source.shared.digest
	plan.reward = reward.digest
	plan["source_application"] = source.application.digest
	plan["effect_inputs"] = source.shared.effect_inputs
	plan["campaign_checkpoint"] = source.shared.campaign_checkpoint
	plan["digest"] = Data.digest(plan)
	return plan


func valid(plan: Dictionary, source: Dictionary, reward: Dictionary) -> bool:
	if not plan.get("settings") is Dictionary:
		return false
	var expected := build(source, reward, plan.settings.get("seed", ""))
	return not expected.is_empty() and expected == plan

## Immutable replay reward provenance/proposal. No entropy or application authority.
extends RefCounted

const Application := preload("res://scripts/network_mini_game_replay_route.gd")
const Post := preload("res://scripts/network_mini_game_replay_post_scores.gd")
const OriginalPost := preload("res://scripts/network_mini_game_post_scores.gd")
const OriginalReward := preload("res://scripts/network_mini_game_reward.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Config := preload("res://scripts/network_configuration.gd")


static func context(
	application: Dictionary, inputs: Dictionary, completion: Dictionary, credits: Dictionary
) -> Dictionary:
	if not Application._valid_application(application):
		return {}
	var route := Post.build(inputs, completion)
	if route.is_empty():
		return {}
	var plan: Dictionary = inputs.ending.ending
	var effect: Dictionary = inputs.publication.descriptor
	if plan.get("source_application") != application.digest or effect.application != application.digest:
		return {}
	var canonical_route := OriginalPost.build(plan, completion.stage)
	var original := OriginalReward.context(plan, application.state, canonical_route, credits)
	if original.is_empty():
		return {}
	var shared := {
		"domain": "replay_reward_prerequisite",
		"ending": plan.digest,
		"application": application.digest,
		"effect_inputs": effect.digest,
		"campaign_checkpoint": effect.campaign_checkpoint,
		"high_scores": completion.stage.digest,
		"credits": credits.get("digest", ""),
		"original": original.digest,
	}
	shared["digest"] = Data.digest(shared)
	var value := {
		"domain": "replay_episode_reward_context",
		"application": application.duplicate(true),
		"inputs": inputs.duplicate(true),
		"completion": completion.duplicate(true),
		"credits": credits.duplicate(true),
		"original": original,
		"shared": shared,
	}
	value["digest"] = Data.digest(value)
	return value


static func valid_context(value: Dictionary) -> bool:
	if value.size() != 8 or value.get("domain") != "replay_episode_reward_context":
		return false
	for field in ["application", "inputs", "completion", "credits", "original", "shared"]:
		if not value.get(field) is Dictionary:
			return false
	var expected := context(value.application, value.inputs, value.completion, value.credits)
	return not expected.is_empty() and expected == value


static func build(source: Dictionary, roll: int) -> Dictionary:
	if not valid_context(source):
		return {}
	var outcome := OriginalReward.build(source.original, roll)
	if outcome.is_empty():
		return {}
	outcome.erase("digest")
	outcome.domain = "replay_episode_reward"
	outcome.prerequisite = source.shared.digest
	outcome["source_application"] = source.application.digest
	outcome["effect_inputs"] = source.shared.effect_inputs
	outcome["campaign_checkpoint"] = source.shared.campaign_checkpoint
	outcome["high_scores"] = source.shared.high_scores
	outcome["digest"] = Data.digest(outcome)
	return outcome


static func valid(outcome: Dictionary, source: Dictionary) -> bool:
	if not Config.integer(outcome.get("roll"), -1, 5):
		return false
	var expected := build(source, outcome.roll)
	return not expected.is_empty() and expected == outcome

## Structural replay post-score route; live callers must own current receipts.
extends RefCounted

const ReplayScores := preload("res://scripts/network_mini_game_replay_high_scores.gd")
const Original := preload("res://scripts/network_mini_game_post_scores.gd")
const Data := preload("res://scripts/network_story_script.gd")


static func build(inputs: Dictionary, completion: Dictionary) -> Dictionary:
	if (
		inputs.size() != 2
		or not inputs.get("ending") is Dictionary
		or not inputs.get("publication") is Dictionary
		or not ReplayScores.inputs_valid(inputs.ending, inputs.publication)
		or completion.size() != 7
		or completion.get("domain") != "replay_high_score_completion"
		or not ReplayScores.OriginalEffects._sealed(completion)
		or completion.get("held") != true
		or completion.get("ending") != inputs.ending.digest
		or completion.get("publication") != inputs.publication.digest
		or not completion.get("context") is Dictionary
		or not completion.get("stage") is Dictionary
	):
		return {}
	var context: Dictionary = completion.context
	var effect: Dictionary = inputs.publication.descriptor
	if (
		context.size() != 5
		or context.get("player") != inputs.publication.receipt.player
		or context.get("decision") != 1
	):
		return {}
	for field in ["session", "epoch", "tick"]:
		if context.get(field) != effect[field]:
			return {}
	var route := Original.build(inputs.ending.ending, completion.stage)
	if route.is_empty():
		return {}
	route.erase("digest")
	route["domain"] = "replay_post_scores"
	route["ending_checkpoint"] = inputs.ending.digest
	route["effect_inputs"] = effect.digest
	route["application"] = effect.application
	route["publication"] = inputs.publication.digest
	route["high_score_checkpoint"] = completion.digest
	route["digest"] = Data.digest(route)
	return route

## Detached ranking only. Current executor/backend ownership must validate snapshots.
extends "res://scripts/network_mini_game_high_scores.gd"

const ReplayInputs := preload("res://scripts/network_mini_game_replay_effects.gd")
const ReplayProfile := preload("res://scripts/network_mini_game_replay_profile_executor.gd")
const ProfileFlow := preload("res://scripts/network_episode_effect_flow.gd")
const OriginalEffects := preload("res://scripts/network_mini_game_effects.gd")


func begin_replay(ending: Dictionary, publication: Dictionary, rows: Array) -> bool:
	if not inputs_valid(ending, publication):
		return _fail("invalid_replay_high_score_source")
	return super.begin_restored(ending.ending, rows)


static func inputs_valid(ending: Dictionary, publication: Dictionary) -> bool:
	if (
		publication.size() != 7
		or publication.get("domain") != "replay_completion_publication"
		or publication.get("held") != true
		or publication.get("published") != true
		or not OriginalEffects._sealed(publication)
		or not publication.get("descriptor") is Dictionary
		or not publication.get("comparison") is Dictionary
		or not publication.get("receipt") is Dictionary
		or not ending.get("ending") is Dictionary
	):
		return false
	var descriptor: Dictionary = publication.descriptor
	var receipt: Dictionary = publication.receipt
	if (
		not ReplayInputs.valid(descriptor)
		or not ReplayProfile.comparison_matches(publication.comparison, descriptor)
		or not ReplayInputs._checkpoint_valid(ending, ending.ending)
		or descriptor.ending != ending.ending.digest
		or descriptor.ending_checkpoint != ending.digest
		or descriptor.presentation != ending.receipt.digest
		or descriptor.application != ending.ending.source_application
		or receipt.size() != 3
		or receipt.get("descriptor") != descriptor.digest
		or not Config.integer(receipt.get("player"), 1, 2)
		or not receipt.get("profile") is Dictionary
		or not ProfileFlow.new()._valid_receipt(receipt.profile)
	):
		return false
	for field in ["session", "epoch", "tick"]:
		if descriptor[field] != ending.ending.get(field):
			return false
	return true

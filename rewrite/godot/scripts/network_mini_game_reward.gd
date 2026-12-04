## Restored post-score source and approved reward as immutable owned data.
extends RefCounted

const Reward := preload("res://scripts/network_episode_reward.gd")
const Shop := preload("res://scripts/network_mini_game_shop.gd")
const Scores := preload("res://scripts/network_mini_game_high_scores.gd")
const Credits := preload("res://scripts/network_episode_credits.gd")
const Config := preload("res://scripts/network_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")


static func context(plan: Dictionary, state: Dictionary, route: Dictionary, credits: Dictionary) -> Dictionary:
	if not Shop._valid_state(state) or not _sealed(route):
		return {}
	if (
		not Config.hex_string(plan.get("session"), 32)
		or plan.get("epoch") != state.input_epoch
		or not Config.integer(plan.get("tick"), 1, 0xffffffff)
		or not Config.integer(state.script_inputs.get("section"), 1, 65535)
	):
		return {}
	var probe := Scores.new()
	if not probe.begin_restored(plan, preload("res://scripts/high_scores.gd").default_high_scores()[11]):
		return {}
	if (
		plan.get("source_campaign") != state.digest
		or plan.get("source_restore") != state.route
		or plan.get("checkpoint") != state.checkpoint
		or plan.get("terminal") != state.terminal
		or plan.settings != state.settings
		or plan.cash != state.cash
		or plan.carry != state.carry
		or plan.history != state.history
		or route.get("ending") != plan.digest
		or route.get("held") != true
		or route.get("reward_applied") != false
		or not Config.hex_string(route.get("high_scores"), 64)
	):
		return {}
	for field in ["session", "epoch", "tick"]:
		if route.get(field) != plan.get(field):
			return {}
	var required: bool = plan.episode > 2 and plan.script.jump_back_to_episode1
	if route.get("credits_required") != required:
		return {}
	if required:
		var descriptor := Credits.build_from_ending(plan, plan.session)
		if route.get("credits") != descriptor or not Data.valid_receipt(credits, descriptor.script, plan.digest):
			return {}
	elif route.get("credits") != {} or not credits.is_empty():
		return {}
	var value := {
		"ending": plan.duplicate(true),
		"campaign": state.duplicate(true),
		"post_scores": route.duplicate(true),
		"credits": credits.duplicate(true)
	}
	value["digest"] = Data.digest(
		{
			"ending": plan.digest,
			"campaign": state.digest,
			"post_scores": route.digest,
			"credits": credits.get("digest", "")
		}
	)
	return value


static func valid_context(value: Dictionary) -> bool:
	if value.size() != 5:
		return false
	for field in ["ending", "campaign", "post_scores", "credits"]:
		if not value.get(field) is Dictionary:
			return false
	return context(value.ending, value.campaign, value.post_scores, value.credits) == value


static func build(source: Dictionary, roll: int) -> Dictionary:
	if not valid_context(source):
		return {}
	var state: Dictionary = source.campaign
	var values := Reward.equipment_outcome(
		state.settings,
		[state.loadout, state.loadout2],
		state.carry,
		state.cash,
		source.ending.script.jump_back_to_episode1,
		roll
	)
	if values.is_empty():
		return {}
	var outcome := {
		"format_version": 1,
		"domain": "restored_episode_reward",
		"ending": source.ending.digest,
		"prerequisite": source.digest,
		"source_campaign": state.digest,
		"checkpoint": state.checkpoint,
		"post_scores": source.post_scores.digest,
		"sequence": 1,
		"next_episode": source.ending.script.next_episode
	}
	outcome.merge(values)
	outcome["digest"] = Data.digest(outcome)
	return outcome


static func valid(outcome: Dictionary, source: Dictionary) -> bool:
	if not Config.integer(outcome.get("roll"), -1, 5):
		return false
	var expected := build(source, outcome.roll)
	return not expected.is_empty() and expected == outcome


static func _sealed(value: Dictionary) -> bool:
	var body := value.duplicate(true)
	body.erase("digest")
	return Config.hex_string(value.get("digest"), 64) and Data.digest(body) == value.digest

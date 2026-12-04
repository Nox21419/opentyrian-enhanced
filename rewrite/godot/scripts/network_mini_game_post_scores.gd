## Source-bound credits/no-credits route. No reward, profile or load authority.
extends RefCounted

const Credits := preload("res://scripts/network_episode_credits.gd")
const Scores := preload("res://scripts/network_mini_game_high_scores.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Config := preload("res://scripts/network_configuration.gd")


static func build(plan: Dictionary, stage: Dictionary) -> Dictionary:
	if (
		not Config.hex_string(plan.get("session"), 32)
		or not Config.integer(plan.get("epoch"), 1, 0xffffffff)
		or not Config.integer(plan.get("tick"), 1, 0xffffffff)
		or stage.size() != 7
		or stage.get("phase") != "done"
		or stage.get("source") != plan.get("digest")
		or not Config.integer(stage.get("serial"), 1, 5)
		or stage.get("entry") != {}
		or stage.get("text") != ""
		or not Scores.valid_rows(stage.get("rows"))
	):
		return {}
	var body := stage.duplicate(true)
	body.erase("digest")
	body.erase("text")
	if Data.digest(body) != stage.get("digest"):
		return {}
	var probe := Scores.new()
	if not probe.begin_restored(plan, stage.rows):
		return {}
	var required: bool = plan.episode > 2 and plan.script.jump_back_to_episode1
	var descriptor := Credits.build_from_ending(plan, plan.session) if required else {}
	if required and descriptor.is_empty():
		return {}
	var route := {
		"format_version": 1,
		"ending": plan.digest,
		"high_scores": stage.digest,
		"session": plan.session,
		"epoch": plan.epoch,
		"tick": plan.tick,
		"credits_required": required,
		"credits": descriptor,
		"reward_applied": false,
		"held": true
	}
	route["digest"] = Data.digest(route)
	return route

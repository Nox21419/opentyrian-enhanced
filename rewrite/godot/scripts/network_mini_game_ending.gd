## Restored ending lineage. No ordinary completion record or profile effects.
extends RefCounted

const Campaign := preload("res://scripts/network_mini_game_campaign.gd")
const Route := preload("res://scripts/network_mini_game_return.gd")
const Checkpoint := preload("res://scripts/network_campaign_checkpoint.gd")
const Shop := preload("res://scripts/network_mini_game_shop.gd")
const Ending := preload("res://scripts/network_episode_end.gd")
const Entry := preload("res://scripts/network_episode_entry.gd")
const Hint := preload("res://scripts/network_episode_hint.gd")
const Score := preload("res://scripts/network_episode_score.gd")
const Data := preload("res://scripts/network_story_script.gd")
var _shop: RefCounted


func _init(data_dir: String) -> void:
	_shop = Shop.new(data_dir)


func build(state: Dictionary, route: Route, checkpoint: Checkpoint, start := {}) -> Dictionary:
	var expected := Campaign.build(route, checkpoint)
	if expected.is_empty() or state != expected:
		return {}
	var script: Dictionary = state.script
	var source_choice := ""
	if script.get("stop") == "shop":
		var menu := Shop.menu(state)
		var choice: Dictionary = _shop.start(state, menu)
		if choice.is_empty() or not _valid_start(start, choice, menu, state, route.descriptor()):
			return {}
		script = choice.script
		source_choice = start.digest
	elif not start.is_empty():
		return {}
	if not Ending._script_valid(script, state.settings.episode) or script.get("autosave", false):
		return {}
	if not Entry._music_accounted(script):
		return {}
	var wrap: bool = script.jump_back_to_episode1
	var plan := {
		"format_version": 1,
		"source_campaign": state.digest,
		"source_restore": state.route,
		"source_choice": source_choice,
		"checkpoint": state.checkpoint,
		"terminal": state.terminal,
		"session": route.descriptor().comparison.session,
		"epoch": state.input_epoch,
		"tick": route.descriptor().policy.terminal.tick,
		"episode": state.settings.episode,
		"settings": state.settings.duplicate(true),
		"script": script.duplicate(true),
		"cash": state.cash.duplicate(),
		"carry": state.carry.duplicate(),
		"history": state.history.duplicate(true),
		"effects":
		{
			"applied": false,
			"completed_names": true,
			"episode_achievement": true,
			"high_score_check": state.settings.episode == state.history.initial_episode and not state.history.repeated,
			"set_repeated": wrap,
			"super_carrot_random_choice_required": wrap,
			"next_episode": script.next_episode,
			"next_section": 1
		}
	}
	plan["digest"] = Data.digest(plan)
	return plan if not plan.digest.is_empty() else {}


static func presentation(plan: Dictionary) -> Dictionary:
	if not plan.get("settings") is Dictionary:
		return {}
	var hint := Hint.build_from_ending(plan, plan.get("session", ""))
	return Score.build_from_ending(plan, hint, plan.get("settings", {}).get("mutators", -1))


static func _sealed(value: Dictionary) -> bool:
	var body := value.duplicate(true)
	var digest: Variant = body.get("digest")
	body.erase("digest")
	return digest is String and digest.length() == 64 and Data.digest(body) == digest


static func _valid_start(
	start: Dictionary, choice: Dictionary, menu: Dictionary, state: Dictionary, route: Dictionary
) -> bool:
	if start.size() != 4 or not _sealed(start) or start.get("held") != true or start.get("choice") != choice:
		return false
	var receipt: Variant = start.get("agreement")
	return (
		receipt is Dictionary
		and receipt.size() == 8
		and _sealed(receipt)
		and receipt.get("held") == true
		and receipt.get("decision") == 1
		and receipt.get("epoch") == state.input_epoch
		and receipt.get("session") == route.comparison.session
		and receipt.get("tick") == route.policy.terminal.tick
		and receipt.get("manifest") == choice.digest
		and receipt.get("diagnostic") == menu.digest
	)

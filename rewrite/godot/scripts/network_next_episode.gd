## Detached next-episode entry/request. Never rerolls or adopts a native runner.
extends RefCounted

const Ending := preload("res://scripts/network_episode_end.gd")
const Reward := preload("res://scripts/network_episode_reward.gd")
const Config := preload("res://scripts/network_configuration.gd")
const LevelConfig := preload("res://scripts/network_level_configuration.gd")
const Next := preload("res://scripts/network_next_level.gd")
const Data := preload("res://scripts/network_story_script.gd")
var _campaign: RefCounted


func _init(data_dir: String, campaign: RefCounted = null) -> void:
	_campaign = campaign
	if _campaign == null and ClassDB.class_exists("TyrianCampaign"):
		_campaign = ClassDB.instantiate("TyrianCampaign")
		_campaign.load(data_dir)


func build(
	previous: Dictionary,
	record: Dictionary,
	proposal: Dictionary,
	history: Dictionary,
	reward: Dictionary,
	seed: String
) -> Dictionary:
	if (
		_campaign == null
		or not Config.hex_string(seed, 16)
		or not Reward.valid(reward, previous, record, proposal, history)
	):
		return {}
	var ending := Ending.build(previous, record, proposal, history)
	var episode: int = ending.effects.next_episode
	if proposal.get("difficulty_rule_review_required") != false:
		return {}
	if not _campaign.episode_available(episode):
		return {}
	if not Config.integer(proposal.get("network_difficulty"), previous.difficulty, 9):
		return {}
	var entry: Dictionary = (
		_campaign
		. run_script(
			episode,
			1,
			previous.initial_difficulty,
			reward.loadout[0],
			record.stats.all_players_alive,
			record.stats.cube_max,
			true,
			0
		)
		. duplicate(true)
	)
	if entry.get("stop") not in ["level", "shop"] or entry.has("mini_game"):
		return {}
	entry["start_section"] = 1  # Same annotation as Game.advance_campaign.
	var settings := previous.duplicate(true)
	settings.episode = episode
	settings.difficulty = proposal.network_difficulty
	settings.seed = seed
	settings.loadout1 = Array(reward.loadout.slice(0, 10))
	settings.loadout2 = Array(reward.loadout2.slice(0, 10))
	settings.cash1 = reward.cash[0]
	settings.cash2 = reward.cash[1]
	# Validate settings with the existing level grammar, then omit the unknown
	# level-file field until the original section-1 route actually selects a level.
	if not LevelConfig.valid(settings):
		return {}
	settings.erase("level_file")
	var plan := {
		"format_version": 1,
		"source_configuration": record.config,
		"source_result": record.digest,
		"source_proposal": proposal.digest,
		"ending": ending.digest,
		"reward": reward.digest,
		"sequence": proposal.sequence,
		"previous_history": history.duplicate(true),
		"history": {"initial_episode": history.initial_episode, "repeated": history.repeated or reward.wrap},
		"settings": settings,
		"carry": reward.carry.duplicate(),
		"entry": entry,
		"kind": entry.stop
	}
	plan["digest"] = Data.digest(plan)
	return plan if not plan.digest.is_empty() else {}


func valid(
	plan: Dictionary,
	previous: Dictionary,
	record: Dictionary,
	proposal: Dictionary,
	history: Dictionary,
	reward: Dictionary
) -> bool:
	if not plan.get("settings") is Dictionary or not Config.hex_string(plan.settings.get("seed"), 16):
		return false
	var expected := build(previous, record, proposal, history, reward, plan.settings.seed)
	return not expected.is_empty() and plan == expected


## The caller must independently validate plan against its owned local inputs.
## This projection neither chooses a shop destination nor skips pending effects.
static func level_request(plan: Dictionary, receipts: Dictionary = {}) -> Dictionary:
	if plan.get("kind") != "level" or not plan.get("entry") is Dictionary or not plan.get("settings") is Dictionary:
		return {}
	var body := plan.duplicate(true)
	body.erase("digest")
	if Data.digest(body) != plan.get("digest") or not Config.integer(plan.get("sequence"), 1, 2):
		return {}
	var configuration: Dictionary = plan.settings.duplicate(true)
	configuration["level_file"] = plan.entry.get("lvl_file_num")
	var request := {
		"configuration": configuration,
		"carry": plan.get("carry"),
		"bonus_level": plan.entry.get("bonus", false) or plan.entry.get("normal_bonus", false),
		"source_configuration": plan.get("source_configuration"),
		"source_result": plan.get("source_result"),
		"source_proposal": plan.digest,
		"sequence": plan.sequence,
		"parent": plan.get("source_proposal"),
		"script": plan.entry.duplicate(true),
		"entry": {}
	}
	if not receipts.is_empty():
		request["story_receipts"] = receipts.duplicate(true)
	request["digest"] = Data.digest(request)
	return request if Next.valid_request(request) else {}

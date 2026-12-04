## Restored source validation; original ranking/cancel/multiplier rules are shared.
extends "res://scripts/network_episode_high_scores.gd"

const RestoredEnding := preload("res://scripts/network_mini_game_ending.gd")
const LevelConfig := preload("res://scripts/network_level_configuration.gd")


func begin_restored(plan: Dictionary, rows: Array) -> bool:
	var body := plan.duplicate(true)
	body.erase("digest")
	if (
		Data.digest(body) != plan.get("digest")
		or RestoredEnding.presentation(plan).is_empty()
		or not LevelConfig.valid(plan.get("settings", {}))
		or plan.settings.episode != plan.get("episode")
		or plan.cash != [plan.settings.cash1, plan.settings.cash2]
		or not Ending._history_valid(plan.get("history", {}))
		or not plan.get("effects") is Dictionary
		or plan.effects.get("applied") != false
		or not plan.effects.get("high_score_check") is bool
		or (
			plan.effects.high_score_check
			!= (plan.settings.episode == plan.history.initial_episode and not plan.history.repeated)
		)
	):
		return _fail("invalid_restored_high_score_source")
	return _begin_values(
		plan.digest,
		11 + (plan.history.initial_episode - 1) * 2,
		plan.settings.difficulty,
		plan.settings.mutators,
		[_cash_bits(plan.cash[0]), _cash_bits(plan.cash[1])],
		plan.effects.high_score_check,
		rows
	)


static func _cash_bits(value: String) -> int:
	var bytes := value.hex_decode()
	bytes.reverse()
	return bytes.decode_s64(0)

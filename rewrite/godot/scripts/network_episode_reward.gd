## Original approved reward as owned data. Never changes Game/Sim or draws RNG.
extends RefCounted

const Ending := preload("res://scripts/network_episode_end.gd")
const Config := preload("res://scripts/network_configuration.gd")
const LevelConfig := preload("res://scripts/network_level_configuration.gd")
const Cursor := preload("res://scripts/network_campaign_cursor.gd")
const Data := preload("res://scripts/network_story_script.gd")


static func roll_from_bytes(bytes: PackedByteArray) -> int:
	if bytes.is_empty() or bytes.size() > 32:
		return -1
	for value in bytes:
		if value < 252:
			return value % 6
	return -1


static func build(
	config: Dictionary, record: Dictionary, proposal: Dictionary, history: Dictionary, roll: int
) -> Dictionary:
	var ending := Ending.build(config, record, proposal, history)
	if ending.is_empty():
		return {}
	var wrap: bool = ending.script.jump_back_to_episode1
	if (wrap and roll not in range(6)) or (not wrap and roll != -1):
		return {}
	var equipment := []
	for field in ["loadout", "loadout2"]:
		var values: Variant = record.stats.get(field)
		if not values is PackedInt32Array or values.size() != 11:
			return {}
		equipment.append(values.duplicate())
	var carry: Variant = record.stats.get("carry")
	if not carry is PackedInt32Array or carry.size() != 7:
		return {}
	if (
		not Config.integer(carry[4], 0, 1)
		or not Config.integer(carry[5], 0, 255)
		or not Config.integer(carry[6], 0, 255)
	):
		return {}
	var won := wrap and roll == 0
	var normalized := _equipment_configuration(config, equipment, record.stats)
	if normalized.is_empty():
		return {}
	if won:
		for i in 5:
			equipment[0][i] = [2, 23, 1, 24, 1][i]
		equipment[1][3] = 24
	normalized = _equipment_configuration(config, equipment, record.stats)
	if normalized.is_empty():
		return {}
	var outcome := {
		"format_version": 1,
		"ending": ending.digest,
		"source_result": record.digest,
		"source_configuration": record.config,
		"source_proposal": proposal.digest,
		"sequence": proposal.sequence,
		"wrap": wrap,
		"roll": roll,
		"won": won,
		"loadout": equipment[0],
		"loadout2": equipment[1],
		"carry": carry.duplicate(),
		"cash": [normalized.cash1, normalized.cash2],
		"next_episode": ending.effects.next_episode
	}
	outcome["digest"] = Data.digest(outcome)
	return outcome


static func _equipment_configuration(config: Dictionary, equipment: Array, stats: Dictionary) -> Dictionary:
	var value := config.duplicate(true)
	value.loadout1 = Array(equipment[0].slice(0, 10))
	value.loadout2 = Array(equipment[1].slice(0, 10))
	value.cash1 = Cursor.unsigned_cash(stats.cash)
	value.cash2 = Cursor.unsigned_cash(stats.cash2)
	return value if LevelConfig.valid(value) else {}


static func valid(
	outcome: Dictionary, config: Dictionary, record: Dictionary, proposal: Dictionary, history: Dictionary
) -> bool:
	if not Config.integer(outcome.get("roll"), -1, 5):
		return false
	var expected := build(config, record, proposal, history, outcome.roll)
	return not expected.is_empty() and outcome == expected

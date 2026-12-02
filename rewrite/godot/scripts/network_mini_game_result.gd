## Local terminal evidence only. Caller owns the node prepared for this entry.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const Entry := preload("res://scripts/network_mini_game_entry.gd")
const StoryData := preload("res://scripts/network_story_script.gd")
const Wire := preload("res://scripts/network_protocol.gd")
var error := ""
var _record := {}


func capture(native: Node, entry: Entry, presented_tick: int, abandoned := false) -> bool:
	if not error.is_empty():
		return false
	if not is_instance_valid(native) or entry == null or entry.descriptor().is_empty():
		return _fail("invalid_mini_game_result_context")
	if (
		not Config.integer(presented_tick, 1, Wire.MAX_TICK)
		or not native.level_ended()
		or native.tick() != presented_tick
	):
		return _fail("mini_game_result_not_final")
	var before: String = native.network_diagnostic_digest()
	if not Config.hex_string(before, 64):
		return _fail("invalid_mini_game_diagnostic")
	var stats: Dictionary = native.level_stats().duplicate(true)
	stats["cash"] = native.player_dict(0).get("cash")
	stats["cash2"] = native.player_dict(1).get("cash")
	stats["carry"] = native.campaign_carry()
	if not _valid_stats(stats):
		return _fail("invalid_mini_game_stats")
	if native.tick() != presented_tick or native.network_diagnostic_digest() != before:
		return _fail("mini_game_result_read_changed_simulation")
	var record := {
		"entry": entry.descriptor().digest,
		"tick": presented_tick,
		"core": before,
		"stats": stats,
		"abandoned": abandoned
	}
	record["digest"] = StoryData.digest(record)
	if record.digest.is_empty():
		return _fail("unhashable_mini_game_result")
	if not _record.is_empty() and _record != record:
		return _fail("conflicting_mini_game_result")
	_record = record.duplicate(true)
	return true


func record() -> Dictionary:
	return _record.duplicate(true) if error.is_empty() else {}


static func _valid_stats(stats: Dictionary) -> bool:
	for field in ["cash", "cash2"]:
		if not stats.get(field) is int:
			return false
	for field in ["all_players_alive", "any_player_alive", "bonus_level"]:
		if not stats.get(field) is bool:
			return false
	if stats.all_players_alive and not stats.any_player_alive:
		return false
	if not Config.integer(stats.get("next_level"), 0, 65535) or not Config.integer(stats.get("cube_max"), 0, 255):
		return false
	for field in ["loadout", "loadout2"]:
		if not stats.get(field) is PackedInt32Array or stats[field].size() != 11:
			return false
		for index in 10:
			if not Config.integer(stats[field][index], 0, 255):
				return false
	var carry: Variant = stats.get("carry")
	return (
		carry is PackedInt32Array
		and carry.size() == 7
		and Config.integer(carry[4], 0, 1)
		and Config.integer(carry[5], 0, 255)
		and Config.integer(carry[6], 0, 255)
	)


func _fail(reason: String) -> bool:
	error = reason
	_record.clear()
	return false

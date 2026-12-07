## Detached replay intent. Does not impersonate a checkpoint or grant activation.
extends RefCounted

const Shop := preload("res://scripts/network_mini_game_shop.gd")
const Entry := preload("res://scripts/network_mini_game_entry.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _campaign: RefCounted
var _descriptor := {}


func _init(data_dir: String) -> void:
	if ClassDB.class_exists("TyrianCampaign"):
		_campaign = ClassDB.instantiate("TyrianCampaign")
		_campaign.load(data_dir)


func capture(state: Dictionary, menu: Dictionary, pair_index: int) -> bool:
	if not error.is_empty():
		return false
	var expected := Shop.menu(state)
	if _campaign == null or expected.is_empty() or menu != expected:
		return _fail("invalid_restored_replay_source")
	var map: PackedInt32Array = expected.script.map
	if pair_index < 0 or pair_index >= map.size() / 2:
		return _fail("invalid_restored_replay_selection")
	var section: int = map[pair_index * 2 + 1]
	var inputs: Dictionary = state.script_inputs.duplicate(true)
	inputs.section = section
	var script: Dictionary = _campaign.run_script(
		inputs.episode,
		inputs.section,
		inputs.initial_difficulty,
		inputs.ship,
		inputs.all_players_alive,
		inputs.cube_max,
		inputs.two_player_or_action,
		inputs.timed
	)
	if (
		not Entry._valid_script(script, inputs.initial_difficulty)
		or not script.get("screens") is Array
		or not script.screens.is_empty()
		or not script.get("songs") is PackedInt32Array
		or not script.songs.is_empty()
	):
		return _fail("unsupported_restored_replay_destination")
	var descriptor := {
		"domain": "restored_mini_game_replay_intent",
		"campaign": state.duplicate(true),
		"menu": expected.digest,
		"selection": {"index": pair_index, "label": map[pair_index * 2], "section": section},
		"script_inputs": inputs,
		"script": script.duplicate(true),
		"held": true
	}
	descriptor["digest"] = Data.digest(descriptor)
	if descriptor.digest.is_empty():
		return _fail("unhashable_restored_replay")
	if not _descriptor.is_empty() and _descriptor != descriptor:
		return _fail("conflicting_restored_replay")
	_descriptor = descriptor
	return true


func descriptor() -> Dictionary:
	return _descriptor.duplicate(true) if error.is_empty() else {}


func _fail(reason: String) -> bool:
	error = reason
	_descriptor.clear()
	return false

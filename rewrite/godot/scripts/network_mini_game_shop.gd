## Restored shop and original default Start. No ordinary result or native load.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const LevelConfig := preload("res://scripts/network_level_configuration.gd")
const Ending := preload("res://scripts/network_episode_end.gd")
const Data := preload("res://scripts/network_story_script.gd")
var _campaign: RefCounted


func _init(data_dir: String) -> void:
	if ClassDB.class_exists("TyrianCampaign"):
		_campaign = ClassDB.instantiate("TyrianCampaign")
		_campaign.load(data_dir)


static func menu(state: Dictionary) -> Dictionary:
	if not _valid_state(state):
		return {}
	var script: Dictionary = state.script
	if (
		script.get("stop") != "shop"
		or script.has("mini_game")
		or not script.get("screens") is Array
		or not script.screens.is_empty()
		or not script.get("songs") is PackedInt32Array
		or not script.songs.is_empty()
		or script.get("autosave") != true
		or script.get("extra_game") != true
		or not Config.integer(script.get("section"), 1, 65534)
		or script.get("save_level") != state.script_inputs.get("section")
		or script.save_level != script.section
	):
		return {}
	var map: Variant = script.get("map")
	if not map is PackedInt32Array or map.size() % 2 != 0:
		return {}
	for index in range(1, map.size(), 2):
		if not Config.integer(map[index], 1, 65535):
			return {}
	var descriptor := {
		"format_version": 1,
		"source": state.digest,
		"route": state.route,
		"episode": state.settings.episode,
		"script": script.duplicate(true),
		"settings": state.settings.duplicate(true),
		"loadout": state.loadout.duplicate(),
		"loadout2": state.loadout2.duplicate(),
		"cash": state.cash.duplicate(),
		"carry": state.carry.duplicate(),
		"history": state.history.duplicate(true),
		"autosave":
		{"kind": "retained_checkpoint", "checkpoint": state.checkpoint, "state": state.digest, "disk_write": false},
		"held": true
	}
	descriptor["digest"] = Data.digest(descriptor)
	return descriptor if not descriptor.digest.is_empty() else {}


func start(state: Dictionary, owned_menu: Dictionary) -> Dictionary:
	var expected := menu(state)
	if _campaign == null or expected.is_empty() or owned_menu != expected:
		return {}
	var map: PackedInt32Array = expected.script.map
	var section: int = expected.script.section + 1 if map.is_empty() else map[-1]
	var inputs: Dictionary = state.script_inputs
	var script: Dictionary = _campaign.run_script(
		state.settings.episode,
		section,
		state.settings.initial_difficulty,
		state.loadout[0],
		inputs.all_players_alive,
		inputs.cube_max,
		true,
		0
	)
	if script.get("stop") not in ["level", "shop", "episode_end"] or script.has("mini_game"):
		return {}
	var descriptor := {
		"format_version": 1,
		"action": "restored_arcade_start",
		"source": state.digest,
		"menu": expected.digest,
		"section": section,
		"entry": expected.script.duplicate(true),
		"script": script.duplicate(true),
		"kind": script.stop,
		"settings": state.settings.duplicate(true),
		"cash": state.cash.duplicate(),
		"carry": state.carry.duplicate(),
		"history": state.history.duplicate(true),
		"held": true
	}
	descriptor["digest"] = Data.digest(descriptor)
	return descriptor if not descriptor.digest.is_empty() else {}


static func _valid_state(state: Dictionary) -> bool:
	var body := state.duplicate(true)
	var digest: Variant = body.get("digest")
	body.erase("digest")
	if (
		state.size() != 19
		or not Config.hex_string(digest, 64)
		or Data.digest(body) != digest
		or state.get("applied") != true
		or state.get("route_pending") != true
		or not LevelConfig.valid(state.get("settings"))
		or not state.get("script_inputs") is Dictionary
		or not state.get("script") is Dictionary
		or not state.get("history") is Dictionary
		or not Ending._history_valid(state.history)
	):
		return false
	for field in ["route", "checkpoint", "comparison", "terminal"]:
		if not Config.hex_string(state.get(field), 64):
			return false
	if not Config.integer(state.get("input_epoch"), 1, 0xffffffff):
		return false
	for field in ["loadout", "loadout2"]:
		if not state.get(field) is PackedInt32Array or state[field].size() != 11:
			return false
	if not state.get("cash") is Array or state.cash != [state.settings.cash1, state.settings.cash2]:
		return false
	if (
		state.settings.loadout1 != Array(state.loadout.slice(0, 10))
		or state.settings.loadout2 != Array(state.loadout2.slice(0, 10))
	):
		return false
	var inputs: Dictionary = state.script_inputs
	return (
		state.get("carry") is PackedInt32Array
		and state.carry.size() == 7
		and Config.integer(state.carry[4], 0, 1)
		and Config.integer(state.carry[5], 0, 255)
		and Config.integer(state.carry[6], 0, 255)
		and state.get("source_level_file") == state.settings.level_file
		and inputs.size() == 8
		and inputs.get("all_players_alive") is bool
		and Config.integer(inputs.get("cube_max"), 0, 255)
		and inputs.get("episode") == state.settings.episode
		and inputs.get("initial_difficulty") == state.settings.initial_difficulty
		and inputs.get("ship") == state.loadout[0]
		and inputs.get("two_player_or_action") == true
		and inputs.get("timed") == 0
	)

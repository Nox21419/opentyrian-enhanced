## Detached same-episode routing only. A receipt shape is never live authority.
extends RefCounted

const Shop := preload("res://scripts/network_mini_game_shop.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Wire := preload("res://scripts/network_mini_game_shop_protocol.gd")
const LevelConfig := preload("res://scripts/network_level_configuration.gd")
var _shop: RefCounted


func _init(data_dir: String) -> void:
	_shop = Shop.new(data_dir)


func derive(state: Dictionary, checkpoint: Dictionary) -> Dictionary:
	var menu := Shop.menu(state)
	if menu.is_empty() or checkpoint.size() != 4 or checkpoint.get("held") != true or not _sealed(checkpoint):
		return {}
	var choice: Dictionary = _shop.start(state, menu)
	if choice.is_empty() or checkpoint.get("choice") != choice or choice.kind not in ["level", "episode_end"]:
		return {}
	var receipt: Variant = checkpoint.get("agreement")
	if not receipt is Dictionary or receipt.size() != 8 or not _sealed(receipt) or receipt.get("held") != true:
		return {}
	var probe: Dictionary = receipt.duplicate(true)
	probe.erase("held")
	probe.erase("digest")
	probe["kind"] = "offer"
	probe["player"] = 1
	if not Wire.valid(probe) or receipt.manifest != choice.digest or receipt.diagnostic != menu.digest:
		return {}
	var script: Dictionary = choice.script
	# Retain effects explicitly; this ledger never grants loading authority.
	if not script.get("screens") is Array or not script.get("songs") is PackedInt32Array or script.has("mini_game"):
		return {}
	var configuration: Dictionary = state.settings.duplicate(true)
	if choice.kind == "level":
		configuration["level_file"] = script.get("lvl_file_num")
	if not LevelConfig.valid(configuration):
		return {}
	var result := {
		"domain": "restored_same_episode_destination",
		"kind": choice.kind,
		"effects_pending":
		script.get("autosave", false) or not script.screens.is_empty() or not script.songs.is_empty(),
		"source_campaign": state.digest,
		"checkpoint": checkpoint.digest,
		"choice": choice.digest,
		"configuration": configuration,
		"script": script.duplicate(true),
		"script_inputs": state.script_inputs.duplicate(true),
		"loadout": state.loadout.duplicate(),
		"loadout2": state.loadout2.duplicate(),
		"cash": state.cash.duplicate(),
		"carry": state.carry.duplicate(),
		"history": state.history.duplicate(true),
		"reset_episode_observer": false,
		"held": true
	}
	result["digest"] = Data.digest(result)
	return result


static func _sealed(value: Dictionary) -> bool:
	var body := value.duplicate(true)
	var digest: Variant = body.get("digest")
	body.erase("digest")
	return digest is String and digest.length() == 64 and Data.digest(body) == digest

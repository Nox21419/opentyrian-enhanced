## Held restored destination. Caller owns matched Start and completed entry receipts.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const Shop := preload("res://scripts/network_episode_shop.gd")
const Entry := preload("res://scripts/network_episode_entry.gd")
const Data := preload("res://scripts/network_story_script.gd")


static func derive(
	choice: Dictionary, entry: Dictionary, receipt: Dictionary = {}, context: Dictionary = {}, background := ""
) -> Dictionary:
	return _derive(
		choice,
		entry,
		receipt,
		context,
		background,
		"restored_episode_shop_start",
		"restored_episode_entry",
		"restored_episode_after_shop"
	)


static func _derive(
	choice: Dictionary,
	entry: Dictionary,
	receipt: Dictionary,
	context: Dictionary,
	background: String,
	choice_domain: String,
	entry_domain: String,
	route_domain: String
) -> Dictionary:
	if (
		choice.get("domain") != choice_domain
		or entry.get("domain") != entry_domain
		or not Shop._sealed(choice)
		or not Shop._sealed(entry)
		or choice.get("action") != "arcade_start"
		or choice.get("source_entry") != entry.digest
		or choice.get("source_plan") != entry.get("source")
		or choice.get("entry") != entry.get("script")
		or entry.get("stage") != "shop"
	):
		return {}
	if (
		not choice.get("script") is Dictionary
		or not choice.get("settings") is Dictionary
		or not choice.get("carry") is PackedInt32Array
		or not choice.get("history") is Dictionary
	):
		return {}
	for key in ["prerequisite", "source_campaign", "settings", "carry", "history"]:
		if choice.get(key) != entry.get(key):
			return {}
	if (
		choice.get("held") != true
		or choice.get("sequence") != 1
		or not Config.hex_string(choice.get("reward"), 64)
		or not choice.get("script_inputs") is Dictionary
		or not entry.get("script_inputs") is Dictionary
	):
		return {}
	var expected_inputs: Dictionary = entry.script_inputs.duplicate(true)
	expected_inputs.section = choice.get("section")
	if not Config.integer(choice.get("section"), 1, 65535) or choice.script_inputs != expected_inputs:
		return {}
	for field in ["loadout", "loadout2"]:
		if not choice.get(field) is PackedInt32Array or choice[field].size() != 11:
			return {}
	if (
		choice.settings.loadout1 != Array(choice.loadout.slice(0, 10))
		or choice.settings.loadout2 != Array(choice.loadout2.slice(0, 10))
		or choice.get("cash") != [choice.settings.cash1, choice.settings.cash2]
	):
		return {}
	var script: Dictionary = choice.script
	if script.get("stop") != choice.get("kind"):
		return {}
	for key in ["map", "songs"]:
		if script.has(key) and not script[key] is PackedInt32Array:
			return {}
	var route := {
		"domain": route_domain,
		"prerequisite": choice.prerequisite,
		"source_campaign": choice.source_campaign,
		"source_plan": choice.source_plan,
		"reward": choice.reward,
		"script_inputs": choice.script_inputs.duplicate(true),
		"source_script_inputs": entry.source_script_inputs.duplicate(true),
		"loadout": choice.loadout.duplicate(),
		"loadout2": choice.loadout2.duplicate(),
		"cash": choice.cash.duplicate(),
		"source": choice.digest,
		"source_entry": entry.digest,
		"kind": choice.kind,
		"script": script.duplicate(true),
		"settings": choice.settings.duplicate(true),
		"carry": choice.carry.duplicate(),
		"history": choice.history.duplicate(true),
		"stage": "blocked",
		"reason": "",
		"story": {},
		"story_receipt": receipt.duplicate(true),
		"request": {}
	}
	if choice.kind not in ["level", "shop"]:
		route.reason = "unsupported_stop"
	elif script.get("autosave", false) != false:
		route.reason = "autosave"
	elif script.has("mini_game"):
		route.reason = "mini_game"
	elif not Data.valid_script(script):
		route.reason = "unsupported_story"
	elif not Entry._music_accounted(script):
		route.reason = "unplayed_songs"
	else:
		if not script.screens.is_empty():
			route.story = Data.prepare(script, choice.digest, context, background)
			if route.story.is_empty():
				return {}
			if receipt.is_empty():
				route.stage = "story"
			elif receipt != Data.receipt(route.story, Data.final_context(script, route.story.context)):
				return {}
		elif not receipt.is_empty():
			return {}
		if route.stage != "story":
			if choice.kind == "shop":
				route.reason = "nested_shop"
			elif script.has("map") and not script.map.is_empty():
				route.reason = "unapplied_map"
			else:
				route.stage = "level"

	if route.stage == "blocked" and not receipt.is_empty() and route.story.is_empty():
		return {}
	route["digest"] = Data.digest(route)
	return route if not route.digest.is_empty() else {}

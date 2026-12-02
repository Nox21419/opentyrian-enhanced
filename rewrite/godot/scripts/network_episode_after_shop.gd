## Data ledger only. Caller independently owns committed Start and entry receipts.
extends RefCounted

const Shop := preload("res://scripts/network_episode_shop.gd")
const Entry := preload("res://scripts/network_episode_entry.gd")
const Data := preload("res://scripts/network_story_script.gd")


static func derive(
	choice: Dictionary, entry: Dictionary, receipt: Dictionary = {}, context: Dictionary = {}, background := ""
) -> Dictionary:
	if (
		not Shop._sealed(choice)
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
	var script: Dictionary = choice.script
	if script.get("stop") != choice.get("kind"):
		return {}
	for key in ["map", "songs"]:
		if script.has(key) and not script[key] is PackedInt32Array:
			return {}
	var route := {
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
				route.request = Shop.level_request(choice, entry, receipt)
				if route.request.is_empty():
					route.reason = "unsupported_level_request"
				else:
					route.stage = "level"
	if route.stage == "blocked" and not receipt.is_empty() and route.story.is_empty():
		return {}
	route["digest"] = Data.digest(route)
	return route if not route.digest.is_empty() else {}

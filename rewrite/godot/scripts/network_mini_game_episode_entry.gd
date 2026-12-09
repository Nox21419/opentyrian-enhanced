## Receipt/data validation only. Caller independently owns the agreed plan.
## Restored held destination only; never builds ordinary loader authority.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const OriginalEntry := preload("res://scripts/network_episode_entry.gd")
const Announcement := preload("res://scripts/network_episode_announcement.gd")
const Data := preload("res://scripts/network_story_script.gd")


static func derive(
	plan: Dictionary,
	announcement: Dictionary,
	story_receipt: Dictionary = {},
	context: Dictionary = {},
	background := ""
) -> Dictionary:
	return _derive(
		plan, announcement, story_receipt, context, background, "restored_next_episode", "restored_episode_entry"
	)


static func _derive(
	plan: Dictionary,
	announcement: Dictionary,
	story_receipt: Dictionary,
	context: Dictionary,
	background: String,
	plan_domain: String,
	route_domain: String
) -> Dictionary:
	if (
		plan.get("domain") != plan_domain
		or not Config.hex_string(plan.get("prerequisite"), 64)
		or not Config.hex_string(plan.get("source_campaign"), 64)
		or not plan.get("script_inputs") is Dictionary
		or not plan.get("source_script_inputs") is Dictionary
	):
		return {}
	var descriptor := Announcement.build(plan)
	if (
		descriptor.is_empty()
		or announcement != Data.receipt(descriptor, Data.final_context(descriptor.script, descriptor.context))
	):
		return {}
	if plan.get("kind") not in ["level", "shop"] or not plan.get("entry") is Dictionary:
		return {}
	if not plan.get("carry") is PackedInt32Array or plan.carry.size() != 7 or not plan.get("history") is Dictionary:
		return {}
	var script: Dictionary = plan.entry
	for key in ["map", "songs"]:
		if script.has(key) and not script[key] is PackedInt32Array:
			return {}
	if script.get("stop") != plan.kind or not script.get("screens") is Array:
		return {}
	var route := {
		"domain": route_domain,
		"source": plan.digest,
		"prerequisite": plan.prerequisite,
		"source_campaign": plan.source_campaign,
		"script_inputs": plan.script_inputs.duplicate(true),
		"source_script_inputs": plan.source_script_inputs.duplicate(true),
		"announcement": announcement.digest,
		"kind": plan.kind,
		"script": script.duplicate(true),
		"settings": plan.settings.duplicate(true),
		"carry": plan.carry.duplicate(),
		"history": plan.history.duplicate(true),
		"stage": "blocked",
		"reason": "",
		"story": {},
		"story_receipt": story_receipt.duplicate(true),
		"request": {}
	}
	if script.get("autosave", false) != false:
		route.reason = "autosave"
	elif script.has("mini_game"):
		route.reason = "mini_game"
	elif not Data.valid_script(script):
		route.reason = "unsupported_story"
	elif not OriginalEntry._music_accounted(script):
		route.reason = "unplayed_songs"
	else:
		if not script.screens.is_empty():
			route.story = Data.prepare(script, plan.digest, context, background)
			if route.story.is_empty():
				return {}
			if story_receipt.is_empty():
				route.stage = "story"
			else:
				if story_receipt != Data.receipt(route.story, Data.final_context(script, route.story.context)):
					return {}
		elif not story_receipt.is_empty():
			return {}
		if route.stage != "story":
			if plan.kind == "shop":
				route.stage = "shop"
			elif script.has("map") and not script.map.is_empty():
				route.reason = "unapplied_map"
			elif script.screens.is_empty() and script.has("songs") and not script.songs.is_empty():
				route.reason = "unplayed_songs"
			else:
				route.stage = "level"

	if route.stage == "blocked" and not story_receipt.is_empty() and route.story.is_empty():
		return {}
	route["digest"] = Data.digest(route)
	return route if not route.digest.is_empty() else {}


static func valid(
	route: Dictionary,
	plan: Dictionary,
	announcement: Dictionary,
	story_receipt: Dictionary = {},
	context: Dictionary = {},
	background := ""
) -> bool:
	var expected := derive(plan, announcement, story_receipt, context, background)
	return not expected.is_empty() and route == expected

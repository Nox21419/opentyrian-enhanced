## Receipt/data validation only. Caller independently owns the agreed plan.
## No scene, transport, campaign mutation, seed choice or native adoption.
extends RefCounted

const Announcement := preload("res://scripts/network_episode_announcement.gd")
const Data := preload("res://scripts/network_story_script.gd")
const NextEpisode := preload("res://scripts/network_next_episode.gd")


static func derive(
	plan: Dictionary,
	announcement: Dictionary,
	story_receipt: Dictionary = {},
	context: Dictionary = {},
	background := ""
) -> Dictionary:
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
		"source": plan.digest,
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
	elif not _music_accounted(script):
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
				var receipts := {} if story_receipt.is_empty() else {"script": story_receipt}
				route.request = NextEpisode.level_request(plan, receipts)
				if route.request.is_empty():
					route.reason = "unsupported_level_request"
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


static func _music_accounted(script: Dictionary) -> bool:
	if not script.has("songs") or script.songs.is_empty():
		return true
	var heard := PackedInt32Array()
	for page: Dictionary in script.screens:
		if page.directive[1] == "M":
			# Same integer prefix as the maintained original renderer's _atoi.
			var text: String = page.directive.substr(3).strip_edges()
			var end := 0
			while end < text.length() and (text[end].is_valid_int() or (end == 0 and text[end] == "-")):
				end += 1
			heard.append(int(text.left(end)) if end > 0 else 0)
	return heard == script.songs

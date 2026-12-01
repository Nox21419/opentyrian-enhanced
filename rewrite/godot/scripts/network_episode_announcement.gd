## One original announcement page, not permission to change episode or load.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")


static func build(plan: Dictionary) -> Dictionary:
	if not Config.hex_string(plan.get("digest"), 64) or not plan.get("settings") is Dictionary:
		return {}
	var body := plan.duplicate(true)
	body.erase("digest")
	if Data.digest(body) != plan.digest or not Config.integer(plan.settings.get("episode"), 1, 5):
		return {}
	var script := {
		"stop": "shop",
		"screens": [{"directive": "]M", "text": PackedStringArray()}],
		"episode_announcement": {"plan": plan.digest, "episode": plan.settings.episode}
	}
	return Data.prepare(script, plan.digest, {}, "")


static func valid(descriptor: Dictionary) -> bool:
	if not Data.valid(descriptor):
		return false
	var script: Dictionary = descriptor.script
	var entry: Variant = script.get("episode_announcement")
	return (
		script.size() == 3
		and script.stop == "shop"
		and script.screens.size() == 1
		and script.screens[0] == {"directive": "]M", "text": PackedStringArray()}
		and entry is Dictionary
		and entry.size() == 2
		and entry.get("plan") == descriptor.source
		and Config.integer(entry.get("episode"), 1, 5)
		and descriptor.context == {"warning_red": false, "use_last_bank": false}
	)

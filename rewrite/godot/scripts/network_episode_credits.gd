## Detached credits descriptor. No reward, campaign or profile permission.
extends RefCounted

const Ending := preload("res://scripts/network_episode_end.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Config := preload("res://scripts/network_configuration.gd")


static func build(
	config: Dictionary, record: Dictionary, proposal: Dictionary, history: Dictionary, session: String
) -> Dictionary:
	var ending := Ending.build(config, record, proposal, history)
	if ending.is_empty() or not ending.presentation.has("credits") or not Config.hex_string(session, 32):
		return {}
	return build_from_ending(ending, session)


## Pure composition after the caller validates its own ending provenance.
static func build_from_ending(ending: Dictionary, session: String) -> Dictionary:
	var body := ending.duplicate(true)
	body.erase("digest")
	if (
		Data.digest(body) != ending.get("digest")
		or not Config.hex_string(session, 32)
		or not Config.integer(ending.get("episode"), 3, 5)
		or not ending.get("script") is Dictionary
		or not Ending._script_valid(ending.script, ending.episode)
		or ending.script.jump_back_to_episode1 != true
	):
		return {}
	var seed := "0" + Data.digest({"credits": ending.digest, "session": session}).left(15)
	var script := {
		"stop": "shop",
		"screens": [{"directive": "]M", "text": PackedStringArray()}],
		"episode_credits": {"ending": ending.digest, "episode": ending.episode, "seed": seed}
	}
	return Data.prepare(script, ending.digest, {}, "")


static func valid(descriptor: Dictionary) -> bool:
	if not Data.valid(descriptor):
		return false
	var script: Dictionary = descriptor.script
	var credits: Variant = script.get("episode_credits")
	return (
		script.size() == 3
		and script.stop == "shop"
		and script.screens.size() == 1
		and script.screens[0] == {"directive": "]M", "text": PackedStringArray()}
		and credits is Dictionary
		and credits.size() == 3
		and credits.get("ending") == descriptor.source
		and Config.integer(credits.get("episode"), 3, 5)
		and Config.hex_string(credits.get("seed"), 16)
		and credits.seed[0] == "0"
		and descriptor.context == {"warning_red": false, "use_last_bank": false}
	)

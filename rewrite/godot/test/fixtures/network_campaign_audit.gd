## Structural audit only: native scripts, fixed boundary contexts, no simulation.
extends RefCounted

const Story := preload("res://scripts/network_story_script.gd")
const Entry := preload("res://scripts/network_episode_entry.gd")
const DIFFICULTIES := [1, 2, 3, 4, 6, 8]
const SHIPS := [11, 13, 2]


## Only record lengths and the first decrypted byte are needed to count '*'.
static func section_count(bytes: PackedByteArray) -> int:
	var cursor := 0
	var count := 0
	while cursor < bytes.size():
		var length := int(bytes[cursor])
		cursor += 1
		if cursor + length > bytes.size():
			return -1
		if length > 0 and (int(bytes[cursor]) ^ 204) == 42:
			count += 1
		cursor += length
	return count


static func contexts() -> Array:
	var result := []
	for difficulty in DIFFICULTIES:
		for ship in SHIPS:
			for alive in [false, true]:
				for cubes in [0, 4]:
					result.append([difficulty, ship, alive, cubes])
	return result


static func holds(script: Dictionary) -> Array:
	var result := []
	if script.get("stop") not in ["level", "shop", "episode_end"]:
		result.append("unsupported_stop")
	if script.get("autosave", false):
		result.append("autosave")
	if script.has("mini_game"):
		result.append("mini_game")
	var display := script.duplicate(true)
	display.stop = "level"
	display.autosave = false
	display.erase("mini_game")
	if not Story.valid_script(display):
		result.append("unsupported_story")
	if script.get("stop") in ["level", "shop"] and not Entry._music_accounted(script):
		result.append("unplayed_songs")
	if script.get("stop") == "level" and not script.get("map", PackedInt32Array()).is_empty():
		result.append("unapplied_level_map")
	return result


static func collect(data_dir: String, campaign: RefCounted, native_build: String) -> Dictionary:
	var matrix := contexts()
	var report := {
		"format_version": 1,
		"finding_scope":
		"Cross-episode entry/post-shop projection checks; ordinary continuation and ending owners have separate policies",
		"native_build": native_build,
		"contexts": matrix,
		"two_player_or_action": true,
		"timed_battle_selection": 0,
		"episodes": [],
		"calls": 0
	}
	for episode in range(1, 6):
		var path := data_dir.path_join("levels%d.dat" % episode)
		var count := section_count(FileAccess.get_file_as_bytes(path))
		if count <= 0 or not campaign.episode_available(episode):
			return {}
		var rows := []
		var scripts := {}
		var stops := {}
		var blocked := {}
		for section in range(1, count + 1):
			var variants := {}
			for context in matrix:
				var script: Dictionary = campaign.run_script(
					episode, section, context[0], context[1], context[2], context[3], true, 0
				)
				report.calls += 1
				var digest := Story.digest(script)
				if digest.is_empty():
					return {}
				var pending := holds(script)
				stops[script.stop] = stops.get(script.stop, 0) + 1
				for reason in pending:
					blocked[reason] = blocked.get(reason, 0) + 1
				if not variants.has(digest):
					var directives := []
					for page in script.get("screens", []):
						directives.append(page.directive)
					variants[digest] = {
						"digest": digest,
						"resolved_section": script.get("section", 0),
						"stop": script.stop,
						"level_file": script.get("lvl_file_num", 0),
						"next_level": script.get("next_level", 0),
						"holds": pending,
						"directives": directives,
						"map": Array(script.get("map", PackedInt32Array())),
						"optional_mini_game": script.get("extra_game", false),
						"songs": Array(script.get("songs", PackedInt32Array())),
						"song_buy": script.get("song_buy", -1),
						"save_level": script.get("save_level", -1),
						"cube_max": script.get("cube_max", -1),
						"contexts": []
					}
				variants[digest].contexts.append(context.duplicate())
				# Exact native results retained transiently for the default-chain audit.
				scripts[[section, context]] = script
			rows.append({"section": section, "variants": variants.values()})
		var chains := []
		for context in matrix:
			var section := 1
			var visited := {}
			var steps := []
			var outcome := ""
			var last_stop := ""
			while true:
				if visited.has(section):
					outcome = "cycle"
					break
				if section < 1 or section > count:
					outcome = "out_of_range"
					break
				visited[section] = true
				var script: Dictionary = scripts[[section, context]]
				var pending := holds(script)
				if last_stop == "shop" and script.stop == "shop":
					pending.append("nested_shop")
				var next := 0
				if script.stop == "shop":
					var map: PackedInt32Array = script.get("map", PackedInt32Array())
					next = script.section + 1 if map.is_empty() else int(map[-1])
				elif script.stop == "level":
					next = script.next_level
				steps.append(
					{
						"section": section,
						"resolved_section": script.get("section", 0),
						"stop": script.stop,
						"holds": pending,
						"next_section": next
					}
				)
				if next == 0:
					outcome = script.stop
					break
				last_stop = script.stop
				section = next
			chains.append({"context": context.duplicate(), "outcome": outcome, "steps": steps})
		report.episodes.append(
			{
				"episode": episode,
				"section_count": count,
				"sha256": FileAccess.get_sha256(path),
				"stops": stops,
				"holds": blocked,
				"sections": rows,
				"default_chains": chains
			}
		)
	return report

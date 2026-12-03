## Approved detached input ownership; no artwork, device polling or activation.
extends RefCounted

const Entry := preload("res://scripts/network_mini_game_entry.gd")
const Config := preload("res://scripts/network_configuration.gd")
const Wire := preload("res://scripts/network_protocol.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Touch := preload("res://scripts/network_touch_inputs.gd")


static func build(entry: Entry, delay: int, dedicated_special: bool) -> Dictionary:
	if entry == null or not Config.integer(delay, 0, 8):
		return {}
	var source := entry.descriptor()
	if source.is_empty():
		return {}
	var galaga: bool = source.script.mini_game.modes[1] == 1
	var profile := {
		"format_version": 1,
		"entry": source.digest,
		"galaga": galaga,
		"input_delay": delay,
		"dedicated_special": dedicated_special and not galaga,
		"primary": 1,
		"companion": 2 if galaga else 0,
		"ending": 1,
		"held": true
	}
	profile["digest"] = Data.digest(profile)
	return profile


static func valid(profile: Dictionary) -> bool:
	if profile.size() != 10 or not Config.integer(profile.get("format_version"), 1, 1):
		return false
	for field in ["galaga", "dedicated_special", "held"]:
		if not profile.get(field) is bool:
			return false
	if not profile.held or (profile.galaga and profile.dedicated_special):
		return false
	if not Config.integer(profile.get("input_delay"), 0, 8) or not Config.hex_string(profile.get("entry"), 64):
		return false
	if (
		not Config.integer(profile.get("primary"), 1, 1)
		or not Config.integer(profile.get("ending"), 1, 1)
		or not Config.integer(profile.get("companion"), 2 if profile.galaga else 0, 2 if profile.galaga else 0)
	):
		return false
	var body := profile.duplicate(true)
	body.erase("digest")
	return Config.hex_string(profile.get("digest"), 64) and Data.digest(body) == profile.digest


static func valid_for(profile: Dictionary, entry: Entry) -> bool:
	return valid(profile) and profile == build(entry, profile.input_delay, profile.dedicated_special)


static func neutral_frame(player: int, profile: Dictionary) -> Dictionary:
	var frame := Wire.neutral_frame()
	if player == 1 and profile.dedicated_special:
		frame.mask = Game.MASK_DEDICATED_SPECIAL
	return frame


static func valid_frame(frame: Dictionary, player: int, profile: Dictionary) -> bool:
	if player not in [1, 2] or not valid(profile) or not Wire.valid_frame(frame):
		return false
	if absi(frame.mouse_dx) > Touch.MAX_DELTA or absi(frame.mouse_dy) > Touch.MAX_DELTA:
		return false
	if frame.analog_x != 0 or frame.analog_y != 0:
		return false
	var dedicated: bool = frame.mask & 0x100 != 0
	var special: bool = frame.mask & 0x200 != 0
	if (dedicated or special) and (player != 1 or not profile.dedicated_special):
		return false
	return not special or dedicated

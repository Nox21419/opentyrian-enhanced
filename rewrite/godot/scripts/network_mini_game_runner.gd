## Approved mini-game runner; the live owner requires a separate handoff receipt.
extends "res://scripts/network_touch_runner.gd"

const MiniPolicy := preload("res://scripts/network_mini_game_inputs.gd")
const Entry := preload("res://scripts/network_mini_game_entry.gd")
var _entry: Entry
const ReplayFlight := preload("res://scripts/network_mini_game_replay_flight.gd")
var _replay_flight: ReplayFlight


func activate(_sim: Node, _config: Dictionary, _session: String, _epoch: int, _player: int) -> bool:
	stop()
	return _fail("mini_game_requires_owned_entry")


func activate_continuation(_sim: Node, _request: Dictionary, _session: String, _epoch: int, _player: int) -> bool:
	stop()
	return _fail("mini_game_requires_owned_entry")


## Caller owns the prepared node and must agree its profile before live adoption.
## Fresh mode/loadout checks are not a content/seed or peer activation receipt.
func activate_mini_game(sim: Node, profile: Dictionary, entry: Entry, session: String, epoch: int, player: int) -> bool:
	stop()
	if not MiniPolicy.valid_for(profile, entry) or not is_instance_valid(sim):
		return _fail("invalid_mini_game_input_profile")
	if not _valid_start(sim, profile, entry.descriptor().script):
		return false
	if not _activate(sim, profile, session, epoch, player, false):
		return false
	_entry = entry
	return true


func activate_replay(flight: ReplayFlight, session: String, epoch: int, player: int) -> bool:
	stop()
	if flight == null or not flight.current():
		return _fail("invalid_replay_flight")
	var identity := flight.identity()
	var preparation := flight.preparation()
	if (
		session != identity.session
		or epoch != identity.epoch
		or not MiniPolicy.valid(preparation.profile)
		or preparation.profile.entry != identity.entry
	):
		return _fail("invalid_replay_input_profile")
	var sim := flight.native_for_binding()
	if not _valid_start(sim, preparation.profile, preparation.script):
		return false
	if not _activate(sim, preparation.profile, session, epoch, player, false):
		return false
	_replay_flight = flight
	return true


func _valid_start(sim: Node, profile: Dictionary, script: Dictionary) -> bool:
	if not sim.has_method("mode_hud") or not sim.has_method("loadout"):
		return _fail("invalid_mini_game_input_node")
	var mode: Dictionary = sim.mode_hud()
	for field in ["galaga", "two_player", "one_player_action"]:
		if not mode.get(field) is bool:
			return _fail("invalid_mini_game_start_mode")
	if mode.get("galaga") != profile.galaga or mode.get("two_player") != false or mode.get("one_player_action") != true:
		return _fail("invalid_mini_game_start_mode")
	if sim.loadout() != script.mini_game.loadout:
		return _fail("invalid_mini_game_start_loadout")
	return true


func stop() -> void:
	super.stop()
	_entry = null
	_replay_flight = null


func _supports_configuration(config: Dictionary, continuation: bool) -> bool:
	return not continuation and MiniPolicy.valid(config)


func _valid_frame(frame: Dictionary, player: int) -> bool:
	return MiniPolicy.valid_frame(frame, player, _config)


func _neutral_frames() -> Array:
	return [MiniPolicy.neutral_frame(1, _config), MiniPolicy.neutral_frame(2, _config)]


func _project_frames(frames: Array) -> Array:
	# Galaga's native gate processes P2 only when its companion is present.
	# Feeding the current P2 frame avoids a display/prior-tick activation decision.
	return frames if _config.galaga else [frames[0], MiniPolicy.neutral_frame(2, _config)]


func _global_new_key(first: Dictionary, _second: Dictionary) -> bool:
	return first.new_key


func _running() -> bool:
	if _active and _replay_flight != null:
		if not _replay_flight.current() or _replay_flight.identity().get("entry") != _config.get("entry"):
			return _fail("replay_input_owner_changed")
	elif _active and (_entry == null or _entry.descriptor().get("digest") != _config.get("entry")):
		return _fail("mini_game_input_entry_changed")
	return super._running()

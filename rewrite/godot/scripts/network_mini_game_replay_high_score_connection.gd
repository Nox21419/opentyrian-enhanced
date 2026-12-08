## Detached current-provider owner; only host binds the maintained score writer.
extends "res://scripts/network_high_score_connection.gd"

const ReplayModel := preload("res://scripts/network_mini_game_replay_high_scores.gd")
const ReplayFlow := preload("res://scripts/network_mini_game_replay_high_score_flow.gd")
const ReplayWire := preload("res://scripts/network_mini_game_replay_high_score_wire.gd")
var _provider := Callable()
var _inputs := {}
var _context := {}
var _path := ""


func begin_replay(context: Dictionary, provider: Callable, path: String) -> bool:
	if not error.is_empty() or not provider.is_valid():
		return false
	var current: Variant = provider.call()
	if not current is Dictionary or current.size() != 2:
		return _fail("replay_high_score_inputs_required")
	if flow != null:
		return context == _context and current == _inputs and path == _path and provider == _provider and _live()
	var probe := ReplayFlow.new()
	if not probe.configure_replay(context, current, Scores.default_high_scores()[11], Time.get_ticks_msec()):
		return _fail(probe.error)
	_provider = provider
	_inputs = current.duplicate(true)
	_context = context.duplicate(true)
	_path = path
	sequence = context.decision
	var rows := []
	if context.player == 1:
		var model := ReplayModel.new()
		if not model.begin_replay(current.ending, current.publication, Scores.default_high_scores()[11]):
			return _fail(model.error)
		var candidate := Profile.new()
		if not _live() or not candidate.begin_current(path, model.table, model.source):
			return _fail("invalid_replay_high_score_profile" if candidate.error.is_empty() else candidate.error)
		profile = candidate
		if not _live():
			return _fail("changed_replay_high_score_source")
		rows = profile.bank()[model.table]
	flow = ReplayFlow.new()
	return flow.configure_replay(context, current, rows, Time.get_ticks_msec()) or _fail(flow.error)


func _live() -> bool:
	return (
		error.is_empty()
		and _provider.is_valid()
		and _provider.call() == _inputs
		and (profile == null or (profile.error.is_empty() and profile._hash() == profile.get("_file_hash")))
	)


func receive(message: Dictionary) -> bool:
	return (_live() or _fail("changed_replay_high_score_source")) and super.receive(message)


func receive_packet(packet: PackedByteArray) -> bool:
	var message := ReplayWire.decode(packet, 3 - int(_context.get("player", 0)))
	return not message.is_empty() and receive(message)


func settle(transport: Node) -> bool:
	return (_live() or _fail("changed_replay_high_score_source")) and super.settle(transport)


func snapshot() -> Dictionary:
	return flow.snapshot() if flow != null and _live() else {}


func checkpoint() -> Dictionary:
	if not error.is_empty() or flow == null or not flow.complete() or not _live():
		return {}
	var result := {
		"domain": "replay_high_score_completion",
		"ending": _inputs.ending.digest,
		"publication": _inputs.publication.digest,
		"context": _context.duplicate(true),
		"stage": flow.snapshot(),
		"held": true,
	}
	result["digest"] = preload("res://scripts/network_story_script.gd").digest(result)
	return result


func _encode_message(message: Dictionary) -> PackedByteArray:
	return ReplayWire.encode(message)

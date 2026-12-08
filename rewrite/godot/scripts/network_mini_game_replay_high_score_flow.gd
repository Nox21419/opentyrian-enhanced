## Original stage semantics with independently verified replay input snapshots.
extends "res://scripts/network_high_score_flow.gd"

const ReplayModel := preload("res://scripts/network_mini_game_replay_high_scores.gd")
const ReplayWire := preload("res://scripts/network_mini_game_replay_high_score_wire.gd")


func configure_replay(context: Dictionary, inputs: Dictionary, rows: Array, now: int) -> bool:
	if (
		inputs.size() != 2
		or not inputs.get("ending") is Dictionary
		or not inputs.get("publication") is Dictionary
		or not ReplayModel.inputs_valid(inputs.ending, inputs.publication)
		or context.get("decision") != 1
		or context.get("player") != inputs.publication.receipt.player
	):
		return _fail("invalid_replay_high_score_context")
	for field in ["session", "epoch", "tick"]:
		if context.get(field) != inputs.ending.ending.get(field):
			return _fail("invalid_replay_high_score_context")
	return _configure(context, [inputs.ending, inputs.publication], rows, now)


func _begin_rows(rows: Array, now: int) -> bool:
	_model = ReplayModel.new()
	if not _model.begin_replay(_inputs[0], _inputs[1], rows):
		return _fail(_model.error)
	_next_entry(now)
	return true


func _message_valid(message: Dictionary) -> bool:
	return ReplayWire.valid(message)

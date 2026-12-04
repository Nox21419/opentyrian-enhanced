extends "res://scripts/network_high_score_flow.gd"

const RestoredModel := preload("res://scripts/network_mini_game_high_scores.gd")
const RestoredWire := preload("res://scripts/network_mini_game_high_score_wire.gd")


func configure_restored(context: Dictionary, plan: Dictionary, rows: Array, now: int) -> bool:
	if context.get("decision") != 1:
		return _fail("invalid_restored_high_score_context")
	for field in ["session", "epoch", "tick"]:
		if context.get(field) != plan.get(field):
			return _fail("invalid_restored_high_score_context")
	return _configure(context, [plan], rows, now)


func _begin_rows(rows: Array, now: int) -> bool:
	_model = RestoredModel.new()
	if not _model.begin_restored(_inputs[0], rows):
		return _fail(_model.error)
	_next_entry(now)
	return true


func _message_valid(message: Dictionary) -> bool:
	return RestoredWire.valid(message)

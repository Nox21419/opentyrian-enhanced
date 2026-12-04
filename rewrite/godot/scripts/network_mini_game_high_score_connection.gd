extends "res://scripts/network_high_score_connection.gd"

const RestoredModel := preload("res://scripts/network_mini_game_high_scores.gd")
const RestoredFlow := preload("res://scripts/network_mini_game_high_score_flow.gd")
const RestoredWire := preload("res://scripts/network_mini_game_high_score_wire.gd")
var _plan := {}


func begin_restored(context: Dictionary, plan: Dictionary, path: String) -> bool:
	if flow != null:
		return _plan == plan and sequence == context.decision
	var probe := RestoredModel.new()
	if not probe.begin_restored(plan, Scores.default_high_scores()[11]):
		return _fail(probe.error)
	sequence = context.decision
	_plan = plan.duplicate(true)
	var rows := []
	if context.player == 1:
		profile = Profile.new()
		if not profile.begin_current(path, probe.table, plan.digest):
			return _fail(profile.error)
		rows = profile.bank()[probe.table]
	flow = RestoredFlow.new()
	return flow.configure_restored(context, plan, rows, Time.get_ticks_msec()) or _fail(flow.error)


func _encode_message(message: Dictionary) -> PackedByteArray:
	return RestoredWire.encode(message)

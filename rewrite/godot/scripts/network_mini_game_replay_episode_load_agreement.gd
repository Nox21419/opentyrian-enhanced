## Loading-only progress deadlines; preserve all inherited send/state checks.
extends "res://scripts/network_episode_load_agreement.gd"

const ReplayWire := preload("res://scripts/network_mini_game_replay_episode_load_protocol.gd")
const PROGRESS_TIMEOUT_MS := 60000
const MAX_ELAPSED_MS := 180000
var _absolute_deadline := 0


func _init() -> void:
	super(ReplayWire)


func begin(context: Dictionary, manifest: String, diagnostic: String) -> bool:
	if not super.begin(context, manifest, diagnostic):
		return false
	var now := Time.get_ticks_msec()
	_absolute_deadline = now + MAX_ELAPSED_MS
	_deadline = now + PROGRESS_TIMEOUT_MS
	return true


func receive(packet: PackedByteArray) -> bool:
	var phase := _phase
	if not super.receive(packet):
		return false
	if _phase > phase:
		_deadline = Time.get_ticks_msec() + PROGRESS_TIMEOUT_MS
	return true


func settle(transport: Node) -> bool:
	var sent := _sent.size()
	if not super.settle(transport):
		return false
	if _sent.size() > sent:
		_deadline = Time.get_ticks_msec() + PROGRESS_TIMEOUT_MS
	return true


func poll() -> bool:
	if _absolute_deadline > 0 and not complete() and Time.get_ticks_msec() >= _absolute_deadline:
		return _fail("replay_episode_load_elapsed_timeout")
	return super.poll()

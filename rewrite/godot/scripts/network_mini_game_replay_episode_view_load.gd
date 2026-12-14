## Send-accounted preparation readiness only. Never prepares or adopts a target.
extends RefCounted

const Wire := preload("res://scripts/network_mini_game_replay_episode_view_protocol.gd")
const TIMEOUT_MS := 120000
var error := ""
var _message := {}
var _sent := false
var _remote := false
var _deadline := 0


func begin(context: Dictionary, manifest: String, diagnostic: String) -> bool:
	if not _message.is_empty() or context.size() != 5:
		return _fail("invalid_replay_view_load_context")
	var message := context.duplicate()
	message["kind"] = "ready"
	message["manifest"] = manifest
	message["diagnostic"] = diagnostic
	if not Wire.valid(message):
		return _fail("invalid_replay_view_load_context")
	_message = message
	_deadline = Time.get_ticks_msec() + TIMEOUT_MS
	return true


func matches(context: Dictionary, manifest: String, diagnostic: String) -> bool:
	if not poll() or context.size() != 5:
		return false
	for field in ["session", "epoch", "tick", "decision", "player"]:
		if context.get(field) != _message.get(field):
			return false
	return _message.manifest == manifest and _message.diagnostic == diagnostic


func announce(transport: Node) -> bool:
	if not poll():
		return false
	if not _sent:
		if not is_instance_valid(transport) or transport.send_packet(Wire.encode(_message)) != OK:
			return _fail("replay_view_load_send_failed")
		_sent = true
	return true


func receive(packet: PackedByteArray) -> bool:
	if not poll():
		return false
	var message := Wire.decode(packet, 3 - _message.player)
	if message.is_empty():
		return _fail("invalid_replay_view_load_packet")
	var expected := _message.duplicate()
	expected.player = 3 - _message.player
	if message != expected:
		return _fail("replay_view_load_state_mismatch")
	_remote = true
	return true


func complete() -> bool:
	return error.is_empty() and _sent and _remote


func poll() -> bool:
	if not error.is_empty():
		return false
	if _message.is_empty() or (not complete() and Time.get_ticks_msec() >= _deadline):
		return _fail("replay_view_load_timeout")
	return true


func _fail(reason: String) -> bool:
	error = reason
	return false

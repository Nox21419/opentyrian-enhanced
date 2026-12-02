## Five-message comparison of independently owned target preparations.
## Receipt is permission data only; no epoch/runner/history adoption occurs here.
extends RefCounted

const Wire := preload("res://scripts/network_episode_load_protocol.gd")
const Data := preload("res://scripts/network_story_script.gd")
const TIMEOUT_MS := 30000
var _wire: Script = Wire
var error := ""
var _context := {}
var _manifest := ""
var _diagnostic := ""
var _phase := 0
var _deadline := 0
var _sent := {}
var _outbox: Array[Dictionary] = []


func _init(wire: Script = Wire) -> void:
	_wire = wire


func begin(context: Dictionary, manifest: String, diagnostic: String) -> bool:
	if not _context.is_empty() or context.size() != 5:
		return _fail("invalid_episode_load_context")
	var probe := context.duplicate()
	probe["kind"] = "offer" if context.get("player") == 1 else "ready"
	probe["manifest"] = manifest
	probe["diagnostic"] = diagnostic
	if not _wire.valid(probe):
		return _fail("invalid_episode_load_context")
	_context = context.duplicate()
	_manifest = manifest
	_diagnostic = diagnostic
	_deadline = Time.get_ticks_msec() + TIMEOUT_MS
	return true


func matches(manifest: String, diagnostic: String) -> bool:
	return poll() and manifest == _manifest and diagnostic == _diagnostic


func offer() -> bool:
	if not poll() or _context.player != 1:
		return false
	if _phase == 0:
		_phase = 1
		_queue("offer")
	return true


func receive(packet: PackedByteArray) -> bool:
	if not poll():
		return false
	var message: Dictionary = _wire.decode(packet, 3 - _context.player)
	if message.is_empty():
		return _fail("invalid_episode_load_packet")
	if message.session != _context.session or message.epoch < _context.epoch:
		return true
	for field in ["epoch", "tick", "decision"]:
		if message[field] != _context[field]:
			return _fail("episode_load_context_mismatch")
	if message.manifest != _manifest or message.diagnostic != _diagnostic:
		return _fail("episode_load_state_mismatch")
	match message.kind:
		"offer":
			if _phase == 0:
				_phase = 1
				_queue("ready")
		"ready":
			if not _sent.has("offer"):
				return _fail("episode_load_ready_before_offer_send")
			if _phase == 1:
				_phase = 2
				_queue("commit")
		"commit":
			if not _sent.has("ready"):
				return _fail("episode_load_commit_before_ready_send")
			if _phase == 1:
				_phase = 2
				_queue("ack")
		"ack":
			if not _sent.has("commit"):
				return _fail("episode_load_ack_before_commit_send")
			if _phase == 2:
				_phase = 3
				_queue("release")
		"release":
			if not _sent.has("ack"):
				return _fail("episode_load_release_before_ack_send")
			_phase = 3
	return true


func settle(transport: Node) -> bool:
	if not poll():
		return false
	if not is_instance_valid(transport):
		return _fail("episode_load_send_failed")
	for message in _outbox:
		if transport.send_packet(_wire.encode(message)) != OK:
			return _fail("episode_load_send_failed")
		_sent[message.kind] = true
	_outbox.clear()
	return true


func complete() -> bool:
	return (
		error.is_empty()
		and _phase == 3
		and _outbox.is_empty()
		and _sent.has("release" if _context.get("player") == 1 else "ack")
	)


func receipt() -> Dictionary:
	if not poll() or not complete():
		return {}
	var result := _context.duplicate()
	result.erase("player")
	result["next_epoch"] = _context.epoch + 1
	result["manifest"] = _manifest
	result["diagnostic"] = _diagnostic
	result["digest"] = Data.digest(result)
	return result


func poll() -> bool:
	if not error.is_empty():
		return false
	if _context.is_empty() or (not complete() and Time.get_ticks_msec() >= _deadline):
		return _fail("episode_load_timeout")
	return true


func _queue(kind: String) -> void:
	var message := _context.duplicate()
	message["kind"] = kind
	message["manifest"] = _manifest
	message["diagnostic"] = _diagnostic
	_outbox.append(message)


func _fail(reason: String) -> bool:
	error = reason
	_outbox.clear()
	return false

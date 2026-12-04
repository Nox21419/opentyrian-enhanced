## Agreement for an independently derived original Start choice. No RNG/scene/native access.
extends RefCounted

const Wire := preload("res://scripts/network_episode_shop_protocol.gd")
const Config := preload("res://scripts/network_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")
const TIMEOUT_MS := 30000
var error := ""
var _wire: Script = Wire

var _context := {}
var _choice := {}
var _deadline := 0
var _proposed := false
var _accepted := false
var _offer_sent := false
var _ack_sent := false
var _committed := false
var _flushed := false
var _outbox: Array[Dictionary] = []


func _init(wire: Script = Wire) -> void:
	_wire = wire


func begin(context: Dictionary, choice: Dictionary) -> bool:
	if not _context.is_empty() or context.size() != 5 or not Config.hex_string(context.get("session"), 32):
		return _fail("invalid_episode_shop_context")
	for field in ["player", "decision", "epoch", "tick"]:
		if not Config.integer(context.get(field), 1, 2 if field in ["player", "decision"] else 0xffffffff):
			return _fail("invalid_episode_shop_context")
	var body := choice.duplicate(true)
	body.erase("digest")
	if (
		choice.get("action") != "arcade_start"
		or choice.get("sequence") != context.decision
		or not Config.hex_string(choice.get("digest"), 64)
		or not Config.hex_string(choice.get("source_entry"), 64)
		or Data.digest(body) != choice.digest
	):
		return _fail("invalid_episode_shop_choice")
	_context = context.duplicate()
	_choice = choice.duplicate(true)
	_deadline = Time.get_ticks_msec() + TIMEOUT_MS
	return true


func candidate_digest() -> String:
	return _choice.get("digest", "")


func entry_digest() -> String:
	return _choice.get("source_entry", "")


func propose() -> bool:
	if not poll() or _context.player != 1:
		return false
	if not _proposed:
		_proposed = true
		_flushed = false
		_outbox.append(_message("offer"))
	return true


func receive(packet: PackedByteArray) -> bool:
	if not poll():
		return false
	var message: Dictionary = _wire.decode(packet, 3 - _context.player)
	if message.is_empty():
		return _fail("invalid_episode_shop_packet")
	if message.session != _context.session or message.epoch < _context.epoch:
		return true
	for field in ["epoch", "tick", "decision"]:
		if message[field] != _context[field]:
			return _fail("episode_shop_context_mismatch")
	if message.entry != entry_digest() or message.digest != candidate_digest():
		return _fail("episode_shop_choice_mismatch")
	match message.kind:
		"offer":
			if not _accepted:
				_accepted = true
				_flushed = false
				_outbox.append(_message("ack"))
		"ack":
			if not _proposed or not _offer_sent:
				return _fail("episode_shop_ack_before_offer_send")
			if not _committed:
				_committed = true
				_flushed = false
				_outbox.append(_message("commit"))
		"commit":
			if not _accepted or not _ack_sent:
				return _fail("episode_shop_commit_before_ack_send")
			_committed = true
	return true


func settle(transport: Node) -> bool:
	if not poll():
		return false
	if not is_instance_valid(transport):
		return _fail("episode_shop_send_failed")
	for message in _outbox:
		var packet: PackedByteArray = _wire.encode(message)
		if packet.is_empty() or transport.send_packet(packet) != OK:
			return _fail("episode_shop_send_failed")
		if message.kind == "offer":
			_offer_sent = true
		elif message.kind == "ack":
			_ack_sent = true
	_outbox.clear()
	_flushed = true
	return true


func complete() -> bool:
	return error.is_empty() and _committed and _flushed


func result() -> Dictionary:
	return _choice.duplicate(true) if complete() else {}


func poll() -> bool:
	if not error.is_empty():
		return false
	if _context.is_empty() or (not complete() and Time.get_ticks_msec() >= _deadline):
		return _fail("episode_shop_timeout")
	return true


func _message(kind: String) -> Dictionary:
	return {
		"kind": kind,
		"player": _context.player,
		"session": _context.session,
		"epoch": _context.epoch,
		"tick": _context.tick,
		"decision": _context.decision,
		"entry": entry_digest(),
		"digest": candidate_digest()
	}


func _fail(reason: String) -> bool:
	error = reason
	return false

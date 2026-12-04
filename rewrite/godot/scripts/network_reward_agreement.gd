## One retained host choice; no Game/native/profile mutation or RNG.
extends RefCounted

const Model := preload("res://scripts/network_episode_reward.gd")
const Ending := preload("res://scripts/network_episode_end.gd")
const Wire := preload("res://scripts/network_reward_protocol.gd")
const Config := preload("res://scripts/network_configuration.gd")
const TIMEOUT_MS := 30000
var error := ""
var _context := {}
var _inputs := []
var _ending := ""
var _outcome := {}
var _committed := false
var _flushed := false
var _deadline := 0
var _offer_sent := false
var _ack_sent := false
var _outbox: Array[Dictionary] = []


func begin(
	context: Dictionary, config: Dictionary, record: Dictionary, proposal: Dictionary, history: Dictionary
) -> bool:
	var ending := Ending.build(config, record, proposal, history)
	if ending.is_empty() or context.get("decision") != proposal.sequence or context.get("tick") != record.tick:
		return _fail("invalid_reward_source")
	return _configure(context, [config, record, proposal, history], ending.digest)


func _configure(context: Dictionary, inputs: Array, ending: String) -> bool:
	if not _context.is_empty() or context.size() != 5 or not Config.hex_string(context.get("session"), 32):
		return _fail("invalid_reward_context")
	for field in ["player", "decision", "epoch", "tick"]:
		if not Config.integer(context.get(field), 1, 2 if field in ["player", "decision"] else 0xffffffff):
			return _fail("invalid_reward_context")
	_context = context.duplicate()
	_inputs = inputs.duplicate(true)
	_ending = ending
	_deadline = Time.get_ticks_msec() + TIMEOUT_MS
	return true


func ending_digest() -> String:
	return _ending


func propose(roll: int) -> bool:
	if not poll() or _context.player != 1:
		return false
	if not _outcome.is_empty():
		return true if _outcome.roll == roll else _fail("conflicting_reward_choice")
	_outcome = _build(roll)
	if _outcome.is_empty():
		return _fail("invalid_reward_choice")
	_flushed = false
	_outbox.append(_message("offer"))
	return true


func receive(packet: PackedByteArray) -> bool:
	if not poll():
		return false
	var message := _decode(packet, 3 - _context.player)
	if message.is_empty():
		return _fail("invalid_reward_packet")
	if message.session != _context.session or message.epoch < _context.epoch:
		return true
	if message.ending != _ending:
		return _fail("reward_source_mismatch")
	for field in ["epoch", "tick", "decision"]:
		if message[field] != _context[field]:
			return _fail("reward_context_mismatch")
	if message.kind == "offer" and _outcome.is_empty():
		_outcome = _build(message.roll)
		if _outcome.is_empty() or _outcome.digest != message.digest:
			return _fail("reward_outcome_mismatch")
		_flushed = false
		_outbox.append(_message("ack"))
		return true
	if _outcome.is_empty():
		return _fail("reward_before_offer")
	if message.roll != _outcome.roll or message.digest != _outcome.digest:
		return _fail("conflicting_reward_choice")
	if not _committed and message.kind == "ack":
		if not _offer_sent:
			return _fail("reward_ack_before_offer_send")
		_committed = true
		_flushed = false
		_outbox.append(_message("commit"))
	elif message.kind == "commit":
		if not _ack_sent:
			return _fail("reward_commit_before_ack_send")
		_committed = true
	return true


func settle(transport: Node) -> bool:
	if not poll():
		return false
	if not is_instance_valid(transport):
		return _fail("reward_send_failed")
	for message in _outbox:
		if transport.send_packet(_encode(message)) != OK:
			return _fail("reward_send_failed")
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
	return _outcome.duplicate(true) if complete() else {}


func poll() -> bool:
	if not error.is_empty():
		return false
	if _context.is_empty() or (not complete() and Time.get_ticks_msec() >= _deadline):
		return _fail("reward_timeout")
	return true


func _message(kind: String) -> Dictionary:
	return {
		"kind": kind,
		"player": _context.player,
		"session": _context.session,
		"epoch": _context.epoch,
		"tick": _context.tick,
		"decision": _context.decision,
		"ending": _ending,
		"roll": _outcome.roll,
		"digest": _outcome.digest
	}


func _fail(reason: String) -> bool:
	error = reason
	return false


func _build(roll: int) -> Dictionary:
	return Model.build(_inputs[0], _inputs[1], _inputs[2], _inputs[3], roll)


func _decode(packet: PackedByteArray, sender: int) -> Dictionary:
	return Wire.decode(packet, sender)


func _encode(message: Dictionary) -> PackedByteArray:
	return Wire.encode(message)

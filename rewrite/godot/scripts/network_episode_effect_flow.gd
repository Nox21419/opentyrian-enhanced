## Pure receipt barrier. Explicit local application is not a filesystem write.
extends RefCounted

const Model := preload("res://scripts/network_episode_effects.gd")
const Wire := preload("res://scripts/network_episode_effect_wire.gd")
const Config := preload("res://scripts/network_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")
const TIMEOUT_MS := 30000
var error := ""
var _descriptor := {}
var _player := 0
var _remote_ready := false
var _local_receipt := ""
var _remote_receipt := ""
var _acknowledged := false
var _deadline := 0
var _outbox: Array[Dictionary] = []


func configure(descriptor: Dictionary, player: int, now: int) -> bool:
	if not _descriptor.is_empty() or not _descriptor_valid(descriptor) or player not in [1, 2] or now < 0:
		return _fail("invalid_episode_effect_context")
	_descriptor = descriptor.duplicate(true)
	_player = player
	_deadline = now + TIMEOUT_MS
	_outbox.append(_message("ready"))
	return true


func may_apply() -> bool:
	return error.is_empty() and not _descriptor.is_empty() and _remote_ready and _local_receipt.is_empty()


func applied(receipt: Dictionary, now: int) -> bool:
	if not poll(now) or not _valid_receipt(receipt):
		return _fail("invalid_episode_effect_receipt") if error.is_empty() else false
	var digest := Data.digest({"descriptor": _descriptor.digest, "player": _player, "receipt": receipt})
	if not _local_receipt.is_empty():
		return true if _local_receipt == digest else _fail("conflicting_local_effect_receipt")
	if not may_apply():
		return false
	_local_receipt = digest
	_outbox.append(_message("applied", digest))
	return true


func receive(message: Dictionary, now: int) -> bool:
	if not poll(now):
		return false
	if not _message_valid(message) or message.player != 3 - _player:
		return _fail("invalid_episode_effect_sender")
	for field in ["session", "epoch", "tick", "decision"]:
		if message[field] != _descriptor[field]:
			return _fail("episode_effect_context_mismatch")
	if message.descriptor != _descriptor.digest:
		return _fail("episode_effect_context_mismatch")
	match message.kind:
		"ready":
			_remote_ready = true
		"applied":
			if not _remote_ready:
				return _fail("episode_effect_before_ready")
			if not _remote_receipt.is_empty() and _remote_receipt != message.receipt:
				return _fail("conflicting_remote_effect_receipt")
			if _remote_receipt.is_empty():
				_remote_receipt = message.receipt
				_outbox.append(_message("ack", message.receipt))
		"ack":
			if _local_receipt.is_empty() or message.receipt != _local_receipt:
				return _fail("invalid_episode_effect_ack")
			_acknowledged = true
	return true


func complete() -> bool:
	return error.is_empty() and not _local_receipt.is_empty() and not _remote_receipt.is_empty() and _acknowledged


func poll(now: int) -> bool:
	if not error.is_empty():
		return false
	if _descriptor.is_empty() or now < 0 or (not complete() and now >= _deadline):
		return _fail("episode_effect_timeout")
	return true


func take_messages() -> Array[Dictionary]:
	var messages: Array[Dictionary] = []
	if error.is_empty():
		messages = _outbox.duplicate(true)
	_outbox.clear()
	return messages


func _message(kind: String, receipt := "") -> Dictionary:
	return {
		"kind": kind,
		"receipt": receipt,
		"player": _player,
		"session": _descriptor.session,
		"epoch": _descriptor.epoch,
		"tick": _descriptor.tick,
		"decision": _descriptor.decision,
		"descriptor": _descriptor.digest
	}


func _valid_receipt(receipt: Dictionary) -> bool:
	if (
		receipt.size() != 5
		or receipt.get("level_name") != "Completed"
		or receipt.get("last_level_name") != "Completed"
		or not Config.hex_string(receipt.get("profile"), 64)
		or (receipt.get("source") != "missing" and not Config.hex_string(receipt.get("source"), 64))
		or not receipt.get("unlocked") is PackedInt32Array
		or receipt.unlocked.size() > 100
	):
		return false
	var seen := {}
	for id in receipt.unlocked:
		if id < 0 or id >= 100 or seen.has(id):
			return false
		seen[id] = true
	return true


func _fail(reason: String) -> bool:
	error = reason
	return false


func _descriptor_valid(descriptor: Dictionary) -> bool:
	return Model.valid(descriptor)


func _message_valid(message: Dictionary) -> bool:
	return Wire.valid(message)

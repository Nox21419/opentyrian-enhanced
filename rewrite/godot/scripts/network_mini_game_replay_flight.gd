## Retained replay native/checkpoint owner. No runner, ticks or backend activation.
extends RefCounted

const Prepared := preload("res://scripts/network_mini_game_replay_preparation.gd")
const Handoff := preload("res://scripts/network_mini_game_replay_handoff.gd")
var error := ""
var _prepared: Prepared
var _native: Node
var _bundle := {}
var _generation := 0


func adopt(handoff: Handoff, prepared: Prepared) -> bool:
	if not error.is_empty() or not _bundle.is_empty() or handoff == null or prepared == null:
		return false
	var generation := _generation
	var bundle := handoff.claim(prepared)
	if bundle.is_empty():
		return false
	if generation != _generation:
		prepared.clear()
		return false
	_prepared = prepared
	_native = prepared.get("_preview")
	_bundle = bundle
	return current()


func current() -> bool:
	if not error.is_empty() or _bundle.is_empty():
		return false
	if (
		_prepared == null
		or not _prepared.get("_consumed")
		or not is_instance_valid(_native)
		or _prepared.get("_preview") != _native
	):
		return _fail("replay_flight_native_changed")
	var context: RefCounted = _prepared.get("_context")
	if context == null or context.identity() != _bundle.preparation.identity:
		return _fail("replay_flight_content_changed")
	return true


func identity() -> Dictionary:
	return _bundle.identity.duplicate(true) if current() else {}


func checkpoint() -> Dictionary:
	return _bundle.checkpoint.duplicate(true) if current() else {}


func preparation() -> Dictionary:
	return _bundle.preparation.duplicate(true) if current() else {}


func native_for_binding() -> Node:
	return _native if current() else null


func clear() -> void:
	_generation += 1
	if _prepared != null and _prepared.get("_preview") == _native:
		_prepared.clear()
	elif is_instance_valid(_native):
		_native.free()
	_prepared = null
	_native = null
	_bundle.clear()
	error = ""


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_native):
		_native.free()


func _fail(reason: String) -> bool:
	clear()
	error = reason
	return false

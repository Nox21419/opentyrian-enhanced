## Retained saved campaign for an agreed replay; no native or ordinary result.
extends RefCounted

const Agreement := preload("res://scripts/network_mini_game_replay_agreement.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _agreement: Agreement
var _descriptor := {}


func capture(agreement: Agreement, state: Dictionary, menu: Dictionary) -> bool:
	if not error.is_empty() or agreement == null:
		return false
	if not _descriptor.is_empty() and (_agreement != agreement or state != _descriptor.campaign):
		return _fail("conflicting_replay_checkpoint")
	var receipt := agreement.receipt(state, menu)
	var intent := agreement.intent(state, menu)
	if receipt.is_empty() or intent.is_empty():
		return false
	var candidate := {
		"domain": "restored_replay_checkpoint",
		"campaign": state.duplicate(true),
		"intent": intent,
		"agreement": receipt,
		"held": true
	}
	candidate["digest"] = Data.digest(candidate)
	if not _descriptor.is_empty() and (_agreement != agreement or candidate != _descriptor):
		return _fail("conflicting_replay_checkpoint")
	_agreement = agreement
	_descriptor = candidate
	return true


func descriptor(state: Dictionary, menu: Dictionary) -> Dictionary:
	if not error.is_empty() or _agreement == null or _descriptor.is_empty():
		return {}
	if state != _descriptor.campaign or _agreement.receipt(state, menu) != _descriptor.agreement:
		_fail("changed_replay_checkpoint_source")
		return {}
	return _descriptor.duplicate(true)


func _fail(reason: String) -> bool:
	error = reason
	_descriptor.clear()
	return false

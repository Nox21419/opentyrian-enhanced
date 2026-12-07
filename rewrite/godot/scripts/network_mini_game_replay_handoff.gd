## Source-bound replay handoff/one-time local claim. No backend/scene activation.
extends RefCounted

const Prepared := preload("res://scripts/network_mini_game_replay_preparation.gd")
const Loaded := preload("res://scripts/network_mini_game_replay_load.gd")
const Exchange := preload("res://scripts/network_episode_load_agreement.gd")
const Wire := preload("res://scripts/network_mini_game_replay_handoff_protocol.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _prepared: Prepared
var _loaded: Loaded
var _exchange: RefCounted
var _descriptor := {}
var _checkpoint := {}
var _parent := {}
var _proposal := {}
var _claimed := false
var _receipt := {}


func begin(context: Dictionary, prepared: Prepared, loaded: Loaded) -> bool:
	if not error.is_empty() or _exchange != null or prepared == null or loaded == null or not loaded.owns(prepared):
		return _fail("invalid_replay_handoff_owner")
	var parent := loaded.receipt()
	var descriptor := prepared.descriptor()
	if not error.is_empty():
		return false
	if parent.is_empty() or descriptor.is_empty() or parent.manifest != descriptor.digest:
		return _fail("replay_handoff_before_prepared_agreement")
	for field in ["session", "epoch", "tick"]:
		if context.get(field) != parent.get(field):
			return _fail("replay_handoff_context_mismatch")
	var checkpoint: Dictionary = prepared.get("_checkpoint").duplicate(true)
	var proposal := {
		"domain": "restored_replay_handoff_proposal",
		"session": parent.session,
		"epoch": parent.epoch,
		"next_epoch": parent.epoch + 1,
		"checkpoint": checkpoint.digest,
		"entry": checkpoint.intent.digest,
		"preparation": descriptor.digest,
		"prepared_receipt": parent.digest,
		"profile": descriptor.profile.digest,
		"diagnostic": descriptor.diagnostic
	}
	proposal["digest"] = Data.digest(proposal)
	var exchange := Exchange.new(Wire)
	if not exchange.begin(context, proposal.digest, descriptor.diagnostic):
		return _fail(exchange.error)
	_prepared = prepared
	_loaded = loaded
	_descriptor = descriptor
	_checkpoint = checkpoint
	_parent = parent
	_proposal = proposal
	_exchange = exchange
	return true


func poll() -> bool:
	if not error.is_empty() or _exchange == null:
		return false
	if not _claimed:
		var prepared := _prepared
		var loaded := _loaded
		var descriptor := _descriptor.duplicate(true)
		var parent := _parent.duplicate(true)
		if prepared == null or loaded == null or not prepared.current():
			return _fail("replay_handoff_owner_changed")
		var receipt := loaded.current_receipt()
		if not error.is_empty() or _exchange == null:
			return false
		if prepared.descriptor() != descriptor or receipt != parent:
			return _fail("replay_handoff_owner_changed")
	return _exchange.poll() or _fail(_exchange.error)


func offer() -> bool:
	if _claimed or not poll():
		return false
	var prepared := _prepared
	if not prepared.verify() or not error.is_empty() or _exchange == null:
		return false
	return _exchange.offer()


## Scheduling only; full provenance checks stay at protocol/claim boundaries.
func poll_deadline() -> bool:
	return error.is_empty() and _exchange != null and (_exchange.poll() or _fail(_exchange.error))


func receive(packet: PackedByteArray) -> bool:
	return poll() and (_exchange.receive(packet) or _fail(_exchange.error))


func settle(transport: Node) -> bool:
	return poll() and (_exchange.settle(transport) or _fail(_exchange.error))


func receipt() -> Dictionary:
	if not poll() or not _exchange.complete():
		return {}
	if _claimed:
		return _receipt.duplicate(true)
	var prepared := _prepared
	if not prepared.verify():
		_fail("replay_handoff_preparation_changed")
		return {}
	if not error.is_empty() or _exchange == null:
		return {}
	var result := {
		"domain": "restored_replay_handoff_agreement",
		"proposal": _proposal.duplicate(true),
		"agreement": _exchange.receipt(),
		"held": true
	}
	result["digest"] = Data.digest(result)
	return result


## One-time authority transfer, never inferred from a receipt dictionary.
func claim(prepared: Prepared) -> Dictionary:
	if _claimed or prepared != _prepared:
		return {}
	var accepted := receipt()
	if accepted.is_empty() or not prepared.consume(_descriptor):
		return {}
	if not error.is_empty() or _exchange == null:
		prepared.clear()
		return {}
	var identity := {
		"domain": "restored_replay_flight",
		"session": _proposal.session,
		"epoch": _proposal.next_epoch,
		"checkpoint": _checkpoint.digest,
		"entry": _checkpoint.intent.digest,
		"handoff": accepted.digest,
		"preparation": _descriptor.digest,
		"prepared_receipt": _parent.digest
	}
	identity["digest"] = Data.digest(identity)
	var bundle := {
		"identity": identity,
		"checkpoint": _checkpoint.duplicate(true),
		"preparation": _descriptor.duplicate(true),
		"handoff": accepted.duplicate(true)
	}
	_claimed = true
	_receipt = accepted
	_prepared = null
	_loaded = null
	return bundle


func stop() -> void:
	_fail("replay_handoff_stopped")


func _fail(reason: String) -> bool:
	error = reason
	_prepared = null
	_loaded = null
	_exchange = null
	_receipt.clear()
	return false

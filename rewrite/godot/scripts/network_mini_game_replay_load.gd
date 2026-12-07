## Detached prepared replay comparison only; held receipt has no next epoch.
extends RefCounted

const Prepared := preload("res://scripts/network_mini_game_replay_preparation.gd")
const Exchange := preload("res://scripts/network_episode_load_agreement.gd")
const Wire := preload("res://scripts/network_mini_game_replay_load_protocol.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _prepared: Prepared
var _exchange: RefCounted
var _descriptor := {}


func begin(context: Dictionary, prepared: Prepared) -> bool:
	if _exchange != null or prepared == null or not prepared.current():
		return _fail("invalid_replay_preparation")
	var descriptor := prepared.descriptor()
	for field in ["session", "epoch", "tick"]:
		if context.get(field) != descriptor.agreement.get(field):
			return _fail("replay_load_context_mismatch")
	var exchange := Exchange.new(Wire)
	if not exchange.begin(context, descriptor.digest, descriptor.diagnostic):
		return _fail(exchange.error)
	_prepared = prepared
	_descriptor = descriptor
	_exchange = exchange
	return true


func poll() -> bool:
	if not error.is_empty() or _exchange == null:
		return false
	if not _prepared.current() or _prepared.descriptor() != _descriptor:
		return _fail("replay_load_owner_changed")
	return _exchange.poll() or _fail(_exchange.error)


func owns(prepared: Prepared) -> bool:
	return prepared == _prepared and poll()


## Scheduling only. Full owner checks remain required at protocol boundaries.
func poll_deadline() -> bool:
	return error.is_empty() and _exchange != null and (_exchange.poll() or _fail(_exchange.error))


func offer() -> bool:
	return poll() and _prepared.verify() and _exchange.offer()


func receive(packet: PackedByteArray) -> bool:
	return poll() and (_exchange.receive(packet) or _fail(_exchange.error))


func settle(transport: Node) -> bool:
	return poll() and (_exchange.settle(transport) or _fail(_exchange.error))


func receipt() -> Dictionary:
	if not poll() or not _exchange.complete() or not _prepared.verify():
		return {}
	return current_receipt()


## Current-owner comparison only; offer/final authority still requires verify.
func current_receipt() -> Dictionary:
	if not poll() or not _exchange.complete():
		return {}
	var result: Dictionary = _exchange.receipt()
	result.erase("next_epoch")
	result.erase("digest")
	result["domain"] = "restored_replay_prepared_agreement"
	result["checkpoint"] = _descriptor.checkpoint
	result["profile"] = _descriptor.profile.digest
	result["seed"] = _descriptor.request.seed
	result["held"] = true
	result["digest"] = Data.digest(result)
	return result


func _fail(reason: String) -> bool:
	error = reason
	return false

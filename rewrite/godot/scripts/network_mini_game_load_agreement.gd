## Full prepared-state comparison only. No activation/epoch/restore authority.
extends RefCounted

const Wire := preload("res://scripts/network_mini_game_load_protocol.gd")
const Exchange := preload("res://scripts/network_episode_load_agreement.gd")
const Prepared := preload("res://scripts/network_mini_game_preparation.gd")
const Identities := preload("res://scripts/network_mini_game_connection.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _prepared: Prepared
var _identities: Identities
var _exchange: RefCounted
var _descriptor := {}
var _parent := {}
var _receipt := {}


func begin(context: Dictionary, prepared: Prepared, identities: Identities) -> bool:
	if _exchange != null or context.size() != 4 or prepared == null or identities == null:
		return _fail("invalid_mini_game_load_context")
	var parent := identities.receipt(2)
	var descriptor := prepared.descriptor()
	if parent.is_empty() or descriptor.is_empty():
		return _fail("mini_game_load_before_entry_agreement")
	var probe := context.duplicate()
	probe.merge(
		{
			"decision": 1,
			"kind": "offer" if context.get("player") == 1 else "ready",
			"manifest": descriptor.digest,
			"diagnostic": descriptor.diagnostic
		}
	)
	if not Wire.valid(probe):
		return _fail("invalid_mini_game_load_context")
	for field in ["session", "epoch", "tick"]:
		if context.get(field) != parent.get(field):
			return _fail("mini_game_load_parent_context_mismatch")
	if parent.identity != descriptor.intent.entry or parent.parent != descriptor.intent.checkpoint:
		return _fail("mini_game_load_parent_mismatch")
	if not prepared.verify():
		return _fail("invalid_mini_game_prepared_state")
	var bound := context.duplicate()
	bound["decision"] = 1
	var exchange := Exchange.new(Wire)
	if not exchange.begin(bound, descriptor.digest, descriptor.diagnostic):
		return _fail(exchange.error)
	_prepared = prepared
	_identities = identities
	_descriptor = descriptor.duplicate(true)
	_parent = parent.duplicate(true)
	_exchange = exchange
	return true


func matches(prepared: Prepared) -> bool:
	return poll() and prepared == _prepared


func offer() -> bool:
	return poll() and _exchange.offer()


func receive(packet: PackedByteArray) -> bool:
	return poll() and (_exchange.receive(packet) or _fail(_exchange.error))


func settle(transport: Node) -> bool:
	if not poll():
		return false
	if not is_instance_valid(transport) or not transport.connected:
		return _fail("mini_game_load_disconnected")
	return _exchange.settle(transport) or _fail(_exchange.error)


func poll() -> bool:
	if not error.is_empty():
		return false
	if _exchange == null or _prepared == null or _identities == null:
		return _fail("mini_game_load_not_started")
	if not _prepared.current() or _prepared.descriptor() != _descriptor or _identities.receipt(2) != _parent:
		return _fail("mini_game_load_owner_changed")
	return _exchange.poll() or _fail(_exchange.error)


func receipt() -> Dictionary:
	if not poll() or not _exchange.complete():
		return {}
	if _receipt.is_empty():
		if not _prepared.verify():
			_fail("mini_game_load_content_changed")
			return {}
		_receipt = {
			"session": _parent.session,
			"epoch": _parent.epoch,
			"tick": _parent.tick,
			"entry_receipt": _parent.digest,
			"preparation": _descriptor.digest,
			"diagnostic": _descriptor.diagnostic,
			"profile": _descriptor.intent.profile.digest,
			"seed": _descriptor.intent.request.seed,
			"held": true
		}
		_receipt["digest"] = Data.digest(_receipt)
	return _receipt.duplicate(true)


func stop() -> void:
	_fail("mini_game_load_stopped")


func _fail(reason: String) -> bool:
	error = reason
	_receipt.clear()
	_exchange = null
	_prepared = null
	_identities = null
	return false

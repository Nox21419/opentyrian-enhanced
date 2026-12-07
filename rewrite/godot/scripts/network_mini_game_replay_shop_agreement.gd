## Current replay-owned default Start comparison. Receipt stays held.
extends RefCounted

const Route := preload("res://scripts/network_mini_game_replay_route.gd")
const Exchange := preload("res://scripts/network_episode_load_agreement.gd")
const Wire := preload("res://scripts/network_mini_game_replay_shop_protocol.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _owner: Route
var _exchange: RefCounted
var _proposal := {}


func begin(context: Dictionary, owner: Route) -> bool:
	if not error.is_empty() or _exchange != null or owner == null:
		return _fail("invalid_replay_shop_context")
	var route := owner.descriptor()
	if route.is_empty() or route.kind != "shop" or route.menu.is_empty() or route.start.is_empty():
		return _fail("invalid_replay_shop_route")
	if (
		context.get("session") != route.session
		or context.get("epoch") != route.epoch
		or context.get("tick") != route.tick
	):
		return _fail("replay_shop_context_mismatch")
	var proposal := {"domain": "restored_replay_shop_proposal", "route": route}
	proposal["digest"] = Data.digest(proposal)
	var exchange := Exchange.new(Wire)
	if not exchange.begin(context, proposal.digest, route.menu.digest):
		return _fail(exchange.error)
	_owner = owner
	_proposal = proposal
	_exchange = exchange
	return poll()


func poll() -> bool:
	if not error.is_empty() or _exchange == null or _owner == null:
		return false
	var expected := _proposal.duplicate(true)
	var route := _owner.descriptor()
	if _exchange == null:
		return false
	if route != expected.route:
		return _fail("replay_shop_owner_changed")
	return _exchange.poll() or _fail(_exchange.error)


func offer() -> bool:
	return poll() and _exchange.offer()


func poll_deadline() -> bool:
	return error.is_empty() and _exchange != null and (_exchange.poll() or _fail(_exchange.error))


## Scheduling hint only; receipt still validates the current owner.
func complete_hint() -> bool:
	return poll_deadline() and _exchange.complete()


func receive(packet: PackedByteArray) -> bool:
	return poll() and (_exchange.receive(packet) or _fail(_exchange.error))


func settle(transport: Node) -> bool:
	return poll() and (_exchange.settle(transport) or _fail(_exchange.error))


func receipt() -> Dictionary:
	if not poll() or not _exchange.complete():
		return {}
	var result: Dictionary = _exchange.receipt()
	result.erase("next_epoch")
	result.erase("digest")
	result["domain"] = "restored_replay_shop_agreement"
	result["application"] = _proposal.route.application
	result["route"] = _proposal.route.digest
	result["menu"] = _proposal.route.menu.digest
	result["choice"] = _proposal.route.start.digest
	result["held"] = true
	result["digest"] = Data.digest(result)
	return result


func stop() -> void:
	_fail("replay_shop_stopped")


func _fail(reason: String) -> bool:
	error = reason
	_owner = null
	_exchange = null
	_proposal.clear()
	return false

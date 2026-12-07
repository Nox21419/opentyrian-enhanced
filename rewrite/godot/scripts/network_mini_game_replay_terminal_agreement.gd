## Detached terminal/return comparison. Flight callback is local owned provenance.
extends RefCounted

const ReturnOwner := preload("res://scripts/network_mini_game_replay_return.gd")
const Exchange := preload("res://scripts/network_episode_load_agreement.gd")
const Wire := preload("res://scripts/network_mini_game_replay_terminal_protocol.gd")
const Config := preload("res://scripts/network_configuration.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _owner: ReturnOwner
var _provider: Callable
var _exchange: RefCounted
var _proposal := {}


func begin(context: Dictionary, owner: ReturnOwner, flight_provider: Callable) -> bool:
	if not error.is_empty() or _exchange != null or owner == null or not flight_provider.is_valid():
		return _fail("invalid_replay_terminal_context")
	var route := owner.descriptor()
	var flight: Dictionary = flight_provider.call()
	if not error.is_empty():
		return false
	if route.is_empty() or not _valid_flight(flight, route):
		return _fail("invalid_replay_terminal_flight")
	if (
		context.get("session") != flight.session
		or context.get("epoch") != flight.epoch
		or context.get("tick") != route.terminal.tick
	):
		return _fail("replay_terminal_context_mismatch")
	var proposal := {"domain": "restored_replay_terminal_proposal", "flight": flight, "return": route}
	proposal["digest"] = Data.digest(proposal)
	var exchange := Exchange.new(Wire)
	if not exchange.begin(context, proposal.digest, route.terminal.core):
		return _fail(exchange.error)
	_owner = owner
	_provider = flight_provider
	_proposal = proposal.duplicate(true)
	_exchange = exchange
	return poll()


func poll() -> bool:
	if not error.is_empty() or _exchange == null or _owner == null or not _provider.is_valid():
		return false
	var expected := _proposal.duplicate(true)
	var provider := _provider
	var route := _owner.descriptor()
	if not error.is_empty() or _exchange == null:
		return false
	var flight: Dictionary = provider.call()
	if _exchange == null or _proposal.is_empty() or route != expected.return or flight != expected.flight:
		return _fail("replay_terminal_owner_changed")
	return _exchange.poll() or _fail(_exchange.error)


func offer() -> bool:
	return poll() and _exchange.offer()


## Scheduling only; local native/flight checks remain required at boundaries.
func poll_deadline() -> bool:
	return error.is_empty() and _exchange != null and (_exchange.poll() or _fail(_exchange.error))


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
	result["domain"] = "restored_replay_terminal_agreement"
	result["flight"] = _proposal.flight.digest
	result["handoff"] = _proposal.flight.handoff
	result["checkpoint"] = _proposal.return.checkpoint
	result["terminal"] = _proposal.return.terminal.digest
	result["return"] = _proposal.return.digest
	result["held"] = true
	result["digest"] = Data.digest(result)
	return result


func stop() -> void:
	_fail("replay_terminal_stopped")


static func _valid_flight(flight: Dictionary, route: Dictionary) -> bool:
	if flight.size() != 9 or flight.get("domain") != "restored_replay_flight":
		return false
	for field in ["checkpoint", "entry", "handoff", "preparation", "prepared_receipt", "digest"]:
		if not Config.hex_string(flight.get(field), 64):
			return false
	var body := flight.duplicate(true)
	body.erase("digest")
	return (
		Data.digest(body) == flight.digest
		and Config.hex_string(flight.get("session"), 32)
		and Config.integer(flight.get("epoch"), 1, 0xffffffff)
		and flight.epoch > route.campaign.input_epoch
		and flight.checkpoint == route.checkpoint
		and flight.entry == route.terminal.entry
	)


func _fail(reason: String) -> bool:
	error = reason
	_owner = null
	_provider = Callable()
	_exchange = null
	_proposal.clear()
	return false

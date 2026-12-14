## Current local proof plus independently derived shared native Start; no adoption authority.
extends "res://scripts/network_episode_shop_agreement.gd"

const Shop := preload("res://scripts/network_mini_game_replay_episode_shop.gd")
const ReplayWire := preload("res://scripts/network_mini_game_replay_episode_shop_protocol.gd")
var _provider := Callable()
var _snapshot := {}
var _builder: RefCounted


func _init() -> void:
	super(ReplayWire)


func begin_replay(context: Dictionary, provider: Callable, builder: RefCounted) -> bool:
	if not provider.is_valid() or not builder is Shop:
		return _fail("invalid_replay_shop_provider")
	var value: Variant = provider.call()
	if not value is Dictionary or value.size() != 3:
		return _fail("invalid_replay_shop_source")
	for field in ["source", "announcement", "route"]:
		if not value.get(field) is Dictionary:
			return _fail("invalid_replay_shop_source")
	_provider = provider
	_snapshot = value.duplicate(true)
	_builder = builder
	var choice := _derive()
	if choice.is_empty() or context != value.source.agreement.context:
		return _fail("invalid_replay_shop_candidate")
	return super.begin(context, choice) and (_live() or _fail("replay_shop_source_changed"))


func _live() -> bool:
	return error.is_empty() and not _snapshot.is_empty() and _provider.is_valid() and _provider.call() == _snapshot


func _projection() -> Dictionary:
	if not _live():
		return {}
	var projection: Dictionary = _builder.project_start(_snapshot.source, _snapshot.announcement, _snapshot.route)
	return projection if _live() else {}


func _derive() -> Dictionary:
	return _projection().get("choice", {})


func _current() -> bool:
	var candidate := _derive()
	return not candidate.is_empty() and candidate == _choice


func propose() -> bool:
	return (_current() or _fail("replay_shop_source_changed")) and super.propose()


func receive(packet: PackedByteArray) -> bool:
	return (
		(_current() or _fail("replay_shop_source_changed"))
		and super.receive(packet)
		and (_live() or _fail("replay_shop_source_changed"))
	)


func settle(transport: Node) -> bool:
	return (
		(_current() or _fail("replay_shop_source_changed"))
		and super.settle(transport)
		and (_live() or _fail("replay_shop_source_changed"))
	)


func result() -> Dictionary:
	return super.result() if _current() else {}


func checkpoint() -> Dictionary:
	var value := result()
	if value.is_empty():
		return {}
	return _receipt(value)


# One source-checked projection for consumers that need all four values together.
func current_start() -> Dictionary:
	if not complete():
		return {}
	var projection := _projection()
	var choice := super.result()
	if choice.is_empty() or projection.get("choice") != choice:
		return {}
	return {
		"source": _snapshot.duplicate(true), "choice": choice, "agreement": _receipt(choice), "menu": projection.menu
	}


func _receipt(value: Dictionary) -> Dictionary:
	var receipt := {
		"domain": "replay_episode_shop_start_agreement",
		"source": _snapshot.source.prerequisite.source.digest,
		"next_agreement": _snapshot.source.agreement.digest,
		"entry": _snapshot.route.digest,
		"candidate": value.digest,
		"context": _context.duplicate(true),
		"held": true
	}
	receipt["digest"] = Data.digest(receipt)
	return receipt

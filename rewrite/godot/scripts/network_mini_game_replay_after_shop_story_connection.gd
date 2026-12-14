## Owned original post-shop pages bound to current replay provenance and frozen render inputs.
extends "res://scripts/network_entry_story_connection.gd"

const After := preload("res://scripts/network_mini_game_replay_episode_after_shop.gd")
const ReplayWire := preload("res://scripts/network_mini_game_replay_after_shop_story_protocol.gd")
var _provider := Callable()
var _snapshot := {}
var _builder: RefCounted


func _init() -> void:
	super(ReplayWire)


func begin_replay(provider: Callable, builder: RefCounted) -> bool:
	if not provider.is_valid() or not builder is After:
		return _fail("invalid_replay_after_shop_story_provider")
	var value: Variant = provider.call()
	if (
		not value is Dictionary
		or value.size() != 5
		or not value.get("source") is Dictionary
		or value.source.size() != 3
		or not value.source.get("source") is Dictionary
		or not value.source.get("announcement") is Dictionary
		or not value.source.get("route") is Dictionary
		or not value.get("choice") is Dictionary
		or not value.get("agreement") is Dictionary
		or not Data.valid_context(value.get("context", {}))
		or not Config.hex_string(value.get("background"), 64)
	):
		return _fail("invalid_replay_after_shop_story_source")
	_provider = provider
	_snapshot = value.duplicate(true)
	_builder = builder
	var route: Dictionary = _derive({})
	if route.get("stage") != "story":
		return _fail("invalid_replay_after_shop_story_route")
	return (
		super.begin(value.source.source.agreement.context, route.story)
		and (_live() or _fail("replay_after_shop_story_source_changed"))
	)


func _live() -> bool:
	return error.is_empty() and not _snapshot.is_empty() and _provider.is_valid() and _provider.call() == _snapshot


func _derive(finished: Dictionary) -> Dictionary:
	if not _live():
		return {}
	var route: Dictionary = _builder.derive(
		_snapshot.source.source,
		_snapshot.source.announcement,
		_snapshot.source.route,
		_snapshot.choice,
		_snapshot.agreement,
		finished,
		_snapshot.context,
		_snapshot.background
	)
	return route if _live() else {}


func _current() -> bool:
	var route := _derive({})
	return not route.is_empty() and route.get("story") == _descriptor


func ready(page: int, digest: String) -> bool:
	return (_current() or _fail("replay_after_shop_story_source_changed")) and super.ready(page, digest)


func advance(page: int, digest: String) -> bool:
	return (_current() or _fail("replay_after_shop_story_source_changed")) and super.advance(page, digest)


func finish(context: Dictionary) -> bool:
	if context != Data.final_context(_descriptor.get("script", {}), _descriptor.get("context", {})):
		return _fail("replay_after_shop_story_finish_context_changed")
	return (_current() or _fail("replay_after_shop_story_source_changed")) and super.finish(context)


func receive(packet: PackedByteArray) -> bool:
	return (_current() or _fail("replay_after_shop_story_source_changed")) and super.receive(packet)


func settle(transport: Node) -> bool:
	return (
		(_current() or _fail("replay_after_shop_story_source_changed"))
		and super.settle(transport)
		and (_current() or _fail("replay_after_shop_story_source_changed"))
	)


func descriptor() -> Dictionary:
	return super.descriptor() if _current() else {}


func complete() -> bool:
	return _current() and super.complete()


func destination() -> Dictionary:
	# Calling receipt() would dispatch back through complete() and rederive
	# the entire route. Validate the finished receipt and its descriptor together.
	var finished := Data.receipt(_descriptor, pages.final_context()) if super.complete() else {}
	var route := _derive(finished)
	return route if route.get("story") == _descriptor else {}

## Owned announcement agreement; caller supplies verified eligibility and transport.
extends RefCounted

const Model := preload("res://scripts/network_episode_announcement.gd")
const Pages := preload("res://scripts/network_story_pages.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Wire := preload("res://scripts/network_announcement_protocol.gd")
const Config := preload("res://scripts/network_configuration.gd")
var error := ""
var pages: RefCounted
var _context := {}
var _descriptor := {}
var _flushed := false
var _wire: Script = Wire


func _init(wire: Script = Wire) -> void:
	_wire = wire


func begin(context: Dictionary, descriptor: Dictionary) -> bool:
	if pages != null or context.size() != 5 or not Model.valid(descriptor):
		return _fail("invalid_announcement_context")
	if not Config.hex_string(context.get("session"), 32) or not Config.integer(context.get("player"), 1, 2):
		return _fail("invalid_announcement_context")
	for field in ["epoch", "tick", "decision"]:
		if not Config.integer(context.get(field), 1, 2 if field == "decision" else 0xffffffff):
			return _fail("invalid_announcement_context")
	var flow := Pages.new()
	if not flow.configure(
		context.get("session", ""),
		context.get("epoch", 0),
		context.get("player", 0),
		context.get("tick", 0),
		context.get("decision", 0),
		descriptor
	):
		return _fail(flow.error)
	_context = context.duplicate()
	_descriptor = descriptor.duplicate(true)
	pages = flow
	return true


func ready(page: int, digest: String) -> bool:
	_flushed = false
	return pages != null and (pages.ready(page, digest, Time.get_ticks_msec()) or _fail(pages.error))


func advance(page: int, digest: String) -> bool:
	if pages == null:
		return false
	var accepted: bool = pages.request_advance(page, digest, Time.get_ticks_msec())
	if not pages.error.is_empty():
		return _fail(pages.error)
	if accepted:
		_flushed = false
	return accepted


func finish(context: Dictionary) -> bool:
	_flushed = false
	return pages != null and (pages.finish(context, Time.get_ticks_msec()) or _fail(pages.error))


func receive(packet: PackedByteArray) -> bool:
	if pages == null:
		return _fail("announcement_before_preparation")
	var message: Dictionary = _wire.decode(packet, 3 - _context.player)
	if message.is_empty():
		return _fail("invalid_announcement_packet")
	_flushed = false
	return pages.receive(message, Time.get_ticks_msec()) or _fail(pages.error)


func poll() -> bool:
	return error.is_empty() and pages != null and (pages.poll(Time.get_ticks_msec()) or _fail(pages.error))


func settle(transport: Node) -> bool:
	if not poll():
		return false
	if not is_instance_valid(transport):
		return _fail("announcement_send_failed")
	for message in pages.take_messages():
		var packet: PackedByteArray = _wire.encode(message)
		if packet.is_empty() or transport.send_packet(packet) != OK:
			return _fail("announcement_send_failed")
	_flushed = true
	return true


func complete() -> bool:
	return error.is_empty() and _flushed and pages != null and pages.complete()


func descriptor() -> Dictionary:
	return _descriptor.duplicate(true)


func receipt() -> Dictionary:
	return Data.receipt(_descriptor, pages.final_context()) if complete() else {}


func _fail(reason: String) -> bool:
	error = reason
	return false

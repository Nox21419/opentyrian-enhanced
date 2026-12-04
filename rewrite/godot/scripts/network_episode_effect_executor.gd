## Session-owned persistence boundary. Screen metadata/banner transfer is separate.
extends RefCounted

const Model := preload("res://scripts/network_episode_effects.gd")
const Flow := preload("res://scripts/network_episode_effect_flow.gd")
const Wire := preload("res://scripts/network_episode_effect_wire.gd")
var error := ""
var flow: RefCounted
var _owner: WeakRef
var _descriptor := {}
var _player := 0
var _path := ""
var _writer: RefCounted
var _disk := {}
var _flushed := false
var _claimed := false
var _delivery := {}
var _published := false


func begin(connection: Node, descriptor: Dictionary, path: String) -> bool:
	if (
		_owner != null
		or not is_instance_valid(connection)
		or not _descriptor_valid(descriptor)
		or not path.is_absolute_path()
	):
		return _fail("invalid_episode_effect_owner")
	_owner = weakref(connection)
	_descriptor = descriptor.duplicate(true)
	_player = connection.player_for_view()
	_path = path
	if not _live():
		return _fail("changed_episode_effect_owner")
	flow = _create_flow()
	return flow.configure(_descriptor, _player, Time.get_ticks_msec()) or _fail(flow.error)


func receive(message: Dictionary) -> bool:
	_flushed = false
	return error.is_empty() and flow != null and (flow.receive(message, Time.get_ticks_msec()) or _fail(flow.error))


## No file/core hashing here; execution and receipt access revalidate ownership.
func poll() -> bool:
	if not error.is_empty() or flow == null:
		return false
	return flow.poll(Time.get_ticks_msec()) or _fail(flow.error)


func settle(transport: Node) -> bool:
	if not error.is_empty():
		return false
	_flushed = false
	if not _live() or flow == null:
		return _fail("changed_episode_effect_owner")
	if not flow.poll(Time.get_ticks_msec()) or not _send(transport):
		return _fail(flow.error) if error.is_empty() else false
	if flow.may_apply():
		if not ClassDB.class_exists("TyrianNetworkEpisodeProfile"):
			return _fail("native_rebuild_required")
		_writer = ClassDB.instantiate("TyrianNetworkEpisodeProfile")
		if not _writer.prepare_reconciled(_path, _descriptor.run):
			return _fail(_writer.get_error())
		if not _live():
			return _fail("changed_episode_effect_owner")
		if not _writer.commit():
			return _fail(_writer.get_error())
		_disk = _writer.receipt().duplicate(true)
		if _disk.is_empty() or not flow.applied(_disk, Time.get_ticks_msec()):
			return _fail("invalid_episode_effect_disk_receipt" if flow.error.is_empty() else flow.error)
	if not _disk.is_empty() and _writer.receipt() != _disk:
		return _fail("changed_episode_effect_profile")
	if not _send(transport):
		return false
	_flushed = true
	return true


func complete() -> bool:
	return (
		error.is_empty()
		and _flushed
		and flow != null
		and flow.complete()
		and _live()
		and not _disk.is_empty()
		and _writer.receipt() == _disk
	)


func receipt() -> Dictionary:
	if not complete():
		return {}
	return {"descriptor": _descriptor.digest, "player": _player, "profile": _disk.duplicate(true)}


func claim_banners(source: String) -> PackedInt32Array:
	if source != _descriptor.get("digest") or _claimed or not complete():
		return PackedInt32Array()
	_claimed = true
	return _disk.unlocked.duplicate()


## A rejecting callback must not change external state. The owned bundle survives retry.
func publish(source: String, accept: Callable) -> bool:
	if source != _descriptor.get("digest") or not complete() or not accept.is_valid():
		return false
	if _published:
		return true
	if _delivery.is_empty():
		var ids := claim_banners(source)
		if ids != _disk.unlocked:
			return _fail("episode_effect_banners_already_claimed")
		_delivery = {"level_name": _disk.level_name, "last_level_name": _disk.last_level_name, "banners": ids}
	var accepted: Variant = accept.call(_delivery.duplicate(true))
	if accepted is bool and accepted:
		_published = true
	return _published


func published() -> bool:
	return _published and complete()


func _live() -> bool:
	var connection: Node = _owner.get_ref() if _owner != null else null
	return (
		is_instance_valid(connection)
		and connection.running()
		and connection.player_for_view() == _player
		and connection.story_complete(_descriptor.decision)
		and connection.episode_effect_descriptor(_descriptor.decision) == _descriptor
	)


func _send(transport: Node) -> bool:
	if not is_instance_valid(transport):
		return _fail("episode_effect_send_failed")
	for message in flow.take_messages():
		if transport.send_packet(_encode_message(message)) != OK:
			return _fail("episode_effect_send_failed")
	return true


func _fail(reason: String) -> bool:
	error = reason
	return false


func _descriptor_valid(descriptor: Dictionary) -> bool:
	return Model.valid(descriptor)


func _create_flow() -> RefCounted:
	return Flow.new()


func _encode_message(message: Dictionary) -> PackedByteArray:
	return Wire.encode(message)

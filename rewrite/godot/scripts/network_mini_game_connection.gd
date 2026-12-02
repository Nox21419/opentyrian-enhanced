## Three identity-only agreements. No native/scene/input/restore authority.
extends RefCounted

const Wire := preload("res://scripts/network_mini_game_protocol.gd")
const Agreement := preload("res://scripts/network_episode_load_agreement.gd")
const Checkpoint := preload("res://scripts/network_campaign_checkpoint.gd")
const Entry := preload("res://scripts/network_mini_game_entry.gd")
const Terminal := preload("res://scripts/network_mini_game_result.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _context := {}
var _flows := {}
var _owners := {}
var _digests := {}
var _stage := 0
var _pending := PackedByteArray()
var _pending_deadline := 0


func begin(context: Dictionary, checkpoint: Checkpoint) -> bool:
	if not _context.is_empty() or context.size() != 4 or checkpoint == null:
		return _fail("invalid_mini_game_agreement_context")
	var saved := checkpoint.descriptor()
	if saved.is_empty():
		return _fail("missing_mini_game_checkpoint")
	_context = context.duplicate()
	return _prepare(1, checkpoint, saved.digest, saved.source_proposal, context.get("tick", 0))


func prepare_entry(entry: Entry) -> bool:
	if not poll() or entry == null or receipt(1).is_empty():
		return false
	var descriptor := entry.descriptor()
	if descriptor.is_empty() or descriptor.checkpoint != _digests[1]:
		return _fail("mini_game_entry_parent_mismatch")
	return _prepare(2, entry, descriptor.digest, descriptor.checkpoint, _context.tick)


func matches_checkpoint(checkpoint: Checkpoint) -> bool:
	return poll() and checkpoint != null and checkpoint.descriptor().get("digest") == _digests[1]


func prepare_result(result: Terminal) -> bool:
	if not poll() or result == null or receipt(2).is_empty():
		return false
	var record := result.record()
	if record.is_empty() or record.entry != _digests[2]:
		return _fail("mini_game_result_parent_mismatch")
	return _prepare(3, result, record.digest, record.entry, record.tick)


func _prepare(stage: int, owner: RefCounted, digest: String, parent: String, tick: int) -> bool:
	if not error.is_empty():
		return false
	if _flows.has(stage):
		return true if _digests[stage] == digest else _fail("changed_mini_game_candidate")
	if stage != _stage + 1:
		return _fail("skipped_mini_game_candidate")
	var context := _context.duplicate()
	context["decision"] = stage
	context.tick = tick
	var flow := Agreement.new(Wire)
	if not flow.begin(context, digest, parent):
		return _fail(flow.error)
	_flows[stage] = flow
	_owners[stage] = owner
	_digests[stage] = digest
	_stage = stage
	if not _pending.is_empty():
		var pending := _pending
		_pending = PackedByteArray()
		_pending_deadline = 0
		return flow.receive(pending) or _fail(flow.error)
	return true


func offer() -> bool:
	return poll() and _flows[_stage].offer()


func receive(packet: PackedByteArray) -> bool:
	if not poll():
		return false
	var message := Wire.decode(packet, 3 - _context.player)
	if message.is_empty():
		return _fail("invalid_mini_game_packet")
	if message.session != _context.session or message.epoch < _context.epoch:
		return true
	if message.epoch != _context.epoch:
		return _fail("mini_game_epoch_mismatch")
	if _flows.has(message.decision):
		var flow: RefCounted = _flows[message.decision]
		return flow.receive(packet) or _fail(flow.error)
	if message.decision != _stage + 1 or message.kind != "offer" or receipt(_stage).is_empty():
		return _fail("skipped_mini_game_stage")
	if not _pending.is_empty() and _pending != packet:
		return _fail("conflicting_mini_game_offer")
	if _pending.is_empty():
		_pending = packet.duplicate()
		_pending_deadline = Time.get_ticks_msec() + Agreement.TIMEOUT_MS
	return true


func settle(transport: Node) -> bool:
	if not poll():
		return false
	if not is_instance_valid(transport) or not transport.connected:
		return _fail("mini_game_disconnected")
	for flow in _flows.values():
		if not flow.settle(transport):
			return _fail(flow.error)
	return true


func receipt(stage: int) -> Dictionary:
	if not poll() or not _flows.has(stage) or not _flows[stage].complete():
		return {}
	var evidence: Dictionary = _flows[stage].receipt()
	var result := {
		"session": evidence.session,
		"epoch": evidence.epoch,
		"tick": evidence.tick,
		"stage": stage,
		"identity": evidence.manifest,
		"parent": evidence.diagnostic
	}
	result["digest"] = Data.digest(result)
	return result


func poll() -> bool:
	if not error.is_empty():
		return false
	if _context.is_empty():
		return _fail("mini_game_agreement_not_started")
	if _pending_deadline > 0 and Time.get_ticks_msec() >= _pending_deadline:
		return _fail("mini_game_pending_timeout")
	for stage in _flows:
		var owned: Dictionary = _owners[stage].record() if stage == 3 else _owners[stage].descriptor()
		if owned.get("digest") != _digests[stage]:
			return _fail("changed_mini_game_owner")
		if not _flows[stage].poll():
			return _fail(_flows[stage].error)
	return true


func stop() -> void:
	_fail("mini_game_agreement_stopped")


func _fail(reason: String) -> bool:
	error = reason
	_pending = PackedByteArray()
	_pending_deadline = 0
	_flows.clear()
	_owners.clear()
	_digests.clear()
	return false

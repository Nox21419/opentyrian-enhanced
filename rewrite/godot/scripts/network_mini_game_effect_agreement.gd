## Compare owned restored completion inputs. No profile/epoch/scene authority.
extends RefCounted

const Model := preload("res://scripts/network_mini_game_effects.gd")
const Wire := preload("res://scripts/network_mini_game_effect_protocol.gd")
const Flow := preload("res://scripts/network_episode_load_agreement.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _flow: RefCounted
var _descriptor := {}


func begin(context: Dictionary, descriptor: Dictionary) -> bool:
	if _flow != null or not Model.valid(descriptor):
		return _fail("invalid_restored_effect_descriptor")
	for field in ["session", "epoch", "tick", "decision"]:
		if context.get(field) != descriptor[field]:
			return _fail("restored_effect_context_mismatch")
	_flow = Flow.new(Wire)
	if not _flow.begin(context, descriptor.digest, descriptor.presentation):
		return _fail(_flow.error)
	_descriptor = descriptor.duplicate(true)
	return true


func matches(descriptor: Dictionary) -> bool:
	return poll() and descriptor == _descriptor and Model.valid(descriptor)


func offer() -> bool:
	return poll() and _flow.offer()


func receive(packet: PackedByteArray) -> bool:
	return poll() and (_flow.receive(packet) or _fail(_flow.error))


func settle(transport: Node) -> bool:
	return poll() and (_flow.settle(transport) or _fail(_flow.error))


func poll() -> bool:
	return error.is_empty() and _flow != null and (_flow.poll() or _fail(_flow.error))


func receipt() -> Dictionary:
	if not poll():
		return {}
	var value: Dictionary = _flow.receipt()
	if value.is_empty():
		return {}
	value.erase("next_epoch")
	value.erase("digest")
	value["domain"] = "restored_episode_effect_comparison"
	value["held"] = true
	value["digest"] = Data.digest(value)
	return value


func _fail(reason: String) -> bool:
	error = reason
	return false

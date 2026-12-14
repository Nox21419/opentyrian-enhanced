## Compare current local replay completion inputs; held receipt grants no write authority.
extends RefCounted

const Model := preload("res://scripts/network_mini_game_replay_effects.gd")
const Wire := preload("res://scripts/network_mini_game_replay_effect_protocol.gd")
const Exchange := preload("res://scripts/network_episode_load_agreement.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _provider: Callable
var _flow: RefCounted
var _descriptor := {}
var _generation := 0


func begin(context: Dictionary, provider: Callable) -> bool:
	if not error.is_empty() or _flow != null or not provider.is_valid():
		return false
	var generation := _generation
	var descriptor: Dictionary = provider.call()
	if generation != _generation or not Model.valid(descriptor):
		return false
	for field in ["session", "epoch", "tick", "decision"]:
		if context.get(field) != descriptor[field]:
			return _fail("replay_effect_context_mismatch")
	var flow := Exchange.new(Wire)
	if not flow.begin(context, descriptor.digest, descriptor.presentation):
		return _fail(flow.error)
	_provider = provider
	_descriptor = descriptor.duplicate(true)
	_flow = flow
	return true


func poll() -> bool:
	if not error.is_empty() or _flow == null or not _provider.is_valid():
		return false
	var generation := _generation
	var expected := _descriptor.duplicate(true)
	var current: Dictionary = _provider.call()
	if generation != _generation or _flow == null:
		return false
	if current != expected or not Model.valid(current):
		return _fail("replay_effect_inputs_changed")
	return poll_deadline()


func poll_deadline() -> bool:
	return error.is_empty() and _flow != null and (_flow.poll() or _fail(_flow.error))


func offer() -> bool:
	return poll() and _flow.offer()


func receive(packet: PackedByteArray) -> bool:
	return poll() and (_flow.receive(packet) or _fail(_flow.error))


func settle(transport: Node) -> bool:
	return poll() and (_flow.settle(transport) or _fail(_flow.error))


func complete_hint() -> bool:
	return error.is_empty() and _flow != null and _flow.complete()


func receipt() -> Dictionary:
	if not poll():
		return {}
	var value: Dictionary = _flow.receipt()
	if value.is_empty():
		return {}
	value.erase("next_epoch")
	value.erase("digest")
	value["domain"] = "replay_episode_effect_comparison"
	value["inputs"] = _descriptor.digest
	value["ending"] = _descriptor.ending
	value["application"] = _descriptor.application
	value["campaign_checkpoint"] = _descriptor.campaign_checkpoint
	value["held"] = true
	value["digest"] = Data.digest(value)
	return value


## Snapshot hint only; caller must first validate receipt/current provider.
func descriptor_hint() -> Dictionary:
	return _descriptor.duplicate(true) if error.is_empty() and _flow != null else {}


func stop() -> void:
	_fail("replay_effect_comparison_stopped")


func _fail(reason: String) -> bool:
	error = reason
	_generation += 1
	_provider = Callable()
	_flow = null
	_descriptor.clear()
	return false

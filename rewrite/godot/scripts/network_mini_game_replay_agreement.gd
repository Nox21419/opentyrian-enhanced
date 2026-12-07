## Detached peer comparison; callers supply current live saved-state ownership.
extends RefCounted

const Intent := preload("res://scripts/network_mini_game_replay.gd")
const Data := preload("res://scripts/network_story_script.gd")
const Comparison := preload("res://scripts/network_episode_load_agreement.gd")
const Wire := preload("res://scripts/network_mini_game_replay_protocol.gd")
var error := ""
var _data_dir: String
var _intent := {}
var _menu := {}
var _flow: RefCounted


func _init(data_dir: String) -> void:
	_data_dir = data_dir


func begin(context: Dictionary, state: Dictionary, menu: Dictionary, pair_index: int) -> bool:
	if not error.is_empty() or _flow != null:
		return _fail("replay_agreement_already_started")
	var owner := Intent.new(_data_dir)
	if not owner.capture(state, menu, pair_index):
		return _fail(owner.error)
	if not context.get("epoch") is int or context.epoch < state.input_epoch:
		return _fail("invalid_replay_epoch")
	var intent := owner.descriptor()
	var flow := Comparison.new(Wire)
	if not flow.begin(context, intent.digest, state.digest):
		return _fail(flow.error)
	_intent = intent
	_menu = menu.duplicate(true)
	_flow = flow
	return true


func current(state: Dictionary, menu: Dictionary) -> bool:
	if not error.is_empty() or _flow == null:
		return false
	if state != _intent.campaign or menu != _menu:
		return _fail("changed_replay_source")
	return _flow.poll() or _fail(_flow.error)


func offer(state: Dictionary, menu: Dictionary) -> bool:
	return current(state, menu) and (_flow.offer() or _fail(_flow.error))


func receive(packet: PackedByteArray, state: Dictionary, menu: Dictionary) -> bool:
	return current(state, menu) and (_flow.receive(packet) or _fail(_flow.error))


func settle(transport: Node, state: Dictionary, menu: Dictionary) -> bool:
	return current(state, menu) and (_flow.settle(transport) or _fail(_flow.error))


func receipt(state: Dictionary, menu: Dictionary) -> Dictionary:
	if not current(state, menu):
		return {}
	var receipt: Dictionary = _flow.receipt()
	if receipt.is_empty():
		return {}
	var owner := Intent.new(_data_dir)
	if not owner.capture(state, menu, _intent.selection.index) or owner.descriptor() != _intent:
		_fail("changed_replay_intent")
		return {}
	receipt.erase("next_epoch")
	receipt.erase("digest")
	receipt["domain"] = "restored_replay_agreement"
	receipt["held"] = true
	receipt["digest"] = Data.digest(receipt)
	return receipt


func intent(state: Dictionary, menu: Dictionary) -> Dictionary:
	return _intent.duplicate(true) if not receipt(state, menu).is_empty() else {}


func _fail(reason: String) -> bool:
	error = reason
	return false

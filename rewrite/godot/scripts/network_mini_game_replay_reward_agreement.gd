## One retained shared choice bound to independent current local replay provenance.
extends "res://scripts/network_reward_agreement.gd"

const ReplayModel := preload("res://scripts/network_mini_game_replay_reward.gd")
const ReplayWire := preload("res://scripts/network_mini_game_replay_reward_protocol.gd")
var _provider := Callable()


func begin_replay(context: Dictionary, provider: Callable) -> bool:
	if not provider.is_valid():
		return _fail("invalid_replay_reward_provider")
	var source: Variant = provider.call()
	if not source is Dictionary or not ReplayModel.valid_context(source):
		return _fail("invalid_replay_reward_source")
	if context.get("decision") != 1 or context.get("player") != source.inputs.publication.receipt.player:
		return _fail("invalid_replay_reward_context")
	for field in ["session", "epoch", "tick"]:
		if context.get(field) != source.original.ending[field]:
			return _fail("invalid_replay_reward_context")
	if not _configure(context, [source], source.shared.digest):
		return false
	_provider = provider
	return _live() or _fail("replay_reward_source_changed")


func _live() -> bool:
	return error.is_empty() and _inputs.size() == 1 and _provider.is_valid() and _provider.call() == _inputs[0]


func propose(roll: int) -> bool:
	return (_live() or _fail("replay_reward_source_changed")) and super.propose(roll)


func receive(packet: PackedByteArray) -> bool:
	return (_live() or _fail("replay_reward_source_changed")) and super.receive(packet)


func settle(transport: Node) -> bool:
	return (_live() or _fail("replay_reward_source_changed")) and super.settle(transport)


func result() -> Dictionary:
	return super.result() if _live() else {}


func checkpoint() -> Dictionary:
	var outcome := result()
	if outcome.is_empty():
		return {}
	var value := {
		"domain": "replay_reward_agreement",
		"source": _inputs[0].digest,
		"shared": _inputs[0].shared.digest,
		"outcome": outcome.digest,
		"context": _context.duplicate(true),
		"held": true,
	}
	value["digest"] = ReplayModel.Data.digest(value)
	return value


func _build(roll: int) -> Dictionary:
	return ReplayModel.build(_inputs[0], roll)


func _decode(packet: PackedByteArray, sender: int) -> Dictionary:
	return ReplayWire.decode(packet, sender)


func _encode(message: Dictionary) -> PackedByteArray:
	return ReplayWire.encode(message)

## One shared native plan with independent current local reward agreement evidence.
extends "res://scripts/network_next_episode_agreement.gd"

const ReplayReward := preload("res://scripts/network_mini_game_replay_reward.gd")
const ReplayNext := preload("res://scripts/network_mini_game_replay_next_episode.gd")
const ReplayWire := preload("res://scripts/network_mini_game_replay_next_episode_protocol.gd")
var _provider := Callable()
var _snapshot := {}


static func source_valid(value: Dictionary) -> bool:
	if value.size() != 3:
		return false
	for field in ["source", "reward", "agreement"]:
		if not value.get(field) is Dictionary:
			return false
	if not ReplayReward.valid(value.reward, value.source):
		return false
	var ending: Dictionary = value.source.original.ending
	var expected := {
		"domain": "replay_reward_agreement",
		"source": value.source.digest,
		"shared": value.source.shared.digest,
		"outcome": value.reward.digest,
		"context":
		{
			"player": value.source.inputs.publication.receipt.player,
			"session": ending.session,
			"epoch": ending.epoch,
			"tick": ending.tick,
			"decision": 1
		},
		"held": true,
	}
	expected["digest"] = ReplayReward.Data.digest(expected)
	return value.agreement == expected


func begin_replay(context: Dictionary, provider: Callable, builder: RefCounted) -> bool:
	if not provider.is_valid() or not builder is ReplayNext:
		return _fail("invalid_replay_next_episode_provider")
	var value: Variant = provider.call()
	if not value is Dictionary or not source_valid(value) or context != value.agreement.context:
		return _fail("invalid_replay_next_episode_source")
	if not _configure(context, [value.source, value.reward], value.reward.digest, builder):
		return false
	_provider = provider
	_snapshot = value.duplicate(true)
	return _live() or _fail("replay_next_episode_source_changed")


func _live() -> bool:
	return error.is_empty() and not _snapshot.is_empty() and _provider.is_valid() and _provider.call() == _snapshot


func propose(seed: String) -> bool:
	return (_live() or _fail("replay_next_episode_source_changed")) and super.propose(seed)


func receive(packet: PackedByteArray) -> bool:
	return (_live() or _fail("replay_next_episode_source_changed")) and super.receive(packet)


func settle(transport: Node) -> bool:
	return (_live() or _fail("replay_next_episode_source_changed")) and super.settle(transport)


func result() -> Dictionary:
	return super.result() if _live() else {}


func checkpoint() -> Dictionary:
	var plan := result()
	if plan.is_empty():
		return {}
	var value := {
		"domain": "replay_next_episode_agreement",
		"source": _snapshot.source.digest,
		"reward": _snapshot.reward.digest,
		"reward_agreement": _snapshot.agreement.digest,
		"plan": plan.digest,
		"context": _context.duplicate(true),
		"held": true,
	}
	value["digest"] = ReplayReward.Data.digest(value)
	return value


func _build(seed: String) -> Dictionary:
	if not _live():
		return {}
	var plan: Dictionary = _builder.build(_inputs[0], _inputs[1], seed)
	return plan if _live() else {}


func _decode(packet: PackedByteArray, sender: int) -> Dictionary:
	return ReplayWire.decode(packet, sender)


func _encode(message: Dictionary) -> PackedByteArray:
	return ReplayWire.encode(message)

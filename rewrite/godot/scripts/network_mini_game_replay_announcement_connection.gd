## Original announcement controls bound to independently current replay plan evidence.
extends "res://scripts/network_episode_announcement_connection.gd"

const NextAgreement := preload("res://scripts/network_mini_game_replay_next_episode_agreement.gd")
const ReplayWire := preload("res://scripts/network_mini_game_replay_announcement_protocol.gd")
var _provider := Callable()
var _snapshot := {}


func _init() -> void:
	super(ReplayWire)


static func source_valid(value: Dictionary, projection: RefCounted = null) -> bool:
	if (
		value.size() != 3
		or not value.get("prerequisite") is Dictionary
		or not value.get("plan") is Dictionary
		or not value.get("agreement") is Dictionary
	):
		return false
	var prerequisite: Dictionary = value.prerequisite
	if not NextAgreement.source_valid(prerequisite):
		return false
	var builder: RefCounted = NextAgreement.ReplayNext.new(Game.data_dir) if projection == null else projection
	if (
		not builder is NextAgreement.ReplayNext
		or not builder.valid(value.plan, prerequisite.source, prerequisite.reward)
	):
		return false
	var expected := {
		"domain": "replay_next_episode_agreement",
		"source": prerequisite.source.digest,
		"reward": prerequisite.reward.digest,
		"reward_agreement": prerequisite.agreement.digest,
		"plan": value.plan.digest,
		"context": prerequisite.agreement.context.duplicate(true),
		"held": true,
	}
	expected["digest"] = Data.digest(expected)
	return value.agreement == expected


func begin_replay(provider: Callable) -> bool:
	if not provider.is_valid():
		return _fail("invalid_replay_announcement_provider")
	var value: Variant = provider.call()
	if not value is Dictionary or not source_valid(value):
		return _fail("invalid_replay_announcement_source")
	_provider = provider
	_snapshot = value.duplicate(true)
	return (
		super.begin(value.agreement.context, Model.build(value.plan))
		and (_live() or _fail("replay_announcement_source_changed"))
	)


func _live() -> bool:
	return error.is_empty() and not _snapshot.is_empty() and _provider.is_valid() and _provider.call() == _snapshot


func ready(page: int, digest: String) -> bool:
	return (_live() or _fail("replay_announcement_source_changed")) and super.ready(page, digest)


func advance(page: int, digest: String) -> bool:
	return (_live() or _fail("replay_announcement_source_changed")) and super.advance(page, digest)


func finish(context: Dictionary) -> bool:
	return (_live() or _fail("replay_announcement_source_changed")) and super.finish(context)


func receive(packet: PackedByteArray) -> bool:
	return (_live() or _fail("replay_announcement_source_changed")) and super.receive(packet)


func settle(transport: Node) -> bool:
	return (_live() or _fail("replay_announcement_source_changed")) and super.settle(transport)


func complete() -> bool:
	return _live() and super.complete()


func descriptor() -> Dictionary:
	return super.descriptor() if _live() else {}

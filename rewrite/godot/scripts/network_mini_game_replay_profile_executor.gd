## Maintained reconciled local writer bound to actual replay source/comparison ownership.
extends "res://scripts/network_episode_effect_executor.gd"

const ReplayModel := preload("res://scripts/network_mini_game_replay_effects.gd")
const ReplayFlow := preload("res://scripts/network_mini_game_replay_profile_flow.gd")
const ReplayWire := preload("res://scripts/network_mini_game_replay_profile_wire.gd")
const Data := preload("res://scripts/network_story_script.gd")
var _comparison := {}


func begin(connection: Node, descriptor: Dictionary, path: String) -> bool:
	if _owner != null or not is_instance_valid(connection) or not ReplayModel.valid(descriptor):
		return _fail("invalid_replay_profile_owner")
	var source: Dictionary = connection.replay_episode_effect_application_source()
	if source.get("descriptor") != descriptor or not comparison_matches(source.get("comparison", {}), descriptor):
		return _fail("replay_profile_comparison_required")
	_comparison = source.comparison.duplicate(true)
	return super.begin(connection, descriptor, path)


static func comparison_matches(value: Dictionary, descriptor: Dictionary) -> bool:
	if (
		not ReplayModel.valid(descriptor)
		or value.size() != 13
		or value.get("domain") != "replay_episode_effect_comparison"
		or value.get("held") != true
		or value.get("manifest") != descriptor.digest
		or value.get("inputs") != descriptor.digest
		or value.get("diagnostic") != descriptor.presentation
		or value.get("ending") != descriptor.ending
		or value.get("application") != descriptor.application
		or value.get("campaign_checkpoint") != descriptor.campaign_checkpoint
	):
		return false
	for field in ["session", "epoch", "tick", "decision"]:
		if value.get(field) != descriptor[field]:
			return false
	var body := value.duplicate(true)
	body.erase("digest")
	return Data.digest(body) == value.get("digest")


func _live() -> bool:
	var connection: Node = _owner.get_ref() if _owner != null else null
	if not is_instance_valid(connection) or not connection.running() or connection.player_for_view() != _player:
		return false
	var source: Dictionary = connection.replay_episode_effect_application_source()
	return (
		source.get("descriptor") == _descriptor
		and source.get("comparison") == _comparison
		and comparison_matches(_comparison, _descriptor)
	)


func receive(message: Dictionary) -> bool:
	return (_live() or _fail("changed_replay_profile_owner")) and super.receive(message)


func _descriptor_valid(descriptor: Dictionary) -> bool:
	return ReplayModel.valid(descriptor)


func _create_flow() -> RefCounted:
	return ReplayFlow.new()


func _encode_message(message: Dictionary) -> PackedByteArray:
	return ReplayWire.encode(message)


func announce_publication(transport: Node) -> bool:
	if not published():
		return false
	return flow.announce(transport, Time.get_ticks_msec()) or _fail(flow.error)


func publication_hint() -> String:
	if not _flushed or not flow.complete():
		return ""
	if not flow.publication_sent:
		return "publish"
	return "scores" if flow.remote_published else ""


func publication_checkpoint() -> Dictionary:
	if not _published:
		return {}
	var applied := receipt()
	if applied.is_empty():
		return {}
	var result := {
		"domain": "replay_completion_publication",
		"descriptor": _descriptor.duplicate(true),
		"comparison": _comparison.duplicate(true),
		"receipt": applied,
		"held": true,
		"published": true,
	}
	result["digest"] = Data.digest(result)
	return result

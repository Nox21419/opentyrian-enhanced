## Existing reconciled writer, bound to restored source and held peer comparison.
extends "res://scripts/network_episode_effect_executor.gd"

const RestoredModel := preload("res://scripts/network_mini_game_effects.gd")
const RestoredFlow := preload("res://scripts/network_mini_game_effect_receipts.gd")
const RestoredWire := preload("res://scripts/network_mini_game_effect_receipt_wire.gd")
const StoryData := preload("res://scripts/network_story_script.gd")
var _comparison := {}


func begin(connection: Node, descriptor: Dictionary, path: String) -> bool:
	if _owner != null or not is_instance_valid(connection) or not RestoredModel.valid(descriptor):
		return _fail("invalid_restored_effect_owner")
	_comparison = connection.restored_episode_effect_comparison_receipt()
	if not comparison_matches(_comparison, descriptor):
		return _fail("restored_effect_comparison_required")
	return super.begin(connection, descriptor, path)


static func comparison_matches(value: Dictionary, descriptor: Dictionary) -> bool:
	if (
		value.size() != 9
		or value.get("domain") != "restored_episode_effect_comparison"
		or value.get("held") != true
		or value.get("manifest") != descriptor.get("digest")
		or value.get("diagnostic") != descriptor.get("presentation")
	):
		return false
	for field in ["session", "epoch", "tick", "decision"]:
		if value.get(field) != descriptor.get(field):
			return false
	var body := value.duplicate(true)
	body.erase("digest")
	return StoryData.digest(body) == value.get("digest")


func _live() -> bool:
	var connection: Node = _owner.get_ref() if _owner != null else null
	return (
		is_instance_valid(connection)
		and connection.running()
		and connection.player_for_view() == _player
		and connection.restored_episode_effect_descriptor() == _descriptor
		and connection.restored_episode_effect_comparison_receipt() == _comparison
		and comparison_matches(_comparison, _descriptor)
	)


func receive(message: Dictionary) -> bool:
	return (_live() or _fail("changed_episode_effect_owner")) and super.receive(message)


func _descriptor_valid(descriptor: Dictionary) -> bool:
	return RestoredModel.valid(descriptor)


func _create_flow() -> RefCounted:
	return RestoredFlow.new()


func _encode_message(message: Dictionary) -> PackedByteArray:
	return RestoredWire.encode(message)

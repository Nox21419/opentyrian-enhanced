## Callback lifetime only; these partial owners grant no preparation authority.
extends GdUnitTestSuite

const ReplayPreparation := preload("res://scripts/network_mini_game_replay_preparation.gd")


class CallbackPreparation:
	extends "res://scripts/network_mini_game_replay_preparation.gd"

	func current() -> bool:
		return true  # Isolate the full-provider callback cleanup boundary.


func test_current_checkpoint_callback_can_clear_its_preparation_synchronously() -> void:
	var prepared := ReplayPreparation.new()
	var native := Node.new()
	prepared.set("_preview", native)
	prepared.set("_descriptor", {"held": true})
	prepared.set("_checkpoint", {"held": true})
	prepared.set(
		"_current_provider",
		func():
			prepared.clear()
			return {}
	)
	assert_bool(prepared.current()).is_false()
	assert_str(prepared.error).is_equal("replay_checkpoint_changed")
	assert_bool(is_instance_valid(native)).is_false()
	prepared.clear()


func test_full_checkpoint_callback_can_clear_its_preparation_synchronously() -> void:
	var prepared := CallbackPreparation.new()
	var native := Node.new()
	prepared.set("_preview", native)
	prepared.set("_descriptor", {"held": true})
	prepared.set("_checkpoint", {"held": true})
	prepared.set(
		"_provider",
		func():
			prepared.clear()
			return {}
	)
	assert_bool(prepared.verify()).is_false()
	assert_str(prepared.error).is_equal("replay_checkpoint_changed")
	assert_bool(is_instance_valid(native)).is_false()
	prepared.clear()

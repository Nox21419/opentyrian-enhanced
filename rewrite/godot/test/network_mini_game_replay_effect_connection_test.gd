## Real ENet/backend protocol with current local Ending/run contracts supplied as fixtures.
extends "res://test/network_mini_game_replay_effect_agreement_test.gd"


class EffectPeer:
	extends "res://test/network_mini_game_connection_test.gd".MiniPeer
	const Inputs := preload("res://scripts/network_mini_game_replay_effects.gd")
	var inputs: Array

	func _ready() -> void:
		super._ready()
		_pause.epoch = 4
		_replay_ending_source = {"tick": 91}  # Controlled finished-ending authority, never a native observer.

	func _gameplay_context() -> Dictionary:
		return {"session": "61".repeat(16), "epoch": 4, "player": role}

	func restored_replay_episode_effect_descriptor() -> Dictionary:
		return Inputs.build(inputs[0], inputs[1], inputs[2], inputs[3], inputs[4], inputs[5])

	func _process(_delta: float) -> void:
		_poll_replay_effect_comparison()


func _effect_connections() -> Array:
	var peers := []
	for i in 2:
		var peer: Node = auto_free(EffectPeer.new())
		peer.role = i + 1
		peer.inputs = _replay_effect_inputs()
		add_child(peer)
		peers.append(peer)
	assert_int(peers[0].get("_connection").transport.host(27824)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27824)).is_equal(OK)
	await _effect_wait(func(): return peers[0].running() and peers[1].running())
	return peers


func _effect_wait(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 10000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func test_enet_offer_waits_for_explicit_guest_comparison_and_current_source_receipts_stay_held() -> void:
	var peers := await _effect_connections()
	assert_bool(peers[0].propose_replay_episode_effect_comparison()).is_true()
	await _effect_wait(func(): return not peers[1].get("_replay_effect_early").is_empty())
	assert_object(peers[1].get("_replay_effect_agreement")).is_null()
	assert_dict(peers[0].replay_episode_effect_comparison_receipt()).is_empty()
	assert_bool(peers[1].prepare_replay_episode_effect_comparison()).is_true()
	await _effect_wait(
		func():
			return (
				not peers[0].replay_episode_effect_comparison_receipt().is_empty()
				and not peers[1].replay_episode_effect_comparison_receipt().is_empty()
			)
	)
	var receipt: Dictionary = peers[0].replay_episode_effect_comparison_receipt()
	assert_dict(receipt).is_equal(peers[1].replay_episode_effect_comparison_receipt())
	assert_bool(receipt.held).is_true()
	assert_bool(receipt.has("next_epoch")).is_false()
	assert_str(receipt.inputs).is_equal(peers[0].restored_replay_episode_effect_descriptor().digest)
	assert_int(peers[0].get("_pause").epoch).is_equal(4)
	peers[0].inputs[5].deaths += 1
	assert_dict(peers[0].replay_episode_effect_comparison_receipt()).is_empty()
	assert_str(peers[0].error).is_equal("replay_effect_inputs_changed")
	for peer in peers:
		peer.stop()


func test_enet_staged_offer_conflict_and_deadline_fail_closed_without_comparison_receipt() -> void:
	for fault in ["conflict", "timeout"]:
		var peers := await _effect_connections()
		assert_bool(peers[0].propose_replay_episode_effect_comparison()).is_true()
		await _effect_wait(func(): return not peers[1].get("_replay_effect_early").is_empty())
		if fault == "timeout":
			peers[1].set("_replay_effect_deadline", 0)
			peers[1]._poll_replay_effect_comparison()
		else:
			var packet: PackedByteArray = peers[1].get("_replay_effect_early")
			var message := ReplayEffectWire.decode(packet, 1)
			message.manifest = "ee".repeat(32)
			peers[1]._receive_input(ReplayEffectWire.encode(message))
		assert_str(peers[1].error).is_not_empty()
		assert_dict(peers[1].replay_episode_effect_comparison_receipt()).is_empty()
		for peer in peers:
			peer.stop()

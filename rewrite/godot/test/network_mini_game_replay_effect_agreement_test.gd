## Current owned Ending/run providers are structural fixtures; no writer authority.
extends "res://test/network_mini_game_replay_effects_test.gd"

const ReplayEffectAgreement := preload("res://scripts/network_mini_game_replay_effect_agreement.gd")
const ReplayEffectWire := preload("res://scripts/network_mini_game_replay_effect_protocol.gd")
const PriorEffectWire := preload("res://scripts/network_mini_game_effect_protocol.gd")


func _effect_peer(player: int) -> Array:
	var parts := _replay_effect_inputs()
	var provider := func(): return _replay_effect_build(parts)
	var descriptor: Dictionary = provider.call()
	var context := {
		"session": descriptor.session,
		"epoch": descriptor.epoch,
		"tick": descriptor.tick,
		"decision": 1,
		"player": player
	}
	var flow := ReplayEffectAgreement.new()
	assert_bool(flow.begin(context, provider)).is_true()
	return [flow, parts, auto_free(ReplayTransport.new()), provider, context]


func test_current_effect_exchange_duplicates_and_domain_separation_export_only_held_receipts() -> void:
	var pair := [_effect_peer(1), _effect_peer(2)]
	assert_bool(pair[1][0].offer()).is_false()
	assert_bool(pair[0][0].offer()).is_true()
	var packets := []
	for turn in 5:
		var sender: Array = pair[turn % 2]
		assert_bool(sender[0].settle(sender[2])).is_true()
		assert_int(sender[2].packets.size()).is_equal(1)
		var packet: PackedByteArray = sender[2].packets[0]
		packets.append(packet)
		assert_int(packet.size()).is_equal(96)
		assert_dict(PriorEffectWire.decode(packet, turn % 2 + 1)).is_empty()
		assert_bool(pair[1 - turn % 2][0].receive(packet)).is_true()
		sender[2].packets.clear()
	var receipt: Dictionary = pair[0][0].receipt()
	assert_dict(receipt).is_not_empty()
	assert_dict(receipt).is_equal(pair[1][0].receipt())
	assert_bool(receipt.held).is_true()
	assert_bool(receipt.has("next_epoch")).is_false()
	assert_str(receipt.inputs).is_equal(pair[0][3].call().digest)
	assert_str(receipt.campaign_checkpoint).is_equal(pair[0][3].call().campaign_checkpoint)
	for packet in packets:
		assert_bool(pair[2 - packet[5]][0].receive(packet)).is_true()
	assert_dict(ReplayEffectWire.decode(packets[0], 2)).is_empty()
	var malformed: PackedByteArray = packets[0].duplicate()
	malformed[7] = 1
	assert_dict(ReplayEffectWire.decode(malformed, 1)).is_empty()
	assert_dict(ReplayEffectWire.decode(packets[0].slice(0, 95), 1)).is_empty()
	receipt.clear()
	assert_dict(pair[0][0].receipt()).is_not_empty()


func test_mismatch_changed_provider_context_timeout_and_reentrant_stop_cannot_export_receipts() -> void:
	var host := _effect_peer(1)
	var parts := _replay_effect_inputs()
	parts[5].deaths += 1
	var guest := ReplayEffectAgreement.new()
	var context: Dictionary = host[4].duplicate()
	context.player = 2
	assert_bool(guest.begin(context, func(): return _replay_effect_build(parts))).is_true()
	assert_bool(host[0].offer()).is_true()
	assert_bool(host[0].settle(host[2])).is_true()
	assert_bool(guest.receive(host[2].packets[0])).is_false()
	assert_str(guest.error).is_equal("episode_load_state_mismatch")
	for field in ["session", "epoch", "tick"]:
		context = host[4].duplicate()
		context[field] = "ee".repeat(16) if field == "session" else 99
		assert_bool(ReplayEffectAgreement.new().begin(context, host[3])).is_false()
	for change in ["drift", "clear", "timeout"]:
		var peer := _effect_peer(1)
		match change:
			"drift":
				peer[1][5].deaths += 1
			"clear":
				peer[1][0].clear()
			"timeout":
				peer[0].get("_flow").set("_deadline", 0)
		assert_bool(peer[0].offer()).is_false()
		assert_dict(peer[0].receipt()).is_empty()
	var flow := ReplayEffectAgreement.new()
	var gate := {"stop": false}
	var provider := func():
		if gate.stop:
			flow.stop()
		return host[3].call()
	assert_bool(flow.begin(host[4], provider)).is_true()
	gate.stop = true
	assert_dict(flow.receipt()).is_empty()


func test_structural_snapshot_helper_rejects_malformed_plan_without_owner_authority() -> void:
	var parts := _replay_effect_inputs()
	var plan: Dictionary = parts[0].descriptor()
	plan.effects = "not effect intent"
	_seal_replay_effect(plan)
	var checkpoint: Dictionary = parts[1].duplicate(true)
	checkpoint.ending = plan
	_seal_replay_effect(checkpoint)
	(
		assert_dict(
			ReplayEffectInputs.build_verified_snapshot(plan, checkpoint, parts[2], parts[3], parts[4], parts[5])
		)
		. is_empty()
	)

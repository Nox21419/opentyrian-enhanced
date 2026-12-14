## Real target/native/ENet ownership; preceding campaign/entry authority supplied.
extends "res://test/network_mini_game_replay_episode_load_test.gd"

const ReplayPending := preload("res://scripts/network_mini_game_replay_episode_preparation.gd")
const RestoredPending := preload("res://scripts/network_mini_game_episode_preparation.gd")
const ReplayTargetWire := preload("res://scripts/network_mini_game_replay_episode_load_protocol.gd")
const RestoredTargetWire := preload("res://scripts/network_mini_game_episode_load_protocol.gd")
const TargetFlow := preload("res://scripts/network_episode_load_agreement.gd")


class TargetPeer:
	extends LoadPeer

	func _gameplay_context() -> Dictionary:
		return _active_context.duplicate() if not _active_context.is_empty() else super._gameplay_context()

	func ticks_executed() -> int:
		return _runner.ticks_executed if not _active_context.is_empty() else super.ticks_executed()

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_replay_episode_view_load()
		if running() and _replay_episode_load_flow != null and not _replay_episode_load_flow.poll():
			_fail(_replay_episode_load_flow.error)


func _target_pair(contracts: Array = []) -> Array:
	var parts := _load_shop_parts() if contracts.is_empty() else contracts
	var peers := []
	for i in 2:
		var peer: Node = auto_free(TargetPeer.new())
		peer.role = i + 1
		peer.owned_source = parts[i][0].duplicate(true)
		peer.owned_announcement = parts[i][1].duplicate(true)
		peer.supplied_route = parts[i][2].duplicate(true)
		peer.oracle = parts[i][3]
		add_child(peer)
		peers.append(peer)
	assert_int(peers[0].get("_connection").transport.host(27851)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27851)).is_equal(OK)
	await _profile_wait(func(): return peers[0].running() and peers[1].running())
	for peer in peers:
		var source := SourceContext.new()
		_source_contexts.append(source)
		var configuration := LoadFixture.configuration()
		configuration.episode = 4
		configuration.level_file = (
			InitialRules.new(Game.data_dir).first_level(4, configuration.initial_difficulty).lvl_file_num
		)
		assert_bool(source.capture(Game.data_dir, PackedStringArray(), {}, 4)).is_true()
		assert_bool(source.validate(configuration)).is_true()
		assert_bool(source.prepare_preview()).is_true()
		peer.set("_preparation", source)
		if peer.supplied_route.stage == "shop":
			assert_bool(peer.prepare_replay_episode_level()).is_false()
	if parts[0][2].stage != "shop":
		return peers
	assert_bool(peers[0].propose_replay_episode_shop_start()).is_true()
	await _profile_wait(func(): return peers[1].replay_episode_shop_start_pending())
	assert_bool(peers[1].prepare_replay_episode_shop_start()).is_true()
	await _profile_wait(
		func():
			return peers[0].get("_replay_episode_shop").complete() and peers[1].get("_replay_episode_shop").complete()
	)
	return peers


func _target_commit(peers: Array) -> void:
	assert_bool(peers[1].offer_replay_episode_load()).is_false()
	assert_object(peers[1].get("_replay_episode_pending_level")).is_null()
	# Explicit local preparation precedes any remote load offer.
	assert_bool(peers[1].prepare_replay_episode_level()).is_true()
	await _target_transport_turns()
	assert_bool(peers[0].prepare_replay_episode_level()).is_true()
	await _target_transport_turns()
	assert_bool(peers[0].offer_replay_episode_load()).is_true()
	await _target_wait(
		func(): return peers[0].replay_episode_load_complete_hint() and peers[1].replay_episode_load_complete_hint()
	)
	assert_dict(peers[0].replay_episode_load_receipt()).is_not_empty()
	assert_dict(peers[0].replay_episode_load_receipt()).is_equal(peers[1].replay_episode_load_receipt())


func _target_transport_turns() -> void:
	for _turn in 3:
		await get_tree().process_frame


func _target_wait(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 60000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func test_independent_native_preparation_preserves_source_and_strict_domains() -> void:
	var peers := await _target_pair()
	var peer: Node = peers[0]
	var source: RefCounted = peer.get("_preparation")
	var native: Node = source.get("_preview")
	var state: String = native.network_diagnostic_digest()
	var manifest: Dictionary = peer.replay_episode_load_manifest()
	var wrong := RestoredPending.new()
	_source_contexts.append(wrong)
	assert_bool(wrong.prepare(source, manifest)).is_false()
	seed(9411)
	var expected := randi()
	seed(9411)
	assert_bool(peer.prepare_replay_episode_level()).is_true()
	assert_int(randi()).is_equal(expected)
	var pending: RefCounted = peer.get("_replay_episode_pending_level")
	var diagnostic: Dictionary = peer.replay_episode_level_diagnostic()
	assert_dict(diagnostic).is_not_empty()
	assert_dict(pending.continuation_request()).is_equal(manifest.request)
	assert_int(pending.get("_episode")).is_not_equal(source.get("_episode"))
	var independent := SourceContext.new()
	_source_contexts.append(independent)
	(
		assert_bool(independent.capture(Game.data_dir, PackedStringArray(), {}, manifest.request.configuration.episode))
		. is_true()
	)
	assert_bool(independent._accept_continuation(manifest.request)).is_true()
	assert_bool(independent.prepare_preview()).is_true()
	assert_dict(independent.identity()).is_equal(diagnostic.identity)
	assert_str(independent.preview_digest()).is_equal(diagnostic.state)
	assert_str(native.network_diagnostic_digest()).is_equal(state)
	assert_object(peer.simulation_for_view()).is_same(native)
	assert_int(peer.seed_draws).is_equal(0)
	assert_bool(peer.prepare_replay_episode_level()).is_true()
	assert_object(peer.get("_replay_episode_pending_level")).is_same(pending)
	diagnostic.clear()
	assert_dict(peer.replay_episode_level_diagnostic()).is_not_empty()
	var target: Node = pending.get("_preview")
	peer.discard_replay_episode_level()
	assert_bool(is_instance_valid(target)).is_false()
	assert_bool(source.verify_preview()).is_true()
	for item in peers:
		item.stop()


func test_enet_load_receipt_stays_held_and_drift_revokes_target_without_source_mutation() -> void:
	var peers := await _target_pair()
	await _target_commit(peers)
	var receipt: Dictionary = peers[0].replay_episode_load_receipt()
	assert_int(receipt.next_epoch).is_equal(peers[0].get("_pause").epoch + 1)
	for peer in peers:
		assert_object(peer.simulation_for_view()).is_same(peer.get("_preparation").get("_preview"))
		assert_bool(peer.advance()).is_false()
		assert_int(peer.seed_draws).is_equal(0)
	receipt.clear()
	assert_dict(peers[0].replay_episode_load_receipt()).is_not_empty()
	var target: Node = peers[1].get("_replay_episode_pending_level").get("_preview")
	target.step(0, 0)
	assert_dict(peers[1].replay_episode_load_receipt()).is_empty()
	assert_bool(is_instance_valid(target)).is_false()
	assert_bool(peers[1].get("_preparation").verify_preview()).is_true()
	for peer in peers:
		peer.stop()


func test_configuration_identity_source_owner_and_route_drift_free_pending_native() -> void:
	var peers := await _target_pair()
	var peer: Node = peers[0]
	var source: RefCounted = peer.get("_preparation")
	for mode in ["configuration", "identity", "owner", "route"]:
		assert_bool(peer.prepare_replay_episode_level()).is_true()
		var pending: RefCounted = peer.get("_replay_episode_pending_level")
		var native: Node = pending.get("_preview")
		match mode:
			"configuration":
				pending.get("_config").seed = "aa".repeat(8)
			"identity":
				pending.get("_identity").client = "aa".repeat(32)
			"owner":
				peer.set("_preparation", peers[1].get("_preparation"))
			"route":
				peer.source_available = false
		assert_dict(peer.replay_episode_level_diagnostic()).is_empty()
		assert_bool(is_instance_valid(native)).is_false()
		assert_dict(peer.replay_episode_load_receipt()).is_empty()
		assert_bool(source.verify_preview()).is_true()
		peer.set("_preparation", source)
		peer.source_available = true
	for item in peers:
		item.stop()


func test_remote_offer_cannot_create_local_preparation() -> void:
	var peers := await _target_pair()
	assert_bool(peers[0].offer_replay_episode_load()).is_true()
	await _target_wait(func(): return not peers[1].error.is_empty())
	assert_str(peers[1].error).is_equal("replay_episode_load_before_local_preparation")
	assert_object(peers[1].get("_replay_episode_pending_level")).is_null()
	assert_dict(peers[1].replay_episode_load_receipt()).is_empty()
	for peer in peers:
		peer.stop()


func test_codec_send_barriers_mismatch_invalid_context_failure_and_timeout() -> void:
	var context := {"session": "ab".repeat(16), "epoch": 4, "tick": 91, "decision": 1, "player": 1}
	var flows := [TargetFlow.new(ReplayTargetWire), TargetFlow.new(ReplayTargetWire)]
	var transports := [auto_free(RewardPackets.new()), auto_free(RewardPackets.new())]
	for i in 2:
		context.player = i + 1
		assert_bool(flows[i].begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
	assert_bool(flows[1].offer()).is_false()
	assert_bool(flows[0].offer()).is_true()
	var offer := PackedByteArray()
	for i in 5:
		var sender := i % 2
		assert_bool(flows[sender].settle(transports[sender])).is_true()
		var packet: PackedByteArray = transports[sender].packets.pop_front()
		assert_dict(RestoredTargetWire.decode(packet, sender + 1)).is_empty()
		assert_dict(ReplayTargetWire.decode(packet.slice(0, 95), sender + 1)).is_empty()
		assert_dict(ReplayTargetWire.decode(packet, 2 - sender)).is_empty()
		if i == 0:
			offer = packet
		assert_bool(flows[1 - sender].receive(packet)).is_true()
	assert_bool(flows[1].settle(transports[1])).is_true()
	assert_dict(flows[0].receipt()).is_equal(flows[1].receipt())
	for field in ["manifest", "diagnostic", "tick", "decision"]:
		var message := ReplayTargetWire.decode(offer, 1)
		message[field] = "cc".repeat(32) if field in ["manifest", "diagnostic"] else 2
		context.player = 2
		var flow := TargetFlow.new(ReplayTargetWire)
		assert_bool(flow.begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
		assert_bool(flow.receive(ReplayTargetWire.encode(message))).is_false()
		assert_dict(flow.receipt()).is_empty()
	context.player = 1
	var failed := TargetFlow.new(ReplayTargetWire)
	assert_bool(failed.begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
	var ready := ReplayTargetWire.decode(offer, 1)
	ready.kind = "ready"
	ready.player = 2
	assert_bool(failed.receive(ReplayTargetWire.encode(ready))).is_false()
	failed = TargetFlow.new(ReplayTargetWire)
	assert_bool(failed.begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
	assert_bool(failed.offer()).is_true()
	transports[0].fail_send = true
	assert_bool(failed.settle(transports[0])).is_false()
	assert_dict(failed.receipt()).is_empty()
	flows[1].set("_phase", 1)
	flows[1].set("_deadline", 0)
	assert_bool(flows[1].poll()).is_false()

## Readiness cannot prepare a target; genuine native/ENet, prior campaign contracts supplied.
extends "res://test/network_mini_game_replay_episode_preparation_test.gd"

const ProgressLoad := preload("res://scripts/network_mini_game_replay_episode_load_agreement.gd")
const ViewLoad := preload("res://scripts/network_mini_game_replay_episode_view_load.gd")
const ViewWire := preload("res://scripts/network_mini_game_replay_episode_view_protocol.gd")


func test_readiness_requires_actual_local_send_and_remote_matching_state() -> void:
	var context := {"session": "ab".repeat(16), "epoch": 4, "tick": 91, "decision": 1, "player": 1}
	var pair := [ViewLoad.new(), ViewLoad.new()]
	var transports := [auto_free(RewardPackets.new()), auto_free(RewardPackets.new())]
	for i in 2:
		context.player = i + 1
		assert_bool(pair[i].begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
	assert_bool(pair[0].announce(transports[0])).is_true()
	var packet: PackedByteArray = transports[0].packets[0]
	assert_dict(ReplayTargetWire.decode(packet, 1)).is_empty()
	assert_dict(ViewWire.decode(packet, 2)).is_empty()
	assert_dict(ViewWire.decode(packet.slice(0, 95), 1)).is_empty()
	assert_bool(pair[1].receive(packet)).is_true()
	assert_bool(pair[1].complete()).is_false()
	assert_bool(pair[1].receive(packet)).is_true()
	assert_bool(pair[1].announce(transports[1])).is_true()
	assert_bool(pair[1].complete()).is_true()
	assert_bool(pair[0].receive(transports[1].packets[0])).is_true()
	assert_bool(pair[0].complete()).is_true()
	assert_bool(pair[0].matches(context.merged({"player": 1}, true), "aa".repeat(32), "bb".repeat(32))).is_true()
	assert_bool(pair[0].matches(context, "aa".repeat(32), "bb".repeat(32))).is_false()
	assert_bool(pair[0].announce(transports[0])).is_true()
	assert_int(transports[0].packets.size()).is_equal(1)
	for field in ["manifest", "diagnostic", "tick"]:
		var changed := ViewWire.decode(packet, 1)
		changed[field] = 2 if field == "tick" else "cc".repeat(32)
		var flow := ViewLoad.new()
		assert_bool(flow.begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
		assert_bool(flow.receive(ViewWire.encode(changed))).is_false()
		assert_bool(flow.complete()).is_false()
	var failed := ViewLoad.new()
	assert_bool(failed.begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
	transports[1].fail_send = true
	assert_bool(failed.announce(transports[1])).is_false()
	var timed := ViewLoad.new()
	assert_bool(timed.begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
	timed.set("_deadline", 0)
	assert_bool(timed.poll()).is_false()


func test_enet_slow_guest_stages_readiness_without_target_then_explicit_prepare_and_load_agree() -> void:
	var peers := await _target_pair()
	for peer in peers:
		assert_bool(peer.set_loading_grace(true)).is_true()
	assert_bool(peers[0].prepare_replay_episode_view_load()).is_true()
	await _target_transport_turns()
	assert_bool(peers[0].announce_replay_episode_view_load()).is_true()
	await _target_wait(func(): return not peers[1].get("_replay_episode_view_early").is_empty())
	assert_object(peers[1].get("_replay_episode_pending_level")).is_null()
	assert_object(peers[1].get("_replay_episode_view_load")).is_null()
	assert_bool(peers[0].replay_episode_view_load_ready_hint()).is_false()
	var early: Dictionary = peers[1].get("_replay_episode_view_early").duplicate(true)
	peers[1]._receive_replay_episode_view_load(early.packet)
	assert_int(peers[1].get("_replay_episode_view_early").deadline).is_equal(early.deadline)
	await _target_transport_turns()
	assert_bool(peers[1].prepare_replay_episode_view_load()).is_true()
	await _target_transport_turns()
	assert_bool(peers[1].announce_replay_episode_view_load()).is_true()
	await _target_wait(
		func(): return peers[0].replay_episode_view_load_ready_hint() and peers[1].replay_episode_view_load_ready_hint()
	)
	for peer in peers:
		assert_bool(peer.replay_episode_view_load_ready()).is_true()
		await _target_transport_turns()
	assert_bool(peers[0].offer_replay_episode_load()).is_true()
	await _target_wait(
		func(): return peers[0].replay_episode_load_complete_hint() and peers[1].replay_episode_load_complete_hint()
	)
	assert_dict(peers[0].replay_episode_load_receipt()).is_equal(peers[1].replay_episode_load_receipt())
	assert_dict(peers[0].replay_episode_load_receipt()).is_not_empty()
	for peer in peers:
		assert_int(peer.seed_draws).is_equal(0)
		peer.stop()


func test_early_readiness_conflict_and_expiry_fail_without_remote_preparation() -> void:
	var peers := await _target_pair()
	for peer in peers:
		assert_bool(peer.set_loading_grace(true)).is_true()
	var manifest: Dictionary = peers[0].replay_episode_load_manifest()
	var context: Dictionary = peers[0]._replay_episode_view_context()
	context["kind"] = "ready"
	context["manifest"] = manifest.digest
	context["diagnostic"] = "bb".repeat(32)
	var packet := ViewWire.encode(context)
	peers[1]._receive_replay_episode_view_load(packet)
	assert_object(peers[1].get("_replay_episode_pending_level")).is_null()
	assert_dict(peers[1].get("_replay_episode_view_early")).is_not_empty()
	peers[1].get("_replay_episode_view_early").deadline = 0
	peers[1]._poll_replay_episode_view_load()
	assert_str(peers[1].error).is_equal("replay_view_load_early_timeout")
	context.player = 2
	peers[0]._receive_replay_episode_view_load(ViewWire.encode(context))
	context.diagnostic = "cc".repeat(32)
	peers[0]._receive_replay_episode_view_load(ViewWire.encode(context))
	assert_str(peers[0].error).is_equal("replay_view_load_early_conflict")
	for peer in peers:
		assert_object(peer.get("_replay_episode_pending_level")).is_null()
		peer.stop()


func test_loading_progress_resets_only_on_new_send_or_phase_and_absolute_cap_still_expires() -> void:
	var context := {"session": "ab".repeat(16), "epoch": 4, "tick": 91, "decision": 1, "player": 1}
	var host := ProgressLoad.new()
	assert_bool(host.begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
	assert_bool(host.offer()).is_true()
	var packets: Node = auto_free(RewardPackets.new())
	var original := Time.get_ticks_msec() + 1000
	host.set("_deadline", original)
	assert_bool(host.settle(packets)).is_true()
	assert_int(host.get("_deadline")).is_greater(original)
	var after_send: int = host.get("_deadline")
	assert_bool(host.settle(packets)).is_true()
	assert_int(host.get("_deadline")).is_equal(after_send)
	context.player = 2
	var guest := ProgressLoad.new()
	assert_bool(guest.begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
	guest.set("_deadline", original)
	assert_bool(guest.receive(packets.packets[0])).is_true()
	assert_int(guest.get("_deadline")).is_greater(original)
	var after_receive: int = guest.get("_deadline")
	assert_bool(guest.receive(packets.packets[0])).is_true()
	assert_int(guest.get("_deadline")).is_equal(after_receive)
	guest.set("_absolute_deadline", Time.get_ticks_msec() - 1)
	assert_bool(guest.poll()).is_false()
	assert_str(guest.error).is_equal("replay_episode_load_elapsed_timeout")

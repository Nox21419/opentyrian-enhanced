## Owned ORT1 controls; prior campaign contracts supplied, actual ORK1 on ENet.
extends "res://test/network_mini_game_replay_episode_after_shop_test.gd"

const AfterFlow := preload("res://scripts/network_mini_game_replay_after_shop_story_connection.gd")
const AfterWire := preload("res://scripts/network_mini_game_replay_after_shop_story_protocol.gd")


class AfterPeer:
	extends StartPeer

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_replay_after_shop_story()


func _after_contracts(inherit_context := false) -> Array:
	var contracts := _shop_contracts(false, inherit_context)
	for parts in contracts:
		if inherit_context:
			var descriptor: Dictionary = parts[2].story
			var receipt := AfterFlow.Data.receipt(
				descriptor, AfterFlow.Data.final_context(descriptor.script, descriptor.context)
			)
			parts[2] = ReplayEntryModel.new(parts[3]).derive(
				parts[0], parts[1], receipt, descriptor.context, descriptor.background
			)
		parts[3].forced = {
			"stop": "level",
			"screens":
			[
				{"directive": "]W  10[", "text": PackedStringArray(["AFTER SHOP"])},
				{"directive": "]C", "text": PackedStringArray()}
			],
			"map": PackedInt32Array(),
			"songs": PackedInt32Array()
		}
	return contracts


func _after_story_models() -> Array:
	var pair := []
	for parts in _after_contracts():
		var menu: Dictionary = parts[4].menu(parts[0], parts[1], parts[2])
		var choice: Dictionary = parts[4].start(parts[0], parts[1], parts[2], menu)
		var source := RewardSource.new()
		source.value = {
			"source": {"source": parts[0], "announcement": parts[1], "route": parts[2]},
			"choice": choice,
			"agreement": _after_proof(parts, choice),
			"context": {"warning_red": false, "use_last_bank": false},
			"background": STORY_BACKGROUND
		}
		var flow := AfterFlow.new()
		assert_bool(flow.begin_replay(source.current, ReplayAfter.new(parts[4]))).is_true()
		pair.append([flow, source, auto_free(RewardPackets.new()), parts[3]])
	return pair


func test_queued_pages_host_advance_and_both_finish_require_actual_send_and_hold_destination() -> void:
	var pair := _after_story_models()
	var descriptor: Dictionary = pair[0][0].descriptor()
	assert_dict(descriptor).is_equal(pair[1][0].descriptor())
	var calls: int = pair[0][3].calls.size()
	assert_bool(pair[0][0].poll()).is_true()
	assert_int(pair[0][3].calls.size()).is_equal(calls)
	_story_pages(pair)
	var context := AfterFlow.Data.final_context(descriptor.script, descriptor.context)
	assert_bool(pair[0][0].finish(context)).is_true()
	assert_dict(pair[0][0].receipt()).is_empty()
	_transfer_reward(pair[0], pair[1])
	assert_bool(pair[1][0].finish(context)).is_true()
	assert_dict(pair[1][0].receipt()).is_empty()
	_transfer_reward(pair[1], pair[0])
	assert_bool(pair[0][0].settle(pair[0][2])).is_true()
	for side in pair:
		assert_bool(side[0].complete()).is_true()
		var route: Dictionary = side[0].destination()
		assert_str(route.stage).is_equal("level")
		assert_bool(route.held).is_true()
		assert_dict(route.request).is_empty()
		var receipt: Dictionary = side[0].receipt()
		receipt.context.clear()
		assert_dict(side[0].receipt().context).is_not_empty()
	pair[0][3].forced = {"stop": "title"}
	assert_dict(pair[0][0].destination()).is_empty()
	pair[1][1].value.source.clear()
	assert_dict(pair[1][0].descriptor()).is_empty()


func test_story_domain_role_source_background_finish_context_send_and_timer_guards() -> void:
	var pair := _after_story_models()
	var descriptor: Dictionary = pair[0][0].descriptor()
	assert_bool(pair[0][0].ready(1, AfterFlow.Data.page_digest(descriptor, 1))).is_true()
	var message: Dictionary = pair[0][0].pages.get("_outbox")[0].duplicate(true)
	var packet := AfterWire.encode(message)
	assert_dict(AfterWire.decode(packet, 2)).is_empty()
	assert_dict(AfterWire.decode(packet.slice(0, 71), 1)).is_empty()
	assert_dict(ReplayStoryWire.decode(packet, 1)).is_empty()
	pair[1][1].value.background = "cd".repeat(32)
	assert_bool(pair[1][0].receive(packet)).is_false()
	pair[0][2].fail_send = true
	assert_bool(pair[0][0].settle(pair[0][2])).is_false()
	pair = _after_story_models()
	_story_pages(pair)
	assert_bool(pair[0][0].finish({"warning_red": false, "use_last_bank": false})).is_false()
	assert_str(pair[0][0].error).is_equal("replay_after_shop_story_finish_context_changed")
	pair[1][1].value.choice.clear()
	assert_dict(pair[1][0].destination()).is_empty()
	assert_bool(AfterFlow.new().begin_replay(Callable(), ReplayAfter.new(null))).is_false()


func _after_story_connections(inherit_context := false) -> Array:
	var contracts := _after_contracts(inherit_context)
	var peers := []
	for i in 2:
		var peer: Node = auto_free(AfterPeer.new())
		peer.role = i + 1
		peer.owned_source = contracts[i][0].duplicate(true)
		peer.owned_announcement = contracts[i][1].duplicate(true)
		peer.supplied_route = contracts[i][2].duplicate(true)
		peer.oracle = contracts[i][3]
		add_child(peer)
		peers.append(peer)
	assert_int(peers[0].get("_connection").transport.host(27849)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27849)).is_equal(OK)
	await _profile_wait(func(): return peers[0].running() and peers[1].running())
	assert_bool(peers[0].prepare_replay_after_shop_story(STORY_BACKGROUND)).is_false()
	assert_bool(peers[0].propose_replay_episode_shop_start()).is_true()
	await _profile_wait(func(): return peers[1].replay_episode_shop_start_pending())
	assert_bool(peers[1].prepare_replay_episode_shop_start()).is_true()
	await _profile_wait(
		func():
			return (
				not peers[0].replay_episode_shop_start_result().is_empty()
				and not peers[1].replay_episode_shop_start_result().is_empty()
			)
	)
	return peers


func test_enet_slow_guest_explicit_background_both_finish_and_frozen_original_context() -> void:
	var peers := await _after_story_connections(true)
	assert_bool(peers[0].prepare_replay_after_shop_story(STORY_BACKGROUND)).is_true()
	var descriptor: Dictionary = peers[0].replay_after_shop_story_for_view()
	assert_bool(descriptor.context.warning_red).is_true()
	assert_bool(peers[0].story_context().warning_red).is_false()
	var digest := AfterFlow.Data.page_digest(descriptor, 1)
	assert_bool(peers[0].replay_after_shop_story_action("ready", 1, digest)).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_after_early").is_empty())
	assert_object(peers[1].get("_replay_after_story")).is_null()
	var early: Dictionary = peers[1].get("_replay_after_early").duplicate(true)
	peers[1]._receive_replay_after_shop_story(early.packet)
	assert_int(peers[1].get("_replay_after_early").deadline).is_equal(early.deadline)
	assert_bool(peers[1].prepare_replay_after_shop_story(STORY_BACKGROUND)).is_true()
	for page in range(1, descriptor.pages.size() + 1):
		digest = AfterFlow.Data.page_digest(descriptor, page)
		for peer in peers:
			assert_bool(peer.replay_after_shop_story_action("ready", page, digest)).is_true()
		assert_bool(peers[1].replay_after_shop_story_action("advance", page, digest)).is_false()
		assert_bool(peers[0].replay_after_shop_story_action("advance", page, digest)).is_true()
		await _profile_wait(
			func():
				return (
					peers[0].replay_after_shop_story_committed_page() == page
					and peers[1].replay_after_shop_story_committed_page() == page
				)
		)
	peers[0].set("_story_context", {"warning_red": true, "use_last_bank": true})
	assert_dict(peers[0].replay_after_shop_story_for_view()).is_equal(descriptor)
	var context := AfterFlow.Data.final_context(descriptor.script, descriptor.context)
	assert_bool(peers[0].replay_after_shop_story_action("finish", 1, "", context)).is_true()
	assert_str(peers[0].replay_episode_after_shop().stage).is_equal("story")
	assert_bool(peers[1].replay_after_shop_story_action("finish", 1, "", context)).is_true()
	await _profile_wait(
		func(): return peers[0].replay_after_shop_story_complete() and peers[1].replay_after_shop_story_complete()
	)
	for peer in peers:
		var route: Dictionary = peer.replay_episode_after_shop()
		assert_str(route.stage).is_equal("level")
		assert_dict(route.request).is_empty()
		assert_bool(route.held).is_true()
		assert_object(peer.simulation_for_view()).is_null()
		assert_int(peer.seed_draws).is_equal(0)
	peers[0].source_available = false
	assert_dict(peers[0].replay_after_shop_story_receipt()).is_empty()
	for peer in peers:
		peer.stop()
		assert_object(peer.get("_replay_after_story")).is_null()
		assert_dict(peer.get("_replay_after_binding")).is_empty()
		assert_dict(peer.get("_replay_after_early")).is_empty()


func test_enet_early_story_timeout_background_premature_context_conflict_and_retry_guards() -> void:
	for violation in ["timeout", "background", "premature", "future", "conflict", "source", "retry"]:
		var peers := await _after_story_connections()
		assert_bool(peers[0].prepare_replay_after_shop_story(STORY_BACKGROUND)).is_true()
		var descriptor: Dictionary = peers[0].replay_after_shop_story_for_view()
		(
			assert_bool(peers[0].replay_after_shop_story_action("ready", 1, AfterFlow.Data.page_digest(descriptor, 1)))
			. is_true()
		)
		await _profile_wait(func(): return not peers[1].get("_replay_after_early").is_empty())
		var early: Dictionary = peers[1].get("_replay_after_early").duplicate(true)
		var message := AfterWire.decode(early.packet, 1)
		match violation:
			"timeout":
				peers[1].get("_replay_after_early").deadline = 0
				peers[1]._poll_replay_after_shop_story()
			"background":
				assert_bool(peers[1].prepare_replay_after_shop_story("cd".repeat(32))).is_false()
			"premature":
				message.kind = AfterWire.Story.Kind.STORY_ADVANCE
				peers[1]._receive_replay_after_shop_story(AfterWire.encode(message))
			"future":
				message.epoch += 1
				peers[1]._receive_replay_after_shop_story(AfterWire.encode(message))
			"conflict":
				message.digest = "cd".repeat(32)
				peers[1]._receive_replay_after_shop_story(AfterWire.encode(message))
			"source":
				peers[1].set("_story_context", {"warning_red": true, "use_last_bank": false})
				assert_bool(peers[1].prepare_replay_after_shop_story(STORY_BACKGROUND)).is_false()
			"retry":
				assert_bool(peers[1].prepare_replay_after_shop_story(STORY_BACKGROUND)).is_true()
				assert_bool(peers[1].prepare_replay_after_shop_story("cd".repeat(32))).is_false()
		assert_str(peers[1].error).is_not_empty()
		assert_dict(peers[1].replay_after_shop_story_receipt()).is_empty()
		for peer in peers:
			peer.stop()

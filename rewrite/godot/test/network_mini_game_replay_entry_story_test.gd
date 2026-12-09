## Source-bound story controls with synthetic native scripts and controlled announcement contracts.
extends "res://test/network_mini_game_replay_episode_entry_test.gd"

const ReplayStoryFlow := preload("res://scripts/network_mini_game_replay_entry_story_connection.gd")
const ReplayStoryWire := preload("res://scripts/network_mini_game_replay_entry_story_protocol.gd")
const STORY_BACKGROUND := "abababababababababababababababababababababababababababababababab"

var _story_capture_options := {}


func before_test() -> void:
	_story_capture_options = Capture._options.duplicate(true)
	Capture._options["rng-seed"] = "0"
	super.before_test()


func after_test() -> void:
	await super.after_test()
	Capture._options = _story_capture_options.duplicate(true)


class StoryPeer:
	extends AnnPeer
	var owned_source := {}
	var owned_announcement := {}
	var oracle: RefCounted
	var source_available := true
	var announcement_available := true

	func replay_announcement_source() -> Dictionary:
		return owned_source.duplicate(true) if running() and source_available else {}

	func replay_announcement_receipt() -> Dictionary:
		return owned_announcement.duplicate(true) if running() and source_available and announcement_available else {}

	func _replay_entry_builder() -> RefCounted:
		return ReplayStoryFlow.Entry.new(oracle)

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_replay_entry_story()


func _entry_story_models() -> Array:
	var bases := _announcement_models()
	var pair := []
	for i in 2:
		var fixture := _with_entry_script(
			bases[i][1].value,
			{
				"stop": "shop",
				"screens":
				[
					{"directive": "]W  10[", "text": PackedStringArray(["ENTRY"])},
					{"directive": "]C", "text": PackedStringArray()}
				]
			}
		)
		var source := RewardSource.new()
		source.value = {
			"source": fixture[0],
			"announcement": _entry_announcement(fixture[0]),
			"context": {"warning_red": false, "use_last_bank": false},
			"background": STORY_BACKGROUND
		}
		var flow := ReplayStoryFlow.new()
		assert_bool(flow.begin_replay(source.current, ReplayStoryFlow.Entry.new(fixture[1]))).is_true()
		pair.append([flow, source, auto_free(RewardPackets.new()), fixture[1]])
	return pair


func _story_pages(pair: Array) -> void:
	var descriptor: Dictionary = pair[0][0].descriptor()
	for page in range(1, descriptor.pages.size() + 1):
		var digest := ReplayStoryFlow.Data.page_digest(descriptor, page)
		for side in pair:
			assert_bool(side[0].ready(page, digest)).is_true()
		_transfer_reward(pair[0], pair[1])
		_transfer_reward(pair[1], pair[0])
		assert_bool(pair[1][0].advance(page, digest)).is_false()
		assert_bool(pair[0][0].advance(page, digest)).is_true()
		_transfer_reward(pair[0], pair[1])


func test_owned_story_keeps_context_pages_send_boundaries_and_held_destination() -> void:
	var pair := _entry_story_models()
	var descriptor: Dictionary = pair[0][0].descriptor()
	assert_dict(descriptor).is_equal(pair[1][0].descriptor())
	var calls: int = pair[0][3].calls.size()
	assert_bool(pair[0][0].poll()).is_true()
	assert_int(pair[0][3].calls.size()).is_equal(calls)
	_story_pages(pair)
	var context := ReplayStoryFlow.Data.final_context(descriptor.script, descriptor.context)
	assert_bool(pair[0][0].finish(context)).is_true()
	assert_dict(pair[0][0].receipt()).is_empty()
	_transfer_reward(pair[0], pair[1])
	assert_bool(pair[1][0].finish(context)).is_true()
	_transfer_reward(pair[1], pair[0])
	assert_bool(pair[0][0].settle(pair[0][2])).is_true()
	for side in pair:
		assert_bool(side[0].complete()).is_true()
		var route: Dictionary = side[0].entry()
		assert_str(route.stage).is_equal("shop")
		assert_dict(route.request).is_empty()
		assert_bool(side[0].receipt().context.warning_red).is_true()
		var receipt: Dictionary = side[0].receipt()
		receipt.context.clear()
		assert_dict(side[0].receipt().context).is_not_empty()
	pair[0][3].available = false
	assert_dict(pair[0][0].receipt()).is_empty()
	assert_dict(pair[0][0].entry()).is_empty()
	pair[1][1].value.source.clear()
	assert_dict(pair[1][0].descriptor()).is_empty()


func test_story_rejects_domain_role_background_source_finish_context_and_failed_send() -> void:
	var pair := _entry_story_models()
	var descriptor: Dictionary = pair[0][0].descriptor()
	assert_bool(pair[0][0].ready(1, ReplayStoryFlow.Data.page_digest(descriptor, 1))).is_true()
	var message: Dictionary = pair[0][0].pages.get("_outbox")[0].duplicate(true)
	var packet := ReplayStoryWire.encode(message)
	assert_dict(ReplayStoryWire.decode(packet, 2)).is_empty()
	assert_dict(ReplayStoryWire.decode(packet.slice(0, 71), 1)).is_empty()
	assert_dict(preload("res://scripts/network_mini_game_entry_story_protocol.gd").decode(packet, 1)).is_empty()
	pair[1][1].value.background = "cd".repeat(32)
	assert_bool(pair[1][0].receive(packet)).is_false()
	pair[0][2].fail_send = true
	assert_bool(pair[0][0].settle(pair[0][2])).is_false()
	pair = _entry_story_models()
	_story_pages(pair)
	assert_bool(pair[0][0].finish({"warning_red": false, "use_last_bank": false})).is_false()
	assert_str(pair[0][0].error).is_equal("replay_entry_story_finish_context_changed")


func _story_connections(contracts: Array = []) -> Array:
	var models := _entry_story_models() if contracts.is_empty() else contracts
	var peers := []
	for i in 2:
		var peer: Node = auto_free(StoryPeer.new())
		peer.role = i + 1
		peer.owned_source = models[i][1].value.source.duplicate(true)
		peer.owned_announcement = models[i][1].value.announcement.duplicate(true)
		peer.oracle = models[i][3]
		add_child(peer)
		peers.append(peer)
	assert_int(peers[0].get("_connection").transport.host(27846)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27846)).is_equal(OK)
	await _profile_wait(func(): return peers[0].running() and peers[1].running())
	return peers


func test_enet_story_slow_guest_explicit_prepare_frozen_inputs_and_both_finish() -> void:
	var peers := await _story_connections()
	assert_str(peers[0].replay_episode_entry().stage).is_equal("story")
	peers[0].announcement_available = false
	assert_bool(peers[0].prepare_replay_entry_story(STORY_BACKGROUND)).is_false()
	peers[0].announcement_available = true
	assert_bool(peers[0].prepare_replay_entry_story(STORY_BACKGROUND)).is_true()
	var descriptor: Dictionary = peers[0].replay_entry_story_for_view()
	var digest := ReplayStoryFlow.Data.page_digest(descriptor, 1)
	assert_bool(peers[0].replay_entry_story_action("ready", 1, digest)).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_entry_early").is_empty())
	assert_object(peers[1].get("_replay_entry_story")).is_null()
	var early: Dictionary = peers[1].get("_replay_entry_early").duplicate(true)
	peers[1]._receive_replay_entry_story(early.packet)
	assert_int(peers[1].get("_replay_entry_early").deadline).is_equal(early.deadline)
	assert_bool(peers[1].prepare_replay_entry_story(STORY_BACKGROUND)).is_true()
	for page in range(1, descriptor.pages.size() + 1):
		digest = ReplayStoryFlow.Data.page_digest(descriptor, page)
		for peer in peers:
			assert_bool(peer.replay_entry_story_action("ready", page, digest)).is_true()
		assert_bool(peers[1].replay_entry_story_action("advance", page, digest)).is_false()
		assert_bool(peers[0].replay_entry_story_action("advance", page, digest)).is_true()
		await _profile_wait(
			func():
				return (
					peers[0].replay_entry_story_committed_page() == page
					and peers[1].replay_entry_story_committed_page() == page
				)
		)
	peers[0].set("_story_context", {"warning_red": true, "use_last_bank": true})
	assert_dict(peers[0].replay_entry_story_for_view()).is_equal(descriptor)
	var context := ReplayStoryFlow.Data.final_context(descriptor.script, descriptor.context)
	assert_bool(peers[0].replay_entry_story_action("finish", 1, "", context)).is_true()
	assert_str(peers[0].replay_episode_entry().stage).is_equal("story")
	assert_bool(peers[1].replay_entry_story_action("finish", 1, "", context)).is_true()
	await _profile_wait(
		func(): return peers[0].replay_entry_story_complete() and peers[1].replay_entry_story_complete()
	)
	for peer in peers:
		assert_str(peer.replay_episode_entry().stage).is_equal("shop")
		assert_dict(peer.replay_episode_entry().request).is_empty()
		assert_dict(peer.get("_mini_campaign_state")).is_empty()
		assert_int(peer.seed_draws).is_equal(0)
	peers[0].source_available = false
	assert_dict(peers[0].replay_entry_story_receipt()).is_empty()
	for peer in peers:
		peer.stop()
		assert_object(peer.get("_replay_entry_story")).is_null()
		assert_dict(peer.get("_replay_entry_binding")).is_empty()
		assert_dict(peer.get("_replay_entry_early")).is_empty()


func test_enet_early_story_timeout_and_background_digest_mismatch_refuse_preparation() -> void:
	var contracts := _entry_story_models()
	for timeout in [true, false]:
		var peers := await _story_connections(contracts)
		assert_bool(peers[0].prepare_replay_entry_story(STORY_BACKGROUND)).is_true()
		var descriptor: Dictionary = peers[0].replay_entry_story_for_view()
		(
			assert_bool(peers[0].replay_entry_story_action("ready", 1, ReplayStoryFlow.Data.page_digest(descriptor, 1)))
			. is_true()
		)
		await _profile_wait(func(): return not peers[1].get("_replay_entry_early").is_empty())
		if timeout:
			peers[1].get("_replay_entry_early").deadline = 0
			peers[1]._poll_replay_entry_story()
			assert_str(peers[1].error).is_equal("replay_entry_story_early_timeout")
		else:
			assert_bool(peers[1].prepare_replay_entry_story("cd".repeat(32))).is_false()
			assert_str(peers[1].error).is_equal("replay_entry_story_early_invalid")
		assert_dict(peers[1].replay_entry_story_receipt()).is_empty()
		for peer in peers:
			peer.stop()


func test_enet_early_story_context_premature_conflict_and_background_retry_guards() -> void:
	var contracts := _entry_story_models()
	for violation in ["future", "premature", "conflict", "context", "retry"]:
		var peers := await _story_connections(contracts)
		assert_bool(peers[0].prepare_replay_entry_story(STORY_BACKGROUND)).is_true()
		var descriptor: Dictionary = peers[0].replay_entry_story_for_view()
		(
			assert_bool(peers[0].replay_entry_story_action("ready", 1, ReplayStoryFlow.Data.page_digest(descriptor, 1)))
			. is_true()
		)
		await _profile_wait(func(): return not peers[1].get("_replay_entry_early").is_empty())
		var early: Dictionary = peers[1].get("_replay_entry_early").duplicate(true)
		var message := ReplayStoryWire.decode(early.packet, 1)
		message.session = "00".repeat(16)
		peers[1]._receive_replay_entry_story(ReplayStoryWire.encode(message))
		message = ReplayStoryWire.decode(early.packet, 1)
		message.epoch -= 1
		peers[1]._receive_replay_entry_story(ReplayStoryWire.encode(message))
		assert_str(peers[1].error).is_empty()
		assert_int(peers[1].get("_replay_entry_early").deadline).is_equal(early.deadline)
		message = ReplayStoryWire.decode(early.packet, 1)
		match violation:
			"future":
				message.epoch += 1
				peers[1]._receive_replay_entry_story(ReplayStoryWire.encode(message))
				assert_str(peers[1].error).is_equal("replay_entry_story_context_mismatch")
			"premature":
				message.kind = ReplayStoryWire.Story.Kind.STORY_ADVANCE
				peers[1]._receive_replay_entry_story(ReplayStoryWire.encode(message))
				assert_str(peers[1].error).is_equal("replay_entry_story_before_preparation")
			"conflict":
				message.digest = "00".repeat(32)
				peers[1]._receive_replay_entry_story(ReplayStoryWire.encode(message))
				assert_str(peers[1].error).is_equal("conflicting_early_replay_entry_story")
			"context":
				peers[1].set("_story_context", {"warning_red": true, "use_last_bank": false})
				assert_bool(peers[1].prepare_replay_entry_story(STORY_BACKGROUND)).is_false()
				assert_str(peers[1].error).is_equal("replay_entry_story_early_source_changed")
			"retry":
				assert_bool(peers[1].prepare_replay_entry_story(STORY_BACKGROUND)).is_true()
				assert_bool(peers[1].prepare_replay_entry_story("cd".repeat(32))).is_false()
				assert_str(peers[1].error).is_equal("changed_replay_entry_story_background")
		assert_dict(peers[1].replay_entry_story_receipt()).is_empty()
		for peer in peers:
			peer.stop()

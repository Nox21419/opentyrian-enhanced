## Replay credits backend with real ENet/files; wrap provenance is synthetic.
extends "res://test/network_mini_game_replay_high_score_connection_test.gd"

const ReplayPost := preload("res://scripts/network_mini_game_replay_post_scores.gd")
const ReplayCreditsWire := preload("res://scripts/network_mini_game_replay_credits_protocol.gd")
const PreviousCreditsWire := preload("res://scripts/network_mini_game_credits_protocol.gd")
const CreditsModel := preload("res://scripts/network_episode_credits.gd")


class CreditsPeer:
	extends LiveScorePeer

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_replay_credits()


func _new_replay_profile_peer() -> Node:
	return CreditsPeer.new()


func _wrap_score_inputs(inputs: Dictionary) -> Dictionary:
	var result := inputs.duplicate(true)
	var plan: Dictionary = result.ending.ending
	plan.script.jump_back_to_episode1 = true
	plan.script.next_episode = 1
	plan.effects.next_episode = 1
	plan.effects.set_repeated = true
	plan.effects.super_carrot_random_choice_required = true
	return _qualifying_score_inputs(result)


func _pure_completion(inputs: Dictionary) -> Dictionary:
	var plan: Dictionary = inputs.ending.ending
	var stage := {
		"source": plan.digest, "serial": 1, "phase": "done", "entry": {}, "rows": Bank.default_high_scores()[17]
	}
	stage["digest"] = ReplayPost.Data.digest(stage)
	stage["text"] = ""
	var result := {
		"domain": "replay_high_score_completion",
		"ending": inputs.ending.digest,
		"publication": inputs.publication.digest,
		"context":
		{
			"player": inputs.publication.receipt.player,
			"session": plan.session,
			"epoch": plan.epoch,
			"tick": plan.tick,
			"decision": 1
		},
		"stage": stage,
		"held": true,
	}
	_reseal_score(result)
	return result


func test_replay_route_binds_full_completion_and_original_credits_condition_without_rng() -> void:
	var inputs := _published_score_inputs()
	for value in [inputs, _wrap_score_inputs(inputs)]:
		var completed := _pure_completion(value)
		seed(98124)
		var expected := randi()
		seed(98124)
		var route := ReplayPost.build(value, completed)
		assert_int(randi()).is_equal(expected)
		assert_dict(route).is_not_empty()
		assert_bool(route.credits_required).is_equal(value.ending.ending.script.jump_back_to_episode1)
		assert_bool(route.reward_applied).is_false()
		assert_bool(route.held).is_true()
		if route.credits_required:
			assert_bool(CreditsModel.valid(route.credits)).is_true()
		var changed := completed.duplicate(true)
		changed.context.player = 3
		_reseal_score(changed)
		assert_dict(ReplayPost.build(value, changed)).is_empty()
		changed = completed.duplicate(true)
		changed.publication = "00".repeat(32)
		_reseal_score(changed)
		assert_dict(ReplayPost.build(value, changed)).is_empty()
		changed = completed.duplicate(true)
		changed.stage.phase = "table"
		_reseal_score(changed)
		assert_dict(ReplayPost.build(value, changed)).is_empty()
		route.credits.clear()
		assert_dict(ReplayPost.build(value, completed)).is_not_empty()
	assert_dict(ReplayPost.build(inputs, {})).is_empty()


func _completed_credits_pair(wrap := true) -> Array:
	var peers := await _live_score_peers()
	for peer in peers:
		assert_dict(peer.replay_post_score_route()).is_empty()
		assert_bool(peer.prepare_replay_credits()).is_false()
		if wrap:
			peer.score_contract = _wrap_score_inputs(peer.replay_high_score_inputs())
		assert_bool(peer.prepare_replay_high_scores()).is_true()
	await _profile_wait(func(): return not peers[1].replay_high_scores_for_view().is_empty())
	while peers[0].replay_high_scores_for_view().phase != "done":
		var stage: Dictionary = peers[0].replay_high_scores_for_view()
		for peer in peers:
			assert_bool(peer.replay_high_score_action("ready", stage.serial)).is_true()
		if stage.phase == "name":
			assert_bool(peers[0].replay_high_score_action("submit", stage.serial, "CREDITS")).is_true()
		else:
			assert_bool(peers[0].replay_high_score_action("advance", stage.serial)).is_true()
		await _profile_wait(
			func():
				return (
					peers[0].replay_high_scores_for_view().serial > stage.serial
					and peers[1].replay_high_scores_for_view().serial > stage.serial
				)
		)
	var serial: int = peers[0].replay_high_scores_for_view().serial
	for peer in peers:
		assert_bool(peer.replay_high_score_action("ready", serial)).is_true()
	assert_bool(peers[0].replay_high_score_action("finish", serial)).is_true()
	assert_dict(peers[0].replay_post_score_route()).is_empty()
	assert_bool(peers[1].replay_high_score_action("finish", serial)).is_true()
	await _profile_wait(
		func():
			return (
				not peers[0].replay_post_score_route().is_empty() and not peers[1].replay_post_score_route().is_empty()
			)
	)
	return peers


func test_enet_replay_credits_slow_guest_host_skip_and_both_finishes() -> void:
	var peers := await _completed_credits_pair()
	var descriptor: Dictionary = peers[0].replay_credits_descriptor()
	assert_dict(descriptor).is_equal(peers[1].replay_credits_descriptor())
	assert_bool(peers[0].prepare_replay_credits()).is_true()
	assert_bool(peers[0].replay_credits_action("ready", 1, descriptor.pages[0])).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_credits_early").is_empty())
	assert_object(peers[1].get("_replay_credits")).is_null()
	var packet: PackedByteArray = peers[1].get("_replay_credits_early").duplicate()
	var deadline: int = peers[1].get("_replay_credits_deadline")
	assert_dict(PreviousCreditsWire.decode(packet, 1)).is_empty()
	assert_dict(ReplayCreditsWire.decode(packet, 2)).is_empty()
	peers[1]._receive_replay_credits(packet)
	assert_int(peers[1].get("_replay_credits_deadline")).is_equal(deadline)
	assert_bool(peers[1].prepare_replay_credits()).is_true()
	assert_bool(peers[1].replay_credits_action("advance", 1, descriptor.pages[0])).is_false()
	assert_bool(peers[1].replay_credits_action("ready", 1, descriptor.pages[0])).is_true()
	await _profile_wait(func(): return peers[0].get("_replay_credits").pages.get("_remote").has(1))
	assert_bool(peers[0].replay_credits_action("advance", 1, descriptor.pages[0])).is_true()
	await _profile_wait(
		func(): return peers[0].replay_credits_committed_page() == 1 and peers[1].replay_credits_committed_page() == 1
	)
	var context := ReplayPost.Data.final_context(descriptor.script, descriptor.context)
	assert_bool(peers[0].replay_credits_action("finish", 1, "", context)).is_true()
	assert_dict(peers[0].replay_credits_receipt()).is_empty()
	assert_bool(peers[1].replay_credits_action("finish", 1, "", context)).is_true()
	await _profile_wait(
		func():
			return not peers[0].replay_credits_receipt().is_empty() and not peers[1].replay_credits_receipt().is_empty()
	)
	assert_dict(peers[0].replay_credits_receipt()).is_equal(peers[1].replay_credits_receipt())
	var receipt: Dictionary = peers[0].replay_credits_receipt()
	receipt.context.clear()
	assert_dict(peers[0].replay_credits_receipt().context).is_not_empty()
	peers[0].inputs[0].clear()
	assert_dict(peers[0].replay_credits_receipt()).is_empty()
	for peer in peers:
		peer.stop()


func test_replay_credits_no_credits_and_early_timeout_cannot_create_owner() -> void:
	var peers := await _completed_credits_pair(false)
	for peer in peers:
		assert_bool(peer.replay_post_score_route().credits_required).is_false()
		assert_dict(peer.replay_credits_descriptor()).is_empty()
		assert_bool(peer.prepare_replay_credits()).is_false()
		peer.stop()
	peers = await _completed_credits_pair()
	var descriptor: Dictionary = peers[0].replay_credits_descriptor()
	assert_bool(peers[0].prepare_replay_credits()).is_true()
	assert_bool(peers[0].replay_credits_action("ready", 1, descriptor.pages[0])).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_credits_early").is_empty())
	peers[1].set("_replay_credits_deadline", 0)
	peers[1]._poll_replay_credits()
	assert_str(peers[1].error).is_equal("replay_credits_early_timeout")
	assert_object(peers[1].get("_replay_credits")).is_null()
	for peer in peers:
		peer.stop()

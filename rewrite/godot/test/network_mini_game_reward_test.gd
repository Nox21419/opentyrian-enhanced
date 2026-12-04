## Saved-source contracts and synthetic wrap; real native parser and ENet.
extends "res://test/network_mini_game_post_scores_test.gd"

const RestoredReward := preload("res://scripts/network_mini_game_reward.gd")
const RestoredNext := preload("res://scripts/network_mini_game_next_episode.gd")
const RestoredRewardFlow := preload("res://scripts/network_mini_game_reward_agreement.gd")
const RestoredPlanFlow := preload("res://scripts/network_mini_game_next_episode_agreement.gd")
const RewardWire := preload("res://scripts/network_mini_game_reward_protocol.gd")
const PlanWire := preload("res://scripts/network_mini_game_next_episode_protocol.gd")
const OrdinaryRewardWire := preload("res://scripts/network_reward_protocol.gd")
const OrdinaryPlanWire := preload("res://scripts/network_next_episode_protocol.gd")
const SEED := "1234567890abcdef"


class RewardPeer:
	extends CreditsPeer
	var supplied := {}
	var reward_draws := 0
	var seed_draws := 0
	var bad_reward := false
	var bad_seed := false

	func restored_reward_context() -> Dictionary:
		return supplied.duplicate(true) if running() and available else {}

	func _restored_reward_entropy() -> PackedByteArray:
		reward_draws += 1
		return PackedByteArray([255]) if bad_reward else PackedByteArray([0])

	func _restored_episode_seed() -> PackedByteArray:
		seed_draws += 1
		return PackedByteArray([1]) if bad_seed else "1234567890abcdef".hex_decode()

	func _process(delta: float) -> void:
		super._process(delta)
		if running() and _restored_reward != null and not _restored_reward.poll():
			_fail(_restored_reward.error)
		if running() and _restored_next_episode != null and not _restored_next_episode.poll():
			_fail(_restored_next_episode.error)


class RecordingCampaign:
	extends RefCounted
	var native: RefCounted
	var calls := []
	var available := true

	func _init() -> void:
		native = ClassDB.instantiate("TyrianCampaign")
		native.load(Game.data_dir)

	func episode_available(episode: int) -> bool:
		return available and native.episode_available(episode)

	func run_script(
		ep: int, section: int, difficulty: int, ship: int, alive: bool, cubes: int, two: bool, timed: int
	) -> Dictionary:
		calls.append([ep, section, difficulty, ship, alive, cubes, two, timed])
		return native.run_script(ep, section, difficulty, ship, alive, cubes, two, timed)


func _reward_source(wrap := false, post_shop := false) -> Dictionary:
	var parts := _ending_fixture(post_shop)
	var plan := _ending_plan(parts)
	if wrap:
		plan.script.jump_back_to_episode1 = true
		plan.script.next_episode = 1
		plan.effects.next_episode = 1
		plan.effects.set_repeated = true
		plan.effects.super_carrot_random_choice_required = true
		_reseal(plan)  # Explicit synthetic restored wrap, not earned history.
	var route := PostScores.build(plan, _done_stage(plan))
	var receipt := {}
	if route.credits_required:
		receipt = ReturnData.receipt(
			route.credits, ReturnData.final_context(route.credits.script, route.credits.context)
		)
	var source := RestoredReward.context(plan, parts[2], route, receipt)
	assert_bool(RestoredReward.valid_context(source)).is_true()
	return source


func test_restored_reward_preserves_saved_equipment_cash_carry_and_original_win_fields_for_all_rolls() -> void:
	for wrap in [false, true]:
		var source := _reward_source(wrap)
		var original := source.duplicate(true)
		for roll in range(6) if wrap else [-1]:
			seed(4301)
			var expected_random := randi()
			seed(4301)
			var outcome := RestoredReward.build(source, roll)
			assert_int(randi()).is_equal(expected_random)
			assert_bool(RestoredReward.valid(outcome, source)).is_true()
			assert_array(outcome.cash).is_equal(source.campaign.cash)
			assert_array(Array(outcome.carry)).is_equal(Array(source.campaign.carry))
			var first: PackedInt32Array = source.campaign.loadout.duplicate()
			var second: PackedInt32Array = source.campaign.loadout2.duplicate()
			if wrap and roll == 0:
				for i in 5:
					first[i] = [2, 23, 1, 24, 1][i]
				second[3] = 24
			assert_array(Array(outcome.loadout)).is_equal(Array(first))
			assert_array(Array(outcome.loadout2)).is_equal(Array(second))
			assert_int(outcome.loadout2[4]).is_equal(source.campaign.loadout2[4])
			outcome.loadout[4] = 99
			assert_dict(source).is_equal(original)
		assert_dict(RestoredReward.build(source, -1 if wrap else 0)).is_empty()


func test_restored_reward_requires_exact_saved_source_and_accounted_credits() -> void:
	var source := _reward_source(true)
	assert_dict(RestoredReward.context(source.ending, source.campaign, source.post_scores, {})).is_empty()
	for part in ["ending", "campaign", "post_scores", "credits"]:
		var changed := source.duplicate(true)
		match part:
			"ending":
				changed.ending.cash[0] = "0000000000000000"
			"campaign":
				changed.campaign.carry[0] += 1
			"post_scores":
				changed.post_scores.credits_required = false
			"credits":
				changed.credits.source = "ee".repeat(32)
		_reseal(changed[part])
		(
			assert_dict(RestoredReward.context(changed.ending, changed.campaign, changed.post_scores, changed.credits))
			. is_empty()
		)
	var nowrap := _reward_source()
	assert_dict(RestoredReward.context(nowrap.ending, nowrap.campaign, nowrap.post_scores, source.credits)).is_empty()


func test_restored_next_episode_uses_exact_native_inputs_saved_difficulty_and_retained_reward() -> void:
	for mode in [[false, false], [false, true], [true, false]]:
		var source := _reward_source(mode[0], mode[1])
		var reward := RestoredReward.build(source, 0 if mode[0] else -1)
		var oracle := RecordingCampaign.new()
		var builder := RestoredNext.new(Game.data_dir, oracle)
		var plan := builder.build(source, reward, SEED)
		assert_dict(plan).is_not_empty()
		var args := [
			reward.next_episode,
			1,
			source.campaign.settings.initial_difficulty,
			reward.loadout[0],
			source.campaign.script_inputs.all_players_alive,
			source.campaign.script_inputs.cube_max,
			true,
			0
		]
		assert_array(oracle.calls[0]).is_equal(args)
		assert_bool(builder.valid(plan, source, reward)).is_true()
		assert_int(plan.settings.difficulty).is_equal(source.campaign.settings.difficulty)
		assert_array([plan.settings.cash1, plan.settings.cash2]).is_equal(source.campaign.cash)
		assert_array(Array(plan.carry)).is_equal(Array(source.campaign.carry))
		assert_dict(plan.source_script_inputs).is_equal(source.campaign.script_inputs)
		assert_int(plan.script_inputs.ship).is_equal(reward.loadout[0])
		assert_bool(plan.history.repeated).is_equal(source.campaign.history.repeated or reward.wrap)
		var expected: Dictionary = oracle.native.run_script(
			args[0], args[1], args[2], args[3], args[4], args[5], args[6], args[7]
		)
		expected["start_section"] = 1
		assert_dict(plan.entry).is_equal(expected)
		oracle.available = false
		assert_dict(builder.build(source, reward, SEED)).is_empty()


func _agreement_context(source: Dictionary, player: int) -> Dictionary:
	return {
		"session": source.ending.session,
		"epoch": source.ending.epoch,
		"tick": source.ending.tick,
		"decision": 1,
		"player": player
	}


func test_restored_agreements_hold_until_sent_and_reject_cross_domains_and_conflicting_choices() -> void:
	var source := _reward_source(true)
	var flows := [RestoredRewardFlow.new(), RestoredRewardFlow.new()]
	var transports := [auto_free(Packets.new()), auto_free(Packets.new())]
	for i in 2:
		assert_bool(flows[i].begin_restored(_agreement_context(source, i + 1), source)).is_true()
	assert_bool(flows[1].propose(0)).is_false()
	assert_bool(flows[0].propose(0)).is_true()
	var packets := []
	for i in 3:
		assert_dict(flows[0].result()).is_empty()
		var sender := i % 2
		assert_bool(flows[sender].settle(transports[sender])).is_true()
		var packet: PackedByteArray = transports[sender].packets.pop_front()
		packets.append(packet)
		assert_bool(flows[1 - sender].receive(packet)).is_true()
	assert_bool(flows[1].settle(transports[1])).is_true()
	assert_dict(flows[0].result()).is_equal(flows[1].result())
	assert_dict(OrdinaryRewardWire.decode(packets[0], 1)).is_empty()
	assert_dict(RewardWire.decode(packets[0].slice(0, 95), 1)).is_empty()
	assert_bool(flows[0].propose(1)).is_false()
	var reward: Dictionary = flows[1].result()
	var plans := [RestoredPlanFlow.new(), RestoredPlanFlow.new()]
	for i in 2:
		(
			assert_bool(
				plans[i].begin_restored(
					_agreement_context(source, i + 1), source, reward, RestoredNext.new(Game.data_dir)
				)
			)
			. is_true()
		)
	assert_bool(plans[0].propose(SEED)).is_true()
	for i in 3:
		assert_dict(plans[0].result()).is_empty()
		var sender := i % 2
		assert_bool(plans[sender].settle(transports[sender])).is_true()
		var packet: PackedByteArray = transports[sender].packets.pop_front()
		assert_int(packet.size()).is_equal(104)
		assert_dict(OrdinaryPlanWire.decode(packet, sender + 1)).is_empty()
		assert_bool(plans[1 - sender].receive(packet)).is_true()
	assert_bool(plans[1].settle(transports[1])).is_true()
	assert_dict(plans[0].result()).is_equal(plans[1].result())
	assert_bool(plans[0].propose("aa".repeat(8))).is_false()


func _reward_peers(wrap := false) -> Array:
	var source := _reward_source(wrap)
	var peers := [auto_free(RewardPeer.new()), auto_free(RewardPeer.new())]
	for i in 2:
		peers[i].role = i + 1
		peers[i].supplied = source.duplicate(true)
		peers[i].descriptor = {"session": source.ending.session, "epoch": source.ending.epoch}
		add_child(peers[i])
	assert_int(peers[0].get("_connection").transport.host(27828)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27828)).is_equal(OK)
	await _until_comparison(func(): return peers[0].running() and peers[1].running())
	return peers


func test_real_enet_restored_choices_are_retained_and_do_not_apply_or_allocate_an_epoch() -> void:
	for wrap in [false, true]:
		var peers := await _reward_peers(wrap)
		var initial_epoch: int = peers[0].get("_pause").epoch
		assert_bool(peers[0].prepare_restored_next_episode()).is_false()
		assert_bool(peers[0].prepare_restored_episode_reward()).is_true()
		assert_bool(peers[0].prepare_restored_episode_reward()).is_true()
		await _until_comparison(
			func():
				return (
					not peers[0].restored_episode_reward_result().is_empty()
					and not peers[1].restored_episode_reward_result().is_empty()
				)
		)
		assert_dict(peers[0].restored_episode_reward_result()).is_equal(peers[1].restored_episode_reward_result())
		assert_int(peers[0].reward_draws).is_equal(1 if wrap else 0)
		assert_int(peers[1].reward_draws).is_equal(0)
		assert_bool(peers[0].prepare_restored_next_episode()).is_true()
		assert_bool(peers[0].prepare_restored_next_episode()).is_true()
		await _until_comparison(
			func():
				return (
					not peers[0].restored_agreed_next_episode().is_empty()
					and not peers[1].restored_agreed_next_episode().is_empty()
				)
		)
		var plan: Dictionary = peers[0].restored_agreed_next_episode()
		assert_dict(plan).is_equal(peers[1].restored_agreed_next_episode())
		assert_dict(peers[0].restored_next_episode_plan(SEED)).is_equal(plan)
		assert_int(peers[0].seed_draws).is_equal(1)
		assert_int(peers[1].seed_draws).is_equal(0)
		for peer in peers:
			assert_int(peer.get("_pause").epoch).is_equal(initial_epoch)
			assert_object(peer.simulation_for_view()).is_null()
			assert_bool(peer.advance()).is_false()
		if wrap:
			peers[1].available = false
			assert_dict(peers[1].restored_agreed_next_episode()).is_empty()
			assert_str(peers[1].error).is_equal("restored_reward_source_changed")
		for peer in peers:
			peer.stop()
			assert_dict(peer.restored_agreed_next_episode()).is_empty()
		await get_tree().process_frame


func test_restored_entropy_failure_timeout_and_source_loss_do_not_expose_results() -> void:
	var peers := await _reward_peers(true)
	peers[0].bad_reward = true
	assert_bool(peers[0].prepare_restored_episode_reward()).is_false()
	assert_str(peers[0].error).is_equal("restored_reward_entropy_failed")
	for peer in peers:
		peer.stop()
	await get_tree().process_frame
	peers = await _reward_peers()
	assert_bool(peers[0].prepare_restored_episode_reward()).is_true()
	await _until_comparison(
		func():
			return (
				not peers[0].restored_episode_reward_result().is_empty()
				and not peers[1].restored_episode_reward_result().is_empty()
			)
	)
	peers[0].bad_seed = true
	assert_bool(peers[0].prepare_restored_next_episode()).is_false()
	assert_str(peers[0].error).is_equal("restored_next_episode_entropy_failed")
	peers[1].available = false
	assert_dict(peers[1].restored_episode_reward_result()).is_empty()
	assert_str(peers[1].error).is_equal("restored_reward_source_changed")
	for peer in peers:
		peer.stop()
	var source := _reward_source()
	var flow := RestoredRewardFlow.new()
	assert_bool(flow.begin_restored(_agreement_context(source, 1), source)).is_true()
	flow.set("_deadline", 0)
	assert_bool(flow.poll()).is_false()
	assert_dict(flow.result()).is_empty()


func test_real_backend_cannot_prepare_restored_reward_before_post_score_prerequisites() -> void:
	var peers := await _post_peers(false, false)
	for peer in peers:
		assert_dict(peer.restored_reward_context()).is_empty()
		assert_bool(peer.prepare_restored_episode_reward()).is_false()
		assert_bool(peer.prepare_restored_next_episode()).is_false()
		assert_dict(peer.restored_agreed_next_episode()).is_empty()
		peer.stop()

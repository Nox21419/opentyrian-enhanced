extends "res://test/network_mini_game_replay_reward_agreement_test.gd"

const SeedFlow := preload("res://scripts/network_mini_game_replay_next_episode_agreement.gd")
const SeedWire := preload("res://scripts/network_mini_game_replay_next_episode_protocol.gd")
const ProjectionFixture := preload("res://test/network_mini_game_replay_next_episode_test.gd")
const PLAN_SEED := "1234567890abcdef"


class SeedPeer:
	extends RewardPeer
	var seed_draws := 0
	var bad_seed := false

	func _replay_episode_seed() -> PackedByteArray:
		seed_draws += 1
		return PackedByteArray([0]) if bad_seed else PLAN_SEED.hex_decode()

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_replay_next_episode()


func _new_replay_profile_peer() -> Node:
	return SeedPeer.new()


func _seed_models() -> Array:
	var rewards := _reward_models()
	assert_bool(rewards[0][0].propose(0)).is_true()
	_transfer_reward(rewards[0], rewards[1])
	_transfer_reward(rewards[1], rewards[0])
	_transfer_reward(rewards[0], rewards[1])
	var pair := []
	for i in 2:
		var provider := RewardSource.new()
		provider.value = {
			"source": rewards[i][1].value, "reward": rewards[i][0].result(), "agreement": rewards[i][0].checkpoint()
		}
		var oracle := ProjectionFixture.ProjectionCampaign.new()
		var model := SeedFlow.new()
		(
			assert_bool(
				model.begin_replay(
					_reward_context(provider.value.source, i + 1),
					provider.current,
					SeedFlow.ReplayNext.new(Game.data_dir, oracle)
				)
			)
			. is_true()
		)
		pair.append([model, provider, auto_free(RewardPackets.new()), oracle])
	return pair


func test_seed_send_boundaries_copied_receipts_and_native_revalidation() -> void:
	var pair := _seed_models()
	assert_bool(pair[0][0].propose(PLAN_SEED)).is_true()
	assert_dict(pair[0][0].result()).is_empty()
	_transfer_reward(pair[0], pair[1])
	assert_dict(pair[1][0].result()).is_empty()
	_transfer_reward(pair[1], pair[0])
	assert_dict(pair[0][0].result()).is_empty()
	_transfer_reward(pair[0], pair[1])
	assert_dict(pair[0][0].result()).is_equal(pair[1][0].result())
	assert_str(pair[0][0].result().settings.seed).is_equal(PLAN_SEED)
	for side in pair:
		var receipt: Dictionary = side[0].checkpoint()
		assert_bool(receipt.held).is_true()
		receipt.context.clear()
		assert_dict(side[0].checkpoint().context).is_not_empty()
	pair[0][3].available = false
	assert_dict(pair[0][0].result()).is_empty()
	assert_str(pair[0][0].error).is_equal("next_episode_source_changed")
	pair[1][1].value.clear()
	assert_dict(pair[1][0].checkpoint()).is_empty()
	assert_bool(pair[1][0].settle(pair[1][2])).is_false()


func test_seed_receipt_role_domain_send_failure_timeout_and_choice_guards() -> void:
	var pair := _seed_models()
	var invalid: Dictionary = pair[0][1].value.duplicate(true)
	invalid.agreement.outcome = "00".repeat(32)
	assert_bool(SeedFlow.source_valid(invalid)).is_false()
	(
		assert_bool(
			SeedFlow.new().begin_replay(
				_reward_context(pair[1][1].value.source, 1), pair[1][1].current, SeedFlow.ReplayNext.new(Game.data_dir)
			)
		)
		. is_false()
	)
	assert_bool(pair[0][0].propose(PLAN_SEED)).is_true()
	var message: Dictionary = pair[0][0].get("_outbox")[0].duplicate(true)
	var packet := SeedWire.encode(message)
	assert_dict(SeedWire.Base.decode(packet, 1)).is_empty()
	assert_dict(SeedWire.decode(packet, 2)).is_empty()
	assert_dict(SeedWire.decode(packet.slice(0, 103), 1)).is_empty()
	message.kind = "ack"
	message.player = 2
	assert_bool(pair[0][0].receive(SeedWire.encode(message))).is_false()
	assert_str(pair[0][0].error).is_equal("next_episode_ack_before_offer_send")
	pair = _seed_models()
	assert_bool(pair[0][0].propose(PLAN_SEED)).is_true()
	pair[0][2].fail_send = true
	assert_bool(pair[0][0].settle(pair[0][2])).is_false()
	pair[1][0].set("_deadline", 0)
	assert_bool(pair[1][0].poll()).is_false()
	pair = _seed_models()
	assert_bool(pair[0][0].propose(PLAN_SEED)).is_true()
	assert_bool(pair[0][0].propose("00".repeat(8))).is_false()


func _seed_connections() -> Array:
	var peers := await _reward_connections()
	for peer in peers:
		assert_bool(peer.prepare_replay_next_episode()).is_false()
		assert_int(peer.seed_draws).is_equal(0)
		assert_bool(peer.prepare_replay_episode_reward()).is_true()
	await _profile_wait(
		func():
			return (
				not peers[0].replay_episode_reward_result().is_empty()
				and not peers[1].replay_episode_reward_result().is_empty()
			)
	)
	return peers


func test_enet_slow_guest_retains_one_seed_until_explicit_prepare() -> void:
	var peers := await _seed_connections()
	assert_bool(peers[0].prepare_replay_next_episode()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_next_early").is_empty())
	assert_object(peers[1].get("_replay_next_episode")).is_null()
	var packet: PackedByteArray = peers[1].get("_replay_next_early").duplicate()
	var deadline: int = peers[1].get("_replay_next_deadline")
	peers[1]._receive_replay_next_episode(packet)
	assert_int(peers[1].get("_replay_next_deadline")).is_equal(deadline)
	assert_bool(peers[0].prepare_replay_next_episode()).is_true()
	assert_int(peers[0].seed_draws).is_equal(1)
	assert_bool(peers[1].prepare_replay_next_episode()).is_true()
	await _profile_wait(
		func():
			return (
				not peers[0].replay_next_episode_result().is_empty()
				and not peers[1].replay_next_episode_result().is_empty()
			)
	)
	assert_dict(peers[0].replay_next_episode_result()).is_equal(peers[1].replay_next_episode_result())
	for peer in peers:
		assert_bool(peer.prepare_replay_next_episode()).is_true()
		assert_dict(peer.replay_next_episode_checkpoint()).is_not_empty()
		assert_dict(peer.get("_mini_campaign_state")).is_empty()
	assert_int(peers[0].seed_draws).is_equal(1)
	assert_int(peers[1].seed_draws).is_equal(0)
	peers[0].reward_available = false
	assert_dict(peers[0].replay_next_episode_result()).is_empty()
	for peer in peers:
		peer.stop()
		assert_object(peer.get("_replay_next_episode")).is_null()


func test_enet_bad_entropy_and_early_timeout() -> void:
	var peers := await _seed_connections()
	peers[0].bad_seed = true
	assert_bool(peers[0].prepare_replay_next_episode()).is_false()
	assert_str(peers[0].error).is_equal("replay_next_episode_entropy_failed")
	assert_int(peers[0].seed_draws).is_equal(1)
	for peer in peers:
		peer.stop()
	peers = await _seed_connections()
	assert_bool(peers[0].prepare_replay_next_episode()).is_true()
	await _profile_wait(func(): return not peers[1].get("_replay_next_early").is_empty())
	var packet: PackedByteArray = peers[1].get("_replay_next_early").duplicate()
	var message := SeedWire.decode(packet, 1)
	message.session = "00".repeat(16)
	peers[1]._receive_replay_next_episode(SeedWire.encode(message))
	message = SeedWire.decode(packet, 1)
	message.epoch -= 1
	peers[1]._receive_replay_next_episode(SeedWire.encode(message))
	assert_str(peers[1].error).is_empty()
	peers[1].set("_replay_next_deadline", 0)
	peers[1]._poll_replay_next_episode()
	assert_str(peers[1].error).is_equal("replay_next_episode_early_timeout")
	for peer in peers:
		peer.stop()


func test_seed_future_context_and_resealed_reward_receipt_are_rejected() -> void:
	var pair := _seed_models()
	var invalid: Dictionary = pair[0][1].value.duplicate(true)
	invalid.agreement.outcome = "00".repeat(32)
	invalid.agreement.erase("digest")
	invalid.agreement.digest = ReplayReward.Data.digest(invalid.agreement)
	assert_bool(SeedFlow.source_valid(invalid)).is_false()
	assert_bool(pair[0][0].propose(PLAN_SEED)).is_true()
	var message: Dictionary = pair[0][0].get("_outbox")[0].duplicate(true)
	message.epoch += 1
	assert_bool(pair[1][0].receive(SeedWire.encode(message))).is_false()
	assert_str(pair[1][0].error).is_equal("next_episode_context_mismatch")
	assert_dict(pair[1][0].result()).is_empty()

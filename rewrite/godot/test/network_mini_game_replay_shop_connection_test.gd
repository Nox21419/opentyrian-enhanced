## Actual ENet/native replay adoption/application; prior campaign/fades are fixtures.
extends "res://test/network_mini_game_replay_application_test.gd"


func test_host_offer_waits_for_explicit_guest_application_and_agrees_held_start() -> void:
	var result := await _replay_application_pair()
	if result.is_empty():
		return
	var pair: Array = result.pair
	var peers: Array = pair[0]
	assert_bool(peers[0].apply_restored_replay_campaign()).is_true()
	assert_bool(peers[0].prepare_restored_replay_ending()).is_false()
	assert_bool(peers[0].propose_restored_replay_shop_start()).is_true()
	await _until_replay(func(): return not peers[1].get("_replay_shop_early").is_empty(), peers)
	assert_bool(peers[1].mini_game_campaign_applied()).is_false()
	assert_object(peers[1].simulation_for_view()).is_not_null()
	assert_dict(peers[1].restored_replay_shop_start_checkpoint()).is_empty()
	assert_bool(peers[1].apply_restored_replay_campaign()).is_true()
	assert_bool(peers[1].prepare_restored_replay_shop()).is_true()
	await _until_replay(
		func():
			return (
				peers[0].get("_replay_shop_flow").get("_exchange").complete()
				and peers[1].get("_replay_shop_flow").get("_exchange").complete()
			),
		peers
	)
	var checkpoint: Dictionary = peers[0].restored_replay_shop_start_checkpoint()
	assert_dict(checkpoint).is_not_empty()
	assert_dict(checkpoint).is_equal(peers[1].restored_replay_shop_start_checkpoint())
	assert_bool(checkpoint.held).is_true()
	assert_bool(checkpoint.agreement.has("next_epoch")).is_false()
	assert_str(checkpoint.agreement.choice).is_equal(checkpoint.route.start.digest)
	assert_str(checkpoint.agreement.application).is_equal(checkpoint.route.application)
	for peer in peers:
		assert_int(peer._gameplay_context().epoch).is_equal(4)
		assert_object(peer.simulation_for_view()).is_null()
		assert_bool(peer.views_ready()).is_false()
		assert_bool(peer.advance()).is_false()
		assert_bool(peer.prepare_restored_shop()).is_false()
	for peer in peers:
		assert_bool(peer.prepare_restored_replay_ending()).is_true()
		assert_dict(peer.restored_replay_ending_plan()).is_not_empty()
		assert_dict(peer.restored_replay_ending_presentation("cd".repeat(32))).is_not_empty()
	assert_dict(peers[0].restored_replay_ending_plan()).is_equal(peers[1].restored_replay_ending_plan())
	var source: Node = peers[0].get("_preparation").get("_preview")
	source.step(0, 0)
	assert_dict(peers[0].restored_replay_shop_start_checkpoint()).is_empty()
	assert_str(peers[0].error).is_equal("replay_application_source_changed")
	assert_dict(peers[0].restored_replay_ending_plan()).is_empty()
	_clear_screen_pair(pair)

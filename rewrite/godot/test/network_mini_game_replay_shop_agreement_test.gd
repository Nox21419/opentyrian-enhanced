## Queued peer controls with native-script/structural application fixtures.
extends "res://test/network_mini_game_replay_route_test.gd"

const ShopAgreement := preload("res://scripts/network_mini_game_replay_shop_agreement.gd")
const ShopControl := preload("res://scripts/network_mini_game_replay_shop_protocol.gd")
const OrdinaryShopControl := preload("res://scripts/network_mini_game_shop_protocol.gd")


func _shop_peer(player: int, ep := 4, shop := 39, section := 40, alive := false, terminal_tick := 47) -> Array:
	var application := _route_application(ep, shop, section, alive, terminal_tick)
	var owner := ReplayRouteOwner.new(Game.data_dir)
	assert_bool(owner.capture(func(): return application.duplicate(true))).is_true()
	var route := owner.descriptor()
	var context := {"session": route.session, "epoch": route.epoch, "tick": route.tick, "decision": 1, "player": player}
	var flow := ShopAgreement.new()
	return [flow, owner, application, auto_free(ReplayTransport.new()), context]


func test_shop_start_exchange_duplicates_and_codec_stay_separate_and_held() -> void:
	var pair := [_shop_peer(1), _shop_peer(2)]
	for peer in pair:
		assert_bool(peer[0].begin(peer[4], peer[1])).is_true()
	assert_bool(pair[1][0].offer()).is_false()
	assert_bool(pair[0][0].offer()).is_true()
	var sent := []
	for turn in 5:
		var sender: Array = pair[turn % 2]
		var receiver: Array = pair[1 - turn % 2]
		assert_bool(sender[0].settle(sender[3])).is_true()
		assert_int(sender[3].packets.size()).is_equal(1)
		var packet: PackedByteArray = sender[3].packets[0]
		sent.append(packet)
		assert_int(packet.size()).is_equal(96)
		assert_dict(OrdinaryShopControl.decode(packet, turn % 2 + 1)).is_empty()
		assert_bool(receiver[0].receive(packet)).is_true()
		sender[3].packets.clear()
	var receipt: Dictionary = pair[0][0].receipt()
	assert_dict(receipt).is_not_empty()
	assert_dict(receipt).is_equal(pair[1][0].receipt())
	assert_bool(receipt.held).is_true()
	assert_bool(receipt.has("next_epoch")).is_false()
	assert_str(receipt.route).is_equal(pair[0][1].descriptor().digest)
	for packet in sent:
		assert_bool(pair[2 - packet[5]][0].receive(packet)).is_true()
	assert_dict(ShopControl.decode(sent[0], 2)).is_empty()
	var malformed: PackedByteArray = sent[0].duplicate()
	malformed[7] = 1
	assert_dict(ShopControl.decode(malformed, 1)).is_empty()
	assert_dict(ShopControl.decode(sent[0].slice(0, 95), 1)).is_empty()
	receipt.clear()
	assert_dict(pair[0][0].receipt()).is_not_empty()


func test_mismatch_context_direct_ending_drift_and_timeout_cannot_agree() -> void:
	var host := _shop_peer(1)
	var guest := _shop_peer(2, 1, 40, 41)
	for peer in [host, guest]:
		assert_bool(peer[0].begin(peer[4], peer[1])).is_true()
	assert_bool(host[0].offer()).is_true()
	assert_bool(host[0].settle(host[3])).is_true()
	assert_bool(guest[0].receive(host[3].packets[0])).is_false()
	assert_str(guest[0].error).is_equal("episode_load_state_mismatch")
	assert_dict(guest[0].receipt()).is_empty()
	for field in ["session", "epoch", "tick"]:
		var context: Dictionary = host[4].duplicate()
		context[field] = "ee".repeat(16) if field == "session" else 5
		var rejected := ShopAgreement.new()
		assert_bool(rejected.begin(context, host[1])).is_false()
	var direct := _shop_peer(1, 4, 39, 40, true)
	assert_bool(direct[0].begin(direct[4], direct[1])).is_false()
	for change in ["clear", "application", "timeout"]:
		var peer := _shop_peer(1)
		assert_bool(peer[0].begin(peer[4], peer[1])).is_true()
		match change:
			"clear":
				peer[1].clear()
			"application":
				peer[2].state.cash.clear()
			"timeout":
				peer[0].get("_exchange").set("_deadline", 0)
		assert_bool(peer[0].offer()).is_false()
		assert_dict(peer[0].receipt()).is_empty()
		assert_str(peer[0].error).is_not_empty()

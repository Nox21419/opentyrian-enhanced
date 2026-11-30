## Real default backend must not accept credits before an eligible ending.
extends "res://test/network_gameplay_connection_test.gd"

const CreditsWire := preload("res://scripts/network_credits_protocol.gd")


func test_running_native_peers_cannot_enter_credits_without_completed_high_scores() -> void:
	var peers := await _pair()
	for peer in peers:
		var native: Node = peer.simulation_for_view()
		var core: String = peer.diagnostic_digest()
		assert_dict(peer.episode_credits_descriptor(1)).is_empty()
		assert_bool(peer.prepare_episode_credits(1)).is_false()
		assert_bool(peer.credits_complete(1)).is_false()
		assert_dict(peer.credits_receipt(1)).is_empty()
		assert_bool(peer.credits_action(1, "advance", 1, "ff".repeat(32))).is_false()
		assert_object(peer.simulation_for_view()).is_same(native)
		assert_str(peer.diagnostic_digest()).is_equal(core)
		assert_bool(peer.running()).is_true()
	var context: Dictionary = peers[0]._gameplay_context()
	var packet := {
		"kind": Wire.Kind.STORY_READY,
		"player": 2,
		"session": "ff".repeat(16),
		"epoch": context.epoch,
		"tick": 1,
		"sequence": (1 << 16) | 1,
		"digest": "ff".repeat(32)
	}
	peers[0]._receive_input(CreditsWire.encode(packet))
	assert_bool(peers[0].running()).is_true()  # An old session cannot prepare credits.
	packet.session = context.session
	peers[0]._receive_input(CreditsWire.encode(packet))
	assert_bool(peers[0].running()).is_false()  # Current ineligible traffic fails closed.

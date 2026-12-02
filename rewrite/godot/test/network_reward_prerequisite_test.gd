extends "res://test/network_gameplay_connection_test.gd"

const PlanWire := preload("res://scripts/network_next_episode_protocol.gd")
const RewardWire := preload("res://scripts/network_reward_protocol.gd")


func test_native_peers_cannot_draw_or_enter_reward_agreement_before_ending_milestones() -> void:
	var peers := await _pair()
	for peer in peers:
		var native: Node = peer.simulation_for_view()
		var core: String = peer.diagnostic_digest()
		assert_bool(peer.prepare_episode_reward(1)).is_false()
		assert_bool(peer.prepare_episode_reward(1)).is_false()
		assert_dict(peer.episode_reward_result(1)).is_empty()
		assert_dict(peer.next_episode_plan(1, "1234567890abcdef")).is_empty()
		assert_bool(peer.prepare_next_episode(1)).is_false()
		assert_bool(peer.prepare_next_episode(1)).is_false()
		assert_dict(peer.agreed_next_episode(1)).is_empty()
		assert_bool(peer.prepare_next_episode_level(1)).is_false()
		assert_bool(peer.offer_next_episode_load(1)).is_false()
		assert_bool(peer.adopt_next_episode(1)).is_false()
		assert_dict(peer.episode_adoption_receipt()).is_empty()
		assert_dict(peer.next_episode_load_receipt(1)).is_empty()
		assert_dict(peer.next_episode_level_diagnostic(1)).is_empty()
		assert_object(peer.get("_pending_episode")).is_null()
		assert_object(peer.get("_next_episode")).is_null()
		assert_bool(peer.prepare_episode_announcement(1)).is_false()
		assert_dict(peer.episode_announcement_descriptor(1)).is_empty()
		assert_dict(peer.announcement_receipt(1)).is_empty()
		assert_dict(peer.next_episode_entry(1)).is_empty()
		assert_dict(peer.next_episode_entry_request(1)).is_empty()
		assert_dict(peer.next_episode_shop_preview(1)).is_empty()
		assert_dict(peer.episode_shop_menu(1)).is_empty()
		assert_bool(peer.prepare_after_shop_story(1, "ab".repeat(32))).is_false()
		assert_dict(peer.after_shop_story_receipt(1)).is_empty()
		assert_dict(peer.next_episode_after_shop_request(1)).is_empty()
		assert_bool(peer.prepare_episode_shop_start(1)).is_false()
		assert_bool(peer.propose_episode_shop_start(1)).is_false()
		assert_dict(peer.agreed_episode_shop_start(1)).is_empty()
		assert_object(peer.get("_episode_shop")).is_null()
		assert_bool(peer.prepare_entry_story(1, "ab".repeat(32))).is_false()
		assert_dict(peer.entry_story_receipt(1)).is_empty()
		assert_object(peer.get("_announcement")).is_null()
		assert_object(peer.get("_reward")).is_null()
		assert_object(peer.simulation_for_view()).is_same(native)
		assert_str(peer.diagnostic_digest()).is_equal(core)
	var context: Dictionary = peers[1]._gameplay_context()
	var message := {
		"kind": "offer",
		"player": 1,
		"session": "ff".repeat(16),
		"epoch": context.epoch,
		"tick": 1,
		"decision": 1,
		"roll": 0,
		"ending": "ff".repeat(32),
		"digest": "ff".repeat(32)
	}
	peers[1]._receive_input(RewardWire.encode(message))
	assert_bool(peers[1].running()).is_true()
	message.session = context.session
	peers[1]._receive_input(RewardWire.encode(message))
	assert_bool(peers[1].running()).is_false()


func test_unsolicited_next_episode_offer_cannot_bypass_reward_or_replace_native() -> void:
	var peers := await _pair()
	var guest: Node = peers[1]
	var native: Node = guest.simulation_for_view()
	var context: Dictionary = guest._gameplay_context()
	var message := {
		"kind": "offer",
		"player": 1,
		"session": "ff".repeat(16),
		"epoch": context.epoch,
		"tick": 1,
		"decision": 1,
		"seed": "1234567890abcdef",
		"reward": "ff".repeat(32),
		"digest": "ff".repeat(32)
	}
	guest._receive_input(PlanWire.encode(message))
	assert_bool(guest.running()).is_true()
	assert_object(guest.simulation_for_view()).is_same(native)
	message.session = context.session
	guest._receive_input(PlanWire.encode(message))
	assert_bool(guest.running()).is_false()
	assert_object(guest.get("_next_episode")).is_null()


func test_unsolicited_announcement_cannot_bypass_agreed_plan() -> void:
	var peers := await _pair()
	var guest: Node = peers[1]
	var context: Dictionary = guest._gameplay_context()
	var message := {
		"kind": Wire.Kind.STORY_READY,
		"player": 1,
		"session": "ff".repeat(16),
		"epoch": context.epoch,
		"tick": 1,
		"sequence": (1 << 16) | 1,
		"digest": "ff".repeat(32)
	}
	var Codec := preload("res://scripts/network_announcement_protocol.gd")
	guest._receive_input(Codec.encode(message))
	assert_bool(guest.running()).is_true()
	message.session = context.session
	guest._receive_input(Codec.encode(message))
	assert_bool(guest.running()).is_false()
	assert_object(guest.get("_announcement")).is_null()


func test_unsolicited_next_episode_story_cannot_bypass_announcement_receipt() -> void:
	var peers := await _pair()
	var guest: Node = peers[1]
	var context: Dictionary = guest._gameplay_context()
	var message := {
		"kind": Wire.Kind.STORY_READY,
		"player": 1,
		"session": "ff".repeat(16),
		"epoch": context.epoch,
		"tick": 1,
		"sequence": (1 << 16) | 1,
		"digest": "ff".repeat(32)
	}
	var Codec := preload("res://scripts/network_entry_story_protocol.gd")
	guest._receive_input(Codec.encode(message))
	assert_bool(guest.running()).is_true()
	message.session = context.session
	guest._receive_input(Codec.encode(message))
	assert_bool(guest.running()).is_false()
	assert_object(guest.get("_entry_story")).is_null()
	assert_dict(guest.get("_entry_story_early")).is_empty()


func test_unsolicited_episode_shop_choice_cannot_bypass_owned_entry() -> void:
	var peers := await _pair()
	var guest: Node = peers[1]
	var context: Dictionary = guest._gameplay_context()
	var message := {
		"kind": "offer",
		"player": 1,
		"session": "ff".repeat(16),
		"epoch": context.epoch,
		"tick": 1,
		"decision": 1,
		"entry": "ff".repeat(32),
		"digest": "ff".repeat(32)
	}
	var Codec := preload("res://scripts/network_episode_shop_protocol.gd")
	guest._receive_input(Codec.encode(message))
	assert_bool(guest.running()).is_true()
	message.session = context.session
	guest._receive_input(Codec.encode(message))
	assert_bool(guest.running()).is_false()
	assert_object(guest.get("_episode_shop")).is_null()


func test_unsolicited_post_shop_story_cannot_bypass_committed_start() -> void:
	var peers := await _pair()
	var guest: Node = peers[1]
	var context: Dictionary = guest._gameplay_context()
	var message := {
		"kind": Wire.Kind.STORY_READY,
		"player": 1,
		"session": "ff".repeat(16),
		"epoch": context.epoch,
		"tick": 1,
		"sequence": (1 << 16) | 1,
		"digest": "ff".repeat(32)
	}
	var Codec := preload("res://scripts/network_after_shop_story_protocol.gd")
	guest._receive_input(Codec.encode(message))
	assert_bool(guest.running()).is_true()
	message.session = context.session
	guest._receive_input(Codec.encode(message))
	assert_bool(guest.running()).is_false()
	assert_object(guest.get("_after_shop_story")).is_null()
	assert_dict(guest.get("_after_shop_story_early")).is_empty()


func test_unsolicited_episode_load_cannot_prepare_or_adopt_a_native_target() -> void:
	var peers := await _pair()
	var guest: Node = peers[1]
	var native: Node = guest.simulation_for_view()
	var core: String = guest.diagnostic_digest()
	var context: Dictionary = guest._gameplay_context()
	var message := {
		"kind": "offer",
		"player": 1,
		"session": "ff".repeat(16),
		"epoch": context.epoch,
		"tick": 1,
		"decision": 1,
		"manifest": "ff".repeat(32),
		"diagnostic": "ff".repeat(32)
	}
	var Codec := preload("res://scripts/network_episode_load_protocol.gd")
	guest._receive_input(Codec.encode(message))
	assert_bool(guest.running()).is_true()
	assert_str(guest.diagnostic_digest()).is_equal(core)
	assert_object(guest.get("_pending_episode")).is_null()
	message.session = context.session
	guest._receive_input(Codec.encode(message))
	assert_bool(guest.running()).is_false()
	assert_bool(is_instance_valid(native)).is_false()
	assert_object(guest.get("_pending_episode")).is_null()
	assert_object(guest.get("_episode_load_agreement")).is_null()
	assert_dict(guest.next_episode_load_receipt(1)).is_empty()

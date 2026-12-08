## Original page state machine with replay-specific fixed control domain.
extends "res://test/network_mini_game_replay_ending_test.gd"

const ReplayEndingControl := preload("res://scripts/network_mini_game_replay_ending_protocol.gd")
const OrdinaryEndingControl := preload("res://scripts/network_mini_game_ending_protocol.gd")
const ReplayPages := preload("res://scripts/network_story_pages.gd")
const PageWire := preload("res://scripts/network_protocol.gd")
const PageData := preload("res://scripts/network_story_script.gd")


func test_replay_page_codec_rejects_cross_domain_wrong_role_and_non_story_controls() -> void:
	var message := {
		"kind": PageWire.Kind.STORY_READY,
		"session": "61".repeat(16),
		"epoch": 4,
		"player": 1,
		"tick": 47,
		"sequence": (1 << 16) + 1,
		"digest": "43".repeat(32)
	}
	var packet := ReplayEndingControl.encode(message)
	assert_int(packet.size()).is_equal(72)
	assert_dict(ReplayEndingControl.decode(packet, 1)).is_equal(message)
	assert_dict(ReplayEndingControl.decode(packet, 2)).is_empty()
	assert_dict(ReplayEndingControl.decode(packet.slice(0, 71), 1)).is_empty()
	assert_dict(OrdinaryEndingControl.decode(packet, 1)).is_empty()
	assert_dict(ReplayEndingControl.decode(OrdinaryEndingControl.encode(message), 1)).is_empty()
	message.kind = PageWire.Kind.LEVEL_READY
	assert_bool(ReplayEndingControl.encode(message).is_empty()).is_true()


func _exchange_replay_pages(pair: Array, now: int) -> void:
	for _round in 5:
		for i in 2:
			for message in pair[i].take_messages():
				(
					assert_bool(
						pair[1 - i].receive(ReplayEndingControl.decode(ReplayEndingControl.encode(message), i + 1), now)
					)
					. is_true()
				)


func test_original_pages_wait_for_both_ready_host_and_final_context_and_reject_timeout() -> void:
	var fixture := _owned_replay_ending(true)
	var plan: Dictionary = fixture[0].descriptor()
	var descriptor: Dictionary = fixture[0].presentation({}, "cd".repeat(32))
	var pair := [ReplayPages.new(), ReplayPages.new()]
	for i in 2:
		assert_bool(pair[i].configure(plan.session, plan.epoch, i + 1, plan.tick, 1, descriptor)).is_true()
	for page in range(1, descriptor.pages.size() + 1):
		var digest := PageData.page_digest(descriptor, page)
		assert_bool(pair[0].ready(page, digest, 100)).is_true()
		assert_bool(pair[0].request_advance(page, digest, 100)).is_true()
		_exchange_replay_pages(pair, 100)
		assert_int(pair[0].committed_page()).is_equal(page - 1)
		assert_bool(pair[1].ready(page, digest, 100)).is_true()
		assert_bool(pair[1].request_advance(page, digest, 100)).is_false()
		_exchange_replay_pages(pair, 100)
		assert_int(pair[1].committed_page()).is_equal(page)
	var final := PageData.final_context(descriptor.script, descriptor.context)
	assert_bool(pair[0].finish(final, 100)).is_true()
	_exchange_replay_pages(pair, 100)
	assert_bool(pair[0].complete()).is_false()
	assert_bool(pair[1].finish(final, 100)).is_true()
	_exchange_replay_pages(pair, 100)
	assert_bool(pair[0].complete()).is_true()
	var rejected := ReplayPages.new()
	assert_bool(rejected.configure(plan.session, plan.epoch, 1, plan.tick, 1, descriptor)).is_true()
	assert_bool(rejected.ready(1, PageData.page_digest(descriptor, 1), 100)).is_true()
	assert_bool(rejected.poll(100 + ReplayPages.RENDER_TIMEOUT_MS + 1)).is_false()
	rejected = ReplayPages.new()
	assert_bool(rejected.configure(plan.session, plan.epoch, 1, plan.tick, 1, descriptor)).is_true()
	assert_bool(rejected.finish({"warning_red": true, "use_last_bank": false}, 100)).is_false()

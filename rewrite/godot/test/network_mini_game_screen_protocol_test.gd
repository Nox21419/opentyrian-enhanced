extends GdUnitTestSuite

const ScreenWire := preload("res://scripts/network_mini_game_screen_protocol.gd")
const ScreenCompletion := preload("res://scripts/network_completion.gd")
const OrdinaryWire := preload("res://scripts/network_protocol.gd")


func test_screen_codec_cannot_cross_ordinary_domains_or_carry_gameplay_messages() -> void:
	var message := {
		"kind": OrdinaryWire.Kind.LEVEL_RESULT,
		"session": "61".repeat(16),
		"epoch": 3,
		"player": 1,
		"tick": 47,
		"sequence": 0,
		"digest": "43".repeat(32),
		"elapsed": 125
	}
	var packet := ScreenWire.encode(message)
	assert_int(packet.size()).is_equal(72)
	assert_dict(ScreenWire.decode(packet, 1)).is_equal(message)
	assert_dict(ScreenWire.decode(packet, 2)).is_empty()
	assert_dict(OrdinaryWire.decode(packet, message.session, 3, 1)).is_empty()
	assert_dict(ScreenWire.decode(OrdinaryWire.encode(message), 1)).is_empty()
	message.kind = OrdinaryWire.Kind.STATE
	message.erase("elapsed")
	assert_bool(ScreenWire.encode(message).is_empty()).is_true()


func test_different_owned_return_routes_cannot_agree_screen_phases() -> void:
	var host := ScreenCompletion.new()
	var guest := ScreenCompletion.new()
	for i in 2:
		var flow := host if i == 0 else guest
		assert_bool(flow.configure("61".repeat(16), 3, i + 1, 0)).is_true()
		assert_bool(flow.reached(47, ("43" if i == 0 else "54").repeat(32), 0, Time.get_ticks_msec())).is_true()
	var packet := ScreenWire.encode(host.take_messages()[0])
	assert_bool(guest.receive(ScreenWire.decode(packet, 1), 47, Time.get_ticks_msec())).is_false()
	assert_str(guest.error).is_equal("completion_state_mismatch")
	assert_bool(guest.agreed()).is_false()
	assert_bool(guest.screen_ready(1)).is_false()


func test_unmatched_or_timed_out_screen_flow_cannot_skip_to_return_handoff() -> void:
	var flow := ScreenCompletion.new()
	assert_bool(flow.configure("61".repeat(16), 3, 1, 0)).is_true()
	assert_bool(flow.reached(47, "43".repeat(32), 125, 0)).is_true()
	assert_bool(flow.screen_ready(3)).is_false()
	assert_bool(flow.request_advance(3, 0)).is_false()
	flow.poll(ScreenCompletion.TIMEOUT_MS)
	assert_str(flow.error).is_equal("completion_timeout")
	assert_int(flow.committed_phase()).is_equal(0)

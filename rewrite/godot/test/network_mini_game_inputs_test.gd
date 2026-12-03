## Native entry/preparation fixtures; detached input only, no visible UI.
extends "res://test/network_mini_game_load_test.gd"

const MiniInputs := preload("res://scripts/network_mini_game_inputs.gd")
const MiniRunner := preload("res://scripts/network_mini_game_runner.gd")
const InputWire := preload("res://scripts/network_protocol.gd")
const InputBuffer := preload("res://scripts/network_input_buffer.gd")
const InputData := preload("res://scripts/network_story_script.gd")
const SESSION := "57575757575757575757575757575757"


class InputProbe:
	extends Node
	var galaga := false
	var equipment := PackedInt32Array()
	var ticks := 0
	var global_key := false
	var guest_dx := 0

	func mode_hud() -> Dictionary:
		return {"galaga": galaga, "two_player": false, "one_player_action": true}

	func loadout() -> PackedInt32Array:
		return equipment

	func tick() -> int:
		return ticks

	func level_ended() -> bool:
		return false

	func network_diagnostic_digest() -> String:
		return "ab".repeat(32)

	func set_player_mice(_m1: int, _x1: int, _y1: int, _m2: int, x2: int, _y2: int) -> void:
		guest_dx = x2

	func set_analog(_x1: int, _y1: int, _x2: int, _y2: int) -> void:
		pass

	func set_new_key(value: bool) -> void:
		global_key = value

	func step(_p1: int, _p2: int) -> void:
		ticks += 1


func _input_entry(ep: int, shop: int, section: int) -> RefCounted:
	var source := _entry_source(ep, shop)
	var entry := Entry.new()
	assert_bool(entry.capture(source[0], source[1], source[2], section)).is_true()
	return entry


func _input_native(ep: int, section: int) -> Node:
	var native := _node()
	var request := _request(ep, section)
	assert_bool(native.prepare_network_mini_game(Game.data_dir, request, _script(request))).is_true()
	return native


func _input_packet(frame: Dictionary, tick: int, epoch := 1) -> PackedByteArray:
	return InputWire.encode(
		{
			"kind": InputWire.Kind.INPUT,
			"session": SESSION,
			"epoch": epoch,
			"player": 2,
			"tick": tick,
			"sequence": 0,
			"frame": frame
		}
	)


func test_profile_binds_original_roles_special_eligibility_and_exact_entry() -> void:
	for route in [[1, 40, 41, true], [4, 44, 45, true], [4, 39, 40, false]]:
		var entry := _input_entry(route[0], route[1], route[2])
		var profile := MiniInputs.build(entry, 3, true)
		assert_bool(MiniInputs.valid_for(profile, entry)).is_true()
		assert_bool(profile.galaga).is_equal(route[3])
		assert_int(profile.primary).is_equal(1)
		assert_int(profile.companion).is_equal(2 if route[3] else 0)
		assert_int(profile.ending).is_equal(1)
		assert_bool(profile.dedicated_special).is_equal(not route[3])
		var other := _input_entry(4, 44, 45) if route[0] == 1 else _input_entry(1, 40, 41)
		assert_bool(MiniInputs.valid_for(profile, other)).is_false()
		for change in ["ending", "delay", "special", "extra"]:
			var changed := profile.duplicate(true)
			match change:
				"ending":
					changed.ending = 2
				"delay":
					changed.input_delay = 3.0
				"special":
					changed.dedicated_special = 1
				"extra":
					changed.extra = true
			changed.erase("digest")
			changed["digest"] = InputData.digest(changed)
			assert_bool(MiniInputs.valid(changed)).is_false()


func test_frame_bounds_and_special_ownership_are_separate_from_ordinary_arcade() -> void:
	var galaga := MiniInputs.build(_input_entry(1, 40, 41), 0, true)
	var time_war := MiniInputs.build(_input_entry(4, 39, 40), 0, true)
	var frame := InputWire.neutral_frame()
	frame.mask = 0x300
	assert_bool(MiniInputs.valid_frame(frame, 1, galaga)).is_false()
	assert_bool(MiniInputs.valid_frame(frame, 1, time_war)).is_true()
	assert_bool(MiniInputs.valid_frame(frame, 2, time_war)).is_false()
	for pair in [["mouse_dx", 31], ["mouse_dy", -31], ["analog_x", 1], ["new_key", 1]]:
		var changed := InputWire.neutral_frame()
		changed[pair[0]] = pair[1]
		assert_bool(MiniInputs.valid_frame(changed, 1, time_war)).is_false()


func test_detached_runner_matches_native_steps_and_ignores_guest_global_new_key() -> void:
	for route in [[1, 40, 41], [4, 44, 45], [4, 39, 40]]:
		var entry := _input_entry(route[0], route[1], route[2])
		var profile := MiniInputs.build(entry, 0, false)
		var native := _input_native(route[0], route[2])
		var reference := _input_native(route[0], route[2])
		var runner := MiniRunner.new()
		assert_bool(runner.activate_mini_game(native, profile, entry, SESSION, 1, 1)).is_true()
		profile.ending = 2
		for tick in 160:
			var first := InputWire.neutral_frame()
			first.mouse_mask = 16
			first.mouse_dx = 8 if tick % 40 < 20 else -8
			first.new_key = tick % 61 == 0
			var second := InputWire.neutral_frame()
			second.mouse_mask = 16
			second.mouse_dx = 13
			second.new_key = true
			assert_bool(runner.capture_local(first).is_empty()).is_false()
			assert_bool(runner.advance()).is_false()
			assert_int(runner.receive(_input_packet(second, tick))).is_equal(InputBuffer.Result.ACCEPTED)
			assert_bool(runner.advance()).is_true()
			assert_bool(runner.advance()).is_false()
			var guest := second if route[2] != 40 else InputWire.neutral_frame()
			reference.set_player_mice(first.mouse_mask, first.mouse_dx, 0, guest.mouse_mask, guest.mouse_dx, 0)
			reference.set_analog(0, 0, 0, 0)
			reference.set_new_key(first.new_key)
			reference.step(first.mask, guest.mask)
			assert_str(native.network_diagnostic_digest()).is_equal(reference.network_diagnostic_digest())
			assert_bool(native.player_dict(1).alive).is_equal(reference.player_dict(1).alive)
		runner.stop()


func test_delay_resume_and_retransmission_preserve_frozen_input_without_mutation() -> void:
	var entry := _input_entry(4, 39, 40)
	var profile := MiniInputs.build(entry, 2, true)
	var native := _input_native(4, 40)
	var runner := MiniRunner.new()
	assert_bool(runner.activate_mini_game(native, profile, entry, SESSION, 1, 1)).is_true()
	var frame := MiniInputs.neutral_frame(1, profile)
	frame.mouse_dx = 8
	var packet := runner.capture_local(frame)
	var changed := frame.duplicate()
	changed.mouse_dx = -8
	assert_array(Array(runner.capture_local(changed))).is_equal(Array(packet))
	assert_bool(runner.advance()).is_true()
	var digest: String = native.network_diagnostic_digest()
	assert_bool(runner.resume_inputs(2, 1)).is_true()
	assert_str(native.network_diagnostic_digest()).is_equal(digest)
	assert_int(runner.receive(_input_packet(InputWire.neutral_frame(), 2, 1))).is_equal(
		InputBuffer.Result.WRONG_SESSION
	)
	assert_bool(runner.capture_local(frame).is_empty()).is_false()
	assert_bool(runner.advance()).is_true()
	assert_int(runner.ticks_executed).is_equal(2)
	runner.stop()


func test_entry_revocation_wrong_mode_and_profile_tampering_reject_activation() -> void:
	var entry := _input_entry(1, 40, 41)
	var profile := MiniInputs.build(entry, 0, false)
	var native := _input_native(1, 41)
	var runner := MiniRunner.new()
	assert_bool(runner.activate_mini_game(native, profile, _input_entry(4, 44, 45), SESSION, 1, 1)).is_false()
	assert_bool(runner.activate_mini_game(_input_native(4, 40), profile, entry, SESSION, 1, 1)).is_false()
	assert_bool(runner.activate(native, profile, SESSION, 1, 1)).is_false()
	assert_bool(runner.needs_local_input()).is_false()
	assert_bool(runner.activate_mini_game(native, profile, entry, SESSION, 1, 1)).is_true()
	entry.call("_fail", "fixture_revoked")
	assert_bool(runner.needs_local_input()).is_false()
	assert_str(runner.error).is_equal("mini_game_input_entry_changed")


func test_only_host_new_key_reaches_native_and_time_war_guest_frames_are_neutral() -> void:
	for route in [[1, 40, 41, true], [4, 39, 40, false]]:
		var entry := _input_entry(route[0], route[1], route[2])
		var profile := MiniInputs.build(entry, 0, false)
		var probe: Node = auto_free(InputProbe.new())
		probe.galaga = route[3]
		probe.equipment = entry.descriptor().script.mini_game.loadout
		var runner := MiniRunner.new()
		assert_bool(runner.activate_mini_game(probe, profile, entry, SESSION, 1, 1)).is_true()
		for tick in 2:
			var first := InputWire.neutral_frame()
			first.new_key = tick == 1
			var second := InputWire.neutral_frame()
			second.new_key = tick == 0
			second.mouse_dx = 13
			assert_bool(runner.capture_local(first).is_empty()).is_false()
			assert_int(runner.receive(_input_packet(second, tick))).is_equal(InputBuffer.Result.ACCEPTED)
			assert_bool(runner.advance()).is_true()
			assert_bool(probe.global_key).is_equal(first.new_key)
			assert_int(probe.guest_dx).is_equal(13 if route[3] else 0)
		runner.stop()


func test_both_runner_roles_keep_matching_native_state_with_delayed_input() -> void:
	var entry := _input_entry(1, 40, 41)
	var profile := MiniInputs.build(entry, 3, false)
	var nodes := [_input_native(1, 41), _input_native(1, 41)]
	var runners := [MiniRunner.new(), MiniRunner.new()]
	for index in 2:
		assert_bool(runners[index].activate_mini_game(nodes[index], profile, entry, SESSION, 1, index + 1)).is_true()
	for tick in 100:
		var packets := []
		for index in 2:
			var frame := InputWire.neutral_frame()
			frame.mouse_dx = 8 if index == 0 else -8
			frame.mouse_mask = 16
			frame.new_key = index == 1
			packets.append(runners[index].capture_local(frame))
		for index in 2:
			assert_int(runners[index].receive(packets[1 - index])).is_equal(InputBuffer.Result.ACCEPTED)
			assert_bool(runners[index].advance()).is_true()
		assert_str(nodes[0].network_diagnostic_digest()).is_equal(nodes[1].network_diagnostic_digest())
	for runner in runners:
		runner.stop()

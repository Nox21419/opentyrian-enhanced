## Live native ENet/view handoff; earned campaign source is a controlled fixture.
extends "res://test/network_mini_game_load_agreement_test.gd"

const FlightView := preload("res://scripts/network_level.gd")
const HandoffWire := preload("res://scripts/network_mini_game_handoff_protocol.gd")
const TickClock := preload("res://scripts/network_tick_clock.gd")
var _old_physics := 35
var _flight_route := [4, 39, 40]


class FlightSession:
	extends "res://scripts/network_session.gd"

	func _start_mini_return_route(_expected_backend: int, _expected_scene: int) -> void:
		pass  # Controlled terminal fixtures stop at the explicitly tested checkpoint.

	func _return_to_lobby(_expected_scene: int) -> void:
		stop()  # Keep the gdUnit root; do not use the global scene manager.


class EndingView:
	extends "res://scripts/network_level.gd"

	func _game_over_shown() -> bool:
		return true


class ControlNative:
	extends Node
	var active := false

	func mode_hud() -> Dictionary:
		return {"galaga": true, "two_player": active}


class FlightPeer:
	extends "res://test/network_mini_game_connection_test.gd".MiniPeer

	func _verify_continuation_state() -> bool:
		return not is_mini_game() and super._verify_continuation_state()

	func ticks_executed() -> int:
		return _runner.ticks_executed if is_mini_game() else 47

	func _gameplay_context() -> Dictionary:
		return _active_context.duplicate() if not _active_context.is_empty() else super._gameplay_context()

	func _process(_delta: float) -> void:
		if _restored_ending_pages != null and not _restored_ending_pages.poll(Time.get_ticks_msec()):
			_fail(_restored_ending_pages.error)
		if _restored_shop_flow != null and not _restored_shop_flow.poll():
			_fail(_restored_shop_flow.error)
		if _mini_screens != null:
			_mini_screens.poll(Time.get_ticks_msec())
			if not _mini_screens.error.is_empty():
				_fail(_mini_screens.error)
		if _mini_restore_flow != null and not _mini_restore_flow.poll():
			_fail(_mini_restore_flow.error)
		if _mini_handoff != null and not _mini_handoff.poll():
			_fail(_mini_handoff.error)
		if _mini_game_load != null and not _mini_game_load.poll():
			_fail(_mini_game_load.error)
		if _mini_game != null and not _mini_game.poll():
			_fail(_mini_game.error)


func before_test() -> void:
	super.before_test()
	_old_physics = Engine.physics_ticks_per_second
	_flight_route = [4, 39, 40]


func after_test() -> void:
	Engine.physics_ticks_per_second = _old_physics
	super.after_test()


func _enet_pair() -> Array:
	var peers := []
	var sources := [
		_restore_source(_flight_route[0], _flight_route[1], _flight_route[2]),
		_restore_source(_flight_route[0], _flight_route[1], _flight_route[2])
	]
	for i in 2:
		var peer: Node = auto_free(FlightPeer.new())
		peer.role = i + 1
		peer.supplied = sources[i][0].descriptor()
		add_child(peer)
		var native := FinishedSimulation.new()
		native.values = peer.supplied.stats.duplicate(true)
		native.cash = [peer.supplied.stats.cash, peer.supplied.stats.cash2]
		assert_bool(peer.get("_level_result").capture(native, peer.supplied.configuration, "TYRIAN", 47)).is_true()
		native.free()
		peers.append(peer)
	assert_int(peers[0].get("_connection").transport.host(27814)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27814)).is_equal(OK)
	await _until_mini(func(): return peers[0].running() and peers[1].running())
	return [peers, sources]


func _flight_pair() -> Array:
	var pair := await _enet_pair()
	var peers: Array = pair[0]
	var sources: Array = pair[1]
	var preparations := []
	for i in 2:
		var settings: Dictionary = sources[i][0].descriptor().configuration
		var source := SourcePrepared.new()
		assert_bool(source.capture(Game.data_dir, PackedStringArray(), {}, settings.episode)).is_true()
		assert_bool(source.validate(settings)).is_true()
		assert_bool(source.prepare_preview()).is_true()
		peers[i].set("_preparation", source)
		peers[i].set("_episode_history", sources[i][0].descriptor().history.duplicate(true))
		var observer: RefCounted = ClassDB.instantiate("TyrianNetworkEpisodeObserver")
		assert_bool(observer.begin_level(source.get("_preview"))).is_true()
		peers[i].set("_episode_observer", observer)
		assert_bool(peers[i].prepare_mini_game_checkpoint(sources[i][0])).is_true()
		var policy := MiniInput.build(sources[i][1], settings.input_delay, settings.dedicated_special)
		var prepared := BoundPrepared.new()
		assert_bool(prepared.prepare(source, sources[i][0], sources[i][1], policy, "0000000000000049")).is_true()
		preparations.append(prepared)
	assert_bool(peers[0].propose_mini_game_agreement()).is_true()
	await _until_mini(
		func(): return not peers[0].mini_game_receipt(1).is_empty() and not peers[1].mini_game_receipt(1).is_empty()
	)
	for i in 2:
		assert_bool(peers[i].prepare_mini_game_entry(sources[i][1])).is_true()
	assert_bool(peers[0].propose_mini_game_agreement()).is_true()
	await _until_mini(
		func(): return not peers[0].mini_game_receipt(2).is_empty() and not peers[1].mini_game_receipt(2).is_empty()
	)
	for i in 2:
		assert_bool(peers[i].prepare_mini_game_load(preparations[i])).is_true()
	assert_bool(peers[0].propose_mini_game_load()).is_true()
	await _until_mini(
		func():
			return not peers[0].mini_game_load_receipt().is_empty() and not peers[1].mini_game_load_receipt().is_empty()
	)
	for peer in peers:
		assert_bool(peer.prepare_mini_game_handoff()).is_true()
	assert_bool(peers[0].propose_mini_game_handoff()).is_true()
	await _until_mini(
		func():
			return (
				not peers[0].mini_game_handoff_receipt().is_empty()
				and not peers[1].mini_game_handoff_receipt().is_empty()
			)
	)
	return [peers, sources, preparations]


func _flight_view(peer: Node) -> Node:
	var view: Node = auto_free(FlightView.new())
	view.use_entry_fade = true
	view.pause_controls = true
	view.set("_touch_pause", true)
	assert_bool(view.bind(peer)).is_true()
	add_child(view)
	assert_bool(view.enable_network_input()).is_true()
	return view


func test_live_handoff_preserves_source_and_waits_for_both_original_fades_and_ready() -> void:
	var pair := await _flight_pair()
	var peers: Array = pair[0]
	var sources := []
	var hashes := []
	var observers := []
	for peer in peers:
		var old: Node = peer.get("_preparation").get("_preview")
		sources.append(old)
		hashes.append(old.network_diagnostic_digest())
		observers.append(peer.get("_episode_observer"))
	assert_dict(peers[0].mini_game_handoff_receipt()).is_equal(peers[1].mini_game_handoff_receipt())
	assert_int(peers[0].mini_game_handoff_receipt().next_epoch).is_equal(3)
	var borrowed: Node = auto_free(Node.new())
	assert_bool(peers[0].register_view_borrow(borrowed)).is_true()
	assert_bool(peers[0].adopt_mini_game()).is_false()
	peers[0].release_view_borrow(borrowed)
	assert_bool(peers[0].adopt_mini_game()).is_true()
	assert_bool(peers[0].advance()).is_false()
	assert_int(peers[0].ticks_executed()).is_equal(0)
	Engine.physics_ticks_per_second = TickClock.ticks_per_second(peers[0].configuration().game_speed)
	var host := _flight_view(peers[0])
	await _until_mini(func(): return not host.entry_pending())
	assert_bool(peers[0].mark_view_ready()).is_true()
	await _until_mini(func(): return peers[1].get("_mini_early_ready"))
	assert_int(peers[0].ticks_executed()).is_equal(0)
	assert_bool(peers[1].adopt_mini_game()).is_true()
	var guest := _flight_view(peers[1])
	assert_bool(peers[1].views_ready()).is_false()
	assert_int(peers[1].ticks_executed()).is_equal(0)
	await _until_mini(func(): return not guest.entry_pending())
	assert_bool(peers[1].mark_view_ready()).is_true()
	await _until_mini(func(): return peers[0].views_ready() and peers[1].views_ready())
	assert_bool(guest._mini_guest_enabled()).is_false()
	assert_float(guest.get("_touch_weapons").modulate.a).is_equal_approx(0.4, 0.001)
	assert_object(host.get("_hud_vga")).is_not_null()
	assert_object(guest.get("_hud_vga")).is_not_null()
	var hud: RefCounted = host.get("_hud_vga").vga
	var image: Image = hud.hud_overlay(0, 0, 264, 184, 24)
	assert_int(image.save_png("res://../../build/mini-time-war-live-hud.png")).is_equal(OK)
	var drag := InputEventScreenTouch.new()
	drag.index = 5
	drag.pressed = true
	drag.position = Vector2(100, 100)
	guest._input(drag)
	assert_bool(guest.get("_touch_flight").active()).is_false()
	for tick in 24:
		for peer in peers:
			(
				assert_bool(
					peer.capture_local(MiniInput.neutral_frame(peer.player_for_view(), peer.mini_game_input_profile()))
				)
				. is_true()
			)
		await _until_mini(
			func():
				return peers[0].get("_runner").get("_buffer").ready() and peers[1].get("_runner").get("_buffer").ready()
		)
		for item in [[peers[0], host], [peers[1], guest]]:
			assert_bool(item[0].advance()).is_true()
			assert_bool(item[1].present_network_tick()).is_true()
		assert_str(peers[0].diagnostic_digest()).is_equal(peers[1].diagnostic_digest())
	for i in 2:
		assert_bool(is_instance_valid(sources[i])).is_true()
		assert_str(sources[i].network_diagnostic_digest()).is_equal(hashes[i])
		assert_object(peers[i].get("_episode_observer")).is_same(observers[i])
		assert_str(observers[i].get_error()).is_empty()
		assert_dict(pair[1][i][0].descriptor().history).is_equal(peers[i].episode_history())
	for view in [host, guest]:
		view._detach()
	# Pause/reset uses the adopted input epoch and preserves both native states.
	assert_bool(peers[0].request_pause()).is_true()
	await _until_mini(func(): return peers[0].inputs_quiesced() and peers[1].inputs_quiesced())
	for _step in 20:
		if peers[0].pause_boundary_reached() and peers[1].pause_boundary_reached():
			break
		for peer in peers:
			if peer.needs_local_input():
				(
					assert_bool(
						peer.capture_local(
							MiniInput.neutral_frame(peer.player_for_view(), peer.mini_game_input_profile())
						)
					)
					. is_true()
				)
		await get_tree().process_frame
		for peer in peers:
			peer.advance()
	for peer in peers:
		assert_bool(peer.pause_boundary_reached()).is_true()
		assert_bool(peer.note_pause_boundary()).is_true()
	await _until_mini(func(): return peers[0].pause_confirmed() and peers[1].pause_confirmed())
	var paused: String = peers[0].diagnostic_digest()
	assert_str(paused).is_equal(peers[1].diagnostic_digest())
	assert_bool(peers[0].request_resume()).is_true()
	await _until_mini(func(): return not peers[0].inputs_quiesced() and not peers[1].inputs_quiesced())
	for peer in peers:
		assert_str(peer.diagnostic_digest()).is_equal(paused)
		assert_int(peer.get("_pause").epoch).is_equal(4)
	for peer in peers:
		peer.stop()
	for prepared in pair[2]:
		prepared.clear()


func test_conditional_guest_controls_and_host_only_game_over_touch_use_original_nodes() -> void:
	var source := _entry_source(1, 40)
	var entry := Entry.new()
	assert_bool(entry.capture(source[0], source[1], source[2], 41)).is_true()
	var profile := MiniInput.build(entry, 3, false)
	for role in [1, 2]:
		var view: Node = auto_free(EndingView.new())
		view.player = role
		view.set("_mini_profile", profile)
		var event := InputEventScreenTouch.new()
		event.index = 7
		event.pressed = true
		event.position = Vector2(100, 100)
		# Exercise the original input handler with a controlled borrowed native view.
		var native: Node = auto_free(ControlNative.new())
		var backend: Node = auto_free(ControlBackend.new())
		backend.native = native
		view.backend = backend
		view.sim = native
		view.set("_network_input_enabled", true)
		view._input(event)
		assert_bool(view._sample_network_touch().new_key).is_equal(role == 1)
		assert_bool(view._sample_network_touch().new_key).is_false()
		if role == 2:
			assert_bool(view._mini_guest_enabled()).is_false()
			native.active = true
			assert_bool(view._mini_guest_enabled()).is_true()
		view.disable_network_input()


class ControlBackend:
	extends Node
	signal changed
	var native: Node

	func simulation_for_view() -> Node:
		return native

	func mini_game_guest_active() -> bool:
		return native.active


func test_terminal_identity_remains_on_campaign_transaction_and_holds_progression() -> void:
	var pair := await _flight_pair()
	var peers: Array = pair[0]
	for peer in peers:
		assert_bool(peer.prepare_mini_game_restore()).is_false()
		assert_bool(peer.adopt_mini_game()).is_true()
		assert_bool(peer.prepare_mini_game_restore()).is_false()
		assert_dict(peer.mini_game_restore_descriptor()).is_empty()
		assert_bool(peer.mark_view_ready()).is_true()
	await _until_mini(func(): return peers[0].views_ready() and peers[1].views_ready())
	# Controlled final-boundary records exercise transaction routing, not earned play.
	for i in 2:
		var result: RefCounted = pair[1][i][2]
		peers[i].set("_mini_terminal", result)
		assert_bool(peers[i].prepare_mini_game_result(result)).is_true()
	assert_bool(peers[0].propose_mini_game_agreement()).is_true()
	await _until_mini(
		func(): return not peers[0].mini_game_receipt(3).is_empty() and not peers[1].mini_game_receipt(3).is_empty()
	)
	assert_dict(peers[0].mini_game_receipt(3)).is_equal(peers[1].mini_game_receipt(3))
	assert_int(peers[0].mini_game_receipt(3).epoch).is_equal(2)
	var proposals := []
	for peer in peers:
		var source: Node = peer.get("_preparation").get("_preview")
		var before: String = source.network_diagnostic_digest()
		var history: Dictionary = peer.episode_history()
		var observer: RefCounted = peer.get("_episode_observer")
		assert_bool(peer.prepare_mini_game_restore()).is_true()
		var proposal: Dictionary = peer.mini_game_restore_descriptor()
		assert_bool(proposal.held).is_true()
		assert_str(proposal.kind).is_equal("next_section_with_checkpoint")
		proposals.append(proposal.duplicate(true))
		proposal.restore.history.clear()
		assert_bool(peer.prepare_mini_game_restore()).is_true()
		assert_dict(peer.mini_game_restore_descriptor()).is_equal(proposals.back())
		assert_str(source.network_diagnostic_digest()).is_equal(before)
		assert_dict(peer.episode_history()).is_equal(history)
		assert_bool(peer.get("_episode_observer") == observer).is_true()
		assert_bool(peer.advance()).is_false()
		assert_bool(peer.needs_local_input()).is_false()
		assert_bool(peer.prepare_continuation()).is_false()
		assert_bool(peer.is_mini_game()).is_true()
		assert_int(peer.ticks_executed()).is_equal(0)
	assert_dict(proposals[0]).is_equal(proposals[1])
	for peer in peers:
		assert_dict(peer.mini_game_restore_receipt()).is_empty()
		assert_bool(peer.prepare_mini_game_restore_agreement()).is_true()
		assert_dict(peer.mini_game_restore_receipt()).is_empty()
	assert_bool(peers[0].propose_mini_game_restore_agreement()).is_true()
	await _until_mini(
		func():
			return (
				not peers[0].mini_game_restore_receipt().is_empty()
				and not peers[1].mini_game_restore_receipt().is_empty()
			)
	)
	var agreed: Dictionary = peers[0].mini_game_restore_receipt()
	assert_dict(agreed).is_equal(peers[1].mini_game_restore_receipt())
	assert_bool(agreed.held).is_true()
	assert_bool(agreed.has("next_epoch")).is_false()
	assert_int(agreed.epoch).is_equal(3)
	var returns := []
	for peer in peers:
		assert_bool(peer.prepare_mini_game_restore_agreement()).is_true()
		assert_bool(peer.prepare_mini_game_return()).is_true()
		returns.append(peer.mini_game_return_owner().descriptor())
		assert_bool(peer.advance()).is_false()
		assert_bool(peer.prepare_continuation()).is_false()
		assert_int(peer.ticks_executed()).is_equal(0)
	assert_dict(returns[0]).is_equal(returns[1])
	# Advancing the retained source is invalid; a held proposal cannot authorize it.
	var changed_source: Node = peers[0].get("_preparation").get("_preview")
	changed_source.step(0, 0)
	assert_bool(peers[0].prepare_mini_game_restore()).is_false()
	assert_str(peers[0].error).is_equal("mini_game_restore_source_changed")
	for peer in peers:
		peer.stop()
		assert_dict(peer.mini_game_restore_descriptor()).is_empty()
		assert_dict(peer.mini_game_restore_receipt()).is_empty()
		assert_object(peer.mini_game_return_owner()).is_null()
	for prepared in pair[2]:
		prepared.clear()


func test_focus_loss_clears_live_target_and_retained_source() -> void:
	var pair := await _flight_pair()
	var peers: Array = pair[0]
	var old: Node = peers[0].get("_preparation").get("_preview")
	var driver: Node = auto_free(FlightSession.new())
	add_child(driver)
	driver.backend = peers[0]
	driver.platform_name = func(): return "Android"
	driver.current_scene = func(): return null
	driver.scene_change = func(path: String, initialize: Callable):
		var scene: Node = auto_free(load(path).instantiate())
		if initialize.is_valid() and not initialize.call(scene):
			scene.free()
			return null
		add_child(scene)
		return scene
	assert_bool(driver.enter_mini_game_player()).is_true()
	assert_str(driver.last_player_exit).is_equal("mini_game_started")
	assert_bool(peers[1].adopt_mini_game()).is_true()
	var native: Node = peers[0].simulation_for_view()
	var view: Node = driver.get("_player_scene")
	assert_bool(view.entry_pending()).is_true()
	view.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_bool(is_instance_valid(native)).is_false()
	assert_bool(is_instance_valid(old)).is_false()
	assert_bool(peers[0].running()).is_false()
	assert_dict(peers[0].mini_game_load_receipt()).is_empty()
	view._detach()
	peers[1].stop()
	for prepared in pair[2]:
		prepared.clear()
	driver.stop()


func test_galaga_handoff_reuses_original_hud_without_forcing_a_second_ship() -> void:
	_flight_route = [1, 40, 41]
	var pair := await _flight_pair()
	var peers: Array = pair[0]
	for peer in peers:
		assert_bool(peer.adopt_mini_game()).is_true()
	Engine.physics_ticks_per_second = TickClock.ticks_per_second(peers[0].configuration().game_speed)
	var views := [_flight_view(peers[0]), _flight_view(peers[1])]
	await _until_mini(func(): return not views[0].entry_pending() and not views[1].entry_pending())
	for i in 2:
		assert_bool(peers[i].mark_view_ready()).is_true()
		var mode: Dictionary = peers[i].simulation_for_view().mode_hud()
		assert_bool(mode.galaga).is_true()
		assert_bool(mode.two_player).is_false()
		assert_int(peers[i].ticks_executed()).is_equal(0)
	await _until_mini(func(): return peers[0].views_ready() and peers[1].views_ready())
	assert_bool(views[1]._mini_guest_enabled()).is_false()
	var hud: RefCounted = views[0].get("_hud_vga").vga
	var image: Image = hud.hud_overlay(0, 0, 264, 184, 24)
	assert_int(image.save_png("res://../../build/mini-galaga-live-hud.png")).is_equal(OK)
	for view in views:
		view._detach()
	for peer in peers:
		peer.stop()
	for prepared in pair[2]:
		prepared.clear()

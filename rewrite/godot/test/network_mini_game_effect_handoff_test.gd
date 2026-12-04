## Controlled ending/history contracts; real deferred session, ENet and files.
extends "res://test/network_mini_game_effect_executor_test.gd"

const Handoff := preload("res://scripts/network_mini_game_effect_handoff.gd")


class OrderingBackend:
	extends SessionContract
	var calls_log: Array[String] = []
	var comparison_ready := false
	var profile_ready := false
	var published := false
	var reject := ""

	func prepare_restored_episode_effect_comparison() -> bool:
		calls_log.append("comparison")
		return reject != "comparison"

	func propose_restored_episode_effect_comparison() -> bool:
		calls_log.append("offer")
		return reject != "offer"

	func restored_episode_effect_comparison_receipt() -> Dictionary:
		return comparison.duplicate(true) if comparison_ready else {}

	func prepare_restored_episode_effects() -> bool:
		calls_log.append("effects")
		return reject != "effects"

	func restored_episode_effects_complete() -> bool:
		return profile_ready

	func restored_episode_effect_receipt() -> Dictionary:
		return {"descriptor": descriptor.digest, "player": player, "profile": {"owned": true}} if profile_ready else {}

	func publish_restored_episode_effects(_source: String) -> bool:
		calls_log.append("publish")
		published = reject != "publish"
		return published

	func restored_episode_effects_published() -> bool:
		return published


class LocalFade:
	extends RefCounted
	var _local_done := "controlled-final-fade"


class AutomaticPeer:
	extends EffectPeer

	func _process(delta: float) -> void:
		super._process(delta)
		_poll_restored_effect_handoff()


class HeldEnding:
	extends Node
	var released := false

	func release() -> void:
		released = true


class AutomaticSession:
	extends "res://scripts/network_session.gd"
	var test_current: Node
	var hold_handoff := false
	var hold_effects := false
	var hold_high_scores := true

	func _queue_restored_high_scores() -> void:
		if not hold_high_scores:
			super._queue_restored_high_scores()

	func _process(_delta: float) -> void:
		if continuing and is_instance_valid(backend) and backend.running():
			_drive_restored_ending()

	func _queue_restored_effect_handoff() -> void:
		if (
			hold_handoff
			or (
				hold_effects
				and _restored_effect_handoff != null
				and _restored_effect_handoff.get("_comparison_requested")
			)
		):
			return
		super._queue_restored_effect_handoff()


func _ordering_backend() -> Node:
	var values := _agreed_inputs()
	var backend: Node = auto_free(OrderingBackend.new())
	backend.descriptor = values[0]
	backend.comparison = values[1]
	return backend


func test_handoff_orders_and_publishes_once_then_owns_local_checkpoint() -> void:
	var backend := _ordering_backend()
	var flow := Handoff.new()
	for now in [0, 1, 2]:
		assert_bool(flow.advance(backend, backend.descriptor.ending, now)).is_false()
	assert_array(backend.calls_log).is_equal(["comparison", "offer"])
	backend.comparison_ready = true
	for now in [3, 4]:
		assert_bool(flow.advance(backend, backend.descriptor.ending, now)).is_false()
	assert_array(backend.calls_log).is_equal(["comparison", "offer", "effects"])
	backend.profile_ready = true
	assert_bool(flow.advance(backend, backend.descriptor.ending, 5)).is_true()
	assert_bool(flow.advance(backend, backend.descriptor.ending, 100000)).is_true()
	assert_array(backend.calls_log).is_equal(["comparison", "offer", "effects", "publish"])
	var owned := flow.checkpoint()
	assert_bool(owned.held).is_true()
	assert_bool(owned.effects_applied).is_true()
	owned.profile.profile.owned = false
	assert_bool(flow.checkpoint().profile.profile.owned).is_true()
	backend.profile_ready = false
	assert_bool(flow.advance(backend, backend.descriptor.ending, 100001)).is_false()
	assert_dict(flow.checkpoint()).is_empty()


func test_handoff_rejects_missing_changed_replaced_timed_out_and_failed_dependencies() -> void:
	for mode in ["missing", "source", "backend", "timeout", "comparison", "offer", "effects", "publish"]:
		var backend := _ordering_backend()
		var flow := Handoff.new()
		if mode in ["comparison", "offer", "effects", "publish"]:
			backend.reject = mode
			backend.comparison_ready = mode in ["effects", "publish"]
			backend.profile_ready = mode == "publish"
			assert_bool(flow.advance(backend, backend.descriptor.ending, 0)).is_false()
		else:
			assert_bool(flow.advance(backend, backend.descriptor.ending, 0)).is_false()
			var source: String = backend.descriptor.ending
			match mode:
				"missing":
					backend.descriptor.clear()
				"source":
					backend.descriptor.run.deaths += 1
				"backend":
					backend = _ordering_backend()
			assert_bool(flow.advance(backend, source, Handoff.TIMEOUT_MS if mode == "timeout" else 1)).is_false()
		assert_str(flow.error).is_not_empty()
		assert_dict(flow.checkpoint()).is_empty()
	var guest := _ordering_backend()
	guest.player = 2
	assert_bool(Handoff.new().advance(guest, guest.descriptor.ending, 0)).is_false()
	assert_array(guest.calls_log).is_equal(["comparison"])


func _automatic_pair() -> Array:
	var descriptor := _effect_build(_effect_inputs())
	var peers := [auto_free(AutomaticPeer.new()), auto_free(AutomaticPeer.new())]
	for i in 2:
		peers[i].role = i + 1
		peers[i].descriptor = descriptor.duplicate(true)
		peers[i].path = _profile_path()
		# Local controlled ending authority; production source/history builders are
		# separately tested and are not bypassed by any incoming packet.
		peers[i].set("_mini_campaign_state", {"digest": "cd".repeat(32)})
		peers[i].set(
			"_restored_ending_plan",
			{
				"digest": descriptor.ending,
				"source_campaign": "cd".repeat(32),
				"source_choice": "",
				"session": descriptor.session,
				"epoch": descriptor.epoch,
				"tick": descriptor.tick
			}
		)
		peers[i].set("_restored_ending_pages", LocalFade.new())
		peers[i].set("_restored_effect_handoff_source", descriptor.ending)
		peers[i].set("_restored_ending_receipt", {"source": descriptor.ending, "held": true})
		add_child(peers[i])
	assert_int(peers[0].get("_connection").transport.host(27825)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27825)).is_equal(OK)
	await _until_comparison(func(): return peers[0].running() and peers[1].running())
	return peers


func _automatic_session(peer: Node, held := false) -> Node:
	var driver: Node = auto_free(AutomaticSession.new())
	driver.backend = peer
	driver.hold_handoff = held
	driver.test_current = auto_free(HeldEnding.new())
	driver.current_scene = func(): return driver.test_current
	driver.scene_change = func(_path: String, _initialize: Callable): return driver.test_current
	driver.continuing = true
	driver.set("_restored_ending_scene", driver.test_current)
	driver.set("_restored_ending_source", peer.descriptor.ending)
	driver.set("_restored_ending_checkpoint", {"receipt": peer.restored_episode_ending_receipt(), "held": true})
	add_child(driver)
	return driver


func test_deferred_sessions_buffer_slow_guest_offer_and_ready_without_early_profile_write() -> void:
	var peers := await _automatic_pair()
	var drivers := [_automatic_session(peers[0]), _automatic_session(peers[1], true)]
	var saved := [Game.level_name, Game.last_level_name, Game.ach_pending.duplicate()]
	await _until_comparison(func(): return not peers[1].get("_restored_effect_offer_early").is_empty())
	assert_object(peers[1].get("_restored_effect_agreement")).is_null()
	assert_bool(FileAccess.file_exists(peers[1].path)).is_false()
	var packet: PackedByteArray = peers[1].get("_restored_effect_offer_early")
	var deadline: int = peers[1].get("_restored_effect_offer_deadline")
	peers[1]._receive_input(packet)
	assert_int(peers[1].get("_restored_effect_offer_deadline")).is_equal(deadline)
	drivers[1].hold_effects = true
	drivers[1].hold_handoff = false
	await _until_comparison(func(): return not peers[1].get("_restored_effect_ready_early").is_empty())
	packet = peers[1].get("_restored_effect_ready_early")
	deadline = peers[1].get("_restored_effect_ready_deadline")
	peers[1]._receive_input(packet)
	assert_int(peers[1].get("_restored_effect_ready_deadline")).is_equal(deadline)
	assert_object(peers[1].get("_restored_episode_effects")).is_null()
	for peer in peers:
		assert_bool(FileAccess.file_exists(peer.path)).is_false()
	drivers[1].hold_effects = false
	await _until_comparison(
		func():
			return (
				not drivers[0].restored_episode_effect_checkpoint().is_empty()
				and not drivers[1].restored_episode_effect_checkpoint().is_empty()
			)
	)
	for i in 2:
		var checkpoint: Dictionary = drivers[i].restored_episode_effect_checkpoint()
		assert_bool(checkpoint.held and checkpoint.effects_applied and checkpoint.published).is_true()
		assert_str(checkpoint.ending).is_equal(peers[i].descriptor.ending)
		assert_str(checkpoint.profile.profile.profile).is_equal(FileAccess.get_sha256(peers[i].path))
		assert_str(drivers[i].last_player_exit).is_equal("restored_episode_effects_published")
		checkpoint.profile.profile.unlocked.clear()
		assert_int(drivers[i].restored_episode_effect_checkpoint().profile.profile.unlocked.size()).is_greater(0)
	assert_array(Game.ach_pending).is_equal(saved[2])
	Game.level_name = saved[0]
	Game.last_level_name = saved[1]
	for driver in drivers:
		driver.stop()
		assert_dict(driver.restored_episode_effect_checkpoint()).is_empty()


func test_armed_early_offer_conflicts_timeouts_and_missing_local_fade_fail_without_writes() -> void:
	for mode in ["conflict", "timeout", "fade"]:
		var peers := await _automatic_pair()
		if mode == "fade":
			peers[1].get("_restored_ending_pages").set("_local_done", "")
		assert_bool(peers[0].propose_restored_episode_effect_comparison()).is_true()
		if mode == "fade":
			await _until_comparison(func(): return not peers[1].error.is_empty())
		else:
			await _until_comparison(func(): return not peers[1].get("_restored_effect_offer_early").is_empty())
			if mode == "timeout":
				peers[1].set("_restored_effect_offer_deadline", 0)
				peers[1]._poll_restored_effect_handoff()
			else:
				var packet: PackedByteArray = peers[1].get("_restored_effect_offer_early").duplicate()
				packet[32] ^= 1
				peers[1]._receive_input(packet)
		assert_str(peers[1].error).is_not_empty()
		for peer in peers:
			assert_bool(FileAccess.file_exists(peer.path)).is_false()
			peer.stop()
		await get_tree().process_frame


func test_early_ready_conflict_timeout_and_focus_cleanup_cannot_write() -> void:
	for mode in ["conflict", "timeout", "focus"]:
		var peers := await _automatic_pair()
		var drivers := [_automatic_session(peers[0]), _automatic_session(peers[1], true)]
		await _until_comparison(func(): return not peers[1].get("_restored_effect_offer_early").is_empty())
		drivers[1].hold_effects = true
		drivers[1].hold_handoff = false
		await _until_comparison(func(): return not peers[1].get("_restored_effect_ready_early").is_empty())
		var paths: Array = [peers[0].path, peers[1].path]
		if mode == "focus":
			drivers[1].notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			await _until_comparison(func(): return not is_instance_valid(drivers[1].backend))
			assert_dict(drivers[1].restored_episode_effect_checkpoint()).is_empty()
		elif mode == "timeout":
			peers[1].set("_restored_effect_ready_deadline", 0)
			peers[1]._poll_restored_effect_handoff()
			assert_str(peers[1].error).is_equal("early_restored_effect_control_timeout")
		else:
			var packet: PackedByteArray = peers[1].get("_restored_effect_ready_early").duplicate()
			packet[32] ^= 1
			peers[1]._receive_input(packet)
			assert_str(peers[1].error).is_equal("early_restored_effect_ready_mismatch")
		for path in paths:
			assert_bool(FileAccess.file_exists(path)).is_false()
		for driver in drivers:
			driver.stop()
		await get_tree().process_frame


func test_stale_deferred_session_callbacks_and_missing_inputs_cannot_write() -> void:
	var peers := await _automatic_pair()
	var driver := _automatic_session(peers[0], true)
	var generation: int = driver.get("_progress_generation")
	driver._advance_restored_effect_handoff(
		peers[0].get_instance_id(), driver.test_current.get_instance_id(), generation - 1, peers[0].descriptor.ending
	)
	assert_object(driver.get("_restored_effect_handoff")).is_null()
	for values in [
		[peers[1].get_instance_id(), driver.test_current.get_instance_id(), peers[0].descriptor.ending],
		[peers[0].get_instance_id(), peers[1].get_instance_id(), peers[0].descriptor.ending],
		[peers[0].get_instance_id(), driver.test_current.get_instance_id(), "ee".repeat(32)]
	]:
		driver._advance_restored_effect_handoff(values[0], values[1], generation, values[2])
		assert_object(driver.get("_restored_effect_handoff")).is_null()
	peers[0].available = false
	driver.hold_handoff = false
	await _until_comparison(func(): return not is_instance_valid(driver.backend))
	assert_str(driver.last_player_exit).is_equal("restored_effect_inputs_unavailable")
	assert_dict(driver.restored_episode_effect_checkpoint()).is_empty()
	peers[1].stop()

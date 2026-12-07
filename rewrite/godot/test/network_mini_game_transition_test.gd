## Controlled completed prerequisites; real restored agreements, views and ENet.
extends "res://test/network_mini_game_reward_test.gd"

const RestoredTransition := preload("res://scripts/network_mini_game_transition.gd")
const RestoredAnnouncementWire := preload("res://scripts/network_mini_game_announcement_protocol.gd")
const OriginalAnnouncementWire := preload("res://scripts/network_announcement_protocol.gd")
const AnnouncementOwner := preload("res://scripts/network_mini_game_announcement_owner.gd")
const SessionDriver := preload("res://scripts/network_session.gd")


class HeldReturn:
	extends RefCounted

	func descriptor() -> Dictionary:
		return {"held": true}


class AnnouncementPeer:
	extends RewardPeer
	var retained_return := HeldReturn.new()

	func mini_game_return_owner() -> RefCounted:
		return retained_return if running() else null

	func restored_post_score_route() -> Dictionary:
		return supplied.post_scores.duplicate(true) if running() and available else {}

	func restored_credits_receipt() -> Dictionary:
		return supplied.credits.duplicate(true) if running() and available else {}

	func _process(delta: float) -> void:
		super._process(delta)
		if running() and _restored_announcement != null and not _restored_announcement.poll():
			_fail(_restored_announcement.error)


class FastAnnouncement:
	extends "res://scripts/network_mini_game_announcement_owner.gd"
	var fading := false
	var finish_fade := false

	func fade_palette(_steps: int, first := 0, last := 255, _surf := VGA_SCREEN) -> void:
		vga.set_palette(first, last)

	func fade_black(_steps: int, _surf := VGA_SCREEN) -> void:
		fading = true
		while not finish_fade and _live():
			await get_tree().process_frame


class TransitionSession:
	extends "res://scripts/network_session.gd"
	var test_current: Node
	var delayed := false
	var opened := 0
	var allow_player_handoff := false

	func _queue_restored_player() -> void:
		if allow_player_handoff:
			super._queue_restored_player()

	# Completed checkpoint ownership is supplied, not earned via a mini-game run.
	func _process(delta: float) -> void:
		if not delayed:
			super._process(delta)


class OrderedBackend:
	extends Node
	var alive := true
	var source := {"digest": "aa".repeat(32), "ending": {"digest": "bb".repeat(32)}}
	var reward := {}
	var plan := {}
	var calls := []

	func running() -> bool:
		return alive

	func restored_reward_context() -> Dictionary:
		return source.duplicate(true)

	func restored_episode_reward_result() -> Dictionary:
		return reward.duplicate(true)

	func restored_agreed_next_episode() -> Dictionary:
		return plan.duplicate(true)

	func prepare_restored_episode_reward() -> bool:
		calls.append("reward")
		return true

	func prepare_restored_next_episode() -> bool:
		calls.append("plan")
		return true

	func supply() -> void:
		reward = {"digest": "cc".repeat(32), "ending": source.ending.digest, "prerequisite": source.digest}
		plan = {
			"digest": "dd".repeat(32),
			"ending": source.ending.digest,
			"prerequisite": source.digest,
			"reward": reward.digest,
			"sequence": 1
		}


func test_restored_transition_orders_requests_once_retains_copies_and_expires() -> void:
	var backend: Node = auto_free(OrderedBackend.new())
	var flow := RestoredTransition.new()
	for now in [0, 1, 2]:
		assert_bool(flow.advance(backend, 1, now)).is_false()
	assert_array(backend.calls).is_equal(["reward"])
	backend.supply()
	var plan: Dictionary = backend.plan.duplicate(true)
	backend.plan = {}
	for now in [3, 4, 5]:
		assert_bool(flow.advance(backend, 1, now)).is_false()
	assert_array(backend.calls).is_equal(["reward", "plan"])
	backend.plan = plan
	assert_bool(flow.advance(backend, 1, 6)).is_true()
	var copy := flow.plan()
	copy.reward = "ee".repeat(32)
	assert_dict(flow.plan()).is_equal(plan)
	assert_bool(flow.advance(backend, 1, 99999)).is_true()
	backend.source.digest = "ff".repeat(32)
	assert_bool(flow.advance(backend, 1, 100000)).is_false()
	assert_dict(flow.plan()).is_empty()
	backend = auto_free(OrderedBackend.new())
	flow = RestoredTransition.new()
	assert_bool(flow.advance(backend, 1, 10)).is_false()
	assert_bool(flow.advance(backend, 1, 30010)).is_false()
	assert_str(flow.error).is_equal("restored_episode_transition_timeout")
	assert_array(backend.calls).is_equal(["reward"])


func _announcement_peers(wrap: bool) -> Array:
	var source := _reward_source(wrap)
	var peers := [auto_free(AnnouncementPeer.new()), auto_free(AnnouncementPeer.new())]
	for i in 2:
		peers[i].role = i + 1
		peers[i].supplied = source.duplicate(true)
		peers[i].descriptor = {"session": source.ending.session, "epoch": source.ending.epoch}
		add_child(peers[i])
	assert_int(peers[0].get("_connection").transport.host(27829)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27829)).is_equal(OK)
	await _until_comparison(func(): return peers[0].running() and peers[1].running())
	return peers


func _transition_session(peer: Node, delayed := false) -> Node:
	var driver: Node = auto_free(TransitionSession.new())
	driver.backend = peer
	driver.delayed = delayed
	driver.test_current = auto_free(HeldEnding.new())
	driver.current_scene = func(): return driver.test_current
	driver.scene_change = func(path: String, initialize: Callable):
		if path == driver.LOBBY_SCENE:
			return driver.test_current
		assert_str(path).is_equal(driver.RESTORED_ANNOUNCEMENT_SCENE)
		var owner: Node = auto_free(load(path).instantiate())
		assert_object(owner.get_script()).is_same(AnnouncementOwner)
		owner.set_script(FastAnnouncement)
		assert_bool(initialize.call(owner)).is_true()
		if driver.test_current.is_inside_tree():
			remove_child(driver.test_current)
		driver.test_current = owner
		driver.opened += 1
		add_child(owner)
		return owner
	driver.continuing = true
	driver.set("_mini_return_checkpoint", {"route": peer.mini_game_return_owner().descriptor()})
	driver.set("_restored_high_score_scene", driver.test_current)
	driver._hold_restored_post_scores(peer.supplied.post_scores, peer.supplied.credits)
	add_child(driver)
	return driver


func test_restored_session_automatically_agrees_and_opens_original_announcement_once_with_both_fades() -> void:
	for wrap in [false, true]:
		var peers := await _announcement_peers(wrap)
		var epoch: int = peers[0].get("_pause").epoch
		var drivers := [_transition_session(peers[0]), _transition_session(peers[1], true)]
		await _until_comparison(func(): return drivers[0].opened == 1 and drivers[0].test_current.get("_page_ready"))
		var host: Node = drivers[0].test_current
		host._input(TyrianControls.key_event(KEY_SPACE))
		await _until_comparison(func(): return peers[1].get("_restored_announcement") != null)
		assert_int(peers[0].restored_announcement_committed_page()).is_equal(0)
		assert_int(drivers[1].opened).is_equal(0)
		(
			assert_bool(
				peers[1].restored_announcement_action(
					"advance", 1, peers[1].restored_announcement_descriptor().pages[0]
				)
			)
			. is_false()
		)
		drivers[1].delayed = false
		await _until_comparison(
			func(): return host.fading and drivers[1].opened == 1 and drivers[1].test_current.fading
		)
		host.finish_fade = true
		await get_tree().process_frame
		assert_dict(drivers[0].restored_announcement_checkpoint()).is_empty()
		assert_dict(drivers[1].restored_announcement_checkpoint()).is_empty()
		drivers[1].test_current.finish_fade = true
		await _until_comparison(
			func():
				return (
					not drivers[0].restored_announcement_checkpoint().is_empty()
					and not drivers[1].restored_announcement_checkpoint().is_empty()
				)
		)
		var held: Dictionary = drivers[0].restored_announcement_checkpoint()
		assert_dict(held).is_equal(drivers[1].restored_announcement_checkpoint())
		(
			assert_bool(
				ReturnData.valid_receipt(
					held.receipt, peers[0].restored_announcement_descriptor().script, held.plan.digest
				)
			)
			. is_true()
		)
		for i in 2:
			assert_int(drivers[i].opened).is_equal(1)
			assert_int(peers[i].get("_pause").epoch).is_equal(epoch)
			assert_object(peers[i].simulation_for_view()).is_null()
			assert_int(peers[i].seed_draws).is_equal(1 if i == 0 else 0)
			assert_int(peers[i].reward_draws).is_equal(1 if wrap and i == 0 else 0)
		peers[0].available = false
		assert_dict(drivers[0].restored_announcement_checkpoint()).is_empty()
		for driver in drivers:
			var current: Node = driver.test_current
			driver.stop()
			if current.is_inside_tree():
				remove_child(current)
		await get_tree().process_frame
		await get_tree().process_frame


func test_restored_announcement_domain_and_premature_controls_cannot_create_authority() -> void:
	var peers := await _announcement_peers(false)
	for peer in peers:
		assert_bool(peer.prepare_restored_announcement()).is_false()
		assert_dict(peer.restored_announcement_receipt()).is_empty()
	var source: Dictionary = peers[0].supplied.ending
	var message := {
		"kind": InputWire.Kind.STORY_READY,
		"player": 1,
		"session": source.session,
		"epoch": source.epoch,
		"tick": source.tick,
		"sequence": (1 << 16) | 1,
		"digest": "ab".repeat(32)
	}
	var packet := RestoredAnnouncementWire.encode(message)
	assert_int(packet.size()).is_equal(72)
	assert_dict(OriginalAnnouncementWire.decode(packet, 1)).is_empty()
	assert_dict(RestoredAnnouncementWire.decode(OriginalAnnouncementWire.encode(message), 1)).is_empty()
	assert_dict(RestoredAnnouncementWire.decode(packet.slice(0, 71), 1)).is_empty()
	assert_int(peers[0].get("_connection").transport.send_packet(packet)).is_equal(OK)
	await _until_comparison(func(): return not peers[1].error.is_empty())
	assert_str(peers[1].error).is_equal("restored_announcement_context_mismatch")
	assert_object(peers[1].get("_restored_announcement")).is_null()
	for peer in peers:
		peer.stop()


func test_restored_transition_source_reward_plan_conflicts_and_loss_revoke_authority() -> void:
	for mode in ["source", "reward", "plan", "lost_reward", "lost_plan", "closed", "decision"]:
		var backend: Node = auto_free(OrderedBackend.new())
		backend.supply()
		var flow := RestoredTransition.new()
		assert_bool(flow.advance(backend, 1, 0)).is_true()
		match mode:
			"source":
				backend.source.digest = "invalid"
			"reward":
				backend.reward.prerequisite = "ee".repeat(32)
			"plan":
				backend.plan.reward = "ee".repeat(32)
			"lost_reward":
				backend.reward = {}
			"lost_plan":
				backend.plan = {}
			"closed":
				backend.alive = false
		assert_bool(flow.advance(backend, 2 if mode == "decision" else 1, 1)).is_false()
		assert_str(flow.error).is_not_empty()
		assert_dict(flow.plan()).is_empty()


func test_restored_transition_deferred_identity_and_scene_replacement_do_not_open() -> void:
	var peers := await _announcement_peers(false)
	var driver := _transition_session(peers[0], true)
	var original: Node = driver.test_current
	var generation: int = driver.get("_progress_generation")
	for ids in [
		[peers[0].get_instance_id(), original.get_instance_id(), generation - 1],
		[peers[1].get_instance_id(), original.get_instance_id(), generation],
		[peers[0].get_instance_id(), peers[1].get_instance_id(), generation]
	]:
		driver._route_restored_transition(ids[0], ids[1], ids[2])
		assert_int(driver.opened).is_equal(0)
		assert_bool(original.released).is_false()
		assert_int(peers[0].seed_draws).is_equal(0)
		assert_object(peers[0].get("_restored_reward")).is_null()
	driver.test_current = auto_free(HeldEnding.new())
	driver._route_restored_transition(peers[0].get_instance_id(), original.get_instance_id(), generation)
	assert_str(driver.last_player_exit).is_equal("restored_transition_scene_replaced")
	assert_int(driver.opened).is_equal(0)
	assert_dict(driver.restored_announcement_checkpoint()).is_empty()
	peers[1].stop()
	await get_tree().process_frame

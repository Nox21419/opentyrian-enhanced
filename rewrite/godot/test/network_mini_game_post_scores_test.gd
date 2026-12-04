## Native route selection plus controlled wrap authority; real credits/ENet/files.
extends "res://test/network_mini_game_high_score_test.gd"

const PostScores := preload("res://scripts/network_mini_game_post_scores.gd")
const CreditsWire := preload("res://scripts/network_mini_game_credits_protocol.gd")
const OrdinaryCreditsWire := preload("res://scripts/network_credits_protocol.gd")
const CreditsOwner := preload("res://scripts/network_mini_game_credits_owner.gd")


class CreditsPeer:
	extends ScorePeer

	func _process(delta: float) -> void:
		super._process(delta)
		if running() and _restored_credits != null and not _restored_credits.poll():
			_fail(_restored_credits.error)


class FastCredits:
	extends "res://scripts/network_mini_game_credits_owner.gd"
	var fading := false
	var finish_fade := false

	func fade_palette(_steps: int, first := 0, last := 255, _surf := VGA_SCREEN) -> void:
		vga.set_palette(first, last)

	func fade_black(_steps: int, _surf := VGA_SCREEN) -> void:
		fading = true
		while not finish_fade and _live():
			await get_tree().process_frame


class PostSession:
	extends ScoreSession
	var delay_post := false

	func _process(delta: float) -> void:
		if is_instance_valid(_restored_credits_scene) and is_instance_valid(backend) and backend.running():
			_drive_restored_credits()
		else:
			super._process(delta)

	func _queue_restored_post_scores() -> void:
		if not delay_post:
			super._queue_restored_post_scores()


func _done_stage(plan: Dictionary) -> Dictionary:
	var stage := {
		"source": plan.digest, "serial": 1, "phase": "done", "entry": {}, "rows": ScoreBank.default_high_scores()[17]
	}
	stage["digest"] = ReturnData.digest(stage)
	stage["text"] = ""
	return stage


func _wrap_plan() -> Dictionary:
	var plan := _score_plan([0, 0])
	# Explicit synthetic restored wrap: shipped mini-game endings do not prove it.
	plan.script.jump_back_to_episode1 = true
	plan.script.next_episode = 1
	plan.effects.next_episode = 1
	plan.effects.set_repeated = true
	plan.effects.super_carrot_random_choice_required = true
	_reseal(plan)
	return plan


func test_native_restored_endings_choose_exact_original_credits_condition_without_rng_or_effects() -> void:
	for post_shop in [false, true]:
		var plan := _ending_plan(_ending_fixture(post_shop))
		var stage := _done_stage(plan)
		seed(4903)
		var expected := randi()
		seed(4903)
		var route := PostScores.build(plan, stage)
		assert_int(randi()).is_equal(expected)
		assert_bool(route.credits_required).is_equal(plan.episode > 2 and plan.script.jump_back_to_episode1)
		assert_bool(route.credits_required).is_false()  # Current native mini-game return endings.
		assert_bool(route.reward_applied).is_false()
		assert_bool(route.held).is_true()
		assert_bool(route.credits.is_empty()).is_equal(not route.credits_required)
		var original := route.duplicate(true)
		route.ending = "ee".repeat(32)
		assert_dict(PostScores.build(plan, stage)).is_equal(original)
	var wrap := _wrap_plan()
	var eligible := PostScores.build(wrap, _done_stage(wrap))
	assert_bool(eligible.credits_required).is_true()
	assert_bool(preload("res://scripts/network_episode_credits.gd").valid(eligible.credits)).is_true()


func test_rehashed_wrong_final_stages_and_separate_credits_controls_cannot_bypass_ownership() -> void:
	var plan := _wrap_plan()
	for field in ["session", "epoch", "tick"]:
		var changed := plan.duplicate(true)
		changed[field] = "invalid" if field == "session" else 0
		_reseal(changed)
		assert_dict(PostScores.build(changed, _done_stage(changed))).is_empty()
	for field in ["source", "serial", "phase", "entry", "rows", "text"]:
		var stage := _done_stage(plan)
		match field:
			"source":
				stage.source = "ee".repeat(32)
			"serial":
				stage.serial = 6
			"phase":
				stage.phase = "table"
			"entry":
				stage.entry = {"player": 1}
			"rows":
				stage.rows = []
			"text":
				stage.text = "UNFINISHED"
		var body := stage.duplicate(true)
		body.erase("digest")
		body.erase("text")
		stage.digest = ReturnData.digest(body)
		assert_dict(PostScores.build(plan, stage)).is_empty()
	var message := {
		"kind": InputWire.Kind.STORY_READY,
		"player": 1,
		"session": plan.session,
		"epoch": plan.epoch,
		"tick": plan.tick,
		"sequence": (1 << 16) | 1,
		"digest": "ab".repeat(32)
	}
	var packet := CreditsWire.encode(message)
	assert_int(packet.size()).is_equal(72)
	assert_dict(CreditsWire.decode(packet, 1)).is_equal(message)
	assert_dict(OrdinaryCreditsWire.decode(packet, 1)).is_empty()
	assert_dict(CreditsWire.decode(OrdinaryCreditsWire.encode(message), 1)).is_empty()


func _post_peers(wrap: bool, complete := true) -> Array:
	var plan := _wrap_plan() if wrap else _score_plan([0, 0])
	var descriptor := _effect_build(_effect_inputs())
	descriptor.ending = plan.digest
	_reseal(descriptor)
	var peers := [auto_free(CreditsPeer.new()), auto_free(CreditsPeer.new())]
	for i in 2:
		peers[i].role = i + 1
		peers[i].descriptor = descriptor.duplicate(true)
		peers[i].path = _profile_path()
		peers[i].score_path = _profile_path()
		peers[i].set("_mini_campaign_state", {"digest": plan.source_campaign})
		peers[i].set("_restored_ending_plan", plan.duplicate(true))
		peers[i].set("_restored_ending_pages", LocalFade.new())
		peers[i].set("_restored_effect_handoff_source", plan.digest)
		peers[i].set("_restored_ending_receipt", {"source": plan.digest, "held": true})
		add_child(peers[i])
	assert_int(peers[0].get("_connection").transport.host(27827)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27827)).is_equal(OK)
	await _until_comparison(func(): return peers[0].running() and peers[1].running())
	if not complete:
		return peers
	for peer in peers:
		assert_bool(peer.prepare_restored_episode_effect_comparison()).is_true()
	assert_bool(peers[0].propose_restored_episode_effect_comparison()).is_true()
	await _until_comparison(
		func():
			return (
				not peers[0].restored_episode_effect_comparison_receipt().is_empty()
				and not peers[1].restored_episode_effect_comparison_receipt().is_empty()
			)
	)
	for peer in peers:
		assert_bool(peer.prepare_restored_episode_effects()).is_true()
	await _until_comparison(
		func(): return peers[0].restored_episode_effects_complete() and peers[1].restored_episode_effects_complete()
	)
	for peer in peers:
		assert_bool(peer.publish_restored_episode_effects(peer.descriptor.digest)).is_true()
		assert_bool(peer.prepare_restored_high_scores()).is_true()
	await _until_comparison(
		func():
			return (
				peers[0].high_scores_for_view().get("phase") == "done"
				and peers[1].high_scores_for_view().get("phase") == "done"
			)
	)
	for peer in peers:
		assert_bool(peer.high_score_action("ready", 1)).is_true()
		assert_bool(peer.high_score_action("finish", 1)).is_true()
	await _until_comparison(func(): return peers[0].high_scores_complete() and peers[1].high_scores_complete())
	return peers


func _post_session(peer: Node, delayed := false) -> Node:
	var driver: Node = auto_free(PostSession.new())
	driver.backend = peer
	driver.hold_post_scores = false
	driver.delay_post = delayed
	driver.test_current = auto_free(HeldEnding.new())
	driver.current_scene = func(): return driver.test_current
	driver.scene_change = func(path: String, initialize: Callable):
		return _change_credits_scene(driver, path, initialize)
	driver.continuing = true
	driver.set("_restored_ending_source", peer.descriptor.ending)
	driver.set("_restored_high_score_scene", driver.test_current)
	var checkpoint := {"ending": peer.descriptor.ending, "stage": peer.high_scores_for_view(), "held": true}
	checkpoint["digest"] = ReturnData.digest(checkpoint)
	driver.set("_restored_high_score_checkpoint", checkpoint)
	add_child(driver)
	return driver


func _change_credits_scene(driver: Node, path: String, initialize: Callable) -> Node:
	if path != driver.RESTORED_CREDITS_SCENE:
		return driver.test_current
	var owner: Node = auto_free(load(path).instantiate())
	assert_object(owner.get_script()).is_same(CreditsOwner)
	owner.set_script(FastCredits)
	assert_bool(initialize.call(owner)).is_true()
	if driver.test_current.is_inside_tree():
		remove_child(driver.test_current)
	driver.test_current = owner
	add_child(owner)
	return owner


func _clear_post_drivers(drivers: Array) -> void:
	for driver in drivers:
		var current: Node = driver.test_current
		driver.stop()
		if current.is_inside_tree():
			remove_child(current)
	await get_tree().process_frame
	await get_tree().process_frame


func test_no_credits_session_records_shared_held_route_without_screen_or_new_profile_effects() -> void:
	var peers := await _post_peers(false)
	var hashes := [FileAccess.get_sha256(peers[0].path), FileAccess.get_sha256(peers[1].path)]
	var drivers := [_post_session(peers[0]), _post_session(peers[1])]
	await _until_comparison(
		func():
			return (
				not drivers[0].restored_post_score_checkpoint().is_empty()
				and not drivers[1].restored_post_score_checkpoint().is_empty()
			)
	)
	assert_dict(drivers[0].restored_post_score_checkpoint()).is_equal(drivers[1].restored_post_score_checkpoint())
	for i in 2:
		var checkpoint: Dictionary = drivers[i].restored_post_score_checkpoint()
		assert_bool(checkpoint.route.credits_required).is_false()
		assert_dict(checkpoint.credits).is_empty()
		assert_object(drivers[i].get("_restored_credits_scene")).is_null()
		assert_bool(peers[i].prepare_restored_credits()).is_false()
		assert_str(FileAccess.get_sha256(peers[i].path)).is_equal(hashes[i])
	await _clear_post_drivers(drivers)


func test_shared_original_credits_wait_for_late_guest_host_skip_and_both_final_fades() -> void:
	var peers := await _post_peers(true)
	var hashes := [FileAccess.get_sha256(peers[0].path), FileAccess.get_sha256(peers[1].path)]
	var drivers := [_post_session(peers[0]), _post_session(peers[1], true)]
	await _until_comparison(
		func():
			return (
				is_instance_valid(drivers[0].get("_restored_credits_scene"))
				and drivers[0].test_current.get("_page_ready")
			)
	)
	var host: Node = drivers[0].test_current
	host._input(TyrianControls.key_event(KEY_SPACE))
	await _until_comparison(func(): return peers[1].get("_restored_credits") != null)
	assert_int(peers[0].restored_credits_committed_page()).is_equal(0)
	assert_object(drivers[1].get("_restored_credits_scene")).is_null()
	assert_object(peers[1].get("_restored_credits")).is_not_null()
	(
		assert_bool(peers[1].restored_credits_action("advance", 1, peers[1].restored_credits_descriptor().pages[0]))
		. is_false()
	)
	drivers[1].delay_post = false
	await _until_comparison(
		func():
			return (
				host.fading
				and is_instance_valid(drivers[1].get("_restored_credits_scene"))
				and drivers[1].test_current.fading
			)
	)
	host.finish_fade = true
	await get_tree().process_frame
	assert_dict(drivers[0].restored_post_score_checkpoint()).is_empty()
	assert_dict(drivers[1].restored_post_score_checkpoint()).is_empty()
	drivers[1].test_current.finish_fade = true
	await _until_comparison(
		func():
			return (
				not drivers[0].restored_post_score_checkpoint().is_empty()
				and not drivers[1].restored_post_score_checkpoint().is_empty()
			)
	)
	var checkpoint: Dictionary = drivers[0].restored_post_score_checkpoint()
	assert_dict(checkpoint).is_equal(drivers[1].restored_post_score_checkpoint())
	assert_bool(checkpoint.route.credits_required).is_true()
	(
		assert_bool(
			ReturnData.valid_receipt(checkpoint.credits, checkpoint.route.credits.script, checkpoint.route.ending)
		)
		. is_true()
	)
	checkpoint.route.ending = "ee".repeat(32)
	assert_dict(drivers[0].restored_post_score_checkpoint()).is_equal(drivers[1].restored_post_score_checkpoint())
	for i in 2:
		assert_str(FileAccess.get_sha256(peers[i].path)).is_equal(hashes[i])
	await _clear_post_drivers(drivers)


func test_premature_and_ineligible_credits_controls_cannot_prepare_or_run_a_view() -> void:
	for complete in [false, true]:
		var peers := await _post_peers(false, complete)
		for peer in peers:
			assert_bool(peer.prepare_restored_credits()).is_false()
			assert_dict(peer.restored_credits_receipt()).is_empty()
		var plan: Dictionary = peers[0].restored_episode_ending_plan()
		var message := {
			"kind": InputWire.Kind.STORY_READY,
			"player": 1,
			"session": plan.session,
			"epoch": plan.epoch,
			"tick": plan.tick,
			"sequence": (1 << 16) | 1,
			"digest": "ab".repeat(32)
		}
		assert_int(peers[0].get("_connection").transport.send_packet(CreditsWire.encode(message))).is_equal(OK)
		await _until_comparison(func(): return not peers[1].error.is_empty())
		assert_str(peers[1].error).is_equal("restored_credits_context_mismatch")
		assert_object(peers[1].get("_restored_credits")).is_null()
		for peer in peers:
			peer.stop()
		await get_tree().process_frame


func test_post_score_deferred_identity_and_changed_source_cannot_activate_or_finish_credits() -> void:
	var peers := await _post_peers(true)
	var driver := _post_session(peers[0], true)
	var original: Node = driver.test_current
	var generation: int = driver.get("_progress_generation")
	for ids in [
		[peers[0].get_instance_id(), original.get_instance_id(), generation - 1],
		[peers[1].get_instance_id(), original.get_instance_id(), generation],
		[peers[0].get_instance_id(), peers[1].get_instance_id(), generation]
	]:
		driver._route_restored_post_scores(ids[0], ids[1], ids[2])
		assert_object(driver.get("_restored_credits_scene")).is_null()
		assert_bool(original.released).is_false()
	driver.test_current = auto_free(HeldEnding.new())
	driver._route_restored_post_scores(peers[0].get_instance_id(), original.get_instance_id(), generation)
	assert_object(driver.get("_restored_credits_scene")).is_null()
	driver.test_current = original
	assert_bool(peers[0].prepare_restored_credits()).is_true()
	var descriptor: Dictionary = peers[0].restored_credits_descriptor()
	var hash_before := FileAccess.get_sha256(peers[0].path)
	peers[0].valid_plan = false
	assert_dict(peers[0].restored_post_score_route()).is_empty()
	assert_bool(peers[0].restored_credits_action("ready", 1, descriptor.pages[0])).is_false()
	assert_dict(peers[0].restored_credits_receipt()).is_empty()
	assert_str(FileAccess.get_sha256(peers[0].path)).is_equal(hash_before)
	driver.stop()
	peers[1].stop()
	await get_tree().process_frame

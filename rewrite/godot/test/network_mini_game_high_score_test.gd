## Controlled restored authority; original views, profile writes and ENet are real.
extends "res://test/network_mini_game_effect_handoff_test.gd"

const RestoredScores := preload("res://scripts/network_mini_game_high_scores.gd")
const ScoreWire := preload("res://scripts/network_mini_game_high_score_wire.gd")
const OriginalWire := preload("res://scripts/network_high_score_wire.gd")
const OriginalCases := preload("res://test/network_episode_high_scores_test.gd")
const ScoreScenes := preload("res://test/network_high_score_scene_connection_test.gd")
const ScoreOwner := preload("res://scripts/network_mini_game_high_score_owner.gd")
const ScoreBank := preload("res://scripts/high_scores.gd")
var _score_bank_before := []
var _score_names_before := []


class ScorePeer:
	extends AutomaticPeer
	var score_path := ""
	var valid_plan := true

	func prepare_restored_episode_ending_plan() -> bool:
		return valid_plan and running() and not _restored_ending_plan.is_empty()

	func _restored_high_score_path() -> String:
		return score_path


class HeldTable:
	extends ScoreScenes.FastTable
	var hold_final := false
	var final_entered := false

	func fade_black(steps: int, surf := VGA_SCREEN) -> void:
		if _table_ready:
			final_entered = true
			while hold_final and _live():
				await get_tree().process_frame
		await super.fade_black(steps, surf)


class FastScoreOwner:
	extends "res://scripts/network_mini_game_high_score_owner.gd"

	func _make_view(phase: String) -> Node:
		if phase == "name":
			return ScoreScenes.FastName.new()
		var view := HeldTable.new()
		view.hold_final = _connection.player_for_view() == 2 and _connection.high_scores_for_view().serial == 4
		return view


class ScoreSession:
	extends AutomaticSession
	var delay_scores := false
	var hold_post_scores := true

	func _queue_restored_post_scores() -> void:
		if not hold_post_scores:
			super._queue_restored_post_scores()

	func _process(delta: float) -> void:
		if is_instance_valid(_restored_high_score_scene) and is_instance_valid(backend) and backend.running():
			_drive_restored_high_scores()
		else:
			super._process(delta)

	func _queue_restored_high_scores() -> void:
		if not delay_scores:
			super._queue_restored_high_scores()


func before_test() -> void:
	super.before_test()
	_score_bank_before = ScoreBank.t2k_high_scores.duplicate(true)
	_score_names_before = [Game.level_name, Game.last_level_name]


func after_test() -> void:
	ScoreBank.t2k_high_scores = _score_bank_before.duplicate(true)
	Game.level_name = _score_names_before[0]
	Game.last_level_name = _score_names_before[1]
	super.after_test()


func _score_plan(cash := [1200, 2400], muts := 0) -> Dictionary:
	var plan := _ending_plan(_ending_fixture())
	plan.cash = [Cursor.unsigned_cash(cash[0]), Cursor.unsigned_cash(cash[1])]
	plan.settings.cash1 = plan.cash[0]
	plan.settings.cash2 = plan.cash[1]
	plan.settings.mutators = muts
	plan.settings.difficulty = 3  # Match the ordinary reference fixture.
	plan.history = {"initial_episode": plan.episode, "repeated": false}
	plan.effects.high_score_check = true
	_reseal(plan)
	return plan


func test_restored_ranking_matches_ordinary_signed_cash_ties_mutators_and_cancel() -> void:
	var original: Node = auto_free(OriginalCases.new())
	for cash in [[1200, 2400], [1000, 1000], [-1, -9223372036854775807 - 1], [100, 99]]:
		for muts in [0, 0x81]:
			var reference: RefCounted = original._transaction(cash, muts)
			var model := RestoredScores.new()
			assert_bool(model.begin_restored(_score_plan(cash, muts), original._rows())).is_true()
			while not model.complete():
				var entry := model.entry()
				var expected: Dictionary = reference.entry()
				for field in ["player", "score", "slot", "mutators"]:
					assert_int(entry[field]).is_equal(expected[field])
				var cancel: bool = entry.player == 0
				var transaction := model.submit("NETWORK", cancel, entry.digest)
				reference.submit("NETWORK", cancel, expected.digest)
				assert_dict(model.submit("NETWORK", cancel, entry.digest)).is_equal(transaction)
				assert_array(model.rows()).is_equal(reference.rows())
			assert_bool(reference.complete()).is_true()


func test_restored_eligibility_and_wire_domain_reject_changed_or_premature_inputs() -> void:
	var plan := _score_plan()
	plan.history.repeated = true
	plan.effects.high_score_check = false
	_reseal(plan)
	var model := RestoredScores.new()
	assert_bool(model.begin_restored(plan, ScoreBank.default_high_scores()[17])).is_true()
	assert_bool(model.complete()).is_true()
	plan.effects.high_score_check = true
	_reseal(plan)
	assert_bool(RestoredScores.new().begin_restored(plan, ScoreBank.default_high_scores()[17])).is_false()
	var message := {
		"kind": "ready",
		"player": 2,
		"session": "ab".repeat(16),
		"epoch": 3,
		"tick": 47,
		"decision": 1,
		"serial": 1,
		"digest": "cd".repeat(32),
		"payload": []
	}
	var packet := ScoreWire.encode(message)
	assert_dict(ScoreWire.decode(packet, 2)).is_equal(message)
	assert_dict(OriginalWire.decode(packet, 2)).is_empty()
	assert_dict(ScoreWire.decode(OriginalWire.encode(message), 2)).is_empty()
	message.decision = 2
	assert_bool(ScoreWire.encode(message).is_empty()).is_true()
	const RestoredFlow := preload("res://scripts/network_mini_game_high_score_flow.gd")
	plan = _score_plan()
	for field in ["session", "epoch", "tick", "decision"]:
		var context := {"session": plan.session, "epoch": plan.epoch, "tick": plan.tick, "decision": 1, "player": 1}
		context[field] = "ee".repeat(16) if field == "session" else context[field] + 1
		(
			assert_bool(RestoredFlow.new().configure_restored(context, plan, ScoreBank.default_high_scores()[17], 0))
			. is_false()
		)


func _score_peers() -> Array:
	var plan := _score_plan()
	var descriptor := _effect_build(_effect_inputs())
	descriptor.ending = plan.digest
	_reseal(descriptor)
	var peers := [auto_free(ScorePeer.new()), auto_free(ScorePeer.new())]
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
	assert_int(peers[0].get("_connection").transport.host(27826)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27826)).is_equal(OK)
	await _until_comparison(func(): return peers[0].running() and peers[1].running())
	return peers


func _score_session(peer: Node) -> Node:
	var driver: Node = auto_free(ScoreSession.new())
	driver.backend = peer
	driver.hold_high_scores = false
	driver.delay_scores = peer.role == 2
	driver.test_current = auto_free(HeldEnding.new())
	driver.current_scene = func(): return driver.test_current
	driver.scene_change = func(path: String, initialize: Callable): return _change_score_scene(driver, path, initialize)
	driver.continuing = true
	driver.set("_restored_ending_scene", driver.test_current)
	driver.set("_restored_ending_source", peer.descriptor.ending)
	driver.set("_restored_ending_checkpoint", {"receipt": peer.restored_episode_ending_receipt(), "held": true})
	add_child(driver)
	return driver


func _change_score_scene(driver: Node, path: String, initialize: Callable) -> Node:
	if path != driver.RESTORED_HIGH_SCORE_SCENE:
		return driver.test_current
	var scene: Node = auto_free(load(path).instantiate())
	assert_object(scene.get_script()).is_same(ScoreOwner)
	scene.set_script(FastScoreOwner)
	if not initialize.call(scene):
		scene.free()
		return null
	if driver.test_current.is_inside_tree():
		remove_child(driver.test_current)
	driver.test_current = scene
	add_child(scene)
	return scene


func _type_score_name(view: Node, name: String) -> void:
	for character in name:
		var key := InputEventKey.new()
		key.pressed = true
		key.unicode = character.unicode_at(0)
		view._unhandled_input(key)
	view._unhandled_input(TyrianControls.key_event(KEY_ENTER))


func _seed_low_score_file(peer: Node) -> void:
	var bank := ScoreBank.default_high_scores()
	bank[17] = [
		{"score": 300, "name": "AAA", "difficulty": 1},
		{"score": 200, "name": "BBB", "difficulty": 1},
		{"score": 100, "name": "CCC", "difficulty": 1}
	]
	var encoded := []
	for rows in bank:
		encoded.append(
			rows.map(
				func(row: Dictionary): return {"score": str(row.score), "name": row.name, "difficulty": row.difficulty}
			)
		)
	var file := FileAccess.open(peer.score_path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"version": 1, "tables": encoded}))
	file.close()


func test_restored_session_original_names_tables_host_file_and_both_final_fades_over_enet() -> void:
	var saved := [Game.level_name, Game.last_level_name]
	var peers := await _score_peers()
	_seed_low_score_file(peers[0])
	var initial := FileAccess.get_sha256(peers[0].score_path)
	var drivers := [_score_session(peers[0]), _score_session(peers[1])]
	await _until_comparison(
		func():
			return (
				is_instance_valid(drivers[0].get("_restored_high_score_scene"))
				and is_instance_valid(drivers[0].test_current.get("_view"))
				and drivers[0].test_current.get("_view").get("_name_ready")
			)
	)
	var view: Node = drivers[0].test_current.get("_view")
	_type_score_name(view, "GUEST")
	await _until_comparison(func(): return view.get("_submitted"))
	assert_str(FileAccess.get_sha256(peers[0].score_path)).is_equal(initial)
	assert_object(drivers[1].get("_restored_high_score_scene")).is_null()
	assert_object(peers[1].get("_restored_high_scores").profile).is_null()
	assert_bool(peers[1].high_score_action("submit", 1, "FORGED")).is_false()
	drivers[1].delay_scores = false
	var names := {1: true}
	var tables := {}
	var deadline := Time.get_ticks_msec() + 30000
	var held: Node
	while Time.get_ticks_msec() < deadline:
		var owner: Node = drivers[0].test_current
		var stage: Dictionary = peers[0].high_scores_for_view()
		view = owner.get("_view")
		if (
			is_instance_valid(view)
			and stage.get("phase") == "name"
			and view.get("_name_ready")
			and not names.has(stage.serial)
		):
			names[stage.serial] = true
			_type_score_name(view, "HOST")
		elif (
			is_instance_valid(view)
			and stage.get("phase") == "table"
			and view.get("_table_ready")
			and not tables.has(stage.serial)
		):
			tables[stage.serial] = true
			view._input(TyrianControls.key_event(KEY_SPACE))
		var guest_view: Node = drivers[1].test_current.get("_view")
		if (
			is_instance_valid(guest_view)
			and guest_view is HeldTable
			and guest_view.hold_final
			and guest_view.final_entered
		):
			held = guest_view
			break
		await get_tree().process_frame
	assert_object(held).is_not_null()
	assert_dict(drivers[0].restored_episode_high_score_checkpoint()).is_empty()
	assert_dict(drivers[1].restored_episode_high_score_checkpoint()).is_empty()
	held.hold_final = false
	await _until_comparison(
		func():
			return (
				not drivers[0].restored_episode_high_score_checkpoint().is_empty()
				and not drivers[1].restored_episode_high_score_checkpoint().is_empty()
			)
	)
	assert_dict(drivers[0].restored_episode_high_score_checkpoint()).is_equal(
		drivers[1].restored_episode_high_score_checkpoint()
	)
	var written: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(peers[0].score_path))
	assert_str(written.tables[17][0].name).is_equal("GUEST")
	assert_str(written.tables[17][1].name).is_equal("HOST")
	assert_bool(FileAccess.file_exists(peers[1].score_path)).is_false()
	for i in 2:
		assert_bool(peers[i].high_scores_complete()).is_true()
		assert_str(drivers[i].last_player_exit).is_equal("restored_episode_high_scores_agreed")
		assert_bool(drivers[i].ending_checkpoint()).is_false()
		var current: Node = drivers[i].test_current
		drivers[i].stop()
		if current.is_inside_tree():
			remove_child(current)
	Game.level_name = saved[0]
	Game.last_level_name = saved[1]
	await get_tree().process_frame
	await get_tree().process_frame


func _published_score_pair() -> Array:
	var peers := await _score_peers()
	for peer in peers:
		assert_bool(peer.prepare_restored_high_scores()).is_false()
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
	return peers


func test_restored_high_score_profile_conflict_and_changed_source_do_not_write() -> void:
	var peers := await _published_score_pair()
	_seed_low_score_file(peers[0])
	peers[0].valid_plan = false
	assert_bool(peers[0].prepare_restored_high_scores()).is_false()
	peers[0].valid_plan = true
	assert_bool(peers[0].prepare_restored_high_scores()).is_true()
	await _until_comparison(func(): return peers[1].high_scores_for_view().get("phase") == "name")
	assert_bool(peers[0].high_score_action("ready", 1)).is_true()
	assert_bool(peers[1].high_score_action("ready", 1)).is_true()
	await _until_comparison(func(): return peers[0].get("_restored_high_scores").flow.get("_remote_ready"))
	var file := FileAccess.open(peers[0].score_path, FileAccess.WRITE)
	file.store_string("externally changed")
	file.close()
	assert_bool(peers[0].high_score_action("submit", 1, "REJECTED")).is_false()
	assert_str(peers[0].error).is_equal("changed_profile_file")
	assert_str(FileAccess.get_file_as_string(peers[0].score_path)).is_equal("externally changed")
	assert_bool(FileAccess.file_exists(peers[1].score_path)).is_false()
	for peer in peers:
		peer.stop()


func test_restored_open_before_owned_effects_cannot_prepare_a_writer() -> void:
	var peers := await _score_peers()
	var message := {
		"kind": "open",
		"player": 1,
		"session": peers[0].descriptor.session,
		"epoch": peers[0].descriptor.epoch,
		"tick": peers[0].descriptor.tick,
		"decision": 1,
		"serial": 1,
		"digest": "ab".repeat(32),
		"payload": ScoreWire.encode_rows(ScoreBank.default_high_scores()[17])
	}
	assert_int(peers[0].get("_connection").transport.send_packet(ScoreWire.encode(message))).is_equal(OK)
	await _until_comparison(func(): return not peers[1].error.is_empty())
	assert_str(peers[1].error).is_equal("restored_high_score_context_mismatch")
	assert_object(peers[1].get("_restored_high_scores")).is_null()
	for peer in peers:
		assert_bool(FileAccess.file_exists(peer.score_path)).is_false()
		peer.stop()


func test_restored_score_scene_replacement_checks_deferred_backend_owner_and_generation() -> void:
	var peers := await _published_score_pair()
	var driver := _score_session(peers[0])
	driver.hold_handoff = true
	driver.delay_scores = true
	var flow := Handoff.new()
	assert_bool(flow.advance(peers[0], peers[0].descriptor.ending, 0)).is_true()
	driver.set("_restored_effect_checkpoint", flow.checkpoint())
	var original: Node = driver.test_current
	var generation: int = driver.get("_progress_generation")
	for ids in [
		[peers[0].get_instance_id(), original.get_instance_id(), generation - 1],
		[peers[1].get_instance_id(), original.get_instance_id(), generation],
		[peers[0].get_instance_id(), peers[1].get_instance_id(), generation]
	]:
		driver._open_restored_high_scores(ids[0], ids[1], ids[2])
		assert_object(driver.get("_restored_high_score_scene")).is_null()
		assert_bool(original.released).is_false()
	driver.test_current = auto_free(HeldEnding.new())
	driver._open_restored_high_scores(peers[0].get_instance_id(), original.get_instance_id(), generation)
	assert_object(driver.get("_restored_high_score_scene")).is_null()
	assert_bool(FileAccess.file_exists(peers[0].score_path)).is_false()
	driver.stop()
	peers[1].stop()
	await get_tree().process_frame

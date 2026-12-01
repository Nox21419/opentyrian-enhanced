## Earned ending prerequisites are explicit fixtures, not full-campaign evidence.
extends "res://test/network_next_episode_agreement_test.gd"

const Transition := preload("res://scripts/network_episode_transition.gd")
const Driver := preload("res://scripts/network_session.gd")
const OwnerFixture := preload("res://test/network_announcement_connection_test.gd")
const FastOwner := OwnerFixture.FastOwner
const Checkpoint := OwnerFixture.Checkpoint


class OrderingBackend:
	extends Node
	var alive := true
	var ending := {"digest": "aa".repeat(32)}
	var reward := {}
	var plan := {}
	var calls := []
	var reject := ""

	func stop() -> void:
		alive = false

	func running() -> bool:
		return alive

	func episode_end_plan(_decision: int) -> Dictionary:
		return ending.duplicate(true)

	func episode_reward_result(_decision: int) -> Dictionary:
		return reward.duplicate(true)

	func agreed_next_episode(_decision: int) -> Dictionary:
		return plan.duplicate(true)

	func prepare_episode_reward(_decision: int) -> bool:
		calls.append("reward")
		return reject != "reward"

	func prepare_next_episode(_decision: int) -> bool:
		calls.append("plan")
		return reject != "plan"

	func supply_reward() -> void:
		reward = {"digest": "bb".repeat(32), "ending": ending.digest}

	func supply_plan() -> void:
		plan = {
			"digest": "cc".repeat(32),
			"ending": ending.digest,
			"reward": reward.digest,
			"sequence": 1,
			"history": {"repeated": false}
		}


func _ordering() -> OrderingBackend:
	var backend := OrderingBackend.new()
	_nodes.append(backend)
	return backend


func _until(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 5000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func test_controller_orders_once_and_owns_agreed_sources() -> void:
	var backend := _ordering()
	var flow := Transition.new()
	for now in [0, 1, 2]:
		assert_bool(flow.advance(backend, 1, now)).is_false()
	assert_array(backend.calls).is_equal(["reward"])
	backend.supply_reward()
	for now in [3, 4, 5]:
		assert_bool(flow.advance(backend, 1, now)).is_false()
	assert_array(backend.calls).is_equal(["reward", "plan"])
	backend.supply_plan()
	assert_bool(flow.advance(backend, 1, 6)).is_true()
	var owned := flow.plan()
	owned.history.repeated = true
	assert_bool(flow.plan().history.repeated).is_false()
	assert_bool(flow.advance(backend, 1, 99999)).is_true()
	assert_array(backend.calls).is_equal(["reward", "plan"])
	backend.plan.history.repeated = true
	assert_bool(flow.advance(backend, 1, 100000)).is_false()
	assert_str(flow.error).is_equal("episode_transition_plan_changed")
	assert_dict(flow.plan()).is_empty()


func test_existing_results_skip_requests_and_deadline_never_refreshes() -> void:
	var backend := _ordering()
	backend.supply_reward()
	backend.supply_plan()
	var flow := Transition.new()
	assert_bool(flow.advance(backend, 1, 100)).is_true()
	assert_array(backend.calls).is_empty()
	backend = _ordering()
	flow = Transition.new()
	assert_bool(flow.advance(backend, 1, 100)).is_false()
	assert_bool(flow.advance(backend, 1, 30099)).is_false()
	assert_bool(flow.advance(backend, 1, 30100)).is_false()
	assert_str(flow.error).is_equal("episode_transition_timeout")
	assert_array(backend.calls).is_equal(["reward"])


func test_source_decision_preparation_and_reward_conflicts_fail_closed() -> void:
	for mode in ["ending", "decision", "reward", "plan", "lost_reward", "wrong_plan", "closed"]:
		var backend := _ordering()
		var flow := Transition.new()
		if mode == "reward":
			backend.reject = "reward"
			assert_bool(flow.advance(backend, 1, 0)).is_false()
		else:
			assert_bool(flow.advance(backend, 1, 0)).is_false()
			match mode:
				"ending":
					backend.ending.digest = "dd".repeat(32)
				"closed":
					backend.alive = false
				"plan":
					backend.supply_reward()
					backend.reject = "plan"
				"lost_reward", "wrong_plan":
					backend.supply_reward()
					assert_bool(flow.advance(backend, 1, 1)).is_false()
					if mode == "lost_reward":
						backend.reward = {}
					else:
						backend.supply_plan()
						backend.plan.reward = "ff".repeat(32)
			assert_bool(flow.advance(backend, 2 if mode == "decision" else 1, 2)).is_false()
		assert_str(flow.error).is_not_empty()
		assert_dict(flow.plan()).is_empty()


func test_real_backend_session_automatically_agrees_and_opens_once_after_either_ending() -> void:
	var native: Node = ClassDB.instantiate("TyrianSim")
	_nodes.append(native)
	Mods.attach(native)
	(
		assert_bool(
			native.prepare_network_continuation(
				Game.data_dir, Fixture.configuration(), PackedInt32Array([3, 4, 5, 6, 1, 3, 2]), false
			)
		)
		. is_true()
	)
	var core: String = native.network_diagnostic_digest()
	for with_credits in [false, true]:
		var source := _wrap_source()
		var peers := [EligibleBackend.new(), EligibleBackend.new()]
		for i in 2:
			peers[i].role = i + 1
			peers[i].source = source.duplicate(true)
			peers[i].earned_reward_supplied = false
			_nodes.append(peers[i])
			add_child(peers[i])
		assert_int(peers[0]._connection.transport.host(27757)).is_equal(OK)
		assert_int(peers[1]._connection.transport.join("127.0.0.1", 27757)).is_equal(OK)
		await _until(func(): return peers[0].running() and peers[1].running())
		var drivers := []
		var owners := []
		for i in 2:
			var driver := Driver.new()
			_nodes.push_front(driver)
			add_child(driver)
			driver.set_process(false)
			driver.backend = peers[i]
			peers[i].changed.connect(driver._queue_progress)
			driver.continuing = true
			driver.platform_name = func(): return "Android"
			driver.set("_progress", Driver.Progress.ENDING_WAIT)
			driver.set("_story_sequence", 1)
			driver.last_player_exit = "episode_credits_agreed" if with_credits else "episode_high_scores_agreed"
			var old := Checkpoint.new()
			old.scene_file_path = Driver.CREDITS_SCENE if with_credits else Driver.HIGH_SCORES_SCENE
			_nodes.append(old)
			add_child(old)
			driver.set("_story_scene", old)
			var current := [old]
			driver.current_scene = func(): return current[0]
			driver.scene_change = func(path: String, prepare: Callable):
				assert_str(path).is_equal(Driver.ANNOUNCEMENT_SCENE)
				var owner := FastOwner.new()
				owner.scene_file_path = path
				_nodes.push_front(owner)
				assert_bool(prepare.call(owner)).is_true()
				current[0] = owner
				owners.append(owner)
				add_child(owner)
				return owner
			driver._process(0)
			await get_tree().process_frame
			assert_object(peers[i].get("_reward")).is_null()
			driver.set("_story_done", true)
			drivers.append(driver)
		var deadline := Time.get_ticks_msec() + 5000
		while owners.size() != 2 and Time.get_ticks_msec() < deadline:
			for driver in drivers:
				driver._process(0)
			await get_tree().process_frame
		(
			assert_int(owners.size())
			. override_failure_message(str(drivers[0].last_player_exit, ", ", drivers[1].last_player_exit))
			. is_equal(2)
		)
		if owners.size() != 2:
			return
		await _until(func(): return owners[0].get("_page_ready") and owners[1].get("_page_ready"))
		var reward: RefCounted = peers[0].get("_reward")
		var plan: Dictionary = peers[0].agreed_next_episode(1)
		owners[0]._input(TyrianControls.key_event(KEY_SPACE))
		await _until(func(): return owners[0].fading and owners[1].fading)
		owners[0].finish_fade = true
		await get_tree().process_frame
		assert_bool(peers[0].announcement_complete(1)).is_false()
		owners[1].finish_fade = true
		await _until(func(): return drivers[0].ending_checkpoint() and drivers[1].ending_checkpoint())
		for driver in drivers:
			assert_str(driver.last_player_exit).is_equal("episode_announcement_agreed")
			# Entry-story auto-routing is covered by its own session/transport suite.
		await get_tree().process_frame
		assert_int(owners.size()).is_equal(2)
		assert_object(peers[0].get("_reward")).is_same(reward)
		assert_dict(peers[0].agreed_next_episode(1)).is_equal(plan)
		assert_dict(peers[0].announcement_receipt(1)).is_not_empty()
		assert_str(native.network_diagnostic_digest()).is_equal(core)
		for driver in drivers:
			driver.stop()
		for owner in owners:
			owner.release()


func test_deferred_backend_owner_generation_and_stop_guards_block_preparation() -> void:
	var backend := _ordering()
	var calls: Array = backend.calls
	var driver := Driver.new()
	_nodes.push_front(driver)
	add_child(driver)
	driver.set_process(false)
	driver.backend = backend
	driver.continuing = true
	driver.platform_name = func(): return "Android"
	driver.set("_progress", Driver.Progress.ENDING_WAIT)
	driver.set("_story_sequence", 1)
	driver.set("_story_done", true)
	driver.last_player_exit = "episode_high_scores_agreed"
	var old := Checkpoint.new()
	old.scene_file_path = Driver.HIGH_SCORES_SCENE
	_nodes.append(old)
	add_child(old)
	driver.set("_story_scene", old)
	driver.current_scene = func(): return old
	var generation: int = driver.get("_progress_generation")
	var identity := backend.get_instance_id()
	var owner := old.get_instance_id()
	driver._advance_episode_transition(identity, owner, generation + 1)
	driver._advance_episode_transition(identity + 1, owner, generation)
	driver.platform_name = func(): return "Windows"
	driver._advance_episode_transition(identity, owner, generation)
	assert_array(calls).is_empty()
	driver.platform_name = func(): return "Android"
	driver._queue_episode_transition()
	driver.stop()
	await get_tree().process_frame
	driver._advance_episode_transition(identity, owner, generation)
	assert_array(calls).is_empty()
	assert_bool(driver.continuing).is_false()
	assert_bool(driver.get("_episode_transition_queued")).is_false()


func test_queued_transition_preserves_external_scene_replacement() -> void:
	var backend := _ordering()
	var calls: Array = backend.calls
	var driver := Driver.new()
	_nodes.push_front(driver)
	add_child(driver)
	driver.set_process(false)
	driver.backend = backend
	driver.continuing = true
	driver.platform_name = func(): return "Android"
	driver.set("_progress", Driver.Progress.ENDING_WAIT)
	driver.set("_story_sequence", 1)
	driver.set("_story_done", true)
	driver.last_player_exit = "episode_credits_agreed"
	var old := Checkpoint.new()
	old.scene_file_path = Driver.CREDITS_SCENE
	_nodes.append(old)
	add_child(old)
	driver.set("_story_scene", old)
	var replacement := Checkpoint.new()
	replacement.scene_file_path = "res://scenes/title.tscn"
	_nodes.append(replacement)
	add_child(replacement)
	driver.current_scene = func(): return replacement
	var changes := []
	driver.scene_change = func(path: String, _prepare: Callable):
		changes.append(path)
		return replacement
	driver._queue_episode_transition()
	await get_tree().process_frame
	assert_array(calls).is_empty()
	assert_array(changes).is_empty()
	assert_bool(old.released).is_true()
	assert_bool(replacement.released).is_false()
	assert_bool(driver.continuing).is_false()
	assert_str(driver.last_player_exit).is_equal("continuation_scene_replaced")

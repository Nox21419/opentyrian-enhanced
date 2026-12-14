## Production session/player and real ENet/native loading; prior campaign/view contracts supplied.
extends "res://test/network_mini_game_replay_episode_preparation_test.gd"

const SessionDriver := preload("res://scripts/network_session.gd")
const PlayerFixture := preload("res://test/network_episode_scene_test.gd")
const PriorStoryFixture := preload("res://test/network_mini_game_replay_after_shop_story_scene_test.gd")
const SceneFrames := preload("res://scripts/network_touch_inputs.gd")
var _session_drivers: Array[Node] = []
var _scene_rate := 35


class FinishedView:
	extends PlayerFixture.FinishedScreen
	var _local_finished := true
	var _finished_here := true


class HandoffDriver:
	extends "res://scripts/network_session.gd"
	var supplied_prior := {}
	var prior_kind := "shop"
	var peer_slot := 0
	var _trace_state := ""

	func _process(delta: float) -> void:
		if Engine.get_process_frames() % 2 == peer_slot:
			super._process(delta)
		var state := "%s:%s:%s" % [_replay_player_loading.get("stage", -1), last_player_exit, _setup_error]
		if state != _trace_state:
			_trace_state = state
			print("REPLAY_SCENE_STAGE ", Time.get_ticks_msec(), " role=", peer_slot + 1, " ", state)

	func _end_progress(reason: String) -> void:
		if is_instance_valid(backend):
			print(
				"REPLAY_SCENE_EXIT ",
				reason,
				" backend=",
				backend.error,
				" transport=",
				backend.get("_connection").transport.status_key,
				" grace=",
				backend.get("_connection").transport.get("_loading_grace")
			)
		super._end_progress(reason)

	func replay_session_episode_shop_checkpoint() -> Dictionary:
		return (
			supplied_prior.duplicate(true) if prior_kind == "shop" else super.replay_session_episode_shop_checkpoint()
		)

	func replay_session_announcement_checkpoint() -> Dictionary:
		return (
			supplied_prior.duplicate(true)
			if prior_kind == "announcement"
			else super.replay_session_announcement_checkpoint()
		)


class PlayerFactory:
	extends RefCounted
	var current: Node
	var parent: Node
	var paths := []
	var fail_player := false
	var role := 1
	var track: Callable

	func read() -> Node:
		return current

	func change(path: String, initialize: Callable) -> Node:
		paths.append(path)
		if path == SessionDriver.PLAYER_SCENE and fail_player:
			return null
		var node: Node
		if path == SessionDriver.PLAYER_SCENE:
			node = PlayerFixture.FreshPlayer.new()
		elif path == SessionDriver.REPLAY_AFTER_SHOP_STORY_SCENE:
			node = load(path).instantiate()
			if role == 2:
				node.set_script(PriorStoryFixture.HeldReplayAfter)
				node.hold_final = true
		else:
			node = FinishedView.new()
		node.scene_file_path = path
		if initialize.is_valid() and not initialize.call(node):
			node.free()
			return null
		if is_instance_valid(current) and current.is_inside_tree():
			parent.remove_child(current)
		current = node
		track.call(node)
		parent.add_child(node)
		return node


func before_test() -> void:
	_scene_rate = Engine.physics_ticks_per_second
	super.before_test()


func after_test() -> void:
	for driver in _session_drivers:
		if is_instance_valid(driver):
			driver.stop()
	_session_drivers.clear()
	Engine.physics_ticks_per_second = _scene_rate
	await get_tree().process_frame
	await super.after_test()


func _direct_scene_contracts() -> Array:
	var pair := []
	for base in _announcement_models():
		var source: Dictionary = base[1].value
		var script := InitialRules.new(Game.data_dir).first_level(
			source.plan.settings.episode, source.plan.settings.initial_difficulty
		)
		script.erase("entry")
		# Prior entry presentation is controlled; native target projection remains real.
		script.screens = []
		script.songs = PackedInt32Array()
		var parts := _with_entry_script(source, script)
		var announcement := _entry_announcement(parts[0])
		var route := ReplayEntryModel.new(parts[1]).derive(parts[0], announcement)
		assert_str(route.stage).is_equal("level")
		pair.append([parts[0], announcement, route, parts[1]])
	return pair


func _scene_setup(mode := "shop") -> Array:
	var contracts := _direct_scene_contracts() if mode == "direct" else _load_shop_parts(mode == "story")
	if mode == "story":
		for parts in contracts:
			parts[3].forced.screens.append({"directive": "]C", "text": PackedStringArray()})
	var peers := await _target_pair(contracts)
	var drivers := []
	var factories := []
	for i in 2:
		var driver: Node = auto_free(HandoffDriver.new())
		_session_drivers.append(driver)
		add_child(driver)
		driver.set_process(false)
		driver.peer_slot = i
		driver.backend = peers[i]
		driver.continuing = true
		driver.platform_name = func(): return "Android"
		var factory := PlayerFactory.new()
		factory.parent = self
		factory.role = i + 1
		factory.track = func(node: Node): auto_free(node)
		var previous: Node = auto_free(FinishedView.new())
		previous.scene_file_path = (
			SessionDriver.REPLAY_ANNOUNCEMENT_SCENE if mode == "direct" else SessionDriver.LOBBY_SCENE
		)
		add_child(previous)
		factory.current = previous
		driver.current_scene = factory.read
		driver.scene_change = factory.change
		var value := {}
		if mode == "direct":
			driver.prior_kind = "announcement"
			value = {
				"domain": "replay_session_announcement",
				"next_episode": "ee".repeat(32),
				"plan": peers[i].owned_source.plan.duplicate(true),
				"receipt": peers[i].owned_announcement.duplicate(true),
				"held": true
			}
		else:
			value = {
				"domain": "replay_session_episode_shop",
				"binding":
				{
					"source":
					SessionDriver.replay_episode_shop_source_identity(peers[i].replay_episode_shop_agreement_source())
				},
				"menu": peers[i].replay_episode_shop_menu(),
				"choice": peers[i].replay_episode_shop_start_result(),
				"receipt": peers[i].replay_episode_shop_start_checkpoint(),
				"held": true
			}
		value["digest"] = AfterFlow.Data.digest(value)
		assert_bool(SessionDriver.session_checkpoint_sealed(value)).is_true()
		driver.supplied_prior = value.duplicate(true)
		if mode == "direct":
			driver.set("_replay_announcement_checkpoint", value.duplicate(true))
			driver.set("_replay_announcement_scene", previous)
			driver.set(
				"_replay_announcement_binding",
				{
					"backend": peers[i].get_instance_id(),
					"generation": driver.get("_progress_generation"),
					"source": peers[i].owned_source.duplicate(true),
					"checkpoint": {"digest": "ee".repeat(32)}
				}
			)
		else:
			driver.set("_replay_episode_shop_checkpoint", value.duplicate(true))
			driver.set("_replay_episode_shop_menu", value.menu.duplicate(true))
			driver.set(
				"_replay_episode_shop_binding",
				{
					"backend": peers[i].get_instance_id(),
					"generation": driver.get("_progress_generation"),
					"source": peers[i].replay_episode_shop_agreement_source()
				}
			)
		peers[i].changed.connect(driver._backend_changed)
		drivers.append(driver)
		factories.append(factory)
		await _target_transport_turns()
	return [peers, drivers, factories]


func _scene_wait(condition: Callable, timeout_ms := 300000) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	var complete: bool = condition.call()
	assert_bool(complete).is_true()
	return complete


func _verify_scene_ticks(setup: Array) -> void:
	var peers: Array = setup[0]
	var factories: Array = setup[2]
	for i in 2:
		assert_str(setup[1][i].last_player_exit).is_equal("replay_episode_continued")
		assert_object(factories[i].current.controller).is_same(setup[1][i])
		assert_bool(factories[i].current.use_entry_fade).is_true()
		assert_int(peers[i].ticks_executed()).is_equal(0)
		assert_bool(peers[i].advance()).is_false()
		assert_dict(setup[1][i].get("_replay_player_loading")).is_empty()
		assert_int(peers[i].seed_draws).is_equal(0)
	await _scene_wait(
		func(): return not factories[0].current.entry_pending() and not factories[1].current.entry_pending()
	)
	assert_bool(peers[0].mark_view_ready()).is_true()
	await _target_transport_turns()
	assert_bool(peers[0].advance()).is_false()
	assert_bool(peers[1].mark_view_ready()).is_true()
	await _scene_wait(func(): return peers[0].views_ready() and peers[1].views_ready())
	await _target_transport_turns()
	for peer in peers:
		assert_bool(peer.get("_connection").transport.get("_loading_grace")).is_false()
	var deadline := Time.get_ticks_msec() + 10000
	while (peers[0].ticks_executed() < 10 or peers[1].ticks_executed() < 10) and Time.get_ticks_msec() < deadline:
		for i in 2:
			if peers[i].ticks_executed() >= 10:
				continue
			if peers[i].needs_local_input():
				(
					assert_bool(peers[i].capture_local(SceneFrames.neutral_frame(i + 1, peers[i].configuration())))
					. is_true()
				)
			if peers[i].advance():
				assert_bool(factories[i].current.present_network_tick()).is_true()
		await get_tree().process_frame
	assert_int(peers[0].ticks_executed()).is_equal(10)
	assert_int(peers[1].ticks_executed()).is_equal(10)
	assert_str(peers[0].diagnostic_digest()).is_equal(peers[1].diagnostic_digest())
	for driver in setup[1]:
		driver.stop()
	for factory in factories:
		if factory.current.is_inside_tree():
			remove_child(factory.current)
	await get_tree().process_frame


func test_direct_and_shop_held_checkpoints_automatically_open_original_player_with_ready_barrier() -> void:
	for mode in ["direct", "shop"]:
		print("REPLAY_SCENE_ROUTE ", mode)
		var setup := await _scene_setup(mode)
		var old := [setup[0][0].simulation_for_view(), setup[0][1].simulation_for_view()]
		for driver in setup[1]:
			var eligible: Dictionary = driver._replay_player_checkpoint()
			assert_dict(eligible).is_not_empty()
			if eligible.is_empty():
				for item in setup[1]:
					item.stop()
				return
			await _target_transport_turns()
		for driver in setup[1]:
			driver.set_process(true)
		await _scene_wait(func(): return not setup[1][0].continuing and not setup[1][1].continuing)
		for i in 2:
			assert_array(setup[2][i].paths).is_equal([SessionDriver.PLAYER_SCENE])
			assert_bool(is_instance_valid(old[i])).is_false()
		await _verify_scene_ticks(setup)


func test_actual_post_shop_story_both_fades_precede_automatic_loading_and_original_player() -> void:
	var setup := await _scene_setup("story")
	setup[1][0]._queue_replay_transition()
	if not await _scene_wait(func(): return setup[2][0].current.get("_page_ready"), 60000):
		_trace_story_setup(setup, "host_page")
		return
	print("REPLAY_STORY host page ready")
	setup[1][1]._queue_replay_transition()
	if not await _scene_wait(func(): return setup[2][1].current.get("_page_ready"), 60000):
		_trace_story_setup(setup, "guest_page")
		return
	print("REPLAY_STORY guest page ready")
	setup[2][0].current._input(TyrianControls.key_event(KEY_SPACE))
	if not await _scene_wait(func(): return setup[2][1].current.fading, 60000):
		_trace_story_setup(setup, "guest_fade")
		return
	print("REPLAY_STORY guest fade held")
	for i in 2:
		assert_bool(setup[1][i].begin_replay_episode_player()).is_false()
		assert_object(setup[0][i].get("_replay_episode_pending_level")).is_null()
	setup[2][1].current.hold_final = false
	if not await _scene_wait(
		func():
			return (
				not setup[1][0].get("_replay_after_shop_story_checkpoint").is_empty()
				and not setup[1][1].get("_replay_after_shop_story_checkpoint").is_empty()
			),
		60000
	):
		_trace_story_setup(setup, "both_finish")
		return
	print("REPLAY_STORY both final checkpoints")
	for driver in setup[1]:
		var eligible: Dictionary = driver._replay_player_checkpoint()
		assert_dict(eligible).is_not_empty()
		if eligible.is_empty():
			_trace_story_setup(setup, "eligibility")
			return
		await _target_transport_turns()
	for driver in setup[1]:
		driver.set_process(true)
	if not await _scene_wait(func(): return not setup[1][0].continuing and not setup[1][1].continuing):
		_trace_story_setup(setup, "handoff")
		return
	for factory in setup[2]:
		assert_array(factory.paths).is_equal([SessionDriver.REPLAY_AFTER_SHOP_STORY_SCENE, SessionDriver.PLAYER_SCENE])
	if setup[1][0].backend == null or setup[1][1].backend == null:
		_trace_story_setup(setup, "closed")
		return
	await _verify_scene_ticks(setup)


func _trace_story_setup(setup: Array, label: String) -> void:
	for i in 2:
		var driver: Node = setup[1][i]
		var peer: Node = driver.backend
		print(
			"REPLAY_STORY_FAILURE ",
			label,
			" role=",
			i + 1,
			" exit=",
			driver.last_player_exit,
			" generation=",
			driver.get("_progress_generation"),
			" binding=",
			driver.get("_replay_after_shop_story_binding").get("generation"),
			" current=",
			setup[2][i].current.scene_file_path
		)
		if is_instance_valid(peer):
			print(
				"REPLAY_STORY_BACKEND ",
				peer.error,
				" running=",
				peer.running(),
				" transport=",
				peer.get("_connection").transport.status_key,
				" complete=",
				peer.replay_after_shop_story_complete()
			)


func test_platform_selection_seal_fade_stale_callbacks_and_foreign_owner_cannot_start_loading() -> void:
	var setup := await _scene_setup("direct")
	var driver: Node = setup[1][0]
	var peer: Node = setup[0][0]
	var current: Node = setup[2][0].current
	driver.platform_name = func(): return "Windows"
	assert_bool(driver.begin_replay_episode_player()).is_false()
	driver.platform_name = func(): return "Android"
	driver.selecting_options = true
	assert_bool(driver.begin_replay_episode_player()).is_false()
	driver.selecting_options = false
	current._finished_here = false
	assert_bool(driver.begin_replay_episode_player()).is_false()
	current._finished_here = true
	var original: Dictionary = driver.supplied_prior.duplicate(true)
	driver.get("_replay_announcement_checkpoint").digest = "aa".repeat(32)
	assert_bool(driver.begin_replay_episode_player()).is_false()
	driver.set("_replay_announcement_checkpoint", original)
	var generation: int = driver.get("_progress_generation")
	driver.set("_replay_transition_queued", "stale")
	driver._begin_replay_transition_checked(
		peer.get_instance_id(), current.get_instance_id(), generation - 1, "start", "stale"
	)
	driver.set("_replay_transition_queued", "stale")
	driver._begin_replay_transition_checked(
		setup[0][1].get_instance_id(), current.get_instance_id(), generation, "start", "stale"
	)
	assert_object(peer.get("_replay_episode_pending_level")).is_null()
	assert_bool(driver.begin_replay_episode_player()).is_true()
	var foreign: Node = auto_free(FinishedView.new())
	setup[2][0].current = foreign
	driver._drive_replay_episode_player()
	assert_str(driver.last_player_exit).is_equal("replay_player_owner_changed")
	assert_bool(SessionDriver.PLAYER_SCENE in setup[2][0].paths).is_false()


func test_load_timeout_focus_loss_and_player_bind_failure_return_to_lobby() -> void:
	for mode in ["timeout", "focus", "bind"]:
		var setup := await _scene_setup("shop")
		var driver: Node = setup[1][0]
		assert_bool(driver.begin_replay_episode_player()).is_true()
		if mode == "timeout":
			driver.get("_replay_player_loading").deadline = 0
			driver._drive_replay_episode_player()
			assert_str(driver.last_player_exit).is_equal("replay_player_load_timeout")
		elif mode == "focus":
			driver._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			await _scene_wait(func(): return driver.backend == null)
			assert_str(driver.last_player_exit).is_equal("continuation_focus_lost")
		else:
			setup[2][0].fail_player = true
			for item in setup[1]:
				item.set_process(true)
			await _scene_wait(func(): return driver.backend == null)
			assert_str(driver.last_player_exit).is_equal("replay_player_bind_failed")
		assert_bool(driver.get("_replay_player_loading").is_empty()).is_true()
		assert_str(setup[2][0].current.scene_file_path).is_equal(SessionDriver.LOBBY_SCENE)
		for item in setup[1]:
			item.stop()
		await get_tree().process_frame

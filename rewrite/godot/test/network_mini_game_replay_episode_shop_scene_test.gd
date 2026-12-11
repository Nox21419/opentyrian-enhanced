## Original host menu and real ORK1; prior announcement/session authority supplied.
extends "res://test/network_mini_game_replay_episode_shop_agreement_test.gd"

const ShopSession := preload("res://scripts/network_session.gd")
const ShopScore := preload("res://scripts/network_episode_score.gd")
var _shop_drivers: Array[Node] = []


class ShopPrior:
	extends Node2D
	var released := false

	func release() -> void:
		released = true


class ShopDriver:
	extends "res://scripts/network_session.gd"
	var test_current: Node
	var prior := {}
	var entry_prior := {}
	var fail_scene := false

	func replay_session_announcement_checkpoint() -> Dictionary:
		return prior.duplicate(true) if test_current is ShopPrior and not test_current.released else {}

	func replay_session_entry_story_checkpoint() -> Dictionary:
		return entry_prior.duplicate(true) if test_current is ShopPrior and not test_current.released else {}


func after_test() -> void:
	for driver in _shop_drivers:
		if is_instance_valid(driver):
			driver.stop()
	_shop_drivers.clear()
	await get_tree().process_frame
	await super.after_test()


func _change_shop(path: String, _initialize: Callable, driver: Node) -> Node:
	if driver.fail_scene:
		return null
	var scene: Node
	if path == ShopSession.ARCADE_SCENE:
		scene = auto_free(load(path).instantiate())
		scene.session_driver = driver
		scene.change_scene = func(target: String): return _change_shop(target, Callable(), driver)
	else:
		scene = auto_free(Node2D.new())
		scene.scene_file_path = path
	var old: Node = driver.test_current
	if is_instance_valid(old) and old.is_inside_tree():
		remove_child(old)
	driver.test_current = scene
	add_child(scene)
	return scene


func _shop_session(peer: Node) -> Node:
	var driver: Node = auto_free(ShopDriver.new())
	add_child(driver)
	driver.set_process(false)
	_shop_drivers.append(driver)
	driver.backend = peer
	driver.continuing = true
	driver.platform_name = func(): return "Android"
	driver.current_scene = func(): return driver.test_current
	driver.scene_change = _change_shop.bind(driver)
	driver.lobby.hosting = peer.role == 1
	driver.lobby.peer = ENetMultiplayerPeer.new()
	driver.lobby.set_process(false)
	driver.prior = {
		"domain": "replay_session_announcement",
		"plan": peer.owned_source.plan.duplicate(true),
		"receipt": peer.owned_announcement.duplicate(true),
		"held": true
	}
	driver.prior["digest"] = ShopSession.StoryData.digest(driver.prior)
	var old: Node = auto_free(ShopPrior.new())
	driver.test_current = old
	driver.set("_replay_announcement_scene", old)
	add_child(old)
	peer.changed.connect(driver._backend_changed)
	return driver


func test_original_shop_options_idle_and_slow_guest_start_hold_copied_checkpoint() -> void:
	var peers := await _start_connections()
	var drivers := [_shop_session(peers[0]), _shop_session(peers[1])]
	var old: Node = drivers[0].test_current
	assert_bool(drivers[0].begin_replay_episode_shop()).is_true()
	assert_bool(old.released).is_true()
	var menu: Node = drivers[0].test_current
	var owned: Dictionary = peers[0].replay_episode_shop_menu()
	assert_array(Array(menu.get("_state").loadout)).is_equal(Array(owned.loadout))
	assert_int(Music.song_playing).is_equal(Music.shop_song(owned.episode, owned.script.section))
	for i in 2:
		assert_str(drivers[0].continuation_cash(i)).is_equal(ShopScore.decimal(owned.cash[i]))
	assert_bool(drivers[1].start_continuation_from_arcade()).is_false()
	menu.set("_arcade_sel", 5)
	menu._arcade_function()
	assert_bool(drivers[0].selecting_options).is_true()
	await get_tree().process_frame
	for peer in peers:
		assert_object(peer.get("_replay_episode_shop")).is_null()
	assert_bool(drivers[0].finish_options()).is_true()
	_change_shop(ShopSession.ARCADE_SCENE, Callable(), drivers[0])
	menu = drivers[0].test_current
	menu.set("_arcade_sel", 2)
	menu._arcade_function()
	await _profile_wait(func(): return peers[1].replay_episode_shop_start_pending())
	assert_object(peers[1].get("_replay_episode_shop")).is_null()
	assert_bool(drivers[1].begin_replay_episode_shop()).is_true()
	await _profile_wait(
		func():
			return (
				not drivers[0].replay_session_episode_shop_checkpoint().is_empty()
				and not drivers[1].replay_session_episode_shop_checkpoint().is_empty()
			)
	)
	for driver in drivers:
		var value: Dictionary = driver.replay_session_episode_shop_checkpoint()
		assert_bool(value.held).is_true()
		assert_bool(ShopSession.session_checkpoint_sealed(value)).is_true()
		assert_str(driver.test_current.scene_file_path).is_equal(ShopSession.LOBBY_SCENE)
		assert_object(driver.backend.simulation_for_view()).is_null()
		assert_bool(driver.backend.advance()).is_false()
		value.choice.clear()
		assert_dict(driver.replay_session_episode_shop_checkpoint().choice).is_not_empty()
	assert_dict(drivers[0].replay_session_episode_shop_checkpoint().choice).is_equal(
		drivers[1].replay_session_episode_shop_checkpoint().choice
	)
	peers[0].source_available = false
	assert_dict(drivers[0].replay_session_episode_shop_checkpoint()).is_empty()


func test_shop_requires_current_announcement_and_shop_route_before_releasing_view() -> void:
	var peers := await _start_connections()
	var driver := _shop_session(peers[0])
	var old: Node = driver.test_current
	var backup: Dictionary = driver.prior.duplicate(true)
	driver.prior.receipt.clear()
	assert_bool(driver.begin_replay_episode_shop()).is_false()
	assert_bool(old.released).is_false()
	driver.prior = backup.duplicate(true)
	peers[0].route_available = false
	assert_bool(driver.begin_replay_episode_shop()).is_false()
	assert_bool(old.released).is_false()
	peers[0].route_available = true
	driver.platform_name = func(): return "Windows"
	assert_bool(driver.begin_replay_episode_shop()).is_false()
	driver.platform_name = func(): return "Android"
	assert_bool(driver.begin_replay_episode_shop()).is_true()
	var calls: int = peers[0].oracle.calls.size()
	driver._process(0)
	assert_int(peers[0].oracle.calls.size()).is_equal(calls)
	driver.test_current.scene_file_path = "res://scenes/title.tscn"
	driver._process(0)
	assert_object(driver.backend).is_null()
	assert_dict(driver.get("_replay_episode_shop_binding")).is_empty()


func test_shop_scene_failure_focus_and_stale_deferred_observer_clear_ownership() -> void:
	var peers := await _start_connections()
	var driver := _shop_session(peers[0])
	driver.fail_scene = true
	assert_bool(driver.begin_replay_episode_shop()).is_false()
	assert_object(driver.backend).is_null()
	driver = _shop_session(peers[1])
	assert_bool(driver.begin_replay_episode_shop()).is_true()
	var generation: int = driver.get("_progress_generation")
	var identity: int = peers[1].get_instance_id()
	driver._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _profile_wait(func(): return driver.backend == null)
	driver._observe_replay_episode_shop(identity, generation)
	assert_dict(driver.replay_session_episode_shop_checkpoint()).is_empty()
	assert_dict(driver.get("_replay_episode_shop_menu")).is_empty()


func test_finished_entry_story_shop_and_disconnected_or_replaced_binding_are_held() -> void:
	var contracts := _shop_contracts(false, true)
	var peers := await _start_connections(contracts)
	var driver := _shop_session(peers[0])
	var old: Node = driver.test_current
	assert_bool(driver.begin_replay_episode_shop()).is_false()
	assert_bool(old.released).is_false()
	var descriptor: Dictionary = peers[0].supplied_route.story
	var receipt := ReplayStoryFlow.Data.receipt(
		descriptor, ReplayStoryFlow.Data.final_context(descriptor.script, descriptor.context)
	)
	var route := ReplayEntryModel.new(contracts[0][3]).derive(
		contracts[0][0], contracts[0][1], receipt, descriptor.context, descriptor.background
	)
	peers[0].supplied_route = route.duplicate(true)
	# Supplied session receipt; actual original story/fade ownership is tested separately.
	driver.entry_prior = {
		"domain": "replay_session_entry_story",
		"route": route.duplicate(true),
		"receipt": receipt.duplicate(true),
		"held": true
	}
	driver.entry_prior["digest"] = ShopSession.StoryData.digest(driver.entry_prior)
	driver.set("_replay_entry_story_scene", old)
	driver.set("_replay_announcement_scene", null)
	assert_bool(driver.begin_replay_episode_shop()).is_true()
	assert_bool(old.released).is_true()
	assert_object(peers[0].get("_replay_episode_shop")).is_null()
	var generation: int = driver.get("_progress_generation")
	driver.set("_progress_generation", generation + 1)
	driver._observe_replay_episode_shop(peers[0].get_instance_id(), generation)
	assert_dict(driver.replay_session_episode_shop_checkpoint()).is_empty()
	driver._process(0)
	assert_object(driver.backend).is_null()
	var guest := _shop_session(peers[1])
	# Pending entry story cannot be skipped even if announcement is supplied.
	assert_bool(guest.begin_replay_episode_shop()).is_false()
	peers[1].supplied_route = contracts[1][2].duplicate(true)
	peers[1].stop()
	assert_bool(guest.begin_replay_episode_shop()).is_false()

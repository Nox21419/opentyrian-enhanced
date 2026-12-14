## Persistent player-menu transport, startup and first-level prototype handoff.
extends Node

signal changed

const Lobby := preload("res://scripts/lan_lobby.gd")
const Gameplay := preload("res://scripts/network_gameplay_connection.gd")
const Rules := preload("res://scripts/network_initial_configuration.gd")
const SETUP := preload("res://scripts/setup.gd")
const Clock := preload("res://scripts/network_tick_clock.gd")
const Cursor := preload("res://scripts/network_campaign_cursor.gd")
const StoryData := preload("res://scripts/network_story_script.gd")
const EpisodeTransition := preload("res://scripts/network_episode_transition.gd")
const RestoredScore := preload("res://scripts/network_episode_score.gd")
const ReplayNext := preload("res://scripts/network_mini_game_replay_next_episode.gd")
const ReplayReward := preload("res://scripts/network_mini_game_replay_reward.gd")
const REPLAY_PLAYER_LOAD_TIMEOUT_MS := 240000
var _replay_player_loading := {}
var _replay_transition_queued := ""
var _replay_transition_seen := ""
const REPLAY_AFTER_SHOP_STORY_SCENE := "res://scenes/network_mini_game_replay_after_shop_story_owner.tscn"
const ReplayAfterShopStoryOwner := preload("res://scripts/network_mini_game_replay_after_shop_story_owner.gd")
var _replay_after_shop_story_scene: Node
var _replay_after_shop_story_binding := {}
var _replay_after_shop_story_checkpoint := {}
var _replay_after_shop_story_entering := false
const REPLAY_ENTRY_STORY_SCENE := "res://scenes/network_mini_game_replay_entry_story_owner.tscn"
const ReplayEntryStoryOwner := preload("res://scripts/network_mini_game_replay_entry_story_owner.gd")
var _replay_entry_story_scene: Node
var _replay_entry_story_binding := {}
var _replay_entry_story_checkpoint := {}
var _replay_entry_story_entering := false
var _replay_episode_shop_binding := {}
var _replay_episode_shop_menu := {}
var _replay_episode_shop_checkpoint := {}
var _replay_episode_shop_entering := false
var _replay_episode_shop_observation_queued := false
const REPLAY_ANNOUNCEMENT_SCENE := "res://scenes/network_mini_game_replay_announcement_owner.tscn"
const ReplayAnnouncementOwner := preload("res://scripts/network_mini_game_replay_announcement_owner.gd")
var _replay_announcement_scene: Node
var _replay_announcement_binding := {}
var _replay_announcement_checkpoint := {}
var _replay_announcement_entering := false
var _replay_next_binding := {}
var _replay_next_checkpoint := {}
var _replay_next_observation_queued := false
var _replay_reward_binding := {}
var _replay_reward_checkpoint := {}
var _replay_reward_observation_queued := false
const REPLAY_ENDING_SCENE := "res://scenes/network_mini_game_replay_ending_owner.tscn"
const REPLAY_HIGH_SCORE_SCENE := "res://scenes/network_mini_game_replay_high_score_owner.tscn"
const REPLAY_CREDITS_SCENE := "res://scenes/network_mini_game_replay_credits_owner.tscn"
var _replay_credits_scene: Node
var _replay_post_route := {}
var _replay_post_checkpoint := {}
var _replay_credits_entering := false
var _replay_high_score_scene: Node
var _replay_score_entry := {}
var _replay_score_backend := 0
var _replay_score_checkpoint := {}
var _replay_score_entering := false
var _replay_ending_scene: Node
var _replay_ending_source := ""
var _replay_ending_backend := 0
var _replay_ending_binding := {}
var _replay_ending_checkpoint := {}
var _replay_publication_checkpoint := {}
var _replay_ending_route := {}
var _replay_ending_queued := false
var _replay_shop_entering := false
var _replay_shop_route := {}
var _replay_shop_choice := {}
var _restored_shop_menu := {}
var _restored_shop_choice := {}
var _mini_return_route_queued := false
const RESTORED_ENDING_SCENE := "res://scenes/network_mini_game_ending_owner.tscn"
const RestoredEffectHandoff := preload("res://scripts/network_mini_game_effect_handoff.gd")
const RESTORED_HIGH_SCORE_SCENE := "res://scenes/network_mini_game_high_score_owner.tscn"
const RESTORED_CREDITS_SCENE := "res://scenes/network_mini_game_credits_owner.tscn"
var _restored_credits_scene: Node
var _restored_post_score_queued := false
var _restored_post_score_checkpoint := {}
const RestoredTransition := preload("res://scripts/network_mini_game_transition.gd")
const RESTORED_ANNOUNCEMENT_SCENE := "res://scenes/network_mini_game_announcement_owner.tscn"
var _restored_transition := RestoredTransition.new()
var _restored_transition_queued := false
var _restored_announcement_scene: Node
var _restored_announcement_checkpoint := {}
const RESTORED_ENTRY_STORY_SCENE := "res://scenes/network_mini_game_entry_story_owner.tscn"
var _restored_entry_queued := false
var _restored_entry_story_scene: Node
var _restored_entry_checkpoint := {}
var _restored_episode_shop_menu := {}
var _restored_episode_shop_choice := {}
var _restored_episode_shop_queued := false
const RESTORED_AFTER_STORY_SCENE := "res://scenes/network_mini_game_after_shop_story_owner.tscn"
var _restored_after_shop_queued := false
var _restored_after_shop_scene: Node
var _restored_after_shop_checkpoint := {}
const RESTORED_LOAD_TIMEOUT_MS := 120000
var _restored_player_queued := false
var _restored_player_loading := false
var _restored_player_manifest := {}
var _restored_player_owner: Node
var _restored_player_deadline := 0
var _restored_player_offered := false
var _restored_high_score_scene: Node
var _restored_high_score_queued := false
var _restored_high_score_checkpoint := {}
var _restored_effect_handoff: RefCounted
var _restored_effect_queued := false
var _restored_effect_checkpoint := {}
var _restored_ending_scene: Node
var _restored_ending_source := ""
var _restored_ending_checkpoint := {}
var _restored_ending_queued := false
var _episode_transition := EpisodeTransition.new()
var _episode_transition_queued := false
const PLAYER_SCENE := "res://scenes/network_player.tscn"
const LOBBY_SCENE := "res://scenes/network_lobby.tscn"
const ARCADE_SCENE := "res://scenes/network_arcade_menu.tscn"
const STORY_SCENE := "res://scenes/network_story_owner.tscn"
const ENDING_SCENE := "res://scenes/network_episode_score_owner.tscn"
const HIGH_SCORES_SCENE := "res://scenes/network_high_score_owner.tscn"
const AFTER_SHOP_STORY_SCENE := "res://scenes/network_after_shop_story_owner.tscn"
var _after_shop_story_queued := false
var _episode_load_queued := false
var _episode_load_sequence := 0
var _episode_load_manifest := {}
var _episode_load_scene: Node
var _episode_load_offered := false
const ENTRY_STORY_SCENE := "res://scenes/network_entry_story_owner.tscn"
var _entry_story_queued := false
var _episode_menu := {}
var _episode_shop_sequence := 0
var _episode_shop_choice := {}
const ANNOUNCEMENT_SCENE := "res://scenes/network_episode_announcement_owner.tscn"
const CREDITS_SCENE := "res://scenes/network_episode_credits_owner.tscn"
enum Progress {
	NONE,
	DECIDING,
	ARCADE,
	CHOOSING,
	LOADING,
	ADOPTING,
	STORY,
	ENDING_WAIT,
	HIGH_SCORES,
	CREDITS,
	ANNOUNCEMENT,
	ENTRY_STORY,
	EPISODE_SHOP,
	EPISODE_CHOOSING,
	EPISODE_WAIT,
	AFTER_SHOP_STORY,
	EPISODE_LOADING,
	RESTORED_ENDING,
	RESTORED_ENDING_WAIT,
	RESTORED_EFFECTS_WAIT,
	RESTORED_HIGH_SCORES,
	RESTORED_HIGH_SCORES_WAIT,
	RESTORED_CREDITS,
	RESTORED_POST_SCORES_WAIT,
}

var lobby := Lobby.new()
var selected_episode := 0
var selected_difficulty := 0
var selecting_episode := false
var selecting_arcade := false
var selecting_options := false
var options_row := 2
var arcade_row := 2
var start_requested := false
var backend: Node
var platform_name := Callable(OS, "get_name")
var last_player_exit := ""
var _player_scene: Node
var _mini_return_checkpoint := {}
var _handoff_queued := false
var _leave_queued := false
var _owns_rate := false
var _previous_rate := 35
var configuration_locked: bool:
	get:
		return continuing or _proposed
var _returning := false
var _proposed := false
var _compared := false
var _stopping := false
var _setup_error := ""
var continuing := false:
	set(value):
		continuing = value
		if value:
			_campaign_transport_grace(true)
var _progress := Progress.NONE
var _progress_queued := false
var _progress_loading := false
var _progress_decision_requested := false
var _progress_choice_requested := false
var _progress_candidate := {}
var scene_change := Callable(Game, "goto_scene")
var current_scene := Callable(Effects, "current_game_scene")
var _progress_generation := 0
var _story_scene: Node
var _story_sequence := 0
var _story_after := Progress.NONE
var _story_done := false


func _ready() -> void:
	add_child(lobby)


func enter_lobby() -> void:
	if not _returning:
		stop()
	_returning = false


func host() -> Error:
	stop()
	var result := _bind_backend()
	if result != OK:
		return result
	return lobby.host()


func join(address: String) -> Error:
	stop()
	var result := _bind_backend()
	if result != OK:
		return result
	return lobby.join(address)


func _bind_backend() -> Error:
	if Mods.api == null:
		_setup_error = "native_unavailable"
		return ERR_UNAVAILABLE
	backend = Gameplay.new()
	add_child(backend)
	backend.changed.connect(_backend_changed)
	var enabled := {}
	for mod in Mods.api.list(1):
		enabled[mod.folder] = bool(mod.enabled)
	var result: int = backend.adopt_lobby(lobby, Game.data_dir, Mods.dirs(), enabled)
	if result != OK:
		_setup_error = backend.error
		lobby.close()
	return result


func begin_episode_selection() -> bool:
	if continuing or not lobby.hosting or lobby.peer == null or _proposed:
		return false
	start_requested = false
	selecting_episode = true
	return true


func finish_episode_selection(episode := 0) -> void:
	if lobby.hosting and episode >= 1 and episode <= 5:
		selected_episode = episode
	elif not lobby.hosting:
		selected_episode = 0
		selected_difficulty = 0
	selecting_episode = false
	_returning = true


func choose_episode(episode: int) -> void:
	if not selecting_episode or not lobby.hosting or episode < 1 or episode > 5:
		return
	if selected_episode != episode:
		selected_difficulty = 0
		start_requested = false
	selected_episode = episode


func finish_difficulty_selection(difficulty: int) -> void:
	if selecting_episode and lobby.hosting and difficulty in [1, 2, 3, 4, 6, 8]:
		selected_difficulty = difficulty
		start_requested = false
	finish_episode_selection()


func begin_arcade_menu() -> bool:
	if not lobby.hosting or lobby.peer == null or selected_episode == 0 or selected_difficulty == 0:
		return false
	selecting_arcade = true
	arcade_row = 2
	options_row = 2
	return true


func finish_arcade_menu() -> void:
	if not lobby.hosting:
		stop()
		_returning = true
		return
	start_requested = lobby.hosting and selecting_arcade
	selecting_arcade = false
	_returning = true


func begin_options() -> bool:
	if not selecting_arcade or not lobby.hosting or lobby.peer == null:
		return false
	selecting_arcade = false
	selecting_options = true
	arcade_row = 5
	return true


func finish_options() -> bool:
	if not selecting_options or not lobby.hosting or lobby.peer == null:
		stop()
		_returning = true
		return false
	selecting_options = false
	selecting_arcade = true
	return true


func _clear_restored_progress() -> void:
	_replay_player_loading.clear()
	_replay_transition_queued = ""
	_replay_transition_seen = ""
	_release_replay_after_shop_story()
	_replay_after_shop_story_binding.clear()
	_replay_after_shop_story_checkpoint.clear()
	_replay_after_shop_story_entering = false
	_replay_episode_shop_binding.clear()
	_replay_episode_shop_menu.clear()
	_replay_episode_shop_checkpoint.clear()
	_replay_episode_shop_entering = false
	_replay_episode_shop_observation_queued = false
	_release_replay_entry_story()
	_replay_entry_story_binding.clear()
	_replay_entry_story_checkpoint.clear()
	_replay_entry_story_entering = false
	_release_replay_announcement()
	_replay_announcement_binding.clear()
	_replay_announcement_checkpoint.clear()
	_replay_announcement_entering = false
	_replay_next_binding.clear()
	_replay_next_checkpoint.clear()
	_replay_next_observation_queued = false
	_replay_reward_binding.clear()
	_replay_reward_checkpoint.clear()
	_replay_reward_observation_queued = false
	_release_replay_credits()
	_replay_post_route.clear()
	_replay_post_checkpoint.clear()
	_replay_credits_entering = false
	_release_replay_high_scores()
	_replay_score_entry.clear()
	_replay_score_checkpoint.clear()
	_replay_score_backend = 0
	_replay_score_entering = false
	_release_replay_ending()
	_replay_ending_source = ""
	_replay_ending_backend = 0
	_replay_ending_binding.clear()
	_replay_ending_route.clear()
	_replay_ending_checkpoint.clear()
	_replay_publication_checkpoint.clear()
	_replay_ending_queued = false
	_replay_shop_entering = false
	_replay_shop_route.clear()
	_replay_shop_choice.clear()
	_restored_player_queued = false
	_restored_player_loading = false
	_restored_player_manifest.clear()
	_restored_player_owner = null
	_restored_player_deadline = 0
	_restored_player_offered = false
	if is_instance_valid(_restored_after_shop_scene):
		_restored_after_shop_scene.release()
	_restored_after_shop_scene = null
	_restored_after_shop_queued = false
	_restored_after_shop_checkpoint.clear()
	_restored_episode_shop_menu.clear()
	_restored_episode_shop_choice.clear()
	_restored_episode_shop_queued = false
	if is_instance_valid(_restored_entry_story_scene):
		_restored_entry_story_scene.release()
	_restored_entry_story_scene = null
	_restored_entry_queued = false
	_restored_entry_checkpoint.clear()
	if is_instance_valid(_restored_announcement_scene):
		_restored_announcement_scene.release()
	_restored_announcement_scene = null
	_restored_announcement_checkpoint.clear()
	_restored_transition = RestoredTransition.new()
	_restored_transition_queued = false
	if is_instance_valid(_restored_credits_scene):
		_restored_credits_scene.release()
	_restored_credits_scene = null
	_restored_post_score_queued = false
	_restored_post_score_checkpoint.clear()
	if is_instance_valid(_restored_high_score_scene):
		_restored_high_score_scene.release()
	_restored_high_score_scene = null
	_restored_high_score_queued = false
	_restored_high_score_checkpoint.clear()
	_restored_effect_handoff = null
	_restored_effect_queued = false
	_restored_effect_checkpoint.clear()
	_release_restored_ending()
	_restored_ending_checkpoint.clear()
	_restored_ending_source = ""
	_restored_ending_queued = false
	_restored_shop_menu.clear()
	_restored_shop_choice.clear()
	_mini_return_route_queued = false
	_mini_return_checkpoint.clear()


func stop() -> void:
	_clear_restored_progress()
	_clear_episode_load()
	_after_shop_story_queued = false
	_episode_menu.clear()
	_episode_shop_choice.clear()
	_episode_shop_sequence = 0
	_entry_story_queued = false
	_episode_transition = EpisodeTransition.new()
	_episode_transition_queued = false
	_stopping = true
	_release_story()
	_progress_generation += 1
	continuing = false
	_progress = Progress.NONE
	_progress_queued = false
	_progress_loading = false
	_progress_decision_requested = false
	_progress_choice_requested = false
	_progress_candidate.clear()
	if is_instance_valid(_player_scene):
		_player_scene.disable_network_input()
	_player_scene = null
	_handoff_queued = false
	_leave_queued = false
	if _owns_rate:
		Engine.physics_ticks_per_second = _previous_rate
		_owns_rate = false
	if is_instance_valid(backend):
		backend.stop()
		backend.free()
	backend = null
	selected_episode = 0
	selected_difficulty = 0
	selecting_episode = false
	selecting_arcade = false
	selecting_options = false
	options_row = 2
	arcade_row = 2
	start_requested = false
	_returning = false
	_proposed = false
	_compared = false
	_setup_error = ""
	lobby.close()
	_stopping = false
	changed.emit()


func ready_screen() -> bool:
	return continuing or (lobby.peer != null and (start_requested or not lobby.hosting or _proposed))


func local_ready() -> bool:
	return is_instance_valid(backend) and backend.readiness().local


func can_ready() -> bool:
	if continuing:
		return false
	return is_instance_valid(backend) and backend.preview_matched() and not local_ready()


func can_start() -> bool:
	if continuing:
		return false
	return (
		lobby.hosting
		and is_instance_valid(backend)
		and backend.readiness().local
		and backend.readiness().remote
		and not backend.running()
	)


func confirm_ready() -> bool:
	return can_ready() and backend.confirm_ready()


func start_game() -> bool:
	return can_start() and backend.start()


func status_key() -> String:
	if not _setup_error.is_empty():
		if _setup_error in ["native_mismatch", "client_mismatch", "engine_mismatch"]:
			return "net_incompatible"
		return "net_content_mismatch" if _setup_error == "content_mismatch" else "net_setup_failed"
	if not is_instance_valid(backend) or not lobby.connected:
		return lobby.status_key
	if continuing:
		return "net_wait_host" if _progress in [Progress.ARCADE, Progress.EPISODE_SHOP] else "net_preparing"
	if backend.running():
		return "net_session_prepared"
	if local_ready():
		return "net_wait_start" if backend.readiness().remote else "net_ready_wait"
	if backend.preview_matched():
		return "net_ready_prompt"
	if backend.agreed():
		return "net_preparing"
	return "net_wait_host" if backend.compatible() else "net_checking"


func _backend_changed() -> void:
	if _stopping or not is_instance_valid(backend):
		return
	if continuing:
		_campaign_transport_grace(true)
	if not backend.error.is_empty():
		_setup_error = backend.error
	var config: Dictionary = backend.configuration()
	if not config.is_empty():
		selected_episode = config.episode
		selected_difficulty = config.initial_difficulty
	changed.emit()
	if not _replay_player_loading.is_empty():
		return
	if (
		_replay_shop_entering
		or _replay_score_entering
		or _replay_credits_entering
		or _replay_announcement_entering
		or _replay_entry_story_entering
		or _replay_after_shop_story_entering
		or _replay_episode_shop_entering
	):
		return
	if is_instance_valid(_replay_after_shop_story_scene):
		if not backend.running():
			_replay_after_shop_story_failed(
				"replay_after_shop_story_disconnected",
				_replay_after_shop_story_scene.get_instance_id(),
				_progress_generation
			)
		return
	if not _replay_episode_shop_binding.is_empty():
		_queue_replay_episode_shop_observation()
		return
	if is_instance_valid(_replay_entry_story_scene):
		if not backend.running():
			_replay_entry_story_failed(
				"replay_entry_story_disconnected", _replay_entry_story_scene.get_instance_id(), _progress_generation
			)
		return
	if is_instance_valid(_replay_announcement_scene):
		if not backend.running():
			_replay_announcement_failed(
				"replay_announcement_disconnected", _replay_announcement_scene.get_instance_id(), _progress_generation
			)
		return
	_queue_replay_session_reward()
	_queue_replay_session_next_episode()
	if _restored_player_loading:
		if not backend.running():
			_end_progress_checked.call_deferred("restored_player_disconnected", _progress_generation)
		return
	if is_instance_valid(_replay_credits_scene):
		if not backend.running():
			_replay_credits_failed(
				"replay_credits_disconnected", _replay_credits_scene.get_instance_id(), _progress_generation
			)
		return
	if is_instance_valid(_replay_high_score_scene):
		if not backend.running():
			_replay_high_score_failed(
				"replay_high_score_disconnected", _replay_high_score_scene.get_instance_id(), _progress_generation
			)
		return
	if is_instance_valid(_replay_ending_scene):
		if not backend.running():
			_end_progress_checked.call_deferred("replay_ending_disconnected", _progress_generation)
		return
	if not _replay_shop_route.is_empty():
		if not backend.running():
			_end_progress_checked.call_deferred("replay_shop_disconnected", _progress_generation)
		return
	if not _mini_return_checkpoint.is_empty():
		if not backend.running():
			if continuing:
				_end_progress_checked.call_deferred("restored_shop_disconnected", _progress_generation)
			elif is_instance_valid(_player_scene):
				leave_player(_player_scene, "mini_game_return_changed")
		return  # The restored route is driven separately from ordinary continuation.
	if _leave_queued and not is_instance_valid(_player_scene):
		return
	if continuing:
		_queue_progress()
		return
	if is_instance_valid(_player_scene):
		if not backend.running():
			leave_player(_player_scene, backend.error if not backend.error.is_empty() else "session_closed")
	elif backend.running() and not _handoff_queued:
		_handoff_queued = true
		_open_player.call_deferred(backend.get_instance_id())


func _open_player(expected_backend: int) -> void:
	if not is_instance_valid(backend) or backend.get_instance_id() != expected_backend:
		return
	_handoff_queued = false
	if _stopping or not backend.running() or is_instance_valid(_player_scene):
		return
	var previous := Effects.current_game_scene()
	if previous == null or previous.scene_file_path != LOBBY_SCENE or platform_name.call() != "Android":
		_setup_error = "unsupported_player_handoff"
		backend.stop()
		return
	previous.set("_handoff", true)
	var scene := Game.goto_scene(PLAYER_SCENE, _prepare_player)
	if scene == null:
		previous.set("_handoff", false)
		_setup_error = "player_handoff_failed"
		backend.stop()
		changed.emit()


func _prepare_player(scene: Node) -> bool:
	var config: Dictionary = backend.configuration()
	var rate := Clock.ticks_per_second(config.game_speed)
	if rate == 0 or not scene.bind(backend):
		return false
	scene.controller = self
	scene.use_entry_fade = true
	scene.set("_touch_pause", true)
	if not _owns_rate:
		_previous_rate = Engine.physics_ticks_per_second
	_owns_rate = true
	Engine.physics_ticks_per_second = rate
	_player_scene = scene
	return true


func leave_player(scene: Node, reason := "left") -> void:
	if _leave_queued or not is_instance_valid(_player_scene) or scene != _player_scene:
		return
	_leave_queued = true
	last_player_exit = reason
	scene.disable_network_input()
	_return_to_lobby.call_deferred(scene.get_instance_id())


func _return_to_lobby(expected_scene: int) -> void:
	if not is_instance_valid(_player_scene) or _player_scene.get_instance_id() != expected_scene:
		return
	stop()
	_returning = true
	Game.goto_scene(LOBBY_SCENE)


func player_scene_exited(scene: Node) -> void:
	if is_instance_valid(_player_scene) and scene == _player_scene:
		last_player_exit = "scene_replaced"
		_player_scene = null
		_leave_queued = true
		if is_instance_valid(backend):
			_stop_after_player_exit.call_deferred(backend.get_instance_id())


func _stop_after_player_exit(expected_backend: int) -> void:
	if (
		_leave_queued
		and not is_instance_valid(_player_scene)
		and is_instance_valid(backend)
		and backend.get_instance_id() == expected_backend
	):
		stop()


func _process(_delta: float) -> void:
	if _stopping:
		return
	if continuing:
		_campaign_transport_grace(true)
	elif is_instance_valid(backend) and is_instance_valid(_player_scene) and backend.views_ready():
		_campaign_transport_grace(false)
	if not _replay_player_loading.is_empty():
		_drive_replay_episode_player()
		return
	if not is_instance_valid(backend) or not _setup_error.is_empty():
		return
	if _leave_queued and not is_instance_valid(_player_scene):
		return
	_queue_replay_transition()
	if not _replay_transition_queued.is_empty():
		return
	if is_instance_valid(_replay_after_shop_story_scene):
		if (
			current_scene.call() != _replay_after_shop_story_scene
			or not backend.running()
			or backend.get_instance_id() != _replay_after_shop_story_binding.get("backend", 0)
			or _progress_generation != _replay_after_shop_story_binding.get("generation", 0)
		):
			_end_progress("replay_after_shop_story_owner_changed")
		return
	if not _replay_episode_shop_binding.is_empty():
		if not _replay_episode_shop_live():
			_end_progress("replay_episode_shop_owner_changed")
		return
	if is_instance_valid(_replay_entry_story_scene):
		if current_scene.call() != _replay_entry_story_scene or not backend.running():
			_end_progress("replay_entry_story_owner_changed")
		return
	if is_instance_valid(_replay_announcement_scene):
		if current_scene.call() != _replay_announcement_scene or not backend.running():
			_end_progress("replay_announcement_owner_changed")
		return
	if is_instance_valid(_replay_credits_scene):
		_drive_replay_credits()
		return
	if is_instance_valid(_replay_high_score_scene):
		_drive_replay_high_scores()
		return
	if is_instance_valid(_replay_ending_scene):
		_drive_replay_ending()
		return
	if not _replay_shop_route.is_empty():
		_drive_replay_shop()
		return
	if _restored_player_loading:
		_drive_restored_player_load()
		return
	if not _mini_return_checkpoint.is_empty():
		var owner: RefCounted = backend.mini_game_return_owner()
		if owner == null or owner.descriptor() != _mini_return_checkpoint.route:
			if continuing:
				_end_progress("restored_shop_disconnected")
			elif is_instance_valid(_player_scene):
				leave_player(_player_scene, "mini_game_return_changed")
		elif is_instance_valid(_restored_after_shop_scene):
			_drive_restored_after_shop_story()
		elif not _restored_episode_shop_menu.is_empty():
			_drive_restored_episode_shop()
		elif is_instance_valid(_restored_entry_story_scene):
			_drive_restored_entry_story()
		elif is_instance_valid(_restored_announcement_scene):
			_drive_restored_announcement()
		elif not _restored_post_score_checkpoint.is_empty():
			_queue_restored_transition()
		elif is_instance_valid(_restored_credits_scene):
			_drive_restored_credits()
		elif is_instance_valid(_restored_high_score_scene):
			_drive_restored_high_scores()
		elif is_instance_valid(_restored_ending_scene):
			_drive_restored_ending()
		elif not _restored_shop_menu.is_empty():
			_drive_restored_shop()
		return
	if continuing:
		_queue_episode_load()
		_queue_after_shop_story()
		_queue_entry_story()
		_queue_episode_transition()
		_queue_progress()
		return
	if lobby.hosting and start_requested and not _proposed and backend.compatible():
		_proposed = true
		var config := _build_configuration()
		var session := Crypto.new().generate_random_bytes(16).hex_encode()
		if config.is_empty() or not backend.propose(config, session, 1):
			_setup_error = (backend.error if not backend.error.is_empty() else "configuration_rejected")
			backend.stop()
			changed.emit()
			return
	if not _compared and backend.agreed():
		_compared = true
		if not backend.compare_preview():
			_setup_error = backend.error if not backend.error.is_empty() else "preview_failed"
		changed.emit()


## Called once by the old player after both final Statistics fades.
func continue_player(scene: Node) -> bool:
	if continuing or scene != _player_scene or not is_instance_valid(backend) or platform_name.call() != "Android":
		return false
	if not backend.running() or not backend.completion_agreed() or backend.result_committed_phase() != 3:
		return false
	continuing = true
	_progress_generation += 1
	_progress = Progress.DECIDING
	_progress_loading = false
	_progress_decision_requested = false
	_progress_choice_requested = false
	scene.disable_network_input()
	_queue_progress()
	return true


func continuation_menu() -> Dictionary:
	if continuing and not _episode_menu.is_empty():
		if is_instance_valid(backend) and backend.episode_shop_menu(_episode_shop_sequence) == _episode_menu:
			return _episode_menu.duplicate(true)
		return {}
	return _progress_candidate.duplicate(true) if continuing and _progress_candidate.get("kind") == "shop" else {}


func start_continuation_from_arcade() -> bool:
	if not _replay_episode_shop_binding.is_empty():
		if (
			not selecting_arcade
			or not _replay_episode_shop_current()
			or backend.player_for_view() != 1
			or current_scene.call().scene_file_path != ARCADE_SCENE
		):
			return false
		if not backend.propose_replay_episode_shop_start():
			return false
		selecting_arcade = false
		_returning = true
		_progress = Progress.CHOOSING
		_queue_replay_episode_shop_observation()
		changed.emit()
		return true
	if not _replay_shop_route.is_empty():
		if (
			not continuing
			or not selecting_arcade
			or not is_instance_valid(backend)
			or backend.player_for_view() != 1
			or restored_shop_menu().is_empty()
		):
			return false
		if not backend.propose_restored_replay_shop_start():
			return false
		selecting_arcade = false
		_returning = true
		_progress = Progress.CHOOSING
		changed.emit()
		return true
	if not _restored_episode_shop_menu.is_empty():
		if (
			not continuing
			or not selecting_arcade
			or not is_instance_valid(backend)
			or backend.player_for_view() != 1
			or restored_shop_menu().is_empty()
		):
			return false
		if not backend.propose_restored_episode_shop_start():
			return false
		selecting_arcade = false
		_returning = true
		_progress = Progress.CHOOSING
		changed.emit()
		return true
	if not _restored_shop_menu.is_empty():
		if not selecting_arcade or not is_instance_valid(backend) or backend.player_for_view() != 1:
			return false
		if not backend.propose_restored_shop_start():
			return false
		selecting_arcade = false
		_returning = true
		_progress = Progress.CHOOSING
		changed.emit()
		return true
	if continuing and _progress == Progress.EPISODE_SHOP and selecting_arcade and lobby.hosting:
		selecting_arcade = false
		_progress = Progress.EPISODE_CHOOSING
		_returning = true
		if not backend.propose_episode_shop_start(_episode_shop_sequence):
			_end_progress("episode_shop_start_failed")
			return false
		_queue_progress()
		return true
	if not continuing or _progress != Progress.ARCADE or not selecting_arcade or not lobby.hosting:
		return false
	selecting_arcade = false
	_progress = Progress.CHOOSING
	_returning = true
	_queue_progress()
	return true


func begin_episode_shop() -> bool:
	if (
		not ending_checkpoint()
		or not _story_done
		or last_player_exit not in ["episode_announcement_agreed", "episode_entry_story_agreed"]
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or not backend.running()
		or not is_instance_valid(_story_scene)
		or current_scene.call() != _story_scene
	):
		return false
	var sequence := _story_sequence
	var menu: Dictionary = backend.episode_shop_menu(sequence)
	if menu.is_empty():
		return false
	_release_story()
	_episode_menu = menu.duplicate(true)
	_episode_shop_sequence = sequence
	_progress = Progress.EPISODE_SHOP
	selecting_arcade = lobby.hosting
	arcade_row = 2
	options_row = 2
	_move_progress_scene(ARCADE_SCENE if lobby.hosting else LOBBY_SCENE)
	return continuing


func episode_shop_checkpoint() -> bool:
	return continuing and _progress == Progress.EPISODE_WAIT and not _episode_shop_choice.is_empty()


func _drive_episode_shop() -> void:
	if _progress == Progress.EPISODE_WAIT and is_instance_valid(_story_scene) and current_scene.call() != _story_scene:
		stop()
		last_player_exit = "continuation_scene_replaced"
		return
	if backend.episode_shop_menu(_episode_shop_sequence) != _episode_menu:
		_end_progress("episode_shop_source_changed")
		return
	var choice: Dictionary = backend.agreed_episode_shop_start(_episode_shop_sequence)
	if choice.is_empty():
		return
	if choice.source_entry != _episode_menu.source_entry or choice.source_plan != _episode_menu.source_plan:
		_end_progress("episode_shop_source_changed")
		return
	if _progress == Progress.EPISODE_WAIT:
		if choice != _episode_shop_choice:
			_end_progress("episode_shop_source_changed")
		return
	_episode_shop_choice = choice.duplicate(true)
	_progress = Progress.EPISODE_WAIT
	selecting_arcade = false
	selecting_options = false
	last_player_exit = "episode_shop_start_agreed"
	_move_progress_scene(LOBBY_SCENE)


func _episode_load_checkpoint() -> bool:
	return (
		(
			ending_checkpoint()
			and _story_done
			and last_player_exit in ["episode_announcement_agreed", "episode_entry_story_agreed"]
		)
		or (
			episode_shop_checkpoint()
			and last_player_exit in ["episode_shop_start_agreed", "episode_post_shop_story_agreed"]
		)
	)


func _queue_episode_load() -> void:
	if (
		_episode_load_queued
		or not _episode_load_checkpoint()
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or not backend.has_method("next_episode_load_manifest")
	):
		return
	var sequence := _episode_shop_sequence if episode_shop_checkpoint() else _story_sequence
	if backend.next_episode_load_manifest(sequence).is_empty():
		return
	var current: Node = current_scene.call()
	if current == null:
		return
	_episode_load_queued = true
	_begin_episode_load.call_deferred(
		backend.get_instance_id(), current.get_instance_id(), _progress_generation, sequence
	)


func _begin_episode_load(owner: int, scene: int, generation: int, sequence: int) -> void:
	if generation != _progress_generation:
		return
	_episode_load_queued = false
	if (
		not continuing
		or not is_instance_valid(backend)
		or backend.get_instance_id() != owner
		or platform_name.call() != "Android"
	):
		return
	if not _episode_load_checkpoint():
		return
	var current: Node = current_scene.call()
	if current == null or current.get_instance_id() != scene:
		stop()
		last_player_exit = "continuation_scene_replaced"
		return
	if (
		(is_instance_valid(_story_scene) and current != _story_scene)
		or (not is_instance_valid(_story_scene) and current.scene_file_path != LOBBY_SCENE)
	):
		stop()
		last_player_exit = "continuation_scene_replaced"
		return
	if not backend.running():
		_end_progress("continuation_disconnected")
		return
	var manifest: Dictionary = backend.next_episode_load_manifest(sequence)
	if manifest.is_empty():
		_end_progress("episode_load_source_changed")
		return
	_episode_load_sequence = sequence
	_episode_load_manifest = manifest.duplicate(true)
	_episode_load_scene = current
	_episode_load_offered = false
	_progress = Progress.EPISODE_LOADING
	_queue_progress()


func _drive_episode_load(current: Node) -> void:
	if not is_instance_valid(_episode_load_scene) or current != _episode_load_scene:
		stop()
		last_player_exit = "continuation_scene_replaced"
		return
	if backend.next_episode_load_manifest(_episode_load_sequence) != _episode_load_manifest:
		_end_progress("episode_load_source_changed")
		return
	if lobby.hosting and not _episode_load_offered:
		_episode_load_offered = true
		if not backend.offer_next_episode_load(_episode_load_sequence):
			_end_progress("episode_load_failed")
		return
	if backend.next_episode_load_receipt(_episode_load_sequence).is_empty():
		return
	var sequence := _episode_load_sequence
	_release_story()
	_detach_progress_player()
	if not backend.adopt_next_episode(sequence):
		_end_progress("episode_adoption_failed")
		return
	if current.scene_file_path == LOBBY_SCENE:
		current.set("_handoff", true)
	selecting_arcade = false
	selecting_options = false
	if scene_change.call(PLAYER_SCENE, _prepare_player) == null:
		_end_progress("episode_player_failed")
		return
	continuing = false
	_progress_generation += 1
	_progress = Progress.NONE
	_progress_queued = false
	_progress_candidate.clear()
	_progress_loading = false
	_progress_decision_requested = false
	_progress_choice_requested = false
	_episode_menu.clear()
	_episode_shop_choice.clear()
	_episode_shop_sequence = 0
	_episode_transition = EpisodeTransition.new()
	_episode_transition_queued = false
	_entry_story_queued = false
	_after_shop_story_queued = false
	_clear_episode_load()
	_returning = false
	last_player_exit = "episode_continued"
	changed.emit()


func _clear_episode_load() -> void:
	_episode_load_queued = false
	_episode_load_sequence = 0
	_episode_load_manifest.clear()
	_episode_load_scene = null
	_episode_load_offered = false


func _queue_after_shop_story() -> void:
	var current: Node = current_scene.call()
	if (
		_after_shop_story_queued
		or _episode_load_queued
		or not episode_shop_checkpoint()
		or last_player_exit != "episode_shop_start_agreed"
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or current == null
	):
		return
	_after_shop_story_queued = true
	_advance_after_shop_story.call_deferred(backend.get_instance_id(), current.get_instance_id(), _progress_generation)


func _advance_after_shop_story(expected_backend: int, scene: int, generation: int) -> void:
	if generation != _progress_generation:
		return
	_after_shop_story_queued = false
	if (
		not continuing
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or platform_name.call() != "Android"
	):
		return
	if not episode_shop_checkpoint() or last_player_exit != "episode_shop_start_agreed":
		return
	var current: Node = current_scene.call()
	if current == null or current.get_instance_id() != scene or current.scene_file_path != LOBBY_SCENE:
		stop()
		last_player_exit = "continuation_scene_replaced"
		return
	if not backend.running():
		_end_progress("continuation_disconnected")
		return
	var route: Dictionary = backend.next_episode_after_shop(_episode_shop_sequence)
	if route.is_empty():
		_end_progress("after_shop_source_changed")
	elif route.get("stage") == "story" and not begin_after_shop_story():
		_end_progress("after_shop_scene_failed")


func begin_after_shop_story() -> bool:
	var current: Node = current_scene.call()
	if (
		not episode_shop_checkpoint()
		or last_player_exit != "episode_shop_start_agreed"
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or not backend.running()
		or current == null
		or current.scene_file_path != LOBBY_SCENE
	):
		return false
	if (
		backend.agreed_episode_shop_start(_episode_shop_sequence) != _episode_shop_choice
		or backend.next_episode_after_shop(_episode_shop_sequence).get("stage") != "story"
		or backend.after_shop_story_complete(_episode_shop_sequence)
	):
		return false
	_progress = Progress.AFTER_SHOP_STORY
	_story_sequence = _episode_shop_sequence
	_story_done = false
	current.set("_handoff", true)
	if scene_change.call(AFTER_SHOP_STORY_SCENE, _prepare_story) == null:
		_end_progress("after_shop_scene_failed")
		return false
	return continuing


func _queue_entry_story() -> void:
	if (
		_entry_story_queued
		or _episode_load_queued
		or not ending_checkpoint()
		or not _story_done
		or last_player_exit not in ["episode_announcement_agreed", "episode_entry_story_agreed"]
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or not is_instance_valid(_story_scene)
	):
		return
	_entry_story_queued = true
	_advance_entry_story.call_deferred(backend.get_instance_id(), _story_scene.get_instance_id(), _progress_generation)


func _advance_entry_story(expected_backend: int, owner: int, generation: int) -> void:
	if generation != _progress_generation:
		return
	_entry_story_queued = false
	if (
		not continuing
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or platform_name.call() != "Android"
	):
		return
	if (
		not ending_checkpoint()
		or not _story_done
		or last_player_exit not in ["episode_announcement_agreed", "episode_entry_story_agreed"]
	):
		return
	if (
		not is_instance_valid(_story_scene)
		or _story_scene.get_instance_id() != owner
		or current_scene.call() != _story_scene
	):
		stop()
		last_player_exit = "continuation_scene_replaced"
		return
	if not backend.running():
		_end_progress("continuation_disconnected")
		return
	var route: Dictionary = backend.next_episode_entry(_story_sequence)
	if route.is_empty():
		_end_progress("episode_entry_source_changed")
	elif route.get("stage") == "story" and not begin_episode_entry_story():
		_end_progress("episode_entry_story_failed")
	elif route.get("stage") == "shop" and not begin_episode_shop():
		_end_progress("episode_shop_entry_failed")


func begin_episode_entry_story() -> bool:
	if (
		not ending_checkpoint()
		or not _story_done
		or last_player_exit != "episode_announcement_agreed"
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or not backend.running()
		or not is_instance_valid(_story_scene)
		or current_scene.call() != _story_scene
	):
		return false
	var sequence := _story_sequence
	if backend.next_episode_entry(sequence).get("stage") != "story" or backend.entry_story_complete(sequence):
		return false
	_release_story()
	_progress = Progress.ENTRY_STORY
	_story_sequence = sequence
	if scene_change.call(ENTRY_STORY_SCENE, _prepare_story) == null:
		_end_progress("entry_story_scene_failed")
		return false
	return continuing


func _queue_episode_transition() -> void:
	if (
		_episode_transition_queued
		or not ending_checkpoint()
		or not _story_done
		or last_player_exit not in ["episode_high_scores_agreed", "episode_credits_agreed"]
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or not is_instance_valid(_story_scene)
	):
		return
	_episode_transition_queued = true
	_advance_episode_transition.call_deferred(
		backend.get_instance_id(), _story_scene.get_instance_id(), _progress_generation
	)


func _advance_episode_transition(expected_backend: int, owner: int, generation: int) -> void:
	if generation != _progress_generation:
		return
	_episode_transition_queued = false
	if (
		not continuing
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or platform_name.call() != "Android"
	):
		return
	if (
		not ending_checkpoint()
		or not _story_done
		or last_player_exit not in ["episode_high_scores_agreed", "episode_credits_agreed"]
	):
		return
	if (
		not is_instance_valid(_story_scene)
		or _story_scene.get_instance_id() != owner
		or current_scene.call() != _story_scene
	):
		stop()
		last_player_exit = "continuation_scene_replaced"
		return
	if not backend.running():
		_end_progress("continuation_disconnected")
		return
	if _episode_transition.advance(backend, _story_sequence, Time.get_ticks_msec()):
		if not begin_episode_announcement():
			_end_progress("episode_announcement_entry_failed")
	elif not _episode_transition.error.is_empty():
		_end_progress(_episode_transition.error)


func _queue_progress() -> void:
	if not _mini_return_checkpoint.is_empty():
		return
	if _progress_queued or not continuing or not is_instance_valid(backend):
		return
	_progress_queued = true
	_advance_progress.call_deferred(backend.get_instance_id(), _progress_generation)


func _advance_progress(expected_backend: int, generation: int) -> void:
	if (
		not continuing
		or generation != _progress_generation
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
	):
		return
	_drive_progress()
	_progress_queued = false


func _drive_progress() -> void:
	var current: Node = current_scene.call()
	if is_instance_valid(_player_scene) and current != _player_scene:
		stop()
		last_player_exit = "continuation_scene_replaced"
		return
	if (
		not is_instance_valid(_player_scene)
		and current != null
		and (
			current.scene_file_path
			not in [
				ARCADE_SCENE,
				LOBBY_SCENE,
				STORY_SCENE,
				ENDING_SCENE,
				HIGH_SCORES_SCENE,
				CREDITS_SCENE,
				ANNOUNCEMENT_SCENE,
				ENTRY_STORY_SCENE,
				AFTER_SHOP_STORY_SCENE,
				"res://scenes/network_options.tscn"
			]
		)
	):
		stop()
		last_player_exit = "continuation_scene_replaced"
		return
	if not backend.running():
		_end_progress("continuation_disconnected")
		return
	match _progress:
		Progress.DECIDING:
			if backend.continuation_sequence() == 0:
				if _progress_decision_requested:
					return
				_progress_decision_requested = true
				var accepted: bool = (
					backend.propose_continuation(1) if lobby.hosting else backend.prepare_continuation(1)
				)
				if not accepted:
					_end_progress("continuation_decision_failed")
				return
			_progress_candidate = backend.committed_continuation(1)
			_route_candidate(1)
		Progress.ARCADE:
			if not lobby.hosting and backend.continuation_sequence() == 2:
				_progress_candidate = backend.committed_continuation(2)
				_route_candidate(2)
		Progress.CHOOSING:
			if backend.continuation_sequence() != 2:
				if _progress_choice_requested:
					return
				_progress_choice_requested = true
				if not backend.propose_continuation(2):
					_end_progress("continuation_choice_failed")
				return
			_progress_candidate = backend.committed_continuation(2)
			_route_candidate(2)
		Progress.STORY, Progress.ENDING_WAIT, Progress.HIGH_SCORES, Progress.CREDITS, Progress.ANNOUNCEMENT:
			_drive_story_progress(current)
		Progress.ENTRY_STORY, Progress.AFTER_SHOP_STORY:
			_drive_story_progress(current)
		Progress.EPISODE_SHOP, Progress.EPISODE_CHOOSING, Progress.EPISODE_WAIT:
			_drive_episode_shop()
		Progress.EPISODE_LOADING:
			_drive_episode_load(current)
		Progress.LOADING:
			var sequence: int = _progress_candidate.get("sequence", 0)
			if lobby.hosting and not _progress_loading:
				_progress_loading = true
				var seed := Crypto.new().generate_random_bytes(8).hex_encode()
				if not backend.prepare_next_level(sequence, seed):
					_end_progress("continuation_load_failed")
				return
			if lobby.hosting and backend.next_level_loaded() and not backend.next_level_load_committed():
				if not backend.commit_next_level_load():
					_end_progress("continuation_activation_failed")
				return
			if backend.next_level_load_committed():
				_progress = Progress.ADOPTING
				_replace_continuation_player()
	changed.emit()


func _drive_story_progress(current: Node) -> void:
	if not is_instance_valid(_story_scene) or current != _story_scene:
		stop()
		last_player_exit = "continuation_scene_replaced"
		return
	if _progress == Progress.STORY and _story_done and backend.story_complete(_story_sequence):
		var next := _story_after
		if next == Progress.HIGH_SCORES:
			var sequence := _story_sequence
			_release_story()
			_open_high_scores(sequence)
		else:
			_release_story()
			_enter_progress(next)
	elif _progress == Progress.HIGH_SCORES and _story_done and backend.high_scores_complete():
		_after_high_scores()
	elif _progress == Progress.CREDITS and _story_done and backend.credits_complete(_story_sequence):
		_progress = Progress.ENDING_WAIT
		last_player_exit = "episode_credits_agreed"
	elif _progress == Progress.ANNOUNCEMENT and _story_done and backend.announcement_complete(_story_sequence):
		_progress = Progress.ENDING_WAIT
		last_player_exit = "episode_announcement_agreed"
	elif _progress == Progress.ENTRY_STORY and _story_done and backend.entry_story_complete(_story_sequence):
		_progress = Progress.ENDING_WAIT
		last_player_exit = "episode_entry_story_agreed"
	elif _progress == Progress.AFTER_SHOP_STORY and _story_done and backend.after_shop_story_complete(_story_sequence):
		_progress = Progress.EPISODE_WAIT
		last_player_exit = "episode_post_shop_story_agreed"


func _route_candidate(sequence: int) -> void:
	var kind: String = _progress_candidate.get("kind", "")
	var script: Variant = _progress_candidate.get("script")
	if kind == "episode_end":
		if not script is Dictionary or script.get("stop") != "episode_end":
			_end_progress("unsupported_continuation_ending")
		else:
			_open_story(sequence, Progress.HIGH_SCORES, ENDING_SCENE)
		return
	if kind not in ["shop", "level"] or (sequence == 2 and kind != "level") or not script is Dictionary:
		_end_progress("unsupported_continuation_route")
		return
	var screens: Variant = script.get("screens", [])
	if script.get("autosave", false) != false or script.has("mini_game") or not screens is Array:
		_end_progress("unsupported_continuation_route")
		return
	var next := Progress.ARCADE if kind == "shop" else Progress.LOADING
	if screens.is_empty():
		_enter_progress(next)
		return
	if not StoryData.valid_script(script):
		_end_progress("unsupported_continuation_story")
		return
	_open_story(sequence, next, STORY_SCENE)


func ending_checkpoint() -> bool:
	return continuing and _progress == Progress.ENDING_WAIT


## Explicit entry; reward/plan scheduling and native adoption are separate.
func begin_episode_announcement() -> bool:
	if (
		not ending_checkpoint()
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or not backend.running()
		or not is_instance_valid(_story_scene)
		or current_scene.call() != _story_scene
	):
		return false
	var sequence := _story_sequence
	if backend.agreed_next_episode(sequence).is_empty() or backend.announcement_complete(sequence):
		return false
	_release_story()
	_progress = Progress.ANNOUNCEMENT
	_story_sequence = sequence
	_story_done = false
	if scene_change.call(ANNOUNCEMENT_SCENE, _prepare_story) == null:
		_end_progress("announcement_scene_failed")
		return false
	return continuing


func _open_high_scores(sequence: int) -> void:
	_progress = Progress.HIGH_SCORES
	_story_sequence = sequence
	_story_done = false
	if scene_change.call(HIGH_SCORES_SCENE, _prepare_story) == null:
		_end_progress("high_score_scene_failed")


func _after_high_scores() -> void:
	var ending: Dictionary = backend.episode_end_plan(_story_sequence)
	if ending.is_empty():
		_end_progress("ending_source_changed")
		return
	if not ending.presentation.has("credits"):
		_progress = Progress.ENDING_WAIT
		last_player_exit = "episode_high_scores_agreed"
		return
	var sequence := _story_sequence
	_release_story()
	_progress = Progress.CREDITS
	_story_sequence = sequence
	_story_done = false
	if scene_change.call(CREDITS_SCENE, _prepare_story) == null:
		_end_progress("credits_scene_failed")


func _open_story(sequence: int, next: int, path: String) -> void:
	_progress = Progress.STORY
	_story_sequence = sequence
	_story_after = next
	_story_done = false
	_detach_progress_player()
	var previous: Node = current_scene.call()
	if previous != null and previous.scene_file_path == LOBBY_SCENE:
		previous.set("_handoff", true)
	if scene_change.call(path, _prepare_story) == null:
		_end_progress("continuation_story_failed")


func _enter_progress(next: int) -> void:
	_progress = next
	if next == Progress.ARCADE:
		selecting_arcade = lobby.hosting
		arcade_row = 2
		options_row = 2
	_move_progress_scene(ARCADE_SCENE if next == Progress.ARCADE and lobby.hosting else LOBBY_SCENE)


func _prepare_story(scene: Node) -> bool:
	if not scene.bind(backend, _story_sequence):
		return false
	_story_scene = scene
	scene.completed.connect(_story_completed.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_story_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _story_completed(identity: int, generation: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(_story_scene)
		and _story_scene.get_instance_id() == identity
	):
		_story_done = true
		_queue_progress()


func _story_failed(reason: String, identity: int, generation: int) -> void:
	_story_failure_checked.call_deferred(reason, identity, generation)


func _story_failure_checked(reason: String, identity: int, generation: int) -> void:
	if (
		generation != _progress_generation
		or not is_instance_valid(_story_scene)
		or _story_scene.get_instance_id() != identity
	):
		return
	if current_scene.call() == _story_scene:
		_end_progress(reason)


func _release_story() -> void:
	if is_instance_valid(_story_scene):
		_story_scene.release()
	_story_scene = null
	_story_sequence = 0
	_story_after = Progress.NONE
	_story_done = false


func _detach_progress_player() -> void:
	if is_instance_valid(_player_scene):
		_player_scene._detach()
	_player_scene = null


func _move_progress_scene(path: String) -> void:
	_detach_progress_player()
	var current: Node = current_scene.call()
	if current != null and current.scene_file_path == path:
		return
	if current != null and current.scene_file_path == LOBBY_SCENE:
		current.set("_handoff", true)
	_returning = path == LOBBY_SCENE
	if scene_change.call(path, Callable()) == null:
		_end_progress("continuation_scene_failed")


func _replace_continuation_player() -> void:
	_detach_progress_player()
	if platform_name.call() != "Android" or not backend.adopt_next_level():
		_end_progress("continuation_adoption_failed")
		return
	var current: Node = current_scene.call()
	if current != null and current.scene_file_path == LOBBY_SCENE:
		current.set("_handoff", true)
	selecting_arcade = false
	selecting_options = false
	if scene_change.call(PLAYER_SCENE, _prepare_player) == null:
		_end_progress("continuation_player_failed")
		return
	continuing = false
	_progress = Progress.NONE
	_progress_candidate.clear()
	_progress_loading = false
	_returning = false
	last_player_exit = "continued"
	changed.emit()


func _end_progress(reason: String) -> void:
	if not continuing:
		return
	_detach_progress_player()
	var current: Node = current_scene.call()
	if current != null and current.scene_file_path == LOBBY_SCENE:
		current.set("_handoff", true)
	stop()
	_setup_error = reason
	last_player_exit = reason
	_returning = true
	scene_change.call(LOBBY_SCENE, Callable())


func continuation_cash(player: int) -> String:
	if not _replay_episode_shop_binding.is_empty() and player in [0, 1]:
		var menu := restored_shop_menu()
		return RestoredScore.decimal(menu.cash[player]) if not menu.is_empty() else "0"
	if not _replay_shop_route.is_empty() and player in [0, 1]:
		var menu := restored_shop_menu()
		return RestoredScore.decimal(menu.cash[player]) if not menu.is_empty() else "0"
	if not _restored_episode_shop_menu.is_empty() and player in [0, 1]:
		return RestoredScore.decimal(_restored_episode_shop_menu.cash[player])
	if not _restored_shop_menu.is_empty() and player in [0, 1]:
		return RestoredScore.decimal(_restored_shop_menu.cash[player])
	var stats: Dictionary = _progress_candidate.get("earned", {})
	if continuing and not _episode_menu.is_empty():
		stats = continuation_menu().get("earned", {})
	var value := int(stats.get("cash" if player == 0 else "cash2", 0))
	if value >= 0:
		return str(value)
	# Convert the unsigned native cash bits without floating point or overflow.
	var decimal := "0"
	for nibble in Cursor.unsigned_cash(value):
		var carry := "0123456789abcdef".find(nibble)
		var next := ""
		for i in range(decimal.length() - 1, -1, -1):
			var digit := int(decimal[i]) * 16 + carry
			next = str(digit % 10) + next
			carry = digit / 10
		while carry > 0:
			next = str(carry % 10) + next
			carry /= 10
		decimal = next
	return decimal


func _notification(what: int) -> void:
	if continuing and what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_end_progress_checked.call_deferred("continuation_focus_lost", _progress_generation)


func _end_progress_checked(reason: String, generation: int) -> void:
	if generation == _progress_generation:
		_end_progress(reason)


func _build_configuration() -> Dictionary:
	var preview := Rules.new(Game.data_dir).first_level(selected_episode, selected_difficulty)
	if preview.is_empty():
		return {}
	return {
		"mode": "arcade",
		"episode": selected_episode,
		"level_file": preview.lvl_file_num,
		"initial_difficulty": selected_difficulty,
		"difficulty": selected_difficulty + 1,
		"seed": Crypto.new().generate_random_bytes(8).hex_encode(),
		"loadout1": Rules.PLAYER1.duplicate(),
		"loadout2": Rules.PLAYER2.duplicate(),
		"cash1": Rules.ZERO_CASH,
		"cash2": Rules.ZERO_CASH,
		"devices": [0, 0],
		"input_delay": 3,
		"mutators": Game.mutators,
		"processor_type": Game.processor_type,
		"game_speed": int(SETUP.settings.game_speed),
		"explosion_style": int(SETUP.settings.explosion_style),
		"hitstop": bool(SETUP.settings.hitstop_enabled),
		"combos": Game.combos_enabled,
		"dedicated_special": true,
		"particles": bool(SETUP.settings.particles_enabled),
		"screenshake": bool(SETUP.settings.screenshake_enabled),
	}


## Explicit flight-screen handoff only; optional shop/map selection is separate.
func enter_mini_game_player() -> bool:
	if platform_name.call() != "Android" or not is_instance_valid(backend) or not backend.running():
		return false
	if backend.mini_game_handoff_receipt().is_empty():
		return false
	_detach_progress_player()
	if not backend.adopt_mini_game():
		return false
	var current: Node = current_scene.call()
	if current != null and current.scene_file_path == LOBBY_SCENE:
		current.set("_handoff", true)
	if scene_change.call(PLAYER_SCENE, _prepare_player) == null:
		backend.stop()
		return false
	continuing = false
	_progress = Progress.NONE
	last_player_exit = "mini_game_started"
	changed.emit()
	return true


## Held, validated session handoff. Applying restored campaign values is separate.
func continue_mini_game_player(scene: Node) -> bool:
	if scene != _player_scene or platform_name.call() != "Android" or not is_instance_valid(backend):
		return false
	if not backend.running() or backend.mini_game_screen_phase() != 3:
		return false
	if not backend.prepare_mini_game_return():
		return false
	var owner: RefCounted = backend.mini_game_return_owner()
	if owner == null:
		return false
	var checkpoint := {"route": owner.descriptor(), "held": true}
	checkpoint["digest"] = StoryData.digest(checkpoint)
	if not _mini_return_checkpoint.is_empty():
		return _mini_return_checkpoint.route == checkpoint.route
	_mini_return_checkpoint = checkpoint
	scene.set_physics_process(false)
	scene._detach()
	continuing = false
	_progress = Progress.NONE
	last_player_exit = "mini_game_return_agreed"
	changed.emit()
	if not _mini_return_route_queued:
		_mini_return_route_queued = true
		_start_mini_return_route.call_deferred(backend.get_instance_id(), scene.get_instance_id())
	return true


func mini_game_return_checkpoint() -> Dictionary:
	if not is_instance_valid(backend) or not backend.running() or _mini_return_checkpoint.is_empty():
		return {}
	var owner: RefCounted = backend.mini_game_return_owner()
	return (
		_mini_return_checkpoint.duplicate(true)
		if owner != null and owner.descriptor() == _mini_return_checkpoint.route
		else {}
	)


## Explicit application at the held, both-fades-finished checkpoint.
func apply_mini_game_campaign() -> bool:
	if mini_game_return_checkpoint().is_empty():
		return false
	if not backend.apply_mini_game_campaign():
		return false
	var state: Dictionary = backend.mini_game_campaign_state()
	if state.is_empty() or state.route != _mini_return_checkpoint.route.digest:
		return false
	if _mini_return_checkpoint.get("applied") == true and _mini_return_checkpoint.get("campaign") == state:
		return true
	_mini_return_checkpoint["campaign"] = state
	_mini_return_checkpoint["applied"] = true
	_mini_return_checkpoint.erase("digest")
	_mini_return_checkpoint["digest"] = StoryData.digest(_mini_return_checkpoint)
	last_player_exit = "mini_game_campaign_restored"
	changed.emit()
	return true


func _start_mini_return_route(expected_backend: int, expected_scene: int) -> void:
	_mini_return_route_queued = false
	if (
		_stopping
		or _leave_queued
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or not is_instance_valid(_player_scene)
		or _player_scene.get_instance_id() != expected_scene
	):
		return
	if not apply_mini_game_campaign():
		leave_player(_player_scene, "mini_game_campaign_apply_failed")
		return
	var state: Dictionary = backend.mini_game_campaign_state()
	if state.script.get("stop") == "shop":
		if not begin_restored_shop():
			leave_player(_player_scene, "restored_shop_entry_failed")
	elif state.script.get("stop") == "episode_end":
		if not begin_restored_episode_ending():
			_end_progress("restored_ending_entry_failed")
	else:
		# Full ending/level effects remain owned; their route-specific owners follow.
		last_player_exit = "restored_campaign_route_pending"
		changed.emit()


## Explicit replay application already exists; no automatic restore or ending.
func begin_restored_replay_shop() -> bool:
	if platform_name.call() != "Android" or not is_instance_valid(backend) or not backend.running():
		return false
	_replay_shop_entering = true
	var prepared: bool = backend.prepare_restored_replay_route()
	_replay_shop_entering = false
	if not prepared:
		return false
	var route: Dictionary = backend.restored_replay_route()
	if route.is_empty() or route.kind != "shop":
		return false
	if not _replay_shop_route.is_empty():
		return _replay_shop_route == route
	_replay_shop_route = route
	_replay_shop_choice.clear()
	_progress_generation += 1
	_progress_queued = false
	_progress_decision_requested = false
	_progress_choice_requested = false
	selected_episode = route.menu.episode
	selected_difficulty = route.menu.settings.initial_difficulty
	continuing = true
	_progress = Progress.ARCADE
	selecting_arcade = backend.player_for_view() == 1
	selecting_options = false
	arcade_row = 2
	options_row = 2
	last_player_exit = "replay_shop_entered"
	_move_progress_scene(ARCADE_SCENE if selecting_arcade else LOBBY_SCENE)
	changed.emit()
	return continuing


func restored_replay_shop_choice_checkpoint() -> Dictionary:
	if restored_shop_menu().is_empty() or _replay_shop_route.is_empty() or _replay_shop_choice.is_empty():
		return {}
	var checkpoint: Dictionary = backend.restored_replay_shop_start_checkpoint()
	return _replay_shop_choice.duplicate(true) if checkpoint == _replay_shop_choice else {}


func _drive_replay_shop() -> void:
	if not backend.running():
		_end_progress("replay_shop_disconnected")
		return
	var current: Node = current_scene.call()
	if (
		current != null
		and current.scene_file_path not in [ARCADE_SCENE, LOBBY_SCENE, "res://scenes/network_options.tscn"]
	):
		_end_progress("replay_shop_scene_replaced")
		return
	if restored_shop_menu().is_empty():
		_end_progress("replay_shop_source_changed")
		return
	if not _replay_shop_choice.is_empty():
		return
	if backend.restored_replay_shop_offer_pending() and not backend.prepare_restored_replay_shop():
		_end_progress("replay_shop_prepare_failed")
		return
	if not backend.restored_replay_shop_start_agreed():
		return
	var checkpoint: Dictionary = backend.restored_replay_shop_start_checkpoint()
	if checkpoint.is_empty():
		return
	_replay_shop_choice = checkpoint
	selecting_arcade = false
	selecting_options = false
	_progress = Progress.CHOOSING
	last_player_exit = "replay_shop_start_agreed"
	_move_progress_scene(LOBBY_SCENE)
	changed.emit()
	if checkpoint.route.start.get("kind") == "episode_end" and not _replay_ending_queued:
		_replay_ending_queued = true
		_open_replay_ending.call_deferred(backend.get_instance_id(), _progress_generation, checkpoint.digest)


func _open_replay_ending(expected_backend: int, generation: int, choice: String) -> void:
	if generation != _progress_generation:
		return
	_replay_ending_queued = false
	if (
		_stopping
		or not continuing
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or current_scene.call() == null
		or current_scene.call().scene_file_path != LOBBY_SCENE
		or restored_replay_shop_choice_checkpoint().get("digest") != choice
	):
		return
	if not begin_restored_replay_ending():
		_end_progress("replay_ending_entry_failed")


func begin_restored_replay_ending() -> bool:
	if is_instance_valid(_replay_high_score_scene) or not _replay_post_route.is_empty():
		return false
	if platform_name.call() != "Android" or _stopping or not is_instance_valid(backend) or not backend.running():
		return false
	_replay_shop_entering = true
	var binding: Dictionary = backend.prepare_replay_ending_entry()
	_replay_shop_entering = false
	if binding.is_empty():
		return false
	var plan: Dictionary = binding.plan
	var route: Dictionary = binding.route
	if plan.is_empty() or route.is_empty():
		return false
	if is_instance_valid(_replay_ending_scene):
		return (
			_replay_ending_source == plan.digest
			and backend.get_instance_id() == _replay_ending_backend
			and current_scene.call() == _replay_ending_scene
		)
	_detach_progress_player()
	_progress_generation += 1
	_progress_queued = false
	continuing = true
	_progress = Progress.RESTORED_ENDING
	selecting_arcade = false
	selecting_options = false
	_replay_ending_source = plan.digest
	_replay_ending_backend = backend.get_instance_id()
	_replay_ending_binding = binding
	_replay_ending_route = route
	_replay_ending_checkpoint.clear()
	_replay_publication_checkpoint.clear()
	var current: Node = current_scene.call()
	if current != null and current.scene_file_path == LOBBY_SCENE:
		current.set("_handoff", true)
	_replay_shop_entering = true
	var scene: Node = scene_change.call(REPLAY_ENDING_SCENE, _prepare_replay_ending_owner)
	_replay_shop_entering = false
	if scene == null:
		_release_replay_ending()
		_end_progress("replay_ending_scene_failed")
		return false
	last_player_exit = "replay_ending_entered"
	changed.emit()
	return true


func _prepare_replay_ending_owner(scene: Node) -> bool:
	if not scene.bind_prepared(backend, _replay_ending_binding):
		return false
	_replay_ending_scene = scene
	scene.completed.connect(_replay_ending_finished.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_replay_ending_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _replay_ending_finished(owner: int, generation: int) -> void:
	if (
		generation != _progress_generation
		or not is_instance_valid(_replay_ending_scene)
		or _replay_ending_scene.get_instance_id() != owner
		or current_scene.call() != _replay_ending_scene
		or not is_instance_valid(backend)
		or backend.get_instance_id() != _replay_ending_backend
	):
		return
	var checkpoint: Dictionary = backend.restored_replay_ending_checkpoint()
	if checkpoint.is_empty() or checkpoint.ending.digest != _replay_ending_source:
		_replay_ending_failed("replay_ending_receipt_missing", owner, generation)
		return
	_replay_ending_checkpoint = checkpoint
	_progress = Progress.RESTORED_ENDING_WAIT
	last_player_exit = "replay_ending_agreed"
	changed.emit()


func _replay_ending_failed(reason: String, owner: int, generation: int) -> void:
	_end_replay_ending.call_deferred(reason, owner, generation)


func _end_replay_ending(reason: String, owner: int, generation: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(_replay_ending_scene)
		and _replay_ending_scene.get_instance_id() == owner
		and is_instance_valid(backend)
		and backend.get_instance_id() == _replay_ending_backend
	):
		_end_progress(reason)


func _drive_replay_ending() -> void:
	if backend.get_instance_id() != _replay_ending_backend:
		_end_progress("replay_ending_backend_replaced")
		return
	if current_scene.call() != _replay_ending_scene:
		_end_progress("replay_ending_scene_replaced")
	elif not backend.running() or not backend.restored_replay_route_current(_replay_ending_route):
		_end_progress("replay_ending_source_changed")


func restored_replay_session_ending_checkpoint() -> Dictionary:
	if (
		_replay_ending_checkpoint.is_empty()
		or not is_instance_valid(backend)
		or not backend.running()
		or backend.get_instance_id() != _replay_ending_backend
		or not is_instance_valid(_replay_ending_scene)
		or current_scene.call() != _replay_ending_scene
	):
		return {}
	var checkpoint: Dictionary = backend.restored_replay_ending_checkpoint()
	return (
		_replay_ending_checkpoint.duplicate(true)
		if (
			checkpoint == _replay_ending_checkpoint
			and checkpoint.get("ending", {}).get("digest") == _replay_ending_source
		)
		else {}
	)


func publish_replay_completion_metadata() -> bool:
	if _stopping or platform_name.call() != "Android" or restored_replay_session_ending_checkpoint().is_empty():
		return false
	var source: Dictionary = backend.replay_episode_effect_application_source()
	var descriptor: Dictionary = source.get("descriptor", {})
	if descriptor.is_empty() or descriptor.get("ending") != _replay_ending_source:
		return false
	if not backend.publish_replay_episode_profile(descriptor.digest):
		return false
	var checkpoint: Dictionary = backend.replay_episode_publication_checkpoint()
	if checkpoint.is_empty() or checkpoint.descriptor != descriptor:
		return false
	_replay_publication_checkpoint = checkpoint.duplicate(true)
	return true


func restored_replay_completion_checkpoint() -> Dictionary:
	if _replay_publication_checkpoint.is_empty() or restored_replay_session_ending_checkpoint().is_empty():
		return {}
	var current: Dictionary = backend.replay_episode_publication_checkpoint()
	return current.duplicate(true) if current == _replay_publication_checkpoint else {}


func _release_replay_ending() -> void:
	if is_instance_valid(_replay_ending_scene):
		_replay_ending_scene.release()
	_replay_ending_scene = null


func begin_restored_shop() -> bool:
	if platform_name.call() != "Android" or mini_game_return_checkpoint().is_empty():
		return false
	if not apply_mini_game_campaign() or not backend.prepare_restored_shop():
		return false
	var menu: Dictionary = backend.restored_shop_menu()
	if menu.is_empty():
		return false
	if not _restored_shop_menu.is_empty():
		return _restored_shop_menu == menu
	_restored_shop_menu = menu
	_restored_shop_choice.clear()
	_progress_generation += 1
	_progress_queued = false
	_progress_decision_requested = false
	_progress_choice_requested = false
	selected_episode = menu.episode
	selected_difficulty = menu.settings.initial_difficulty
	continuing = true
	_progress = Progress.ARCADE
	selecting_arcade = backend.player_for_view() == 1
	arcade_row = 2
	options_row = 2
	last_player_exit = "restored_shop_entered"
	_move_progress_scene(ARCADE_SCENE if selecting_arcade else LOBBY_SCENE)
	changed.emit()
	return continuing


func restored_shop_menu() -> Dictionary:
	if not _replay_episode_shop_binding.is_empty():
		return _replay_episode_shop_menu.duplicate(true) if _replay_episode_shop_current() else {}
	if not _replay_shop_route.is_empty():
		return (
			_replay_shop_route.menu.duplicate(true)
			if (
				is_instance_valid(backend)
				and backend.running()
				and backend.restored_replay_route_current(_replay_shop_route)
			)
			else {}
		)
	if not _restored_episode_shop_menu.is_empty():
		return (
			_restored_episode_shop_menu.duplicate(true)
			if (
				is_instance_valid(backend)
				and backend.running()
				and backend.restored_episode_shop_menu() == _restored_episode_shop_menu
			)
			else {}
		)
	if not is_instance_valid(backend) or not backend.running() or _restored_shop_menu.is_empty():
		return {}
	return _restored_shop_menu.duplicate(true) if backend.restored_shop_menu() == _restored_shop_menu else {}


func restored_shop_choice_checkpoint() -> Dictionary:
	if not _replay_episode_shop_binding.is_empty():
		return {}
	if not _replay_shop_route.is_empty():
		return {}
	if not _restored_episode_shop_menu.is_empty():
		return {}
	return _restored_shop_choice.duplicate(true) if not restored_shop_menu().is_empty() else {}


func _drive_restored_shop() -> void:
	var current: Node = current_scene.call()
	if (
		current != null
		and (current.scene_file_path not in [ARCADE_SCENE, LOBBY_SCENE, "res://scenes/network_options.tscn"])
	):
		_end_progress("restored_shop_scene_replaced")
		return
	if restored_shop_menu().is_empty():
		_end_progress("restored_shop_source_changed")
		return
	var choice: Dictionary = backend.restored_shop_start_checkpoint()
	if choice.is_empty() or not _restored_shop_choice.is_empty():
		return
	_restored_shop_choice = choice
	selecting_arcade = false
	_progress = Progress.CHOOSING
	last_player_exit = "restored_shop_start_agreed"
	_move_progress_scene(LOBBY_SCENE)
	changed.emit()
	if choice.choice.get("kind") == "episode_end" and not _restored_ending_queued:
		_restored_ending_queued = true
		_open_restored_ending.call_deferred(backend.get_instance_id(), _progress_generation, choice.digest)


func _open_restored_ending(expected_backend: int, generation: int, choice: String) -> void:
	_restored_ending_queued = false
	if (
		_stopping
		or generation != _progress_generation
		or not continuing
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or restored_shop_choice_checkpoint().get("digest") != choice
	):
		return
	if not begin_restored_episode_ending():
		_end_progress("restored_ending_entry_failed")


func begin_restored_episode_ending() -> bool:
	if platform_name.call() != "Android" or mini_game_return_checkpoint().is_empty():
		return false
	if not apply_mini_game_campaign() or not backend.prepare_restored_episode_ending_plan():
		return false
	var plan: Dictionary = backend.restored_episode_ending_plan()
	if plan.is_empty():
		return false
	if is_instance_valid(_restored_ending_scene):
		return _restored_ending_source == plan.digest
	if not backend.enable_restored_episode_effect_handoff(plan.digest):
		return false
	_detach_progress_player()
	continuing = true
	_progress_generation += 1
	_progress = Progress.RESTORED_ENDING
	_restored_ending_source = plan.digest
	_restored_ending_checkpoint.clear()
	_restored_effect_handoff = null
	_restored_effect_checkpoint.clear()
	var current: Node = current_scene.call()
	if current != null and current.scene_file_path == LOBBY_SCENE:
		current.set("_handoff", true)
	var scene: Node = scene_change.call(RESTORED_ENDING_SCENE, _prepare_restored_ending_owner)
	if scene == null:
		_release_restored_ending()
		return false
	last_player_exit = "restored_episode_ending_entered"
	changed.emit()
	return true


func _prepare_restored_ending_owner(scene: Node) -> bool:
	if not scene.bind(backend, 1):
		return false
	_restored_ending_scene = scene
	scene.completed.connect(_restored_ending_finished.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_restored_ending_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _restored_ending_finished(owner: int, generation: int) -> void:
	if (
		generation != _progress_generation
		or not is_instance_valid(_restored_ending_scene)
		or _restored_ending_scene.get_instance_id() != owner
		or not is_instance_valid(backend)
	):
		return
	var receipt: Dictionary = backend.restored_episode_ending_receipt()
	if receipt.is_empty() or receipt.source != _restored_ending_source:
		_restored_ending_failed("restored_ending_receipt_missing", owner, generation)
		return
	var checkpoint := {
		"plan": backend.restored_episode_ending_plan(),
		"receipt": receipt,
		"campaign": backend.mini_game_campaign_state().digest,
		"held": true,
		"effects_applied": false
	}
	checkpoint["digest"] = StoryData.digest(checkpoint)
	_restored_ending_checkpoint = checkpoint
	_progress = Progress.RESTORED_ENDING_WAIT
	last_player_exit = "restored_episode_ending_agreed"
	changed.emit()


func _restored_ending_failed(reason: String, owner: int, generation: int) -> void:
	_end_restored_ending.call_deferred(reason, owner, generation)


func _end_restored_ending(reason: String, owner: int, generation: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(_restored_ending_scene)
		and _restored_ending_scene.get_instance_id() == owner
	):
		_end_progress(reason)


func _drive_restored_ending() -> void:
	if current_scene.call() != _restored_ending_scene:
		_end_progress("restored_ending_scene_replaced")
	elif backend.restored_episode_ending_plan().get("digest") != _restored_ending_source:
		_end_progress("restored_ending_source_changed")
	else:
		_queue_restored_effect_handoff()
		_queue_restored_high_scores()


func _queue_restored_effect_handoff() -> void:
	if _restored_effect_queued or _restored_ending_checkpoint.is_empty() or not _restored_effect_checkpoint.is_empty():
		return
	_restored_effect_queued = true
	_advance_restored_effect_handoff.call_deferred(
		backend.get_instance_id(),
		_restored_ending_scene.get_instance_id(),
		_progress_generation,
		_restored_ending_source
	)


func _advance_restored_effect_handoff(expected_backend: int, owner: int, generation: int, source: String) -> void:
	if generation != _progress_generation:
		return
	_restored_effect_queued = false
	if (
		_stopping
		or not continuing
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or not is_instance_valid(_restored_ending_scene)
		or _restored_ending_scene.get_instance_id() != owner
		or current_scene.call() != _restored_ending_scene
		or source != _restored_ending_source
		or restored_episode_ending_checkpoint().is_empty()
	):
		return
	if _restored_effect_handoff == null:
		_restored_effect_handoff = RestoredEffectHandoff.new()
	if not _restored_effect_handoff.advance(backend, source, Time.get_ticks_msec()):
		if not _restored_effect_handoff.error.is_empty():
			_end_progress(_restored_effect_handoff.error)
		return
	_restored_effect_checkpoint = _restored_effect_handoff.checkpoint()
	_progress = Progress.RESTORED_EFFECTS_WAIT
	last_player_exit = "restored_episode_effects_published"
	changed.emit()


func restored_episode_effect_checkpoint() -> Dictionary:
	if not is_instance_valid(backend) or not backend.running() or _restored_effect_checkpoint.is_empty():
		return {}
	if (
		restored_episode_ending_checkpoint().is_empty()
		or not backend.restored_episode_effects_published()
		or backend.restored_episode_effect_receipt() != _restored_effect_checkpoint.profile
	):
		return {}
	return _restored_effect_checkpoint.duplicate(true)


func _queue_restored_high_scores() -> void:
	if (
		_restored_high_score_queued
		or is_instance_valid(_restored_high_score_scene)
		or _restored_effect_checkpoint.is_empty()
	):
		return
	_restored_high_score_queued = true
	_open_restored_high_scores.call_deferred(
		backend.get_instance_id(), _restored_ending_scene.get_instance_id(), _progress_generation
	)


func _open_restored_high_scores(expected_backend: int, owner: int, generation: int) -> void:
	if generation != _progress_generation:
		return
	_restored_high_score_queued = false
	if (
		_stopping
		or not continuing
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or not is_instance_valid(_restored_ending_scene)
		or _restored_ending_scene.get_instance_id() != owner
		or current_scene.call() != _restored_ending_scene
		or restored_episode_effect_checkpoint().is_empty()
	):
		return
	_release_restored_ending()
	_progress_generation += 1
	_progress = Progress.RESTORED_HIGH_SCORES
	if scene_change.call(RESTORED_HIGH_SCORE_SCENE, _prepare_restored_high_score_owner) == null:
		_end_progress("restored_high_score_scene_failed")


func _prepare_restored_high_score_owner(scene: Node) -> bool:
	if not scene.bind(backend, 1):
		return false
	_restored_high_score_scene = scene
	scene.completed.connect(_restored_high_scores_finished.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_restored_high_score_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _restored_high_scores_finished(owner: int, generation: int) -> void:
	if (
		generation != _progress_generation
		or not is_instance_valid(_restored_high_score_scene)
		or _restored_high_score_scene.get_instance_id() != owner
	):
		return
	if not backend.high_scores_complete():
		_restored_high_score_failed("restored_high_score_receipt_missing", owner, generation)
		return
	var checkpoint := {"ending": _restored_ending_source, "stage": backend.high_scores_for_view(), "held": true}
	checkpoint["digest"] = StoryData.digest(checkpoint)
	_restored_high_score_checkpoint = checkpoint
	_progress = Progress.RESTORED_HIGH_SCORES_WAIT
	last_player_exit = "restored_episode_high_scores_agreed"
	changed.emit()


func _restored_high_score_failed(reason: String, owner: int, generation: int) -> void:
	_end_restored_high_scores.call_deferred(reason, owner, generation)


func _end_restored_high_scores(reason: String, owner: int, generation: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(_restored_high_score_scene)
		and _restored_high_score_scene.get_instance_id() == owner
	):
		_end_progress(reason)


func _drive_restored_high_scores() -> void:
	if current_scene.call() != _restored_high_score_scene:
		_end_progress("restored_high_score_scene_replaced")
	elif backend.restored_episode_ending_plan().get("digest") != _restored_ending_source:
		_end_progress("restored_high_score_source_changed")
	else:
		_queue_restored_post_scores()


func _queue_restored_post_scores() -> void:
	if (
		_restored_post_score_queued
		or _restored_high_score_checkpoint.is_empty()
		or not _restored_post_score_checkpoint.is_empty()
	):
		return
	_restored_post_score_queued = true
	_route_restored_post_scores.call_deferred(
		backend.get_instance_id(), _restored_high_score_scene.get_instance_id(), _progress_generation
	)


func _route_restored_post_scores(expected_backend: int, owner: int, generation: int) -> void:
	if generation != _progress_generation:
		return
	_restored_post_score_queued = false
	if (
		_stopping
		or not continuing
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or not is_instance_valid(_restored_high_score_scene)
		or _restored_high_score_scene.get_instance_id() != owner
		or current_scene.call() != _restored_high_score_scene
		or restored_episode_high_score_checkpoint().is_empty()
	):
		return
	var route: Dictionary = backend.restored_post_score_route()
	if route.is_empty() or route.ending != _restored_ending_source:
		_end_progress("restored_post_score_source_changed")
		return
	if not route.credits_required:
		_hold_restored_post_scores(route, {})
		return
	_restored_high_score_scene.release()
	_restored_high_score_scene = null
	_progress_generation += 1
	_progress = Progress.RESTORED_CREDITS
	if scene_change.call(RESTORED_CREDITS_SCENE, _prepare_restored_credits_owner) == null:
		_end_progress("restored_credits_scene_failed")


func _prepare_restored_credits_owner(scene: Node) -> bool:
	if not scene.bind(backend, 1):
		return false
	_restored_credits_scene = scene
	scene.completed.connect(_restored_credits_finished.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_restored_credits_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _restored_credits_finished(owner: int, generation: int) -> void:
	if (
		generation != _progress_generation
		or not is_instance_valid(_restored_credits_scene)
		or _restored_credits_scene.get_instance_id() != owner
	):
		return
	var receipt: Dictionary = backend.restored_credits_receipt()
	var route: Dictionary = backend.restored_post_score_route()
	if receipt.is_empty() or route.is_empty() or receipt.source != _restored_ending_source:
		_restored_credits_failed("restored_credits_receipt_missing", owner, generation)
		return
	_hold_restored_post_scores(route, receipt)


func _hold_restored_post_scores(route: Dictionary, receipt: Dictionary) -> void:
	_restored_post_score_checkpoint = {"route": route.duplicate(true), "credits": receipt.duplicate(true), "held": true}
	_restored_post_score_checkpoint["digest"] = StoryData.digest(_restored_post_score_checkpoint)
	_progress = Progress.RESTORED_POST_SCORES_WAIT
	last_player_exit = "restored_episode_post_scores_agreed"
	changed.emit()


func _restored_credits_failed(reason: String, owner: int, generation: int) -> void:
	_end_restored_credits.call_deferred(reason, owner, generation)


func _end_restored_credits(reason: String, owner: int, generation: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(_restored_credits_scene)
		and _restored_credits_scene.get_instance_id() == owner
	):
		_end_progress(reason)


func _drive_restored_credits() -> void:
	if current_scene.call() != _restored_credits_scene:
		_end_progress("restored_credits_scene_replaced")
	elif backend.restored_episode_ending_plan().get("digest") != _restored_ending_source:
		_end_progress("restored_credits_source_changed")


func restored_post_score_checkpoint() -> Dictionary:
	if not is_instance_valid(backend) or not backend.running() or _restored_post_score_checkpoint.is_empty():
		return {}
	var owned := _restored_post_score_checkpoint
	if backend.restored_post_score_route() != owned.route:
		return {}
	if owned.route.credits_required and backend.restored_credits_receipt() != owned.credits:
		return {}
	return owned.duplicate(true)


func restored_episode_high_score_checkpoint() -> Dictionary:
	if (
		not is_instance_valid(backend)
		or not backend.running()
		or not backend.high_scores_complete()
		or _restored_high_score_checkpoint.is_empty()
	):
		return {}
	return (
		_restored_high_score_checkpoint.duplicate(true)
		if backend.high_scores_for_view() == _restored_high_score_checkpoint.stage
		else {}
	)


func restored_episode_ending_checkpoint() -> Dictionary:
	if not is_instance_valid(backend) or not backend.running() or _restored_ending_checkpoint.is_empty():
		return {}
	return (
		_restored_ending_checkpoint.duplicate(true)
		if backend.restored_episode_ending_receipt() == _restored_ending_checkpoint.receipt
		else {}
	)


func _release_restored_ending() -> void:
	if is_instance_valid(_restored_ending_scene):
		_restored_ending_scene.release()
	_restored_ending_scene = null


func _queue_restored_transition() -> void:
	if (
		_restored_transition_queued
		or is_instance_valid(_restored_announcement_scene)
		or _restored_post_score_checkpoint.is_empty()
	):
		return
	if not is_instance_valid(backend) or not backend.running():
		return
	var owner: Node = (
		_restored_credits_scene if is_instance_valid(_restored_credits_scene) else _restored_high_score_scene
	)
	if not is_instance_valid(owner):
		return
	_restored_transition_queued = true
	_route_restored_transition.call_deferred(backend.get_instance_id(), owner.get_instance_id(), _progress_generation)


func _route_restored_transition(expected_backend: int, owner: int, generation: int) -> void:
	if generation != _progress_generation:
		return
	_restored_transition_queued = false
	var held: Node = (
		_restored_credits_scene if is_instance_valid(_restored_credits_scene) else _restored_high_score_scene
	)
	if (
		_stopping
		or not continuing
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or not is_instance_valid(held)
		or held.get_instance_id() != owner
		or is_instance_valid(_restored_announcement_scene)
	):
		return
	if current_scene.call() != held:
		_end_progress("restored_transition_scene_replaced")
		return
	if restored_post_score_checkpoint().is_empty():
		_end_progress("restored_transition_checkpoint_changed")
		return
	if not _restored_transition.advance(backend, 1, Time.get_ticks_msec()):
		if not _restored_transition.error.is_empty():
			_end_progress(_restored_transition.error)
		return
	if backend.restored_agreed_next_episode() != _restored_transition.plan():
		_end_progress("restored_transition_plan_changed")
		return
	held.release()
	_restored_credits_scene = null
	_restored_high_score_scene = null
	_progress_generation += 1
	_progress = Progress.RESTORED_POST_SCORES_WAIT
	if scene_change.call(RESTORED_ANNOUNCEMENT_SCENE, _prepare_restored_announcement_owner) == null:
		_end_progress("restored_announcement_scene_failed")


func _prepare_restored_announcement_owner(scene: Node) -> bool:
	if not scene.bind(backend, 1):
		return false
	_restored_announcement_scene = scene
	scene.completed.connect(_restored_announcement_finished.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_restored_announcement_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _restored_announcement_finished(owner: int, generation: int) -> void:
	if (
		generation != _progress_generation
		or not is_instance_valid(_restored_announcement_scene)
		or _restored_announcement_scene.get_instance_id() != owner
		or current_scene.call() != _restored_announcement_scene
	):
		return
	var receipt: Dictionary = backend.restored_announcement_receipt()
	var plan: Dictionary = backend.restored_agreed_next_episode()
	if receipt.is_empty() or plan != _restored_transition.plan() or receipt.source != plan.get("digest"):
		_end_progress("restored_announcement_receipt_missing")
		return
	_restored_announcement_checkpoint = {"plan": plan.duplicate(true), "receipt": receipt.duplicate(true), "held": true}
	_restored_announcement_checkpoint["digest"] = StoryData.digest(_restored_announcement_checkpoint)
	last_player_exit = "restored_episode_announcement_agreed"
	changed.emit()


func _restored_announcement_failed(reason: String, owner: int, generation: int) -> void:
	_end_restored_announcement.call_deferred(reason, owner, generation)


func _end_restored_announcement(reason: String, owner: int, generation: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(_restored_announcement_scene)
		and _restored_announcement_scene.get_instance_id() == owner
	):
		_end_progress(reason)


func _drive_restored_announcement() -> void:
	if current_scene.call() != _restored_announcement_scene:
		_end_progress("restored_announcement_scene_replaced")
	elif backend.restored_agreed_next_episode() != _restored_transition.plan():
		_end_progress("restored_announcement_source_changed")
	elif not _restored_entry_checkpoint.is_empty():
		_queue_restored_player()
		_queue_restored_episode_shop()
	elif not _restored_announcement_checkpoint.is_empty():
		_queue_restored_entry()


func restored_announcement_checkpoint() -> Dictionary:
	if not is_instance_valid(backend) or not backend.running() or _restored_announcement_checkpoint.is_empty():
		return {}
	var owned := _restored_announcement_checkpoint.duplicate(true)
	if backend.restored_agreed_next_episode() != owned.plan or backend.restored_announcement_receipt() != owned.receipt:
		return {}
	return owned


func _queue_restored_entry() -> void:
	if (
		_restored_entry_queued
		or not _restored_entry_checkpoint.is_empty()
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or not is_instance_valid(_restored_announcement_scene)
		or _restored_announcement_checkpoint.is_empty()
	):
		return
	_restored_entry_queued = true
	_route_restored_entry.call_deferred(
		backend.get_instance_id(), _restored_announcement_scene.get_instance_id(), _progress_generation
	)


func _route_restored_entry(expected_backend: int, owner: int, generation: int) -> void:
	if generation != _progress_generation:
		return
	_restored_entry_queued = false
	if (
		_stopping
		or not continuing
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or not is_instance_valid(_restored_announcement_scene)
		or _restored_announcement_scene.get_instance_id() != owner
	):
		return
	if current_scene.call() != _restored_announcement_scene:
		_end_progress("restored_entry_scene_replaced")
		return
	if restored_announcement_checkpoint().is_empty():
		_end_progress("restored_entry_announcement_changed")
		return
	var route: Dictionary = backend.restored_episode_entry()
	if route.is_empty():
		_end_progress("restored_entry_source_changed")
		return
	if route.stage != "story":
		_hold_restored_entry(route)
		return
	_restored_announcement_scene.release()
	_restored_announcement_scene = null
	_progress_generation += 1
	if scene_change.call(RESTORED_ENTRY_STORY_SCENE, _prepare_restored_entry_story_owner) == null:
		_end_progress("restored_entry_story_scene_failed")


func _prepare_restored_entry_story_owner(scene: Node) -> bool:
	if not scene.bind(backend, 1):
		return false
	_restored_entry_story_scene = scene
	scene.completed.connect(_restored_entry_story_finished.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_restored_entry_story_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _restored_entry_story_finished(owner: int, generation: int) -> void:
	if (
		generation != _progress_generation
		or not is_instance_valid(_restored_entry_story_scene)
		or _restored_entry_story_scene.get_instance_id() != owner
		or current_scene.call() != _restored_entry_story_scene
	):
		return
	var route: Dictionary = backend.restored_episode_entry()
	if (
		not backend.restored_entry_story_complete()
		or route.is_empty()
		or route.stage not in ["level", "shop", "blocked"]
	):
		_end_progress("restored_entry_story_receipt_missing")
		return
	_hold_restored_entry(route)


func _hold_restored_entry(route: Dictionary) -> void:
	_restored_entry_checkpoint = {"route": route.duplicate(true), "held": true}
	_restored_entry_checkpoint["digest"] = StoryData.digest(_restored_entry_checkpoint)
	last_player_exit = "restored_episode_entry_agreed"
	changed.emit()


func _restored_entry_story_failed(reason: String, owner: int, generation: int) -> void:
	_end_restored_entry_story.call_deferred(reason, owner, generation)


func _end_restored_entry_story(reason: String, owner: int, generation: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(_restored_entry_story_scene)
		and _restored_entry_story_scene.get_instance_id() == owner
	):
		_end_progress(reason)


func _drive_restored_entry_story() -> void:
	if current_scene.call() != _restored_entry_story_scene:
		_end_progress("restored_entry_story_scene_replaced")
	elif backend.restored_episode_entry().is_empty():
		_end_progress("restored_entry_story_source_changed")
	elif not _restored_entry_checkpoint.is_empty():
		_queue_restored_player()
		_queue_restored_episode_shop()


func restored_entry_checkpoint() -> Dictionary:
	if not is_instance_valid(backend) or not backend.running() or _restored_entry_checkpoint.is_empty():
		return {}
	var owned := _restored_entry_checkpoint.duplicate(true)
	return owned if backend.restored_episode_entry() == owned.route else {}


func _queue_restored_episode_shop() -> void:
	if (
		_restored_episode_shop_queued
		or not _restored_episode_shop_menu.is_empty()
		or platform_name.call() != "Android"
		or _restored_entry_checkpoint.get("route", {}).get("stage") != "shop"
		or not is_instance_valid(backend)
	):
		return
	if backend.restored_episode_shop_menu().is_empty():
		return
	var owner: Node = (
		_restored_entry_story_scene if is_instance_valid(_restored_entry_story_scene) else _restored_announcement_scene
	)
	if not is_instance_valid(owner):
		return
	_restored_episode_shop_queued = true
	_open_restored_episode_shop.call_deferred(backend.get_instance_id(), owner.get_instance_id(), _progress_generation)


func _open_restored_episode_shop(expected_backend: int, owner: int, generation: int) -> void:
	if generation != _progress_generation:
		return
	_restored_episode_shop_queued = false
	var held: Node = (
		_restored_entry_story_scene if is_instance_valid(_restored_entry_story_scene) else _restored_announcement_scene
	)
	if (
		_stopping
		or not continuing
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or not is_instance_valid(held)
		or held.get_instance_id() != owner
		or not _restored_episode_shop_menu.is_empty()
	):
		return
	if current_scene.call() != held:
		_end_progress("restored_episode_shop_scene_replaced")
		return
	if restored_entry_checkpoint().get("route", {}).get("stage") != "shop":
		_end_progress("restored_episode_shop_entry_changed")
		return
	var menu: Dictionary = backend.restored_episode_shop_menu()
	if menu.is_empty():
		_end_progress("restored_episode_shop_source_changed")
		return
	held.release()
	_restored_entry_story_scene = null
	_restored_announcement_scene = null
	_restored_episode_shop_menu = menu.duplicate(true)
	_progress_generation += 1
	selected_episode = menu.episode
	selected_difficulty = menu.settings.initial_difficulty
	_progress = Progress.ARCADE
	selecting_arcade = backend.player_for_view() == 1
	arcade_row = 2
	options_row = 2
	last_player_exit = "restored_episode_shop_entered"
	_move_progress_scene(ARCADE_SCENE if selecting_arcade else LOBBY_SCENE)
	changed.emit()


func _drive_restored_episode_shop() -> void:
	var current: Node = current_scene.call()
	if (
		current == null
		or current.scene_file_path not in [ARCADE_SCENE, LOBBY_SCENE, "res://scenes/network_options.tscn"]
	):
		_end_progress("restored_episode_shop_scene_replaced")
		return
	if restored_shop_menu().is_empty():
		_end_progress("restored_episode_shop_source_changed")
		return
	var choice: Dictionary = backend.restored_episode_shop_start_result()
	if choice.is_empty():
		return
	if not _restored_episode_shop_choice.is_empty():
		if choice != _restored_episode_shop_choice:
			_end_progress("restored_episode_shop_choice_changed")
		else:
			_queue_restored_player()
			_queue_restored_after_shop()
		return
	_restored_episode_shop_choice = choice.duplicate(true)
	selecting_arcade = false
	selecting_options = false
	_progress = Progress.CHOOSING
	last_player_exit = "restored_episode_shop_start_agreed"
	_move_progress_scene(LOBBY_SCENE)
	changed.emit()
	_queue_restored_after_shop()


func restored_episode_shop_choice_checkpoint() -> Dictionary:
	if not is_instance_valid(backend) or not backend.running() or _restored_episode_shop_choice.is_empty():
		return {}
	return (
		_restored_episode_shop_choice.duplicate(true)
		if backend.restored_episode_shop_start_result() == _restored_episode_shop_choice
		else {}
	)


func _queue_restored_after_shop() -> void:
	if (
		_restored_after_shop_queued
		or is_instance_valid(_restored_after_shop_scene)
		or not _restored_after_shop_checkpoint.is_empty()
		or platform_name.call() != "Android"
		or _restored_episode_shop_choice.is_empty()
		or not is_instance_valid(backend)
	):
		return
	var current: Node = current_scene.call()
	if current == null or current.scene_file_path != LOBBY_SCENE:
		return
	_restored_after_shop_queued = true
	_open_restored_after_shop.call_deferred(backend.get_instance_id(), current.get_instance_id(), _progress_generation)


func _open_restored_after_shop(expected_backend: int, owner: int, generation: int) -> void:
	if generation != _progress_generation:
		return
	_restored_after_shop_queued = false
	if (
		_stopping
		or not continuing
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
		or is_instance_valid(_restored_after_shop_scene)
		or not _restored_after_shop_checkpoint.is_empty()
	):
		return
	var current: Node = current_scene.call()
	if current == null or current.get_instance_id() != owner or current.scene_file_path != LOBBY_SCENE:
		_end_progress("restored_after_shop_scene_replaced")
		return
	if restored_episode_shop_choice_checkpoint().is_empty():
		_end_progress("restored_after_shop_choice_changed")
		return
	var route: Dictionary = backend.restored_episode_after_shop()
	if route.is_empty():
		_end_progress("restored_after_shop_source_changed")
		return
	if route.stage != "story":
		_hold_restored_after_shop(route)
		return
	current.set("_handoff", true)
	_progress_generation += 1
	if scene_change.call(RESTORED_AFTER_STORY_SCENE, _prepare_restored_after_shop_owner) == null:
		_end_progress("restored_after_shop_story_scene_failed")


func _prepare_restored_after_shop_owner(scene: Node) -> bool:
	if not scene.bind(backend, 1):
		return false
	_restored_after_shop_scene = scene
	scene.completed.connect(_restored_after_shop_finished.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_restored_after_shop_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _restored_after_shop_finished(owner: int, generation: int) -> void:
	if (
		generation != _progress_generation
		or not is_instance_valid(_restored_after_shop_scene)
		or _restored_after_shop_scene.get_instance_id() != owner
		or current_scene.call() != _restored_after_shop_scene
	):
		return
	var route: Dictionary = backend.restored_episode_after_shop()
	if not backend.restored_after_shop_story_complete() or route.is_empty() or route.stage not in ["level", "blocked"]:
		_end_progress("restored_after_shop_story_receipt_missing")
		return
	_hold_restored_after_shop(route)


func _hold_restored_after_shop(route: Dictionary) -> void:
	_restored_after_shop_checkpoint = {"route": route.duplicate(true), "held": true}
	_restored_after_shop_checkpoint["digest"] = StoryData.digest(_restored_after_shop_checkpoint)
	last_player_exit = "restored_episode_after_shop_agreed"
	changed.emit()


func _restored_after_shop_failed(reason: String, owner: int, generation: int) -> void:
	_end_restored_after_shop.call_deferred(reason, owner, generation)


func _end_restored_after_shop(reason: String, owner: int, generation: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(_restored_after_shop_scene)
		and _restored_after_shop_scene.get_instance_id() == owner
	):
		_end_progress(reason)


func _drive_restored_after_shop_story() -> void:
	if current_scene.call() != _restored_after_shop_scene:
		_end_progress("restored_after_shop_story_scene_replaced")
	elif backend.restored_episode_after_shop().is_empty():
		_end_progress("restored_after_shop_story_source_changed")
	elif not _restored_after_shop_checkpoint.is_empty():
		_queue_restored_player()


func restored_after_shop_checkpoint() -> Dictionary:
	if not is_instance_valid(backend) or not backend.running() or _restored_after_shop_checkpoint.is_empty():
		return {}
	var owned := _restored_after_shop_checkpoint.duplicate(true)
	return owned if backend.restored_episode_after_shop() == owned.route else {}


func _restored_player_checkpoint() -> Dictionary:
	if not _restored_after_shop_checkpoint.is_empty():
		return restored_after_shop_checkpoint()
	return restored_entry_checkpoint() if _restored_entry_checkpoint.get("route", {}).get("stage") == "level" else {}


func _queue_restored_player() -> void:
	if (
		_restored_player_queued
		or _restored_player_loading
		or platform_name.call() != "Android"
		or not continuing
		or not is_instance_valid(backend)
	):
		return
	var held: Dictionary = (
		_restored_after_shop_checkpoint
		if not _restored_after_shop_checkpoint.is_empty()
		else _restored_entry_checkpoint
	)
	if held.get("route", {}).get("stage") != "level":
		return
	var current: Node = current_scene.call()
	if current == null:
		return
	_restored_player_queued = true
	_begin_restored_player_load.call_deferred(
		backend.get_instance_id(), current.get_instance_id(), _progress_generation
	)


func _begin_restored_player_load(owner: int, scene: int, generation: int) -> void:
	if generation != _progress_generation:
		return
	_restored_player_queued = false
	if (
		_stopping
		or not continuing
		or platform_name.call() != "Android"
		or not is_instance_valid(backend)
		or backend.get_instance_id() != owner
	):
		return
	var current: Node = current_scene.call()
	if current == null or current.get_instance_id() != scene:
		_end_progress("restored_player_scene_replaced")
		return
	var checkpoint := _restored_player_checkpoint()
	if checkpoint.get("route", {}).get("stage") != "level":
		return
	if not backend.running():
		_end_progress("restored_player_disconnected")
		return
	var manifest: Dictionary = backend.restored_episode_load_manifest()
	if manifest.is_empty():
		_end_progress("restored_player_manifest_changed")
		return
	_restored_player_manifest = manifest.duplicate(true)
	_restored_player_owner = current
	_restored_player_loading = true
	_restored_player_deadline = Time.get_ticks_msec() + RESTORED_LOAD_TIMEOUT_MS
	_restored_player_offered = false


func _drive_restored_player_load() -> void:
	if not is_instance_valid(_restored_player_owner) or current_scene.call() != _restored_player_owner:
		_end_progress("restored_player_scene_replaced")
		return
	if not backend.running():
		_end_progress("restored_player_disconnected")
		return
	if Time.get_ticks_msec() >= _restored_player_deadline:
		_end_progress("restored_player_load_timeout")
		return
	if backend.player_for_view() == 1 and not _restored_player_offered:
		_restored_player_offered = true
		if not backend.offer_restored_episode_load():
			_end_progress("restored_player_load_failed")
		return
	if not backend.restored_episode_load_complete_hint():
		return
	if (
		backend.restored_episode_load_manifest() != _restored_player_manifest
		or backend.restored_episode_load_receipt().is_empty()
		or _restored_player_checkpoint().is_empty()
	):
		_end_progress("restored_player_source_changed")
		return
	var current: Node = _restored_player_owner
	if current.has_method("release"):
		current.release()
	_detach_progress_player()
	if not backend.adopt_restored_episode():
		_end_progress("restored_player_adoption_failed")
		return
	if current.scene_file_path == LOBBY_SCENE:
		current.set("_handoff", true)
	selecting_arcade = false
	selecting_options = false
	_clear_restored_progress()
	if scene_change.call(PLAYER_SCENE, _prepare_player) == null:
		_end_progress("restored_player_bind_failed")
		return
	continuing = false
	_progress_generation += 1
	_progress = Progress.NONE
	_progress_queued = false
	_progress_candidate.clear()
	_progress_loading = false
	_progress_decision_requested = false
	_progress_choice_requested = false
	_clear_episode_load()
	_returning = false
	last_player_exit = "restored_episode_continued"
	changed.emit()


func begin_replay_high_scores() -> bool:
	if not _replay_post_route.is_empty():
		return false
	if _stopping or platform_name.call() != "Android" or not is_instance_valid(backend) or not backend.running():
		return false
	if is_instance_valid(_replay_high_score_scene):
		return _replay_score_owner_current()
	var publication := restored_replay_completion_checkpoint()
	if publication.is_empty():
		return false
	var inputs: Dictionary = backend.replay_high_score_inputs()
	if inputs.get("ending") != _replay_ending_checkpoint or inputs.get("publication") != publication:
		return false
	_replay_score_entry = inputs.duplicate(true)
	_replay_score_backend = backend.get_instance_id()
	_replay_score_checkpoint.clear()
	_progress_generation += 1
	continuing = true
	_progress = Progress.RESTORED_HIGH_SCORES
	_replay_score_entering = true
	_release_replay_ending()
	var scene: Node = scene_change.call(REPLAY_HIGH_SCORE_SCENE, _prepare_replay_high_score_owner)
	_replay_score_entering = false
	if scene == null:
		_release_replay_high_scores()
		_end_progress("replay_high_score_scene_failed")
		return false
	last_player_exit = "replay_high_scores_entered"
	changed.emit()
	return true


func _prepare_replay_high_score_owner(scene: Node) -> bool:
	if not _replay_score_source_current() or not scene.bind(backend, 1):
		return false
	_replay_high_score_scene = scene
	scene.completed.connect(_replay_high_scores_finished.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_replay_high_score_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _replay_score_source_current() -> bool:
	return (
		not _stopping
		and not _replay_score_entry.is_empty()
		and is_instance_valid(backend)
		and backend.running()
		and backend.get_instance_id() == _replay_score_backend
		and _replay_score_entry.ending.ending.digest == _replay_ending_source
		and backend.replay_high_score_inputs() == _replay_score_entry
	)


func _replay_score_owner_current() -> bool:
	return (
		is_instance_valid(_replay_high_score_scene)
		and current_scene.call() == _replay_high_score_scene
		and _replay_score_source_current()
	)


func _replay_high_scores_finished(owner: int, generation: int) -> void:
	if not _replay_post_route.is_empty():
		return
	if (
		generation != _progress_generation
		or not _replay_score_owner_current()
		or _replay_high_score_scene.get_instance_id() != owner
	):
		return
	var checkpoint: Dictionary = _replay_high_score_scene.checkpoint()
	if checkpoint.is_empty() or backend.replay_high_score_checkpoint() != checkpoint:
		_replay_high_score_failed("replay_high_score_receipt_missing", owner, generation)
		return
	_replay_score_checkpoint = checkpoint.duplicate(true)
	_progress = Progress.RESTORED_HIGH_SCORES_WAIT
	last_player_exit = "replay_high_scores_agreed"
	changed.emit()


func replay_session_high_score_checkpoint() -> Dictionary:
	if _replay_score_checkpoint.is_empty() or not _replay_score_owner_current():
		return {}
	var checkpoint: Dictionary = _replay_high_score_scene.checkpoint()
	return (
		checkpoint.duplicate(true)
		if checkpoint == _replay_score_checkpoint and backend.replay_high_score_checkpoint() == checkpoint
		else {}
	)


func _replay_high_score_failed(reason: String, owner: int, generation: int) -> void:
	_end_replay_high_scores.call_deferred(reason, owner, generation, _replay_score_backend)


func _end_replay_high_scores(reason: String, owner: int, generation: int, expected_backend: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(_replay_high_score_scene)
		and _replay_high_score_scene.get_instance_id() == owner
		and current_scene.call() == _replay_high_score_scene
		and is_instance_valid(backend)
		and backend.get_instance_id() == expected_backend
		and _replay_score_backend == expected_backend
	):
		_end_progress(reason)


func _drive_replay_high_scores() -> void:
	if backend.get_instance_id() != _replay_score_backend:
		_end_progress("replay_high_score_backend_replaced")
	elif current_scene.call() != _replay_high_score_scene:
		_end_progress("replay_high_score_scene_replaced")
	elif not backend.running() or not backend.restored_replay_route_current(_replay_ending_route):
		_end_progress("replay_high_score_source_changed")


func _release_replay_high_scores() -> void:
	if is_instance_valid(_replay_high_score_scene):
		_replay_high_score_scene.release()
	_replay_high_score_scene = null


func begin_replay_post_scores() -> bool:
	if _stopping or platform_name.call() != "Android" or not is_instance_valid(backend) or not backend.running():
		return false
	if not _replay_post_route.is_empty():
		return _replay_post_owner_current()
	if replay_session_high_score_checkpoint().is_empty():
		return false
	var route: Dictionary = backend.replay_post_score_route()
	if (
		route.is_empty()
		or route.ending != _replay_ending_source
		or route.high_score_checkpoint != _replay_score_checkpoint.digest
	):
		return false
	_replay_post_route = route.duplicate(true)
	_replay_post_checkpoint.clear()
	if not route.credits_required:
		_hold_replay_post_scores({})
		return true
	_progress_generation += 1
	_progress = Progress.RESTORED_CREDITS
	_replay_credits_entering = true
	_release_replay_high_scores()
	var scene: Node = scene_change.call(REPLAY_CREDITS_SCENE, _prepare_replay_credits_owner)
	_replay_credits_entering = false
	if scene == null:
		_release_replay_credits()
		_end_progress("replay_credits_scene_failed")
		return false
	last_player_exit = "replay_credits_entered"
	changed.emit()
	return true


func _replay_post_source_current() -> bool:
	return (
		not _replay_post_route.is_empty()
		and _replay_score_source_current()
		and backend.replay_high_score_checkpoint() == _replay_score_checkpoint
		and backend.replay_post_score_route() == _replay_post_route
	)


func _replay_post_owner_current() -> bool:
	if not _replay_post_source_current():
		return false
	if _replay_post_route.credits_required:
		return is_instance_valid(_replay_credits_scene) and current_scene.call() == _replay_credits_scene
	return _replay_score_owner_current() and not _replay_post_checkpoint.is_empty()


func _prepare_replay_credits_owner(scene: Node) -> bool:
	if not _replay_post_source_current() or not scene.bind(backend, 1):
		return false
	_replay_credits_scene = scene
	scene.completed.connect(_replay_credits_finished.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_replay_credits_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _replay_credits_finished(owner: int, generation: int) -> void:
	if (
		generation != _progress_generation
		or not is_instance_valid(_replay_credits_scene)
		or not _replay_post_owner_current()
		or _replay_credits_scene.get_instance_id() != owner
	):
		return
	var checkpoint: Dictionary = _replay_credits_scene.checkpoint()
	if (
		checkpoint.is_empty()
		or checkpoint.route != _replay_post_route.digest
		or checkpoint.credits != backend.replay_credits_receipt()
	):
		_replay_credits_failed("replay_credits_receipt_missing", owner, generation)
		return
	_hold_replay_post_scores(checkpoint)


func _hold_replay_post_scores(credits: Dictionary) -> void:
	if not _replay_post_checkpoint.is_empty():
		return
	_replay_post_checkpoint = {
		"domain": "replay_session_post_scores",
		"route": _replay_post_route.duplicate(true),
		"high_scores": _replay_score_checkpoint.duplicate(true),
		"credits_scene": credits.duplicate(true),
		"held": true,
	}
	_replay_post_checkpoint["digest"] = StoryData.digest(_replay_post_checkpoint)
	_progress = Progress.RESTORED_POST_SCORES_WAIT
	last_player_exit = "replay_post_scores_agreed"
	changed.emit()


func replay_session_post_score_checkpoint() -> Dictionary:
	if _replay_post_checkpoint.is_empty() or not _replay_post_owner_current():
		return {}
	var owned := _replay_post_checkpoint.duplicate(true)
	if owned.route != _replay_post_route or owned.high_scores != _replay_score_checkpoint:
		return {}
	if owned.route.credits_required:
		var checkpoint: Dictionary = _replay_credits_scene.checkpoint()
		if checkpoint != owned.credits_scene or checkpoint.get("credits") != backend.replay_credits_receipt():
			return {}
	elif not owned.credits_scene.is_empty() or replay_session_high_score_checkpoint().is_empty():
		return {}
	return owned.duplicate(true)


func _replay_credits_failed(reason: String, owner: int, generation: int) -> void:
	_end_replay_credits.call_deferred(reason, owner, generation, _replay_score_backend)


func _end_replay_credits(reason: String, owner: int, generation: int, expected_backend: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(_replay_credits_scene)
		and _replay_credits_scene.get_instance_id() == owner
		and current_scene.call() == _replay_credits_scene
		and is_instance_valid(backend)
		and backend.get_instance_id() == expected_backend
		and _replay_score_backend == expected_backend
	):
		_end_progress(reason)


func _drive_replay_credits() -> void:
	if backend.get_instance_id() != _replay_score_backend:
		_end_progress("replay_credits_backend_replaced")
	elif current_scene.call() != _replay_credits_scene:
		_end_progress("replay_credits_scene_replaced")
	elif not backend.running() or not backend.restored_replay_route_current(_replay_ending_route):
		_end_progress("replay_credits_source_changed")


func _release_replay_credits() -> void:
	if is_instance_valid(_replay_credits_scene):
		_replay_credits_scene.release()
	_replay_credits_scene = null


func prepare_replay_session_reward() -> bool:
	if _stopping or platform_name.call() != "Android":
		return false
	var post := replay_session_post_score_checkpoint()
	if post.is_empty():
		return false
	var source: Dictionary = backend.replay_reward_context()
	var credits: Dictionary = post.credits_scene.get("credits", {}) if post.route.credits_required else {}
	if (
		not ReplayReward.valid_context(source)
		or source.inputs != _replay_score_entry
		or source.completion != post.high_scores
		or source.credits != credits
		or ReplayReward.Post.build(source.inputs, source.completion) != post.route
	):
		return false
	var scene: Node = current_scene.call()
	var binding := {
		"backend": backend.get_instance_id(),
		"scene": scene.get_instance_id(),
		"generation": _progress_generation,
		"post_scores": post,
		"source": source,
	}
	if not _replay_reward_binding.is_empty() and _replay_reward_binding != binding:
		return false
	_replay_reward_binding = binding.duplicate(true)
	if not backend.prepare_replay_episode_reward():
		return false
	_record_replay_session_reward()
	return _replay_session_reward_binding_current()


func _replay_session_reward_binding_current() -> bool:
	var binding := _replay_reward_binding.duplicate(true)
	if binding.is_empty() or _stopping or _progress_generation != binding.generation:
		return false
	var scene: Node = current_scene.call()
	if (
		not is_instance_valid(backend)
		or not backend.running()
		or backend.get_instance_id() != binding.backend
		or not is_instance_valid(scene)
		or scene.get_instance_id() != binding.scene
		or replay_session_post_score_checkpoint() != binding.post_scores
	):
		return false
	return backend.replay_reward_context() == binding.source


func _replay_session_reward_value() -> Dictionary:
	if not _replay_session_reward_binding_current():
		return {}
	var binding := _replay_reward_binding.duplicate(true)
	var outcome: Dictionary = backend.replay_episode_reward_result()
	if not ReplayReward.valid(outcome, binding.source):
		return {}
	var agreement: Dictionary = backend.replay_episode_reward_checkpoint()
	var ending: Dictionary = binding.source.original.ending
	var expected := {
		"domain": "replay_reward_agreement",
		"source": binding.source.digest,
		"shared": binding.source.shared.digest,
		"outcome": outcome.digest,
		"context":
		{
			"player": backend.player_for_view(),
			"session": ending.session,
			"epoch": ending.epoch,
			"tick": ending.tick,
			"decision": 1
		},
		"held": true,
	}
	expected["digest"] = StoryData.digest(expected)
	if agreement != expected:
		return {}
	var value := {
		"domain": "replay_session_reward",
		"post_scores": binding.post_scores.digest,
		"source": binding.source.digest,
		"shared": binding.source.shared.digest,
		"outcome": outcome.duplicate(true),
		"agreement": agreement.duplicate(true),
		"held": true,
	}
	value["digest"] = StoryData.digest(value)
	return value


func _record_replay_session_reward() -> void:
	var value := _replay_session_reward_value()
	if value.is_empty() or not _replay_reward_checkpoint.is_empty():
		return
	_replay_reward_checkpoint = value
	last_player_exit = "replay_reward_agreed"
	changed.emit()


func replay_session_reward_checkpoint() -> Dictionary:
	if _replay_reward_checkpoint.is_empty():
		return {}
	var value := _replay_session_reward_value()
	return value.duplicate(true) if value == _replay_reward_checkpoint else {}


func _queue_replay_session_reward() -> void:
	if _replay_reward_observation_queued or _replay_reward_binding.is_empty():
		return
	_replay_reward_observation_queued = true
	_refresh_replay_session_reward.call_deferred(
		_replay_reward_binding.backend, _replay_reward_binding.scene, _replay_reward_binding.generation
	)


func _refresh_replay_session_reward(expected_backend: int, owner: int, generation: int) -> void:
	if (
		_replay_reward_binding.is_empty()
		or _replay_reward_binding.backend != expected_backend
		or _replay_reward_binding.scene != owner
		or _replay_reward_binding.generation != generation
	):
		return
	_replay_reward_observation_queued = false
	_record_replay_session_reward()


func replay_session_next_episode_preview(seed: String) -> Dictionary:
	if not ReplayNext.Config.hex_string(seed, 16):
		return {}
	var receipt := replay_session_reward_checkpoint()
	if receipt.is_empty():
		return {}
	var source: Dictionary = _replay_reward_binding.source.duplicate(true)
	var plan: Dictionary = backend.replay_next_episode_plan(seed)
	if plan.is_empty():
		return {}
	var builder := ReplayNext.new(Game.data_dir)
	if not builder.valid(plan, source, receipt.outcome) or replay_session_reward_checkpoint() != receipt:
		return {}
	return plan.duplicate(true)


func prepare_replay_session_next_episode() -> bool:
	if _stopping or platform_name.call() != "Android":
		return false
	var reward := replay_session_reward_checkpoint()
	if reward.is_empty():
		return false
	var source: Dictionary = backend.replay_next_episode_agreement_source()
	if (
		source.is_empty()
		or source.source != _replay_reward_binding.source
		or source.reward != reward.outcome
		or source.agreement != reward.agreement
	):
		return false
	var scene: Node = current_scene.call()
	var binding := {
		"backend": backend.get_instance_id(),
		"scene": scene.get_instance_id(),
		"generation": _progress_generation,
		"reward": reward,
		"source": source,
	}
	if not _replay_next_binding.is_empty() and _replay_next_binding != binding:
		return false
	_replay_next_binding = binding.duplicate(true)
	if not backend.prepare_replay_next_episode():
		return false
	_record_replay_session_next_episode()
	return _replay_session_next_binding_current()


func _replay_session_next_binding_current() -> bool:
	var binding := _replay_next_binding.duplicate(true)
	if binding.is_empty() or _stopping or _progress_generation != binding.generation:
		return false
	var scene: Node = current_scene.call()
	if (
		not is_instance_valid(backend)
		or not backend.running()
		or backend.get_instance_id() != binding.backend
		or not is_instance_valid(scene)
		or scene.get_instance_id() != binding.scene
		or replay_session_reward_checkpoint() != binding.reward
	):
		return false
	return backend.replay_next_episode_agreement_source() == binding.source


func _replay_session_next_value() -> Dictionary:
	if not _replay_session_next_binding_current():
		return {}
	var binding := _replay_next_binding.duplicate(true)
	var plan: Dictionary = backend.replay_next_episode_result()
	if plan.is_empty():
		return {}
	var builder := ReplayNext.new(Game.data_dir)
	if not builder.valid(plan, binding.source.source, binding.source.reward):
		return {}
	var agreement: Dictionary = backend.replay_next_episode_checkpoint()
	var expected := {
		"domain": "replay_next_episode_agreement",
		"source": binding.source.source.digest,
		"reward": binding.source.reward.digest,
		"reward_agreement": binding.source.agreement.digest,
		"plan": plan.digest,
		"context": binding.source.agreement.context.duplicate(true),
		"held": true,
	}
	expected["digest"] = StoryData.digest(expected)
	if agreement != expected or not _replay_session_next_binding_current():
		return {}
	var value := {
		"domain": "replay_session_next_episode",
		"reward": binding.reward.digest,
		"source": binding.source.source.digest,
		"plan": plan.duplicate(true),
		"agreement": agreement.duplicate(true),
		"held": true,
	}
	value["digest"] = StoryData.digest(value)
	return value


func _record_replay_session_next_episode() -> void:
	if not _replay_next_checkpoint.is_empty():
		return
	var value := _replay_session_next_value()
	if value.is_empty():
		return
	_replay_next_checkpoint = value
	last_player_exit = "replay_next_episode_agreed"
	changed.emit()


func replay_session_next_episode_checkpoint() -> Dictionary:
	if _replay_next_checkpoint.is_empty():
		return {}
	var value := _replay_session_next_value()
	return value.duplicate(true) if value == _replay_next_checkpoint else {}


func _queue_replay_session_next_episode() -> void:
	if _replay_next_observation_queued or _replay_next_binding.is_empty():
		return
	_replay_next_observation_queued = true
	_refresh_replay_session_next_episode.call_deferred(
		_replay_next_binding.backend, _replay_next_binding.scene, _replay_next_binding.generation
	)


func _refresh_replay_session_next_episode(expected_backend: int, owner: int, generation: int) -> void:
	if (
		_replay_next_binding.is_empty()
		or _replay_next_binding.backend != expected_backend
		or _replay_next_binding.scene != owner
		or _replay_next_binding.generation != generation
	):
		return
	_replay_next_observation_queued = false
	_record_replay_session_next_episode()


func begin_replay_announcement() -> bool:
	if (
		_stopping
		or platform_name.call() != "Android"
		or not continuing
		or not is_instance_valid(backend)
		or not backend.running()
	):
		return false
	if is_instance_valid(_replay_announcement_scene):
		return _replay_announcement_owner_current()
	var checkpoint := replay_session_next_episode_checkpoint()
	if checkpoint.is_empty():
		return false
	var source: Dictionary = backend.replay_announcement_source()
	if source.is_empty() or source.plan != checkpoint.plan or source.agreement != checkpoint.agreement:
		return false
	_replay_announcement_binding = {
		"backend": backend.get_instance_id(),
		"generation": _progress_generation + 1,
		"source": source.duplicate(true),
		"checkpoint": checkpoint.duplicate(true),
	}
	_progress_generation += 1
	_replay_announcement_entering = true
	_release_replay_credits()
	_release_replay_high_scores()
	_replay_next_binding.clear()
	_replay_next_checkpoint.clear()
	_replay_next_observation_queued = false
	_replay_reward_binding.clear()
	_replay_reward_checkpoint.clear()
	_replay_reward_observation_queued = false
	var scene: Node = scene_change.call(REPLAY_ANNOUNCEMENT_SCENE, _prepare_replay_announcement_owner)
	_replay_announcement_entering = false
	if scene == null or scene != _replay_announcement_scene or not _replay_announcement_owner_current():
		_end_progress("replay_announcement_scene_failed")
		return false
	last_player_exit = "replay_announcement_entered"
	changed.emit()
	return true


func _prepare_replay_announcement_owner(scene: Node) -> bool:
	if not scene is ReplayAnnouncementOwner or not scene.bind(backend, 1):
		return false
	_replay_announcement_scene = scene
	scene.completed.connect(_replay_announcement_finished.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_replay_announcement_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _replay_announcement_owner_current() -> bool:
	var binding := _replay_announcement_binding.duplicate(true)
	if binding.is_empty() or _stopping or _progress_generation != binding.generation:
		return false
	if (
		not is_instance_valid(backend)
		or not backend.running()
		or backend.get_instance_id() != binding.backend
		or not is_instance_valid(_replay_announcement_scene)
		or current_scene.call() != _replay_announcement_scene
	):
		return false
	return backend.replay_announcement_source() == binding.source


func _replay_announcement_finished(owner: int, generation: int) -> void:
	if (
		generation != _progress_generation
		or not is_instance_valid(_replay_announcement_scene)
		or _replay_announcement_scene.get_instance_id() != owner
		or not _replay_announcement_scene.get("_finished_here")
		or not _replay_announcement_owner_current()
	):
		return
	if not _replay_announcement_checkpoint.is_empty():
		return
	var receipt: Dictionary = backend.replay_announcement_receipt()
	var source: Dictionary = _replay_announcement_binding.source
	var descriptor := Gameplay.Announcement.build(source.plan)
	if (
		receipt != StoryData.receipt(descriptor, StoryData.final_context(descriptor.script, descriptor.context))
		or not _replay_announcement_owner_current()
	):
		_end_progress("replay_announcement_receipt_missing")
		return
	var value := {
		"domain": "replay_session_announcement",
		"next_episode": _replay_announcement_binding.checkpoint.digest,
		"plan": source.plan.duplicate(true),
		"receipt": receipt.duplicate(true),
		"held": true
	}
	value["digest"] = StoryData.digest(value)
	_replay_announcement_checkpoint = value
	last_player_exit = "replay_announcement_agreed"
	changed.emit()


func replay_session_announcement_checkpoint() -> Dictionary:
	if _replay_announcement_checkpoint.is_empty() or not _replay_announcement_owner_current():
		return {}
	var owned := _replay_announcement_checkpoint.duplicate(true)
	return owned if backend.replay_announcement_receipt() == owned.receipt else {}


func _replay_announcement_failed(reason: String, owner: int, generation: int) -> void:
	_end_replay_announcement.call_deferred(reason, owner, generation, _replay_announcement_binding.get("backend", 0))


func _end_replay_announcement(reason: String, owner: int, generation: int, expected_backend: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(backend)
		and backend.get_instance_id() == expected_backend
		and is_instance_valid(_replay_announcement_scene)
		and _replay_announcement_scene.get_instance_id() == owner
		and current_scene.call() == _replay_announcement_scene
	):
		_end_progress(reason)


func _release_replay_announcement() -> void:
	if is_instance_valid(_replay_announcement_scene):
		_replay_announcement_scene.release()
	_replay_announcement_scene = null


func begin_replay_entry_story() -> bool:
	if (
		_stopping
		or platform_name.call() != "Android"
		or not continuing
		or not is_instance_valid(backend)
		or not backend.running()
	):
		return false
	if is_instance_valid(_replay_entry_story_scene):
		return _replay_entry_story_owner_current()
	var announcement := replay_session_announcement_checkpoint()
	if announcement.is_empty():
		return false
	var source: Dictionary = backend.replay_announcement_source()
	var route: Dictionary = backend.replay_episode_entry()
	var context: Dictionary = backend.story_context()
	if (
		source.is_empty()
		or source.plan != announcement.plan
		or backend.replay_announcement_receipt() != announcement.receipt
		or route.get("stage") != "story"
		or route.get("source") != source.plan.digest
		or route.get("script") != source.plan.entry
		or not StoryData.valid_context(context)
	):
		return false
	_replay_entry_story_binding = {
		"backend": backend.get_instance_id(),
		"generation": _progress_generation + 1,
		"source": source.duplicate(true),
		"announcement": announcement.duplicate(true),
		"context": context.duplicate(),
		"route": route.duplicate(true)
	}
	_progress_generation += 1
	_replay_entry_story_entering = true
	_release_replay_announcement()
	_replay_announcement_binding.clear()
	_replay_announcement_checkpoint.clear()
	var scene: Node = scene_change.call(REPLAY_ENTRY_STORY_SCENE, _prepare_replay_entry_story_owner)
	_replay_entry_story_entering = false
	if scene == null or scene != _replay_entry_story_scene or not _replay_entry_story_owner_current():
		_end_progress("replay_entry_story_scene_failed")
		return false
	last_player_exit = "replay_entry_story_entered"
	changed.emit()
	return true


func _prepare_replay_entry_story_owner(scene: Node) -> bool:
	if not scene is ReplayEntryStoryOwner or not scene.bind(backend, 1):
		return false
	_replay_entry_story_scene = scene
	scene.completed.connect(_replay_entry_story_finished.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_replay_entry_story_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _replay_entry_story_owner_current() -> bool:
	var binding := _replay_entry_story_binding.duplicate(true)
	if binding.is_empty() or _stopping or _progress_generation != binding.generation:
		return false
	if (
		not is_instance_valid(backend)
		or not backend.running()
		or backend.get_instance_id() != binding.backend
		or not is_instance_valid(_replay_entry_story_scene)
		or current_scene.call() != _replay_entry_story_scene
	):
		return false
	return (
		backend.replay_announcement_source() == binding.source
		and backend.replay_announcement_receipt() == binding.announcement.receipt
		and backend.story_context() == binding.context
	)


func _replay_entry_story_finished(owner: int, generation: int) -> void:
	if (
		generation != _progress_generation
		or not is_instance_valid(_replay_entry_story_scene)
		or _replay_entry_story_scene.get_instance_id() != owner
		or not _replay_entry_story_scene.get("_local_finished")
		or not _replay_entry_story_owner_current()
	):
		return
	if not _replay_entry_story_checkpoint.is_empty():
		return
	var receipt: Dictionary = backend.replay_entry_story_receipt()
	var descriptor: Dictionary = backend.replay_entry_story_for_view()
	var route: Dictionary = backend.replay_episode_entry()
	var binding := _replay_entry_story_binding.duplicate(true)
	var expected := StoryData.prepare(
		binding.route.script, binding.source.plan.digest, binding.context, descriptor.get("background", "")
	)
	if (
		descriptor.is_empty()
		or descriptor != expected
		or receipt != StoryData.receipt(expected, StoryData.final_context(expected.script, expected.context))
		or route.get("story_receipt") != receipt
		or route.get("story") != descriptor
		or route.get("source") != binding.source.plan.digest
		or route.get("stage") not in ["shop", "level", "blocked"]
		or not route.get("request", {"invalid": true}).is_empty()
		or not _replay_entry_story_owner_current()
	):
		_end_progress("replay_entry_story_receipt_missing")
		return
	for field in ["settings", "script_inputs", "source_script_inputs", "carry", "history"]:
		if route.get(field) != binding.source.plan.get(field):
			_end_progress("replay_entry_story_destination_changed")
			return
	var value := {
		"domain": "replay_session_entry_story",
		"announcement": binding.announcement.digest,
		"route": route.duplicate(true),
		"receipt": receipt.duplicate(true),
		"held": true
	}
	value["digest"] = StoryData.digest(value)
	_replay_entry_story_checkpoint = value
	last_player_exit = "replay_entry_story_agreed"
	changed.emit()


func replay_session_entry_story_checkpoint() -> Dictionary:
	if _replay_entry_story_checkpoint.is_empty() or not _replay_entry_story_owner_current():
		return {}
	var value := _replay_entry_story_checkpoint.duplicate(true)
	return (
		value
		if backend.replay_entry_story_receipt() == value.receipt and backend.replay_episode_entry() == value.route
		else {}
	)


func _replay_entry_story_failed(reason: String, owner: int, generation: int) -> void:
	_end_replay_entry_story.call_deferred(reason, owner, generation, _replay_entry_story_binding.get("backend", 0))


func _end_replay_entry_story(reason: String, owner: int, generation: int, expected_backend: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(backend)
		and backend.get_instance_id() == expected_backend
		and is_instance_valid(_replay_entry_story_scene)
		and _replay_entry_story_scene.get_instance_id() == owner
		and current_scene.call() == _replay_entry_story_scene
	):
		_end_progress(reason)


func _release_replay_entry_story() -> void:
	if is_instance_valid(_replay_entry_story_scene):
		_replay_entry_story_scene.release()
	_replay_entry_story_scene = null


## Explicit original shop ownership; Start agreement begins only on host action.
func begin_replay_episode_shop() -> bool:
	if _stopping or platform_name.call() != "Android" or not continuing:
		return false
	if not _replay_episode_shop_binding.is_empty():
		return _replay_episode_shop_current()
	if not is_instance_valid(backend) or not backend.running():
		return false
	var prior := replay_session_entry_story_checkpoint()
	if prior.is_empty():
		prior = replay_session_announcement_checkpoint()
	if prior.is_empty():
		return false
	var source: Dictionary = backend.replay_episode_shop_agreement_source()
	var menu: Dictionary = backend.replay_episode_shop_menu()
	if source.is_empty() or menu.is_empty() or source.route.get("stage") != "shop":
		return false
	if prior.get("domain") == "replay_session_entry_story":
		if prior.get("route") != source.route or prior.get("receipt") != source.route.get("story_receipt"):
			return false
	elif (
		prior.get("domain") != "replay_session_announcement"
		or prior.get("receipt") != source.announcement
		or prior.get("plan") != source.source.plan
		or not source.route.get("story", {}).is_empty()
	):
		return false
	_progress_generation += 1
	_replay_episode_shop_binding = {
		"backend": backend.get_instance_id(),
		"generation": _progress_generation,
		"source": source.duplicate(true),
		"prior": prior.duplicate(true)
	}
	_replay_episode_shop_menu = menu.duplicate(true)
	_replay_episode_shop_entering = true
	_release_replay_entry_story()
	_replay_entry_story_binding.clear()
	_replay_entry_story_checkpoint.clear()
	_release_replay_announcement()
	_replay_announcement_binding.clear()
	_replay_announcement_checkpoint.clear()
	selected_episode = menu.episode
	selected_difficulty = source.source.plan.settings.initial_difficulty
	_progress = Progress.ARCADE
	selecting_arcade = backend.player_for_view() == 1
	selecting_options = false
	arcade_row = 2
	options_row = 2
	_move_progress_scene(ARCADE_SCENE if selecting_arcade else LOBBY_SCENE)
	_replay_episode_shop_entering = false
	if not _replay_episode_shop_current():
		_end_progress("replay_episode_shop_scene_failed")
		return false
	last_player_exit = "replay_episode_shop_entered"
	_queue_replay_episode_shop_observation()
	changed.emit()
	return true


func _replay_episode_shop_live() -> bool:
	var binding := _replay_episode_shop_binding
	var scene: Node = current_scene.call()
	return (
		not binding.is_empty()
		and not _stopping
		and continuing
		and binding.generation == _progress_generation
		and is_instance_valid(backend)
		and backend.get_instance_id() == binding.backend
		and backend.running()
		and is_instance_valid(scene)
		and scene.scene_file_path in [ARCADE_SCENE, LOBBY_SCENE, "res://scenes/network_options.tscn"]
	)


func _replay_episode_shop_current() -> bool:
	return (
		_replay_episode_shop_live()
		and backend.replay_episode_shop_agreement_source() == _replay_episode_shop_binding.source
		and backend.replay_episode_shop_menu() == _replay_episode_shop_menu
	)


func _queue_replay_episode_shop_observation() -> void:
	if _replay_episode_shop_observation_queued or _replay_episode_shop_binding.is_empty():
		return
	_replay_episode_shop_observation_queued = true
	_observe_replay_episode_shop.call_deferred(
		_replay_episode_shop_binding.backend, _replay_episode_shop_binding.generation
	)


func _observe_replay_episode_shop(expected_backend: int, generation: int) -> void:
	if (
		_replay_episode_shop_binding.is_empty()
		or generation != _progress_generation
		or not is_instance_valid(backend)
		or backend.get_instance_id() != expected_backend
	):
		return
	_replay_episode_shop_observation_queued = false
	if not _replay_player_loading.is_empty():
		return
	if not _replay_episode_shop_current():
		_end_progress("replay_episode_shop_source_changed")
		return
	if backend.player_for_view() == 2 and backend.replay_episode_shop_start_pending():
		if not backend.prepare_replay_episode_shop_start():
			_end_progress("replay_episode_shop_prepare_failed")
			return
	var result: Dictionary = backend.replay_episode_shop_start_result()
	var receipt: Dictionary = backend.replay_episode_shop_start_checkpoint()
	if result.is_empty() or receipt.is_empty():
		return
	if not _replay_episode_shop_current() or receipt.candidate != result.digest:
		_end_progress("replay_episode_shop_result_changed")
		return
	if not _replay_episode_shop_checkpoint.is_empty():
		return
	var value := {
		"domain": "replay_session_episode_shop",
		"binding":
		{
			"backend": _replay_episode_shop_binding.backend,
			"generation": _replay_episode_shop_binding.generation,
			"source": replay_episode_shop_source_identity(_replay_episode_shop_binding.source),
			"prior": _replay_episode_shop_binding.prior.digest
		},
		"menu": _replay_episode_shop_menu.duplicate(true),
		"choice": result.duplicate(true),
		"receipt": receipt.duplicate(true),
		"held": true
	}
	value["digest"] = StoryData.digest(value)
	if not session_checkpoint_sealed(value):
		_end_progress("replay_episode_shop_checkpoint_invalid")
		return
	_replay_episode_shop_checkpoint = value
	selecting_arcade = false
	selecting_options = false
	_progress = Progress.CHOOSING
	_move_progress_scene(LOBBY_SCENE)
	last_player_exit = "replay_episode_shop_start_agreed"
	changed.emit()


func replay_session_episode_shop_checkpoint() -> Dictionary:
	if not session_checkpoint_sealed(_replay_episode_shop_checkpoint) or not _replay_episode_shop_current():
		return {}
	var value := _replay_episode_shop_checkpoint.duplicate(true)
	return (
		value
		if (
			backend.replay_episode_shop_start_result() == value.choice
			and backend.replay_episode_shop_start_checkpoint() == value.receipt
		)
		else {}
	)


## Explicit original story ownership after the held, agreed replay shop Start.
func begin_replay_after_shop_story() -> bool:
	if (
		_stopping
		or platform_name.call() != "Android"
		or not continuing
		or not is_instance_valid(backend)
		or not backend.running()
	):
		return false
	if is_instance_valid(_replay_after_shop_story_scene):
		return _replay_after_shop_story_owner_current()
	var prior := replay_session_episode_shop_checkpoint()
	var previous: Node = current_scene.call()
	if (
		prior.is_empty()
		or not is_instance_valid(previous)
		or previous.scene_file_path != LOBBY_SCENE
		or selecting_arcade
		or selecting_options
	):
		return false
	var source := _replay_after_shop_current_source()
	var route: Dictionary = backend.replay_episode_after_shop()
	var context: Dictionary = source.get("source", {}).get("route", {}).get("story_receipt", {}).get(
		"context", backend.story_context()
	)
	if (
		source.is_empty()
		or prior.get("domain") != "replay_session_episode_shop"
		or not session_checkpoint_sealed(prior)
		or prior.get("held") != true
		or prior.get("choice") != source.choice
		or prior.get("receipt") != source.agreement
		or prior.get("binding", {}).get("source") != replay_episode_shop_source_identity(source.source)
		or prior.get("menu") != backend.replay_episode_shop_menu()
		or route.get("stage") != "story"
		or route.get("source") != source.choice.digest
		or route.get("script") != source.choice.script
		or route.get("held") != true
		or not route.get("request", {"invalid": true}).is_empty()
		or not StoryData.valid_context(context)
	):
		return false
	_replay_after_shop_story_binding = {
		"backend": backend.get_instance_id(),
		"generation": _progress_generation + 1,
		"source": source.duplicate(true),
		"prior": prior.duplicate(true),
		"context": context.duplicate(),
		"route": route.duplicate(true)
	}
	_progress_generation += 1
	_replay_after_shop_story_entering = true
	_replay_episode_shop_binding.clear()
	_replay_episode_shop_menu.clear()
	_replay_episode_shop_checkpoint.clear()
	_replay_episode_shop_observation_queued = false
	_detach_progress_player()
	previous.set("_handoff", true)
	var scene: Node = scene_change.call(REPLAY_AFTER_SHOP_STORY_SCENE, _prepare_replay_after_shop_story_owner)
	_replay_after_shop_story_entering = false
	if scene == null or scene != _replay_after_shop_story_scene or not _replay_after_shop_story_owner_current():
		_end_progress("replay_after_shop_story_scene_failed")
		return false
	last_player_exit = "replay_after_shop_story_entered"
	changed.emit()
	return true


func _replay_after_shop_current_source() -> Dictionary:
	if not is_instance_valid(backend) or not backend.running():
		return {}
	var source: Dictionary = backend.replay_episode_shop_agreement_source()
	var choice: Dictionary = backend.replay_episode_shop_start_result()
	var agreement: Dictionary = backend.replay_episode_shop_start_checkpoint()
	return (
		{"source": source, "choice": choice, "agreement": agreement}
		if (not source.is_empty() and not choice.is_empty() and not agreement.is_empty())
		else {}
	)


func _prepare_replay_after_shop_story_owner(scene: Node) -> bool:
	if not scene is ReplayAfterShopStoryOwner or not scene.bind(backend, 1):
		return false
	_replay_after_shop_story_scene = scene
	scene.completed.connect(_replay_after_shop_story_finished.bind(scene.get_instance_id(), _progress_generation))
	scene.failed.connect(_replay_after_shop_story_failed.bind(scene.get_instance_id(), _progress_generation))
	return true


func _replay_after_shop_story_owner_current() -> bool:
	var binding := _replay_after_shop_story_binding
	return (
		not binding.is_empty()
		and not _stopping
		and continuing
		and _progress_generation == binding.generation
		and is_instance_valid(backend)
		and backend.running()
		and backend.get_instance_id() == binding.backend
		and is_instance_valid(_replay_after_shop_story_scene)
		and current_scene.call() == _replay_after_shop_story_scene
		and _replay_after_shop_current_source() == binding.source
	)


func _replay_after_shop_story_finished(owner: int, generation: int) -> void:
	if (
		generation != _progress_generation
		or not is_instance_valid(_replay_after_shop_story_scene)
		or _replay_after_shop_story_scene.get_instance_id() != owner
		or not _replay_after_shop_story_scene.get("_local_finished")
		or not _replay_after_shop_story_owner_current()
		or not _replay_after_shop_story_checkpoint.is_empty()
	):
		return
	var receipt: Dictionary = backend.replay_after_shop_story_receipt()
	var descriptor: Dictionary = backend.replay_after_shop_story_for_view()
	var route: Dictionary = backend.replay_episode_after_shop()
	var binding := _replay_after_shop_story_binding
	var expected := StoryData.prepare(
		binding.source.choice.script, binding.source.choice.digest, binding.context, descriptor.get("background", "")
	)
	if (
		descriptor.is_empty()
		or descriptor != expected
		or receipt != StoryData.receipt(expected, StoryData.final_context(expected.script, expected.context))
		or route.get("story_receipt") != receipt
		or route.get("story") != descriptor
		or route.get("stage") not in ["level", "blocked"]
		or route.get("held") != true
		or not route.get("request", {"invalid": true}).is_empty()
		or not _replay_after_shop_story_owner_current()
	):
		_end_progress("replay_after_shop_story_receipt_missing")
		return
	for field in binding.route:
		if (
			field not in ["digest", "stage", "reason", "story", "story_receipt"]
			and route.get(field) != binding.route[field]
		):
			_end_progress("replay_after_shop_story_destination_changed")
			return
	var value := {
		"domain": "replay_session_after_shop_story",
		"shop": binding.prior.digest,
		"route": route.duplicate(true),
		"receipt": receipt.duplicate(true),
		"held": true
	}
	value["digest"] = StoryData.digest(value)
	if not session_checkpoint_sealed(value):
		_end_progress("replay_after_shop_story_checkpoint_invalid")
		return
	_replay_after_shop_story_checkpoint = value
	last_player_exit = "replay_after_shop_story_agreed"
	changed.emit()


func replay_session_after_shop_story_checkpoint() -> Dictionary:
	if (
		not session_checkpoint_sealed(_replay_after_shop_story_checkpoint)
		or not _replay_after_shop_story_owner_current()
	):
		return {}
	var value := _replay_after_shop_story_checkpoint.duplicate(true)
	return (
		value
		if (
			backend.replay_after_shop_story_receipt() == value.receipt
			and backend.replay_episode_after_shop() == value.route
		)
		else {}
	)


func _replay_after_shop_story_failed(reason: String, owner: int, generation: int) -> void:
	_end_replay_after_shop_story.call_deferred(
		reason, owner, generation, _replay_after_shop_story_binding.get("backend", 0)
	)


func _end_replay_after_shop_story(reason: String, owner: int, generation: int, expected_backend: int) -> void:
	if (
		generation == _progress_generation
		and is_instance_valid(backend)
		and backend.get_instance_id() == expected_backend
		and is_instance_valid(_replay_after_shop_story_scene)
		and _replay_after_shop_story_scene.get_instance_id() == owner
		and current_scene.call() == _replay_after_shop_story_scene
	):
		_end_progress(reason)


func _release_replay_after_shop_story() -> void:
	if is_instance_valid(_replay_after_shop_story_scene):
		_replay_after_shop_story_scene.release()
	_replay_after_shop_story_scene = null


## Canonical local receipt identity; full proof remains independently owned/validated.
static func replay_episode_shop_source_identity(source: Dictionary) -> Dictionary:
	var next: Dictionary = source.get("source", {})
	var prerequisite: Dictionary = next.get("prerequisite", {})
	var value := {
		"reward_source": prerequisite.get("source", {}).get("digest", ""),
		"reward": prerequisite.get("reward", {}).get("digest", ""),
		"reward_agreement": prerequisite.get("agreement", {}).get("digest", ""),
		"plan": next.get("plan", {}).get("digest", ""),
		"next_agreement": next.get("agreement", {}).get("digest", ""),
		"announcement": source.get("announcement", {}).get("digest", ""),
		"entry": source.get("route", {}).get("digest", "")
	}
	for digest in value.values():
		if not StoryData.Config.hex_string(digest, 64):
			return {}
	return value


static func session_checkpoint_sealed(value: Dictionary) -> bool:
	if not StoryData.Config.hex_string(value.get("digest"), 64):
		return false
	var body := value.duplicate(true)
	body.erase("digest")
	return StoryData.digest(body) == value.digest


## Current completed view evidence, never a caller-supplied backend receipt.
func _replay_player_checkpoint() -> Dictionary:
	if not is_instance_valid(backend) or not backend.running():
		return {}
	var current: Node = current_scene.call()
	if not is_instance_valid(current) or selecting_arcade or selecting_options:
		return {}
	var prior := {}
	var binding := {}
	var owner: Node
	var kind := ""
	if not _replay_after_shop_story_checkpoint.is_empty():
		kind = "after_story"
		prior = _replay_after_shop_story_checkpoint
		binding = _replay_after_shop_story_binding
		owner = _replay_after_shop_story_scene
	elif not _replay_episode_shop_checkpoint.is_empty():
		kind = "shop"
		prior = _replay_episode_shop_checkpoint
		binding = _replay_episode_shop_binding
		owner = current if current.scene_file_path == LOBBY_SCENE else null
	elif not _replay_entry_story_checkpoint.is_empty():
		kind = "entry_story"
		prior = _replay_entry_story_checkpoint
		binding = _replay_entry_story_binding
		owner = _replay_entry_story_scene
	elif not _replay_announcement_checkpoint.is_empty():
		kind = "announcement"
		prior = _replay_announcement_checkpoint
		binding = _replay_announcement_binding
		owner = _replay_announcement_scene
	var domains := {
		"after_story": "replay_session_after_shop_story",
		"shop": "replay_session_episode_shop",
		"entry_story": "replay_session_entry_story",
		"announcement": "replay_session_announcement"
	}
	if (
		kind.is_empty()
		or prior.get("domain") != domains.get(kind)
		or not session_checkpoint_sealed(prior)
		or prior.get("held") != true
		or owner != current
		or binding.get("backend") != backend.get_instance_id()
		or binding.get("generation") != _progress_generation
		or (kind == "announcement" and current.get("_finished_here") != true)
		or (kind in ["entry_story", "after_story"] and current.get("_local_finished") != true)
	):
		return {}
	var evidence: Dictionary = backend.replay_episode_load_snapshot()
	if evidence.is_empty():
		return {}
	var route: Dictionary = evidence.after if kind in ["shop", "after_story"] else evidence.entry
	if route.get("stage") != "level" or not route.get("request", {"invalid": true}).is_empty():
		return {}
	var shop_source := {"source": evidence.source, "announcement": evidence.announcement, "route": evidence.entry}
	match kind:
		"announcement":
			if (
				binding.get("source") != evidence.source
				or prior.get("plan") != evidence.source.plan
				or prior.get("receipt") != evidence.announcement
				or prior.get("next_episode") != binding.get("checkpoint", {}).get("digest")
			):
				return {}
		"entry_story":
			if (
				binding.get("source") != evidence.source
				or binding.get("announcement", {}).get("receipt") != evidence.announcement
				or prior.get("announcement") != binding.get("announcement", {}).get("digest")
				or prior.get("route") != route
				or prior.get("receipt") != route.story_receipt
			):
				return {}
		"shop":
			if (
				binding.get("source") != shop_source
				or prior.get("binding", {}).get("source") != replay_episode_shop_source_identity(shop_source)
				or prior.get("choice") != evidence.choice
				or prior.get("receipt") != evidence.agreement
				or prior.get("menu") != evidence.menu
			):
				return {}
		"after_story":
			var expected := {"source": shop_source, "choice": evidence.choice, "agreement": evidence.agreement}
			if (
				binding.get("source") != expected
				or prior.get("shop") != binding.get("prior", {}).get("digest")
				or prior.get("route") != route
				or prior.get("receipt") != route.story_receipt
			):
				return {}
	return {
		"kind": kind,
		"checkpoint": prior.duplicate(true),
		"route": route.duplicate(true),
		"manifest": evidence.manifest.duplicate(true)
	}


## Explicit entry is also used by the guarded deferred scheduler.
func begin_replay_episode_player() -> bool:
	if (
		_stopping
		or platform_name.call() != "Android"
		or not continuing
		or not is_instance_valid(backend)
		or not backend.running()
	):
		return false
	if not _replay_player_loading.is_empty():
		return _replay_player_live()
	_campaign_transport_grace(true)
	var checkpoint := _replay_player_checkpoint()
	if checkpoint.is_empty():
		return false
	var current: Node = current_scene.call()
	var manifest: Dictionary = checkpoint.manifest
	if manifest.is_empty():
		return false
	_replay_player_loading = {
		"backend": backend.get_instance_id(),
		"generation": _progress_generation,
		"scene": current.get_instance_id(),
		"checkpoint": checkpoint.duplicate(true),
		"manifest": manifest.duplicate(true),
		"deadline": Time.get_ticks_msec() + REPLAY_PLAYER_LOAD_TIMEOUT_MS,
		"stage": 0
	}
	last_player_exit = "replay_episode_loading"
	return true


func _replay_player_live() -> bool:
	var value := _replay_player_loading
	var current: Node = current_scene.call()
	return (
		not value.is_empty()
		and not _stopping
		and continuing
		and platform_name.call() == "Android"
		and is_instance_valid(backend)
		and backend.running()
		and backend.get_instance_id() == value.backend
		and _progress_generation == value.generation
		and is_instance_valid(current)
		and current.get_instance_id() == value.scene
		and not selecting_arcade
		and not selecting_options
	)


func _replay_player_source_current() -> bool:
	return _replay_player_live() and _replay_player_checkpoint() == _replay_player_loading.checkpoint


func _drive_replay_episode_player() -> void:
	if not _replay_player_live():
		var reason: String = backend.error if is_instance_valid(backend) else ""
		_end_progress(reason if not reason.is_empty() else "replay_player_owner_changed")
		return
	if Time.get_ticks_msec() >= _replay_player_loading.deadline:
		_end_progress("replay_player_load_timeout")
		return
	match _replay_player_loading.stage:
		0:
			if not _replay_player_source_current() or not backend.prepare_replay_episode_view_load():
				_end_progress("replay_player_preparation_failed")
				return
			_replay_player_loading.stage = 1
		1:
			if not _replay_player_source_current() or not backend.announce_replay_episode_view_load():
				_end_progress("replay_player_preflight_failed")
				return
			_replay_player_loading.stage = 2
		2:
			if not backend.replay_episode_view_load_ready_hint():
				return
			if backend.player_for_view() == 2:
				_replay_player_loading.stage = 3
				return
			if not _replay_player_source_current() or not backend.replay_episode_view_load_ready():
				_end_progress("replay_player_source_changed")
				return
			if backend.player_for_view() == 1 and not backend.offer_replay_episode_load():
				_end_progress("replay_player_load_failed")
				return
			_replay_player_loading.stage = 3
		3:
			if not backend.replay_episode_load_complete_hint():
				return
			var receipt: Dictionary = backend.replay_episode_load_receipt()
			if (
				_replay_player_checkpoint() != _replay_player_loading.checkpoint
				or not backend.replay_episode_view_load_ready_hint()
				or receipt.get("manifest") != _replay_player_loading.manifest.digest
			):
				_end_progress("replay_player_source_changed")
				return
			_replay_player_loading.stage = 4
		4:
			if _replay_player_checkpoint() != _replay_player_loading.checkpoint:
				_end_progress("replay_player_source_changed")
				return
			_finish_replay_episode_player()


func _finish_replay_episode_player() -> void:
	var current: Node = current_scene.call()
	if current.has_method("release"):
		current.release()
	_detach_progress_player()
	if not backend.adopt_replay_episode():
		_end_progress("replay_player_adoption_failed")
		return
	if current.scene_file_path == LOBBY_SCENE:
		current.set("_handoff", true)
	selecting_arcade = false
	selecting_options = false
	_progress_generation += 1
	_clear_restored_progress()
	if scene_change.call(PLAYER_SCENE, _prepare_player) == null:
		_end_progress("replay_player_bind_failed")
		return
	continuing = false
	_progress = Progress.NONE
	_progress_queued = false
	_progress_candidate.clear()
	_progress_loading = false
	_progress_decision_requested = false
	_progress_choice_requested = false
	_clear_episode_load()
	_returning = false
	last_player_exit = "replay_episode_continued"
	changed.emit()


# Retained receipts outlive their views. Only the active owner may advance.
func _replay_transition() -> String:
	if is_instance_valid(_replay_after_shop_story_scene):
		return "player" if _replay_after_shop_story_checkpoint.get("route", {}).get("stage") == "level" else ""
	if not _replay_episode_shop_binding.is_empty():
		return "start" if not _replay_episode_shop_checkpoint.is_empty() else ""
	if is_instance_valid(_replay_entry_story_scene):
		return "entry" if not _replay_entry_story_checkpoint.is_empty() else ""
	if is_instance_valid(_replay_announcement_scene):
		return "announcement" if not _replay_announcement_checkpoint.is_empty() else ""
	if is_instance_valid(_replay_high_score_scene) or is_instance_valid(_replay_credits_scene):
		if _replay_post_route.is_empty():
			return "post" if not _replay_score_checkpoint.is_empty() else ""
		if _replay_post_checkpoint.is_empty():
			return ""
		if _replay_reward_binding.is_empty():
			return "reward"
		if _replay_reward_checkpoint.is_empty():
			return ""
		if _replay_next_binding.is_empty():
			return "plan"
		return "announce" if not _replay_next_checkpoint.is_empty() else ""
	if (
		is_instance_valid(_replay_ending_scene)
		and not _replay_ending_checkpoint.is_empty()
		and is_instance_valid(backend)
	):
		return backend.replay_completion_hint()
	return ""


func _replay_transition_allowed() -> bool:
	return (
		continuing
		and not _stopping
		and not _leave_queued
		and _setup_error.is_empty()
		and not selecting_arcade
		and not selecting_options
		and _replay_player_loading.is_empty()
		and platform_name.call() == "Android"
		and is_instance_valid(backend)
		and backend.running()
	)


func _queue_replay_transition() -> void:
	if not _replay_transition_queued.is_empty() or not continuing:
		return
	var action := _replay_transition()
	if action.is_empty() or not _replay_transition_allowed():
		return
	var current: Node = current_scene.call()
	if not is_instance_valid(current):
		return
	var key := "%s:%s:%s:%s" % [backend.get_instance_id(), current.get_instance_id(), _progress_generation, action]
	if _replay_transition_seen == key:
		return
	if action in ["announcement", "entry", "start", "player"]:
		var preparation = backend.get("_preparation")
		if preparation == null or preparation.configuration().is_empty():
			return
	_replay_transition_queued = key
	_begin_replay_transition_checked.call_deferred(
		backend.get_instance_id(), current.get_instance_id(), _progress_generation, action, key
	)


func _begin_replay_transition_checked(owner: int, scene: int, generation: int, action: String, key: String) -> void:
	if key.is_empty() or _replay_transition_queued != key:
		return
	_replay_transition_queued = ""
	if generation != _progress_generation or not _replay_transition_allowed():
		return
	var current: Node = current_scene.call()
	if (
		backend.get_instance_id() != owner
		or not is_instance_valid(current)
		or current.get_instance_id() != scene
		or _replay_transition() != action
	):
		return
	_replay_transition_seen = key
	if not _advance_replay_transition(action) and generation == _progress_generation and continuing:
		_end_progress("replay_transition_failed_" + action)


func _advance_replay_completion(action: String) -> bool:
	if (
		restored_replay_session_ending_checkpoint().is_empty()
		or not backend.restored_replay_route_current(_replay_ending_route)
	):
		return false
	match action:
		"compare":
			# A finished view alone cannot authorize profile writes.
			if backend.restored_replay_episode_effect_descriptor().is_empty():
				return true
			if backend.player_for_view() == 1:
				return backend.propose_replay_episode_effect_comparison()
			return backend.prepare_replay_episode_effect_comparison()
		"profile":
			return backend.prepare_replay_episode_profile()
		"publish":
			return publish_replay_completion_metadata() and backend.announce_replay_publication()
		"scores":
			return begin_replay_high_scores()
	return false


func _advance_replay_transition(action: String) -> bool:
	match action:
		"compare", "profile", "publish", "scores":
			return _advance_replay_completion(action)
		"post":
			return begin_replay_post_scores()
		"reward":
			return prepare_replay_session_reward()
		"plan":
			return prepare_replay_session_next_episode()
		"announce":
			return begin_replay_announcement()
		"announcement", "entry", "start":
			var route: Dictionary = (
				backend.replay_episode_after_shop() if action == "start" else backend.replay_episode_entry()
			)
			match route.get("stage", ""):
				"story":
					return (
						begin_replay_after_shop_story()
						if action == "start"
						else action == "announcement" and begin_replay_entry_story()
					)
				"shop":
					return action != "start" and begin_replay_episode_shop()
				"level":
					return begin_replay_episode_player()
				"blocked":
					return true
		"player":
			return begin_replay_episode_player()
	return false


func _campaign_transport_grace(enabled: bool) -> void:
	if is_instance_valid(backend) and backend.running() and backend.has_method("set_loading_grace"):
		backend.set_loading_grace(enabled)

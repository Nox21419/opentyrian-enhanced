## Detached Android-profile simulation over ENet. Player scene/input/HUD wiring
## is separate; only explicit Ready, Start, capture and advance calls do work.
extends "res://scripts/network_preview_connection.gd"

const MiniHandoffWire := preload("res://scripts/network_mini_game_handoff_protocol.gd")
const MiniRunner := preload("res://scripts/network_mini_game_runner.gd")
const MiniTerminal := preload("res://scripts/network_mini_game_result.gd")
const MiniRestore := preload("res://scripts/network_mini_game_restore.gd")
const MiniReturn := preload("res://scripts/network_mini_game_return.gd")
const MiniCampaign := preload("res://scripts/network_mini_game_campaign.gd")
const RestoredShop := preload("res://scripts/network_mini_game_shop.gd")
const RestoredEnding := preload("res://scripts/network_mini_game_ending.gd")
const RestoredEndingWire := preload("res://scripts/network_mini_game_ending_protocol.gd")
const RestoredEffects := preload("res://scripts/network_mini_game_effects.gd")
const RestoredEffectWire := preload("res://scripts/network_mini_game_effect_protocol.gd")
const RestoredEffectAgreement := preload("res://scripts/network_mini_game_effect_agreement.gd")
const RestoredEffectExecutor := preload("res://scripts/network_mini_game_effect_executor.gd")
const RestoredEffectReceiptWire := preload("res://scripts/network_mini_game_effect_receipt_wire.gd")
const RestoredHighScoreConnection := preload("res://scripts/network_mini_game_high_score_connection.gd")
const RestoredHighScoreWire := preload("res://scripts/network_mini_game_high_score_wire.gd")
var _restored_high_scores: RefCounted
var _restored_high_score_source := ""
const RestoredPostScores := preload("res://scripts/network_mini_game_post_scores.gd")
const RestoredCreditsWire := preload("res://scripts/network_mini_game_credits_protocol.gd")
const RestoredAnnouncementWire := preload("res://scripts/network_mini_game_announcement_protocol.gd")
const RestoredEpisodeShop := preload("res://scripts/network_mini_game_episode_shop.gd")
const RestoredEpisodeShopWire := preload("res://scripts/network_mini_game_episode_shop_protocol.gd")
var _restored_episode_shop: RefCounted
const RestoredLoad := preload("res://scripts/network_mini_game_episode_load.gd")
const RestoredLoadPreparation := preload("res://scripts/network_mini_game_episode_preparation.gd")
const RestoredLoadWire := preload("res://scripts/network_mini_game_episode_load_protocol.gd")
const RestoredLoadSettings := preload("res://scripts/network_level_configuration.gd")
var _restored_pending_level: RefCounted
var _restored_pending_manifest := {}
var _restored_load_flow: RefCounted
var _restored_load_error := ""
var _restored_pending_view_ready := false
const RestoredAfterShop := preload("res://scripts/network_mini_game_episode_after_shop.gd")
const RestoredAfterStoryWire := preload("res://scripts/network_mini_game_after_shop_story_protocol.gd")
var _restored_after_shop_story: RefCounted
var _restored_after_shop_story_initial := {}
var _restored_after_shop_story_background := ""
var _restored_after_shop_story_entry := ""
var _restored_after_shop_story_early := {}
const RestoredEntry := preload("res://scripts/network_mini_game_episode_entry.gd")
const RestoredEntryStoryWire := preload("res://scripts/network_mini_game_entry_story_protocol.gd")
var _restored_entry_story: RefCounted
var _restored_entry_story_initial := {}
var _restored_entry_story_background := ""
var _restored_entry_story_announcement := ""
var _restored_entry_story_early := {}
var _restored_announcement: RefCounted
var _restored_announcement_plan := {}
var _restored_credits: RefCounted
var _restored_credits_route := {}
const RestoredReward := preload("res://scripts/network_mini_game_reward.gd")
const RestoredRewardAgreement := preload("res://scripts/network_mini_game_reward_agreement.gd")
const RestoredRewardWire := preload("res://scripts/network_mini_game_reward_protocol.gd")
const RestoredNext := preload("res://scripts/network_mini_game_next_episode.gd")
const RestoredNextAgreement := preload("res://scripts/network_mini_game_next_episode_agreement.gd")
const RestoredNextWire := preload("res://scripts/network_mini_game_next_episode_protocol.gd")
var _restored_reward: RefCounted
var _restored_reward_source := {}
var _restored_next_episode: RefCounted
var _restored_next_builder: RefCounted
var _restored_next_source := {}
var _restored_episode_effects: RefCounted
var _restored_effect_handoff_source := ""
var _restored_effect_offer_early := PackedByteArray()
var _restored_effect_offer_deadline := 0
var _restored_effect_ready_early := PackedByteArray()
var _restored_effect_ready_deadline := 0
var _restored_effect_agreement: RefCounted
var _restored_ending_builder: RefCounted
var _restored_ending_plan := {}
var _restored_ending_descriptor := {}
var _restored_ending_pages: RefCounted
var _restored_ending_early := PackedByteArray()
var _restored_ending_deadline := 0
var _restored_ending_receipt := {}
const RestoredShopWire := preload("res://scripts/network_mini_game_shop_protocol.gd")
var _restored_shop_builder: RefCounted
var _restored_shop_menu := {}
var _restored_shop_choice := {}
var _restored_shop_flow: RefCounted
var _restored_shop_early := PackedByteArray()
var _restored_shop_deadline := 0
const ReplayWire := preload("res://scripts/network_mini_game_replay_protocol.gd")
const ReplayAgreement := preload("res://scripts/network_mini_game_replay_agreement.gd")
const ReplayCheckpoint := preload("res://scripts/network_mini_game_replay_checkpoint.gd")
var _replay_flow: RefCounted
var _replay_checkpoint: RefCounted
var _replay_selection := -1
var _replay_early := PackedByteArray()
var _replay_deadline := 0
const ReplayPrepared := preload("res://scripts/network_mini_game_replay_preparation.gd")
const ReplayLoad := preload("res://scripts/network_mini_game_replay_load.gd")
const ReplayLoadWire := preload("res://scripts/network_mini_game_replay_load_protocol.gd")
var _replay_prepared: RefCounted
var _replay_load: RefCounted
var _replay_seed := ""
var _replay_load_early := PackedByteArray()
var _replay_load_deadline := 0
const ReplayHandoff := preload("res://scripts/network_mini_game_replay_handoff.gd")
const ReplayHandoffWire := preload("res://scripts/network_mini_game_replay_handoff_protocol.gd")
const ReplayFlight := preload("res://scripts/network_mini_game_replay_flight.gd")
const ReplayReturn := preload("res://scripts/network_mini_game_replay_return.gd")
var _replay_handoff: RefCounted
var _replay_handoff_early := PackedByteArray()
var _replay_handoff_deadline := 0
var _replay_view_ready := false
var _active_replay_flight: RefCounted
var _replay_local_return: RefCounted
const ReplayTerminal := preload("res://scripts/network_mini_game_replay_terminal_agreement.gd")
const ReplayTerminalWire := preload("res://scripts/network_mini_game_replay_terminal_protocol.gd")
var _replay_terminal_flow: RefCounted
var _replay_terminal_early := PackedByteArray()
var _replay_terminal_deadline := 0
const ReplayScreenWire := preload("res://scripts/network_mini_game_replay_screen_protocol.gd")
var _replay_screens: RefCounted
var _replay_screen_source := {}
const ReplayCampaign := preload("res://scripts/network_mini_game_replay_campaign.gd")
const ReplayRoute := preload("res://scripts/network_mini_game_replay_route.gd")
var _replay_return_route: RefCounted
var _replay_route_hint := {}
const ReplayEnding := preload("res://scripts/network_mini_game_replay_ending.gd")
const ReplayEffects := preload("res://scripts/network_mini_game_replay_effects.gd")
const ReplayEffectWire := preload("res://scripts/network_mini_game_replay_effect_protocol.gd")
const ReplayEffectAgreement := preload("res://scripts/network_mini_game_replay_effect_agreement.gd")
var _replay_effect_agreement: RefCounted
var _replay_effect_early := PackedByteArray()
var _replay_effect_deadline := 0
const ReplayProfileExecutor := preload("res://scripts/network_mini_game_replay_profile_executor.gd")
const ReplayProfileWire := preload("res://scripts/network_mini_game_replay_profile_wire.gd")
const ReplayEpisodeLoadAgreement := preload("res://scripts/network_mini_game_replay_episode_load_agreement.gd")
const ReplayEpisodeViewLoad := preload("res://scripts/network_mini_game_replay_episode_view_load.gd")
const ReplayEpisodeViewWire := preload("res://scripts/network_mini_game_replay_episode_view_protocol.gd")
var _replay_episode_view_load: RefCounted
var _replay_episode_view_early := {}
const ReplayEpisodePreparation := preload("res://scripts/network_mini_game_replay_episode_preparation.gd")
const ReplayEpisodeLoadWire := preload("res://scripts/network_mini_game_replay_episode_load_protocol.gd")
var _replay_episode_pending_level: RefCounted
var _replay_episode_pending_manifest := {}
var _replay_episode_load_flow: RefCounted
var _replay_episode_load_error := ""
var _replay_episode_pending_view_ready := false
const ReplayEpisodeShopAgreement := preload("res://scripts/network_mini_game_replay_episode_shop_agreement.gd")
const ReplayEpisodeShopWire := preload("res://scripts/network_mini_game_replay_episode_shop_protocol.gd")
var _replay_episode_shop: RefCounted
var _replay_episode_shop_early := {}
const ReplayAfterStory := preload("res://scripts/network_mini_game_replay_after_shop_story_connection.gd")
const ReplayAfterStoryWire := preload("res://scripts/network_mini_game_replay_after_shop_story_protocol.gd")
var _replay_after_story: RefCounted
var _replay_after_binding := {}
var _replay_after_early := {}
const ReplayEntryStory := preload("res://scripts/network_mini_game_replay_entry_story_connection.gd")
const ReplayEntryStoryWire := preload("res://scripts/network_mini_game_replay_entry_story_protocol.gd")
var _replay_entry_story: RefCounted
var _replay_entry_binding := {}
var _replay_entry_early := {}
const ReplayAnnouncement := preload("res://scripts/network_mini_game_replay_announcement_connection.gd")
const ReplayAnnouncementWire := preload("res://scripts/network_mini_game_replay_announcement_protocol.gd")
var _replay_announcement: RefCounted
var _replay_announcement_early := PackedByteArray()
var _replay_announcement_source := {}
var _replay_announcement_deadline := 0
const ReplayNextAgreement := preload("res://scripts/network_mini_game_replay_next_episode_agreement.gd")
const ReplayNextWire := preload("res://scripts/network_mini_game_replay_next_episode_protocol.gd")
var _replay_next_episode: RefCounted
var _replay_next_early := PackedByteArray()
var _replay_next_early_source := {}
var _replay_next_deadline := 0
const ReplayRewardAgreement := preload("res://scripts/network_mini_game_replay_reward_agreement.gd")
const ReplayRewardWire := preload("res://scripts/network_mini_game_replay_reward_protocol.gd")
var _replay_reward: RefCounted
var _replay_reward_early := PackedByteArray()
var _replay_reward_early_source := {}
var _replay_reward_deadline := 0
const ReplayPostScores := preload("res://scripts/network_mini_game_replay_post_scores.gd")
const ReplayCreditsWire := preload("res://scripts/network_mini_game_replay_credits_protocol.gd")
var _replay_credits: RefCounted
var _replay_credits_route := {}
var _replay_credits_early := PackedByteArray()
var _replay_credits_early_route := {}
var _replay_credits_deadline := 0
const ReplayScoreConnection := preload("res://scripts/network_mini_game_replay_high_score_connection.gd")
const ReplayScoreWire := preload("res://scripts/network_mini_game_replay_high_score_wire.gd")
var _replay_scores: RefCounted
const MAX_EARLY_REPLAY_SCORE_CONTROLS := 64
var _replay_score_controls: Array[PackedByteArray] = []
var _replay_score_early_inputs := {}
var _replay_score_early := PackedByteArray()
var _replay_score_deadline := 0
var _replay_profile: RefCounted
var _replay_profile_early := PackedByteArray()
var _replay_profile_deadline := 0
var _replay_ending_owner: RefCounted
var _replay_ending_binding := {}
const ReplayEndingWire := preload("res://scripts/network_mini_game_replay_ending_protocol.gd")
var _replay_ending_pages: RefCounted
var _replay_ending_source := {}
var _replay_ending_descriptor := {}
var _replay_ending_receipt := {}
var _replay_ending_early := PackedByteArray()
var _replay_ending_deadline := 0
const ReplayShopWire := preload("res://scripts/network_mini_game_replay_shop_protocol.gd")
const ReplayShopAgreement := preload("res://scripts/network_mini_game_replay_shop_agreement.gd")
var _replay_shop_flow: RefCounted
var _replay_shop_early := PackedByteArray()
var _replay_shop_deadline := 0
var _replay_application := {}
var _replay_application_source: RefCounted
var _mini_campaign_state := {}
const MiniScreenWire := preload("res://scripts/network_mini_game_screen_protocol.gd")
var _mini_screens: RefCounted
var _mini_screen_route := ""
var _mini_elapsed := 0
var _mini_return: RefCounted
const MiniRestoreWire := preload("res://scripts/network_mini_game_restore_protocol.gd")
var _mini_restore_flow: RefCounted
var _mini_restore_candidate := {}
var _mini_restore: RefCounted
var _mini_restore_receipt := {}
var _mini_handoff: RefCounted
var _mini_handoff_candidate := {}
var _mini_flight: MiniPrepared
var _mini_flight_descriptor := {}
var _mini_campaign_controls := {}
var _mini_view_config := {}
var _mini_early_ready := false
var _mini_terminal := MiniTerminal.new()

const MiniPrepared := preload("res://scripts/network_mini_game_preparation.gd")
const MiniLoad := preload("res://scripts/network_mini_game_load_agreement.gd")
const MiniLoadWire := preload("res://scripts/network_mini_game_load_protocol.gd")
var _mini_game_load: RefCounted

const MiniGame := preload("res://scripts/network_mini_game_connection.gd")
const MiniGameWire := preload("res://scripts/network_mini_game_protocol.gd")
var _mini_game: RefCounted

const Runner := preload("res://scripts/network_touch_runner.gd")
const Buffer := preload("res://scripts/network_input_buffer.gd")
const Wire := preload("res://scripts/network_protocol.gd")
const Config := preload("res://scripts/network_configuration.gd")
const PauseController := preload("res://scripts/network_pause.gd")
const Completion := preload("res://scripts/network_completion.gd")
const LevelResult := preload("res://scripts/network_level_result.gd")
const Continuation := preload("res://scripts/network_continuation.gd")
const CampaignCursor := preload("res://scripts/network_campaign_cursor.gd")
const LevelLoad := preload("res://scripts/network_level_load.gd")
const Next := preload("res://scripts/network_next_level.gd")
const StoryScript := preload("res://scripts/network_story_script.gd")
const StoryPages := preload("res://scripts/network_story_pages.gd")
const EpisodeLoad := preload("res://scripts/network_episode_load.gd")
const EpisodeLoadAgreement := preload("res://scripts/network_episode_load_agreement.gd")
const EpisodeLoadWire := preload("res://scripts/network_episode_load_protocol.gd")
const EpisodeEnd := preload("res://scripts/network_episode_end.gd")
const EpisodeHint := preload("res://scripts/network_episode_hint.gd")
const EpisodeScore := preload("res://scripts/network_episode_score.gd")
const HighScoreConnection := preload("res://scripts/network_high_score_connection.gd")
const HighScoreWire := preload("res://scripts/network_high_score_wire.gd")
const EffectExecutor := preload("res://scripts/network_episode_effect_executor.gd")
const EffectWire := preload("res://scripts/network_episode_effect_wire.gd")
const Credits := preload("res://scripts/network_episode_credits.gd")
const CreditsConnection := preload("res://scripts/network_episode_credits_connection.gd")
const CreditsWire := preload("res://scripts/network_credits_protocol.gd")
const Reward := preload("res://scripts/network_episode_reward.gd")
const RewardAgreement := preload("res://scripts/network_reward_agreement.gd")
const RewardWire := preload("res://scripts/network_reward_protocol.gd")
const Announcement := preload("res://scripts/network_episode_announcement.gd")
const AnnouncementConnection := preload("res://scripts/network_episode_announcement_connection.gd")
const AnnouncementWire := preload("res://scripts/network_announcement_protocol.gd")
var _announcement: RefCounted
var _announcement_sequence := 0
const EntryStory := preload("res://scripts/network_entry_story_connection.gd")
const EntryStoryWire := preload("res://scripts/network_entry_story_protocol.gd")
var _entry_story: RefCounted
var _entry_story_sequence := 0
var _entry_story_initial := {}
var _entry_story_background := ""
var _entry_story_announcement := ""
var _entry_story_early := {}
const AfterShop := preload("res://scripts/network_episode_after_shop.gd")
const AfterShopStory := preload("res://scripts/network_after_shop_story_connection.gd")
const AfterShopWire := preload("res://scripts/network_after_shop_story_protocol.gd")
var _after_shop_story: RefCounted
var _after_shop_story_sequence := 0
var _after_shop_story_initial := {}
var _after_shop_story_background := ""
var _after_shop_story_entry := ""
var _after_shop_story_early := {}
const EpisodeShopAgreement := preload("res://scripts/network_episode_shop_agreement.gd")
const EpisodeShopWire := preload("res://scripts/network_episode_shop_protocol.gd")
var _episode_shop: RefCounted
var _episode_shop_sequence := 0
const EpisodeShop := preload("res://scripts/network_episode_shop.gd")
const EpisodeEntry := preload("res://scripts/network_episode_entry.gd")
const NextEpisode := preload("res://scripts/network_next_episode.gd")
const NextEpisodeAgreement := preload("res://scripts/network_next_episode_agreement.gd")
const NextEpisodeWire := preload("res://scripts/network_next_episode_protocol.gd")
var _next_episode: RefCounted
var _next_episode_sequence := 0
var _reward: RefCounted
var _reward_sequence := 0
var _credits: RefCounted
var _credits_sequence := 0
var _episode_effects: RefCounted
var _high_scores := HighScoreConnection.new()
var _episode_observer: RefCounted
var _episode_observer_failure := ""
var _episode_history := {}
var _pending_episode: RefCounted
var _pending_episode_manifest := {}
var _pending_episode_sequence := 0
var _episode_preparation_error := ""
var _episode_load_agreement: RefCounted
var _episode_load_sequence := 0
var _pending_episode_view_ready := false
var _episode_adoption := {}
var _episode_notifications: Array[int] = []
var _runner := Runner.new()
var _activated := false
var _view_local := false
var _view_remote := false
var _pause := PauseController.new()
var _completion := Completion.new()
var _level_result := LevelResult.new()
var _continuation := Continuation.new()
var _campaign_cursor: RefCounted
var _continuation_candidates := {}
var _level_load := LevelLoad.new()
var _pending_preparation: RefCounted
var _load_sequence := 0
var _active_context := {}
var _active_request := {}
var _view_borrows := {}
var _pending_view_ready := false
var _awaiting_new_views := false
var _story_pages := {}
var _story_descriptors := {}
var _story_early := {}
var _story_receipts := {}
var _story_context := {"warning_red": false, "use_last_bank": false}


func _ready() -> void:
	super._ready()
	_connection.gameplay_packet_received.connect(_receive_input)


func stop() -> void:
	_clear_mini_game()
	_episode_adoption.clear()
	discard_next_episode_level()
	_episode_history.clear()
	_episode_observer = null
	_episode_observer_failure = ""
	_clear_stories(true)
	_active_context.clear()
	_active_request.clear()
	_view_borrows.clear()
	_awaiting_new_views = false
	_clear_pending_load()
	_continuation = Continuation.new()
	_campaign_cursor = null
	_continuation_candidates.clear()
	_completion = Completion.new()
	_level_result = LevelResult.new()
	_pause = PauseController.new()
	_view_local = false
	_view_remote = false
	_runner.stop()
	_activated = false
	super.stop()


func confirm_ready() -> bool:
	if not _healthy() or _connection.startup.phase not in [Startup.Phase.LOADED, Startup.Phase.READY]:
		return false
	if not _preparation.verify_preview():
		if not _preparation.error.is_empty():
			_fail(_preparation.error)
		return false
	var accepted: bool = _connection.confirm_ready()
	return accepted and _healthy()


func start() -> bool:
	if not _healthy() or _connection.startup.phase != Startup.Phase.READY:
		return false
	if not _preparation.verify_preview():
		if not _preparation.error.is_empty():
			_fail(_preparation.error)
		return false
	var accepted: bool = _connection.start()
	return accepted and running()


func running() -> bool:
	return _activated and _healthy() and _connection.running


func needs_local_input() -> bool:
	if (
		(_active_replay_flight != null and _replay_local_return != null)
		or (is_mini_game() and not _mini_terminal.record().is_empty())
	):
		return false
	return (
		running()
		and (not _awaiting_new_views or views_ready())
		and _pause.may_advance(ticks_executed())
		and _completion.may_advance(ticks_executed())
		and _runner.needs_local_input()
	)


func capture_local(frame: Dictionary) -> bool:
	if (
		(_active_replay_flight != null and _replay_local_return != null)
		or (is_mini_game() and not _mini_terminal.record().is_empty())
	):
		return false
	if _awaiting_new_views and not views_ready():
		return false
	if not running() or not _pause.may_advance(ticks_executed()) or not _completion.may_advance(ticks_executed()):
		return false
	var packet: PackedByteArray = _runner.capture_local(frame)
	if not _runner.error.is_empty():
		return _fail(_runner.error)
	if packet.is_empty():
		return false
	if _connection.transport.send_packet(packet) != OK:
		return _fail("input_send_failed")
	return running()


func advance() -> bool:
	if (
		(_active_replay_flight != null and _replay_local_return != null)
		or (is_mini_game() and not _mini_terminal.record().is_empty())
	):
		return false
	if _awaiting_new_views and not views_ready():
		return false
	if not running() or not _pause.may_advance(ticks_executed()) or not _completion.may_advance(ticks_executed()):
		return false
	var advanced: bool = _runner.advance()
	if not _runner.error.is_empty():
		return _fail(_runner.error)
	if advanced and not is_mini_game() and _episode_observer != null and _episode_observer_failure.is_empty():
		if not _episode_observer.observe_tick(simulation_for_view()):
			_episode_observer_failure = _episode_observer.get_error()
	return advanced


func ticks_executed() -> int:
	return _runner.ticks_executed


## Borrow only: preparation retains ownership. Never parent/free this node.
## A view must recheck this accessor before using a previously borrowed node.
func simulation_for_view() -> Node:
	if _active_replay_flight != null:
		return _active_replay_flight.native_for_binding() if running() else null
	if not running() or mini_game_campaign_applied():
		return null
	var native: Node = _mini_flight.get("_preview") if is_mini_game() else _preparation.get("_preview")
	return native if is_instance_valid(native) else null


func player_for_view() -> int:
	return int(_gameplay_context().get("player", 0)) if running() else 0


func _gameplay_context() -> Dictionary:
	return _active_context.duplicate() if not _active_context.is_empty() else _connection.startup.context()


func _configuration_digest() -> String:
	if _active_replay_flight != null:
		return _active_replay_flight.identity().get("handoff", "")
	if mini_game_campaign_applied():
		return _mini_campaign_state.digest
	if is_mini_game():
		return _mini_flight_descriptor.handoff
	return (
		Next.configuration_digest(configuration()) if not _active_request.is_empty() else Config.digest(configuration())
	)


func continuation_level_for_view() -> Dictionary:
	return _active_request.get("script", {}).duplicate(true) if running() else {}


## Source-level bonus context, never the result's similarly named warp flag.
func bonus_completion_for_view() -> bool:
	return completion_agreed() and bool(_active_request.get("bonus_level", false))


func register_view_borrow(view: Node) -> bool:
	if not running() or not is_instance_valid(view) or simulation_for_view() == null:
		return false
	_view_borrows[view.get_instance_id()] = weakref(view)
	return true


func release_view_borrow(view: Node) -> void:
	if is_instance_valid(view):
		_view_borrows.erase(view.get_instance_id())


## Caller must detach all old views before swapping native ownership.
func adopt_next_level() -> bool:
	if not next_level_load_committed() or not _verify_continuation_state() or _pending_preparation == null:
		return false
	for id in _view_borrows.keys():
		if _view_borrows[id].get_ref() == null:
			_view_borrows.erase(id)
	if not _view_borrows.is_empty():
		return false
	if not _pending_preparation.verify_preview():
		return _fail(_pending_preparation.error)
	var request: Dictionary = _pending_preparation.continuation_request()
	if not Next.valid_request(request):
		return _fail("invalid_continuation_request")
	var context := _gameplay_context()
	context.epoch = _level_load.next_epoch
	var runner := Runner.new()
	var native: Node = _pending_preparation.get("_preview")
	if not runner.activate_continuation(native, request, context.session, context.epoch, context.player):
		return _fail(runner.error)
	var pause := PauseController.new()
	if not pause.configure(context.session, context.epoch, context.player, request.configuration.input_delay):
		return _fail(pause.error)
	var cursor := CampaignCursor.new(_pending_preparation.get("_data_dir"))
	if not cursor.begin_continuation(request.configuration, request.script, request.entry):
		return _fail(cursor.error)
	# Cursor construction reads scripts. Reverify both owned snapshots around it
	# and bind the request/state back to the already committed load digest.
	if not _verify_continuation_state():
		return false
	if not _pending_preparation.verify_preview():
		return _fail(_pending_preparation.error)
	if not _level_load.loaded(request.digest, _pending_preparation.preview_digest(), Time.get_ticks_msec()):
		return _fail(_level_load.error)
	_begin_episode_observation(native)
	var previous: RefCounted = _preparation
	_runner.stop()
	_runner = runner
	_preparation = _pending_preparation
	_pending_preparation = null
	_clear_mini_game()
	_active_context = context
	_active_request = request.duplicate(true)
	_pause = pause
	_campaign_cursor = cursor
	_completion = Completion.new()
	_level_result = LevelResult.new()
	_continuation = Continuation.new()
	_continuation_candidates.clear()
	_view_local = false
	_view_remote = _pending_view_ready
	_awaiting_new_views = true
	_clear_pending_load()
	previous.clear()
	_clear_stories(false)
	changed.emit()
	return running()


## Production scene barrier, after its original entry fade. No core stepping.
func mark_view_ready() -> bool:
	if mini_game_campaign_applied():
		return false
	if not running():
		return false
	if _view_local:
		return true
	if ticks_executed() != 0:
		return false
	var context: Dictionary = _gameplay_context()
	var packet := Wire.encode(
		{
			"kind": Wire.Kind.READY,
			"session": context.session,
			"epoch": context.epoch,
			"player": context.player,
			"tick": 0,
			"sequence": 1,
			"digest": _configuration_digest()
		}
	)
	if _connection.transport.send_packet(packet) != OK:
		return _fail("view_ready_send_failed")
	_view_local = true
	changed.emit()
	return running()


func views_ready() -> bool:
	return running() and _view_local and _view_remote


func request_pause() -> bool:
	if mini_game_campaign_applied():
		return false
	if is_mini_game() and simulation_for_view().level_ended():
		return false
	if not views_ready() or _completion.active() or not _pause.request_pause(ticks_executed(), Time.get_ticks_msec()):
		return false
	return _settle_pause()


func request_resume() -> bool:
	if not views_ready() or _completion.active() or not _pause.request_resume(Time.get_ticks_msec()):
		return false
	return _settle_pause()


func inputs_quiesced() -> bool:
	if mini_game_campaign_applied():
		return true
	if (
		(_active_replay_flight != null and _replay_local_return != null)
		or (is_mini_game() and not _mini_terminal.record().is_empty())
	):
		return true
	return running() and (_pause.quiesced() or _completion.local_reached())


func pause_boundary_reached() -> bool:
	return running() and not _pause.may_advance(ticks_executed())


func pause_confirmed() -> bool:
	return running() and _pause.phase == PauseController.Phase.PAUSED


func local_paused() -> bool:
	return running() and _pause.local_paused()


func note_pause_boundary() -> bool:
	if running() and _pause.local_paused():
		return true
	if not running() or not _pause.reached(ticks_executed(), diagnostic_digest()):
		return _fail(_pause.error if not _pause.error.is_empty() else "invalid_pause_boundary")
	return _settle_pause()


func _settle_pause() -> bool:
	if not _pause.error.is_empty():
		return _fail(_pause.error)
	if _pause.needs_input_reset():
		if not _runner.resume_inputs(_pause.epoch + 1, _pause.target):
			return _fail(_runner.error)
		if not _pause.input_reset_done(diagnostic_digest()):
			return _fail(_pause.error)
	for message in _pause.take_messages():
		if _connection.transport.send_packet(Wire.encode(message)) != OK:
			return _fail("pause_send_failed")
	changed.emit()
	return running()


func _process(_delta: float) -> void:
	_poll_replay_episode_view_load()
	if running() and _restored_reward != null and not _restored_reward.poll():
		_fail(_restored_reward.error)
	if running() and _restored_next_episode != null and not _restored_next_episode.poll():
		_fail(_restored_next_episode.error)
	if running() and _replay_episode_load_flow != null and not _replay_episode_load_flow.poll():
		_fail(_replay_episode_load_flow.error)
	if running() and _restored_load_flow != null and not _restored_load_flow.poll():
		_fail(_restored_load_flow.error)
	if running() and _restored_after_shop_story != null and not _restored_after_shop_story.poll():
		_fail(_restored_after_shop_story.error)
	if (
		running()
		and not _restored_after_shop_story_early.is_empty()
		and Time.get_ticks_msec() >= _restored_after_shop_story_early.time + StoryPages.RENDER_TIMEOUT_MS
	):
		_fail("restored_after_shop_story_timeout")
	if running() and _restored_episode_shop != null and not _restored_episode_shop.poll():
		_fail(_restored_episode_shop.error)
	if running() and _restored_entry_story != null and not _restored_entry_story.poll():
		_fail(_restored_entry_story.error)
	if (
		running()
		and not _restored_entry_story_early.is_empty()
		and Time.get_ticks_msec() >= _restored_entry_story_early.time + StoryPages.RENDER_TIMEOUT_MS
	):
		_fail("restored_entry_story_timeout")
	if running() and _restored_announcement != null and not _restored_announcement.poll():
		_fail(_restored_announcement.error)
	if running() and _restored_credits != null and not _restored_credits.poll():
		_fail(_restored_credits.error)
	if running() and _restored_high_scores != null and not _restored_high_scores.flow.poll(Time.get_ticks_msec()):
		_fail(_restored_high_scores.flow.error)
	_poll_restored_effect_handoff()
	if running() and _restored_episode_effects != null and not _restored_episode_effects.poll():
		_fail(_restored_episode_effects.error)
	if running() and _restored_effect_agreement != null and not _restored_effect_agreement.poll():
		_fail(_restored_effect_agreement.error)
	if running() and _restored_ending_pages != null and not _restored_ending_pages.poll(Time.get_ticks_msec()):
		_fail(_restored_ending_pages.error)
	if running() and not _restored_ending_early.is_empty() and Time.get_ticks_msec() >= _restored_ending_deadline:
		_fail("restored_ending_early_timeout")
	_poll_restored_replay()
	_poll_replay_preparation()
	_poll_replay_handoff()
	_poll_replay_terminal()
	_poll_replay_shop()
	_poll_replay_ending()
	_poll_replay_effect_comparison()
	_poll_replay_profile()
	_poll_replay_high_scores()
	_poll_replay_credits()
	_poll_replay_reward()
	_poll_replay_next_episode()
	_poll_replay_announcement()
	_poll_replay_entry_story()
	_poll_replay_after_shop_story()
	_poll_replay_episode_shop()
	if running() and _replay_screens != null:
		_replay_screens.poll(Time.get_ticks_msec())
		if not _replay_screens.error.is_empty():
			_fail(_replay_screens.error)
	if running() and _restored_shop_flow != null and not _restored_shop_flow.poll():
		_fail(_restored_shop_flow.error)
	if running() and not _restored_shop_early.is_empty() and Time.get_ticks_msec() >= _restored_shop_deadline:
		_fail("restored_shop_early_timeout")
	if running() and _mini_screens != null:
		_mini_screens.poll(Time.get_ticks_msec())
		if not _mini_screens.error.is_empty():
			_fail(_mini_screens.error)
	if running() and _mini_restore_flow != null and not _mini_restore_flow.poll():
		_fail(_mini_restore_flow.error)
	if running() and _mini_handoff != null and not _mini_handoff.poll():
		_fail(_mini_handoff.error)
	if running() and _mini_game_load != null and not _mini_game_load.poll():
		_fail(_mini_game_load.error)
	if running() and _mini_game != null and not _mini_game.poll():
		_fail(_mini_game.error)
	if running() and _episode_load_agreement != null and not _episode_load_agreement.poll():
		_fail(_episode_load_agreement.error)
	if running() and _after_shop_story != null and not _after_shop_story.poll():
		_fail(_after_shop_story.error)
	if (
		running()
		and not _after_shop_story_early.is_empty()
		and Time.get_ticks_msec() >= _after_shop_story_early.time + StoryPages.RENDER_TIMEOUT_MS
	):
		_fail("after_shop_story_timeout")
	if running() and _episode_shop != null and not _episode_shop.poll():
		_fail(_episode_shop.error)
	if running() and _entry_story != null and not _entry_story.poll():
		_fail(_entry_story.error)
	if (
		running()
		and not _entry_story_early.is_empty()
		and Time.get_ticks_msec() >= _entry_story_early.time + StoryPages.RENDER_TIMEOUT_MS
	):
		_fail("entry_story_timeout")
	if running() and _announcement != null and not _announcement.poll():
		_fail(_announcement.error)
	if running() and _next_episode != null and not _next_episode.poll():
		_fail(_next_episode.error)
	if running() and _reward != null and not _reward.poll():
		_fail(_reward.error)
	if running() and _credits != null and not _credits.poll():
		_fail(_credits.error)
	if running() and _episode_effects != null:
		if not _episode_effects.poll():
			_fail(_episode_effects.error)
	if running() and not _high_scores.settle(_connection.transport):
		_fail(_high_scores.error)
	if running():
		if _completion.active():
			_completion.poll(Time.get_ticks_msec())
			if not _completion.error.is_empty():
				_fail(_completion.error)
		else:
			_pause.poll(Time.get_ticks_msec())
			if not _pause.error.is_empty():
				_fail(_pause.error)
	if running():
		_continuation.poll(Time.get_ticks_msec())
		if not _continuation.error.is_empty():
			_fail(_continuation.error)
	if running() and not _level_load.poll(Time.get_ticks_msec()):
		_fail(_level_load.error)
	if running():
		for story in _story_pages.values():
			if not story.poll(Time.get_ticks_msec()):
				_fail(story.error)
				return
		for early in _story_early.values():
			if Time.get_ticks_msec() >= early.time + StoryPages.RENDER_TIMEOUT_MS:
				_fail("story_timeout")
				return


## Explicit independent preparation. The presentation owner supplies its own
## entry-frame hash; no peer-provided pixels or script objects are accepted.
func prepare_story(sequence: int, background: String) -> bool:
	if not Config.hex_string(background, 64) or _load_sequence != 0 or not _verify_continuation_state():
		return false
	var candidate := committed_continuation(sequence)
	if candidate.is_empty() or candidate.get("kind") not in ["level", "shop"]:
		return false
	if _story_descriptors.has(sequence):
		var saved: Dictionary = _story_descriptors[sequence]
		return (
			true
			if saved.source == candidate.digest and saved.background == background
			else _fail("changed_story_descriptor")
		)
	if not _story_order_ready(sequence):
		return false
	var descriptor := StoryScript.prepare(candidate.script, candidate.digest, _story_context, background)
	return _prepare_story_descriptor(sequence, descriptor)


## Original ending score/hint only; completion does not apply ending effects.
func prepare_episode_score(sequence: int, background: String) -> bool:
	if not Config.hex_string(background, 64) or _load_sequence != 0 or not _verify_continuation_state():
		return false
	var candidate := committed_continuation(sequence)
	var script := _episode_score_script(sequence)
	if script.is_empty():
		return false
	if _story_descriptors.has(sequence):
		var saved: Dictionary = _story_descriptors[sequence]
		return (
			true
			if saved.source == candidate.digest and saved.background == background and saved.script == script
			else _fail("changed_story_descriptor")
		)
	if not _story_order_ready(sequence):
		return false
	var descriptor := StoryScript.prepare(script, candidate.digest, _story_context, background)
	return _prepare_story_descriptor(sequence, descriptor)


func _episode_score_script(sequence: int) -> Dictionary:
	var candidate := committed_continuation(sequence)
	if candidate.get("kind") != "episode_end":
		return {}
	return EpisodeScore.build(
		configuration(), _level_result.record(), candidate, episode_history(), _gameplay_context().session
	)


func _prepare_story_descriptor(sequence: int, descriptor: Dictionary) -> bool:
	if descriptor.is_empty() or descriptor.pages.is_empty():
		return false
	var context := _gameplay_context()
	var pages := StoryPages.new()
	if not pages.configure(context.session, _pause.epoch, context.player, ticks_executed(), sequence, descriptor):
		return _fail(pages.error)
	_story_pages[sequence] = pages
	_story_descriptors[sequence] = descriptor
	if _story_early.has(sequence):
		var early: Dictionary = _story_early[sequence]
		_story_early.erase(sequence)
		if not pages.receive(early.message, early.time):
			return _fail(pages.error)
	return _settle_story(sequence)


func story_for_view(sequence: int) -> Dictionary:
	return _story_descriptors.get(sequence, {}).duplicate(true) if running() else {}


func story_committed_page(sequence: int) -> int:
	return _story_pages[sequence].committed_page() if running() and _story_pages.has(sequence) else 0


func story_complete(sequence: int) -> bool:
	return running() and _story_pages.has(sequence) and _story_pages[sequence].complete()


func story_receipt(sequence: int) -> Dictionary:
	return _story_receipts.get(sequence, {}).duplicate(true) if story_complete(sequence) else {}


func story_context() -> Dictionary:
	return _story_context.duplicate() if running() else {}


func mark_story_ready(sequence: int, page: int, digest: String) -> bool:
	if not _story_pages.has(sequence) or not _verify_continuation_state():
		return false
	var pages: RefCounted = _story_pages[sequence]
	return _settle_story(sequence) if pages.ready(page, digest, Time.get_ticks_msec()) else _fail(pages.error)


func request_story_advance(sequence: int, page: int, digest: String) -> bool:
	if player_for_view() != 1 or not _story_pages.has(sequence) or not _verify_continuation_state():
		return false
	var pages: RefCounted = _story_pages[sequence]
	if not pages.request_advance(page, digest, Time.get_ticks_msec()):
		return false if pages.error.is_empty() else _fail(pages.error)
	return _settle_story(sequence)


func mark_story_finished(sequence: int, context: Dictionary) -> bool:
	if not _story_pages.has(sequence) or not _verify_continuation_state():
		return false
	var descriptor: Dictionary = _story_descriptors[sequence]
	if context != StoryScript.final_context(descriptor.script, descriptor.context):
		return _fail("invalid_rendered_story_context")
	var pages: RefCounted = _story_pages[sequence]
	return _settle_story(sequence) if pages.finish(context, Time.get_ticks_msec()) else _fail(pages.error)


func _settle_story(sequence: int) -> bool:
	var pages: RefCounted = _story_pages[sequence]
	if not pages.poll(Time.get_ticks_msec()):
		return _fail(pages.error)
	for message in pages.take_messages():
		if _connection.transport.send_packet(Wire.encode(message)) != OK:
			return _fail("story_send_failed")
	if pages.complete() and not _story_receipts.has(sequence):
		_story_context = pages.final_context()
		var descriptor: Dictionary = _story_descriptors[sequence]
		var receipt := StoryScript.receipt(descriptor, _story_context)
		if receipt.is_empty():
			return _fail("invalid_story_receipt")
		_story_receipts[sequence] = receipt
	changed.emit()
	return running()


func _story_pending() -> bool:
	if not _story_early.is_empty():
		return true
	for pages in _story_pages.values():
		if not pages.complete():
			return true
	return false


func _story_order_ready(sequence: int) -> bool:
	if sequence == 1:
		return not _story_pages.has(2) and not _story_early.has(2)
	var first := committed_continuation(1)
	if first.is_empty():
		return false
	var screens: Array = first.get("script", {}).get("screens", [])
	return screens.is_empty() or story_complete(1)


func _clear_stories(reset_context: bool) -> void:
	_after_shop_story = null
	_after_shop_story_sequence = 0
	_after_shop_story_initial.clear()
	_after_shop_story_background = ""
	_after_shop_story_entry = ""
	_after_shop_story_early.clear()
	_episode_shop = null
	_episode_shop_sequence = 0
	_entry_story = null
	_entry_story_sequence = 0
	_entry_story_initial.clear()
	_entry_story_background = ""
	_entry_story_announcement = ""
	_entry_story_early.clear()
	_announcement = null
	_announcement_sequence = 0
	_next_episode = null
	_next_episode_sequence = 0
	_reward = null
	_reward_sequence = 0
	_credits = null
	_credits_sequence = 0
	_episode_effects = null
	_high_scores = HighScoreConnection.new()
	_story_pages.clear()
	_story_descriptors.clear()
	_story_early.clear()
	_story_receipts.clear()
	if reset_context:
		_episode_notifications.clear()
		_story_context = {"warning_red": false, "use_last_bank": false}


func prepare_high_scores(sequence: int) -> bool:
	if not _high_score_context(sequence):
		return false
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = ticks_executed()
	context["decision"] = sequence
	if not _high_scores.begin(
		context, configuration(), _level_result.record(), committed_continuation(sequence), episode_history()
	):
		return _fail(_high_scores.error)
	return _settle_high_scores()


func high_scores_for_view() -> Dictionary:
	if _restored_high_scores != null:
		# Presentation snapshot only; actions/receive/persistence revalidate fully.
		return (
			_restored_high_scores.flow.snapshot()
			if running() and _restored_ending_current() and _restored_high_score_source == _restored_ending_plan.digest
			else {}
		)
	return _high_scores.flow.snapshot() if running() and _high_scores.flow != null else {}


func high_scores_complete() -> bool:
	if _restored_high_scores != null:
		return _restored_high_score_context() and _restored_high_scores.flow.complete()
	return running() and _high_scores.flow != null and _high_scores.flow.complete()


func high_score_action(action: String, serial: int, name := "", cancel := false) -> bool:
	if _restored_high_scores != null:
		return _restored_high_score_action(action, serial, name, cancel)
	if (
		_high_scores.flow == null
		or _high_scores.flow.snapshot().is_empty()
		or not _high_score_context(_high_scores.sequence)
	):
		return false
	var flow: RefCounted = _high_scores.flow
	var now := Time.get_ticks_msec()
	var accepted := false
	match action:
		"ready":
			accepted = flow.ready(serial, now)
		"edit":
			accepted = serial == flow.snapshot().serial and flow.edit(name)
		"submit":
			accepted = serial == flow.snapshot().serial and flow.submit(name, cancel, now)
		"advance":
			accepted = flow.advance(serial, now)
		"finish":
			accepted = serial == flow.snapshot().serial and flow.finish(now)
	if not flow.error.is_empty():
		return _fail(flow.error)
	return _settle_high_scores() if accepted else false


func _high_score_context(sequence: int) -> bool:
	return (
		_load_sequence == 0
		and _episode_high_score_effects_ready()
		and story_complete(sequence)
		and committed_continuation(sequence).get("kind") == "episode_end"
		and _verify_continuation_state()
	)


func _episode_high_score_effects_ready() -> bool:
	return episode_effects_published()


func _settle_high_scores() -> bool:
	if not _high_scores.settle(_connection.transport):
		return _fail(_high_scores.error)
	changed.emit()
	return running()


func _receive_high_scores(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := HighScoreWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_high_score_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch or message.tick != ticks_executed():
		_fail("high_score_context_mismatch")
		return
	if (
		not _episode_high_score_effects_ready()
		and context.player == 2
		and message.kind == "open"
		and message.serial == 1
		and episode_effects_complete()
	):
		var receipt := episode_effect_receipt()
		if not publish_episode_effects(receipt.get("descriptor", "")):
			_fail("episode_effect_publication_failed")
			return
	if not _high_score_context(message.decision):
		_fail("high_score_context_mismatch")
		return
	if _high_scores.flow == null:
		if message.kind != "open" or context.player != 2 or message.serial != 1:
			_fail("high_score_before_preparation")
			return
		# Backend preparation does not mark a slow presentation owner ready.
		if not prepare_high_scores(message.decision):
			return
	if not _high_scores.receive(message):
		_fail(_high_scores.error)
		return
	_settle_high_scores()


## Explicit backend-only load offer. Does not replace the runner or its owner.
func prepare_next_level(sequence: int, seed: String) -> bool:
	if player_for_view() != 1 or not _load_context(sequence):
		return false
	if not _level_load.offer(seed, Time.get_ticks_msec()):
		return _fail(_level_load.error) if not _level_load.error.is_empty() else false
	if not _settle_load() or not _prepare_pending_load():
		return false
	return _settle_load()


func next_level_loaded() -> bool:
	return running() and _level_load.ready()


func next_level_load_committed() -> bool:
	return running() and _level_load.committed()


func next_level_request() -> Dictionary:
	return _pending_preparation.continuation_request() if running() and _pending_preparation != null else {}


## Activation permission only. Scene detachment and runner adoption are separate.
func commit_next_level_load() -> bool:
	if player_for_view() != 1 or not _verify_continuation_state() or _pending_preparation == null:
		return false
	if not _pending_preparation.verify_preview():
		return _fail(_pending_preparation.error)
	if not _level_load.activate(Time.get_ticks_msec()):
		return _fail(_level_load.error) if not _level_load.error.is_empty() else false
	return _settle_load()


func _load_context(sequence: int) -> bool:
	if _story_pending():
		return false
	if not _verify_continuation_state():
		return false
	var candidate := committed_continuation(sequence)
	if candidate.is_empty() or candidate.get("kind") != "level":
		return false
	if _load_sequence != 0:
		return true if _load_sequence == sequence else _fail("changed_load_decision")
	var context: Dictionary = _gameplay_context()
	if not _level_load.configure(
		context.session, _pause.epoch, context.player, ticks_executed(), sequence, candidate.digest
	):
		return _fail(_level_load.error)
	_load_sequence = sequence
	return true


func _prepare_pending_load() -> bool:
	if _pending_preparation != null:
		return true if _pending_preparation.verify_preview() else _fail(_pending_preparation.error)
	var receipts := {}
	if _story_receipts.has(_load_sequence):
		receipts["script"] = _story_receipts[_load_sequence].duplicate(true)
	if _load_sequence == 2 and _story_receipts.has(1):
		receipts["entry"] = _story_receipts[1].duplicate(true)
	_pending_preparation = _preparation.fork_continuation(
		committed_continuation(_load_sequence), _level_load.seed, receipts
	)
	if _pending_preparation == null:
		return _fail("next_level_preparation_failed")
	if not _verify_continuation_state():
		return false
	return (
		_level_load.loaded(
			_pending_preparation.continuation_request().digest,
			_pending_preparation.preview_digest(),
			Time.get_ticks_msec()
		)
		or _fail(_level_load.error)
	)


func _settle_load() -> bool:
	if not _level_load.poll(Time.get_ticks_msec()):
		return _fail(_level_load.error)
	for message in _level_load.take_messages():
		if _connection.transport.send_packet(Wire.encode(message)) != OK:
			return _fail("load_send_failed")
	changed.emit()
	return running()


func _clear_pending_load() -> void:
	_pending_view_ready = false
	if _pending_preparation != null:
		_pending_preparation.clear()
	_pending_preparation = null
	_level_load = LevelLoad.new()
	_load_sequence = 0


## Explicit read-only post-fade proposals; never called by the prototype's live
## lobby exit. Native loading/adoption remains a separate approved operation.
func prepare_continuation(sequence := 1) -> bool:
	if not _verify_continuation_state() or sequence not in [1, 2] or not _continuation_context():
		return false
	if _campaign_cursor == null:
		_campaign_cursor = CampaignCursor.new(_preparation.get("_data_dir"))
		if not _campaign_cursor.begin(configuration()):
			return _fail(_campaign_cursor.error)
	var candidate: Dictionary
	if sequence == 1:
		candidate = _campaign_cursor.completed(_level_result.record())
	else:
		var parent: String = _continuation.committed_digest(1)
		if parent.is_empty():
			return false
		candidate = _campaign_cursor.preview_arcade_start(parent)
	if candidate.is_empty():
		return _fail(_campaign_cursor.error)
	if not _valid_continuation_candidate(candidate, sequence):
		return _fail("invalid_continuation_candidate")
	if not _verify_continuation_state():
		return false
	if not _continuation.prepare(sequence, candidate.digest, Time.get_ticks_msec()):
		return _fail(_continuation.error)
	_continuation_candidates[sequence] = candidate.duplicate(true)
	return _settle_continuation()


func propose_continuation(sequence := 1) -> bool:
	if sequence == 2 and _story_pending():
		return false
	if player_for_view() != 1 or not prepare_continuation(sequence):
		return false
	if not _continuation.propose(sequence, Time.get_ticks_msec()):
		return _fail(_continuation.error)
	return _settle_continuation()


func continuation_sequence() -> int:
	return _continuation.committed_sequence() if running() else 0


## Detached ledger only. The session has no live episode-finalization owner yet.
func episode_end_plan(sequence := 1) -> Dictionary:
	if _load_sequence != 0 or _story_pending() or not _verify_continuation_state():
		return {}
	var candidate := committed_continuation(sequence)
	if candidate.get("kind") != "episode_end":
		return {}
	return EpisodeEnd.build(configuration(), _level_result.record(), candidate, episode_history())


## Session-owned history. Ordinary level adoption preserves this snapshot.
## Cross-episode history may change only with a future agreed native adoption.
func episode_history() -> Dictionary:
	return _episode_history.duplicate(true) if running() else {}


## Detached load intent only. It neither prepares a native node nor adopts history.
func next_episode_load_manifest(sequence: int) -> Dictionary:
	var plan := agreed_next_episode(sequence)
	var entry := next_episode_entry(sequence)
	if plan.is_empty() or entry.is_empty():
		return {}
	var choice := {}
	var request := next_episode_entry_request(sequence)
	if entry.get("stage") == "shop":
		choice = agreed_episode_shop_start(sequence)
		request = next_episode_after_shop_request(sequence)
	var manifest := EpisodeLoad.build(plan, entry, choice, request, episode_history(), _level_result.record())
	if (
		manifest.is_empty()
		or agreed_next_episode(sequence) != plan
		or next_episode_entry(sequence) != entry
		or episode_history() != manifest.previous_history
	):
		return {}
	if not choice.is_empty() and agreed_episode_shop_start(sequence) != choice:
		return {}
	return manifest


## Explicit pending preparation only; no peer controls or runner/history adoption.
func prepare_next_episode_level(sequence: int) -> bool:
	var manifest := next_episode_load_manifest(sequence)
	if manifest.is_empty():
		_drop_episode_preparation("episode_manifest_unavailable")
		return false
	if _pending_episode != null:
		return not next_episode_level_diagnostic(sequence).is_empty()
	var source := _preparation
	var pending: RefCounted = source.fork_episode(manifest)
	if pending == null:
		_drop_episode_preparation("episode_preparation_failed")
		return false
	if _preparation != source or next_episode_load_manifest(sequence) != manifest:
		pending.clear()
		_drop_episode_preparation("episode_preparation_source_changed")
		return false
	_pending_episode = pending
	_pending_episode_manifest = manifest.duplicate(true)
	_pending_episode_sequence = sequence
	_episode_preparation_error = ""
	return not next_episode_level_diagnostic(sequence).is_empty()


func next_episode_level_diagnostic(sequence: int) -> Dictionary:
	if _pending_episode == null:
		return {}
	var manifest := next_episode_load_manifest(sequence)
	if _pending_episode == null:
		return {}
	if sequence != _pending_episode_sequence or manifest.is_empty() or manifest != _pending_episode_manifest:
		_drop_episode_preparation("episode_preparation_source_changed")
		return {}
	var diagnostic: Dictionary = _pending_episode.episode_load_diagnostic()
	if diagnostic.is_empty():
		_drop_episode_preparation(
			_pending_episode.error if not _pending_episode.error.is_empty() else "episode_preparation_failed"
		)
	return diagnostic


func next_episode_level_error() -> String:
	return _episode_preparation_error


func discard_next_episode_level() -> void:
	_drop_episode_preparation("")


func _drop_episode_preparation(reason: String) -> void:
	_pending_episode_view_ready = false
	_episode_load_agreement = null
	_episode_load_sequence = 0
	if _pending_episode != null:
		_pending_episode.clear()
	_pending_episode = null
	_pending_episode_manifest.clear()
	_pending_episode_sequence = 0
	_episode_preparation_error = reason


## Explicit agreement only; receipt does not install an epoch or native runner.
func offer_next_episode_load(sequence: int) -> bool:
	if player_for_view() != 1 or not _begin_episode_load(sequence):
		return false
	if not _episode_load_agreement.offer():
		return _fail(_episode_load_agreement.error)
	return _settle_episode_load()


func next_episode_load_receipt(sequence: int) -> Dictionary:
	if _episode_load_agreement == null or not _episode_load_current(sequence):
		return {}
	return _episode_load_agreement.receipt()


## Explicit ownership swap only. Old views must detach before native release.
func adopt_next_episode(sequence: int) -> bool:
	var receipt := next_episode_load_receipt(sequence)
	if receipt.is_empty() or _pending_episode == null:
		return false
	for id in _view_borrows.keys():
		if _view_borrows[id].get_ref() == null:
			_view_borrows.erase(id)
	if not _view_borrows.is_empty():
		return false
	var pending := _pending_episode
	var manifest := _pending_episode_manifest.duplicate(true)
	var request: Dictionary = pending.continuation_request()
	var context := _gameplay_context()
	context.epoch = receipt.next_epoch
	var native: Node = pending.get("_preview")
	var runner := Runner.new()
	if not runner.activate_continuation(native, request, context.session, context.epoch, context.player):
		return _fail(runner.error)
	var pause := PauseController.new()
	if not pause.configure(context.session, context.epoch, context.player, request.configuration.input_delay):
		return _fail(pause.error)
	var cursor := CampaignCursor.new(pending.get("_data_dir"))
	if not cursor.begin_continuation(request.configuration, request.script, request.entry):
		return _fail(cursor.error)
	if not ClassDB.class_exists("TyrianNetworkEpisodeObserver"):
		return _fail("native_rebuild_required")
	var observer: RefCounted = ClassDB.instantiate("TyrianNetworkEpisodeObserver")
	if not observer.begin_level(native):
		return _fail(observer.get_error())
	if _pending_episode != pending or next_episode_load_receipt(sequence) != receipt:
		return false
	if _pending_episode_manifest != manifest or episode_history() != manifest.previous_history:
		return _fail("episode_adoption_source_changed")
	var remote_ready := _pending_episode_view_ready
	var previous := _preparation
	_runner.stop()
	_runner = runner
	_preparation = pending
	_pending_episode = null
	_clear_mini_game()
	_active_context = context
	_active_request = request.duplicate(true)
	_episode_history = manifest.history.duplicate(true)
	_episode_observer = observer
	_episode_observer_failure = ""
	_episode_adoption = receipt.duplicate(true)
	_pause = pause
	_campaign_cursor = cursor
	_completion = Completion.new()
	_level_result = LevelResult.new()
	_continuation = Continuation.new()
	_continuation_candidates.clear()
	_view_local = false
	_view_remote = remote_ready
	_awaiting_new_views = true
	_clear_pending_load()
	discard_next_episode_level()
	_clear_stories(false)
	previous.clear()
	changed.emit()
	return running()


func episode_adoption_receipt() -> Dictionary:
	return _episode_adoption.duplicate(true) if running() else {}


func _begin_episode_load(sequence: int) -> bool:
	if _episode_load_agreement != null:
		return _episode_load_current(sequence)
	if not prepare_next_episode_level(sequence):
		return false
	var diagnostic := next_episode_level_diagnostic(sequence)
	if diagnostic.is_empty():
		return false
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = ticks_executed()
	context["decision"] = sequence
	var agreement := EpisodeLoadAgreement.new()
	if not agreement.begin(context, diagnostic.manifest, diagnostic.digest):
		return _fail(agreement.error)
	_episode_load_agreement = agreement
	_episode_load_sequence = sequence
	return true


func _episode_load_current(sequence: int) -> bool:
	var agreement := _episode_load_agreement
	if agreement == null or sequence != _episode_load_sequence or not running():
		return false
	var diagnostic := next_episode_level_diagnostic(sequence)
	if diagnostic.is_empty() or _episode_load_agreement != agreement:
		return _fail("episode_load_source_changed")
	if not agreement.matches(diagnostic.manifest, diagnostic.digest):
		return _fail(agreement.error if not agreement.error.is_empty() else "episode_load_state_changed")
	return true


func _settle_episode_load() -> bool:
	if not _episode_load_current(_episode_load_sequence):
		return false
	if not _episode_load_agreement.settle(_connection.transport):
		return _fail(_episode_load_agreement.error)
	changed.emit()
	return running()


func _receive_episode_load(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := EpisodeLoadWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_episode_load_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch or message.tick != ticks_executed():
		_fail("episode_load_context_mismatch")
		return
	if _episode_load_agreement == null:
		if message.kind != "offer" or not _begin_episode_load(message.decision):
			_fail("episode_load_before_preparation")
			return
	if message.decision != _episode_load_sequence:
		_fail("episode_load_context_mismatch")
		return
	if not _episode_load_current(message.decision):
		return
	if not _episode_load_agreement.receive(packet):
		_fail(_episode_load_agreement.error)
		return
	_settle_episode_load()


## Cosmetic choices from already agreed inputs, not presentation completion.
func episode_hint_for_view(sequence := 1) -> Dictionary:
	var ending := episode_end_plan(sequence)
	if ending.is_empty():
		return {}
	return EpisodeHint.build(
		configuration(),
		_level_result.record(),
		committed_continuation(sequence),
		ending.history,
		_gameplay_context().session
	)


func _valid_continuation_candidate(candidate: Dictionary, sequence: int) -> bool:
	var record := _level_result.record()
	if candidate.get("sequence") != sequence or candidate.get("source_result") != record.digest:
		return false
	if candidate.get("source_configuration") != record.config:
		return false
	if not candidate.get("requires_loader_adaptation") is bool or not candidate.requires_loader_adaptation:
		return false
	if not candidate.get("difficulty_rule_review_required") is bool:
		return false
	if (
		sequence == 2
		and (candidate.get("parent") != _continuation.committed_digest(1) or candidate.get("action") != "arcade_start")
	):
		return false
	return (
		Config.hex_string(candidate.get("digest"), 64) and CampaignCursor.proposal_digest(candidate) == candidate.digest
	)


func committed_continuation(sequence := 1) -> Dictionary:
	if not running() or not _continuation_candidates.has(sequence):
		return {}
	var candidate: Dictionary = _continuation_candidates[sequence]
	return candidate.duplicate(true) if _continuation.committed_digest(sequence) == candidate.digest else {}


func _verify_continuation_state() -> bool:
	if is_mini_game():
		return false
	if not completion_agreed() or result_committed_phase() != 3:
		return false
	if not _preparation.verify_current():
		return _fail(_preparation.error)
	if _level_result.record().digest != _completion.result_digest():
		return _fail("changed_continuation_result")
	if diagnostic_digest() != _level_result.record().core:
		return _fail("changed_continuation_state")
	return true


func _continuation_context() -> bool:
	if _continuation.epoch == _pause.epoch:
		return true
	if _continuation.epoch != 0:
		return _fail("changed_continuation_epoch")
	var context: Dictionary = _gameplay_context()
	if not _continuation.configure(context.session, _pause.epoch, context.player, ticks_executed()):
		return _fail(_continuation.error)
	return true


func _settle_continuation() -> bool:
	_continuation.poll(Time.get_ticks_msec())
	if not _continuation.error.is_empty():
		return _fail(_continuation.error)
	for message in _continuation.take_messages():
		if _connection.transport.send_packet(Wire.encode(message)) != OK:
			return _fail("continuation_send_failed")
	changed.emit()
	return running()


## Explicit final post-presentation boundary. Never steps/reloads the native node.
func note_level_result(presented_tick: int, level_name: String, elapsed_seconds: int) -> bool:
	if is_mini_game():
		return note_mini_game_terminal(presented_tick)
	if not views_ready() or not _completion_context():
		return false
	var native := simulation_for_view()
	if _episode_observer != null and _episode_observer_failure.is_empty():
		if not _episode_observer.finish_level(native):
			_episode_observer_failure = _episode_observer.get_error()
	if not _level_result.capture(native, configuration(), level_name, presented_tick, not _active_request.is_empty()):
		return _fail(_level_result.error)
	var record := _level_result.record()
	if not _completion.reached(record.tick, record.digest, elapsed_seconds, Time.get_ticks_msec()):
		return _fail(_completion.error)
	return _settle_completion()


func completion_agreed() -> bool:
	return running() and _completion.agreed()


func _begin_episode_observation(native: Node) -> void:
	if _episode_observer != null and _episode_observer_failure.is_empty():
		if not _episode_observer.begin_level(native):
			_episode_observer_failure = _episode_observer.get_error()


func episode_observer_error() -> String:
	return _episode_observer_failure


## Award eligibility only; this does not apply an effect or read a profile.
func episode_run_context(sequence := 1) -> Dictionary:
	if is_mini_game():
		return {}
	if _episode_observer == null or not _episode_observer_failure.is_empty():
		return {}
	if not _verify_continuation_state() or committed_continuation(sequence).get("kind") != "episode_end":
		return {}
	var context: Dictionary = _episode_observer.context(simulation_for_view())
	if context.is_empty():
		_episode_observer_failure = _episode_observer.get_error()
		return {}
	var record := _level_result.record()
	if (
		context.core != record.core
		or context.tick != record.tick
		or context.finished_episode != configuration().episode
		or context.mutators != configuration().mutators
	):
		_episode_observer_failure = "episode_observer_result_changed"
		return {}
	context["source_result"] = record.digest
	context["source_configuration"] = record.config
	return context


## Verified inputs only. Does not prepare/write a profile or release a checkpoint.
func episode_effect_descriptor(sequence := 1) -> Dictionary:
	var run := episode_run_context(sequence)
	var ending := episode_end_plan(sequence)
	if run.is_empty() or ending.is_empty():
		return {}
	return preload("res://scripts/network_episode_effects.gd").build(
		configuration(),
		_level_result.record(),
		committed_continuation(sequence),
		ending.history,
		_gameplay_context().session,
		_pause.epoch,
		run
	)


## Explicit backend entry; the screen owner does not invoke this yet.
func prepare_episode_effects(sequence := 1) -> bool:
	var descriptor := episode_effect_descriptor(sequence)
	if descriptor.is_empty() or not story_complete(sequence):
		return false
	if _episode_effects == null:
		var executor := EffectExecutor.new()
		if not executor.begin(self, descriptor, Game.ach_dat_path()):
			return _fail(executor.error)
		_episode_effects = executor
	return _settle_episode_effects()


func episode_effects_complete() -> bool:
	return running() and _episode_effects != null and _episode_effects.complete()


func episode_effect_receipt() -> Dictionary:
	return _episode_effects.receipt() if episode_effects_complete() else {}


func claim_episode_banners(source: String) -> PackedInt32Array:
	return _episode_effects.claim_banners(source) if episode_effects_complete() else PackedInt32Array()


func publish_episode_effects(source: String) -> bool:
	return episode_effects_complete() and _episode_effects.publish(source, _apply_episode_metadata)


func episode_effects_published() -> bool:
	return running() and _episode_effects != null and _episode_effects.published()


func episode_credits_descriptor(sequence: int) -> Dictionary:
	if not high_scores_complete() or not _episode_high_score_effects_ready():
		return {}
	var ending := episode_end_plan(sequence)
	if ending.is_empty():
		return {}
	return Credits.build(
		configuration(),
		_level_result.record(),
		committed_continuation(sequence),
		ending.history,
		_gameplay_context().session
	)


func prepare_episode_credits(sequence: int) -> bool:
	var descriptor := episode_credits_descriptor(sequence)
	if descriptor.is_empty():
		return false
	if _credits != null:
		return _credits_sequence == sequence and _credits.descriptor() == descriptor
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = ticks_executed()
	context["decision"] = sequence
	var owner := CreditsConnection.new()
	if not owner.begin(context, descriptor):
		return _fail(owner.error)
	_credits = owner
	_credits_sequence = sequence
	return _settle_credits()


func credits_for_view(sequence: int) -> Dictionary:
	return _credits.descriptor() if _credits_current(sequence) else {}


func credits_complete(sequence: int) -> bool:
	return _credits_current(sequence) and _credits.complete()


func credits_receipt(sequence: int) -> Dictionary:
	return _credits.receipt() if credits_complete(sequence) else {}


func credits_committed_page(sequence: int) -> int:
	return _credits.pages.committed_page() if _credits_current(sequence) else 0


func credits_action(sequence: int, action: String, page := 1, digest := "", context := {}) -> bool:
	if not _credits_current(sequence):
		return false
	var accepted := false
	match action:
		"ready":
			accepted = _credits.ready(page, digest)
		"advance":
			accepted = _credits.advance(page, digest)
		"finish":
			accepted = _credits.finish(context)
	if not _credits.error.is_empty():
		return _fail(_credits.error)
	return _settle_credits() if accepted else false


func _credits_current(sequence: int) -> bool:
	return (
		running()
		and _credits != null
		and _credits_sequence == sequence
		and _credits.descriptor() == episode_credits_descriptor(sequence)
	)


func _settle_credits() -> bool:
	if not _credits.settle(_connection.transport):
		return _fail(_credits.error)
	changed.emit()
	return running()


func _receive_credits(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := CreditsWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_credits_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var sequence: int = message.sequence >> 16
	if (
		message.epoch != _pause.epoch
		or message.tick != ticks_executed()
		or episode_credits_descriptor(sequence).is_empty()
	):
		_fail("credits_context_mismatch")
		return
	if _credits == null:
		if message.kind != Wire.Kind.STORY_READY or not prepare_episode_credits(sequence):
			_fail("credits_before_preparation")
			return
	var owner: RefCounted = _credits
	if not _credits_current(sequence) or not owner.receive(packet):
		_fail("credits_context_mismatch" if owner.error.is_empty() else owner.error)
		return
	_settle_credits()


func episode_announcement_descriptor(sequence: int) -> Dictionary:
	var plan := agreed_next_episode(sequence)
	return Announcement.build(plan) if not plan.is_empty() else {}


func prepare_episode_announcement(sequence: int) -> bool:
	var descriptor := episode_announcement_descriptor(sequence)
	if descriptor.is_empty():
		return false
	if _announcement != null:
		return _announcement_sequence == sequence and _announcement.descriptor() == descriptor
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = ticks_executed()
	context["decision"] = sequence
	var owner := AnnouncementConnection.new()
	if not owner.begin(context, descriptor):
		return _fail(owner.error)
	_announcement = owner
	_announcement_sequence = sequence
	return _settle_announcement()


func announcement_for_view(sequence: int) -> Dictionary:
	return _announcement.descriptor() if _announcement_current(sequence) else {}


func announcement_complete(sequence: int) -> bool:
	return _announcement_current(sequence) and _announcement.complete()


func announcement_receipt(sequence: int) -> Dictionary:
	return _announcement.receipt() if announcement_complete(sequence) else {}


func announcement_committed_page(sequence: int) -> int:
	return _announcement.pages.committed_page() if _announcement_current(sequence) else 0


func announcement_action(sequence: int, action: String, page := 1, digest := "", context := {}) -> bool:
	if not _announcement_current(sequence):
		return false
	var accepted := false
	match action:
		"ready":
			accepted = _announcement.ready(page, digest)
		"advance":
			accepted = _announcement.advance(page, digest)
		"finish":
			accepted = _announcement.finish(context)
	if not _announcement.error.is_empty():
		return _fail(_announcement.error)
	return _settle_announcement() if accepted else false


func _announcement_current(sequence: int) -> bool:
	return (
		running()
		and _announcement != null
		and _announcement_sequence == sequence
		and _announcement.descriptor() == episode_announcement_descriptor(sequence)
	)


func _settle_announcement() -> bool:
	if not _announcement.settle(_connection.transport):
		return _fail(_announcement.error)
	changed.emit()
	return running()


func _receive_announcement(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := AnnouncementWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_announcement_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var sequence: int = message.sequence >> 16
	if (
		message.epoch != _pause.epoch
		or message.tick != ticks_executed()
		or episode_announcement_descriptor(sequence).is_empty()
	):
		_fail("announcement_context_mismatch")
		return
	if _announcement == null:
		if message.kind != Wire.Kind.STORY_READY or not prepare_episode_announcement(sequence):
			_fail("announcement_before_preparation")
			return
	var owner: RefCounted = _announcement
	if not _announcement_current(sequence) or not owner.receive(packet):
		_fail("announcement_context_mismatch" if owner.error.is_empty() else owner.error)
		return
	_settle_announcement()


func _reward_ending(sequence: int) -> Dictionary:
	if not high_scores_complete() or not _episode_high_score_effects_ready():
		return {}
	var ending := episode_end_plan(sequence)
	if ending.is_empty() or (ending.presentation.has("credits") and not credits_complete(sequence)):
		return {}
	return ending


## Explicit backend boundary. Scene progression/native adoption is still held.
func prepare_episode_reward(sequence: int) -> bool:
	var ending := _reward_ending(sequence)
	if ending.is_empty():
		return false
	if _reward != null:
		return _reward_sequence == sequence and _reward.ending_digest() == ending.digest and _settle_reward()
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = ticks_executed()
	context["decision"] = sequence
	var agreement := RewardAgreement.new()
	if not agreement.begin(
		context, configuration(), _level_result.record(), committed_continuation(sequence), ending.history
	):
		return _fail(agreement.error)
	_reward = agreement
	_reward_sequence = sequence
	if context.player == 1:
		var roll := -1
		if ending.script.jump_back_to_episode1:
			roll = Reward.roll_from_bytes(Crypto.new().generate_random_bytes(32))
			if roll < 0:
				return _fail("reward_entropy_failed")
		if not agreement.propose(roll):
			return _fail(agreement.error)
	return _settle_reward()


func episode_reward_result(sequence: int) -> Dictionary:
	if not running() or _reward == null or sequence != _reward_sequence:
		return {}
	var ending := _reward_ending(sequence)
	return _reward.result() if not ending.is_empty() and ending.digest == _reward.ending_digest() else {}


## Detached preview only. It grants neither announcement nor native adoption.
func next_episode_plan(sequence: int, seed: String) -> Dictionary:
	if not Config.hex_string(seed, 16):
		return {}
	var reward := episode_reward_result(sequence)
	var ending := _reward_ending(sequence)
	if reward.is_empty() or ending.is_empty():
		return {}
	var oracle: RefCounted = _campaign_cursor.get("_campaign") if _campaign_cursor is CampaignCursor else null
	var builder := NextEpisode.new(_preparation.get("_data_dir"), oracle)
	var plan := builder.build(
		configuration(), _level_result.record(), committed_continuation(sequence), ending.history, reward, seed
	)
	return plan if episode_reward_result(sequence) == reward else {}


## Explicit preparation only; the current ending checkpoint stays held.
func prepare_next_episode(sequence: int) -> bool:
	var reward := episode_reward_result(sequence)
	var ending := _reward_ending(sequence)
	if reward.is_empty() or ending.is_empty():
		return false
	if _next_episode != null:
		return (
			_next_episode_sequence == sequence
			and _next_episode.reward_digest() == reward.digest
			and _settle_next_episode()
		)
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = ticks_executed()
	context["decision"] = sequence
	var oracle: RefCounted = _campaign_cursor.get("_campaign") if _campaign_cursor is CampaignCursor else null
	var builder := NextEpisode.new(_preparation.get("_data_dir"), oracle)
	var agreement := NextEpisodeAgreement.new()
	if not agreement.begin(
		context,
		configuration(),
		_level_result.record(),
		committed_continuation(sequence),
		ending.history,
		reward,
		builder
	):
		return _fail(agreement.error)
	_next_episode = agreement
	_next_episode_sequence = sequence
	if context.player == 1:
		var bytes := Crypto.new().generate_random_bytes(8)
		if bytes.size() != 8:
			return _fail("next_episode_entropy_failed")
		if not agreement.propose(bytes.hex_encode()):
			return _fail(agreement.error)
	return _settle_next_episode()


func agreed_next_episode(sequence: int) -> Dictionary:
	if not running() or _next_episode == null or _next_episode_sequence != sequence:
		return {}
	var reward := episode_reward_result(sequence)
	if reward.is_empty() or reward.digest != _next_episode.reward_digest():
		return {}
	var plan: Dictionary = _next_episode.result()
	if not _next_episode.error.is_empty():
		_fail(_next_episode.error)
		return {}
	if plan.is_empty():
		return {}
	if next_episode_plan(sequence, plan.settings.seed) != plan:
		_fail("next_episode_source_changed")
		return {}
	return plan


## Read-only ledger. Arbitrary caller receipts never authorize backend loading.
func next_episode_entry(sequence: int) -> Dictionary:
	var plan := agreed_next_episode(sequence)
	var receipt := announcement_receipt(sequence)
	if plan.is_empty() or receipt.is_empty():
		return {}
	var context := story_context()
	var background := ""
	var story := {}
	if _entry_story != null:
		if not _entry_story_current(sequence):
			return {}
		context = _entry_story_initial.duplicate()
		background = _entry_story_background
		story = _entry_story.receipt()
	var route := EpisodeEntry.derive(plan, receipt, story, context, background)
	return route if agreed_next_episode(sequence) == plan and announcement_receipt(sequence) == receipt else {}


## Owned render context only; never adopts new-episode Game/native state.
func episode_shop_menu(sequence: int) -> Dictionary:
	var plan := agreed_next_episode(sequence)
	var route := next_episode_entry(sequence)
	var reward := episode_reward_result(sequence)
	if (
		plan.is_empty()
		or route.get("stage") != "shop"
		or reward.is_empty()
		or not Config.integer(route.script.get("section"), 1, 65535)
	):
		return {}
	var record := _level_result.record()
	var menu := {
		"kind": "shop",
		"episode": plan.settings.episode,
		"source_plan": plan.digest,
		"source_entry": route.digest,
		"script": route.script.duplicate(true),
		"earned":
		{
			"loadout": reward.loadout.duplicate(),
			"loadout2": reward.loadout2.duplicate(),
			"cash": record.stats.cash,
			"cash2": record.stats.cash2
		}
	}
	menu["digest"] = StoryScript.digest(menu)
	return (
		menu
		if (
			not menu.digest.is_empty()
			and agreed_next_episode(sequence) == plan
			and next_episode_entry(sequence) == route
			and episode_reward_result(sequence) == reward
		)
		else {}
	)


## Original Start derivation only; no remote choice or loading permission.
func next_episode_shop_preview(sequence: int) -> Dictionary:
	var plan := agreed_next_episode(sequence)
	var route := next_episode_entry(sequence)
	if plan.is_empty() or route.get("stage") != "shop":
		return {}
	var oracle: RefCounted = _campaign_cursor.get("_campaign") if _campaign_cursor is CampaignCursor else null
	var builder := EpisodeShop.new(_preparation.get("_data_dir"), oracle)
	var choice := builder.build(plan, route, _level_result.record())
	return choice if agreed_next_episode(sequence) == plan and next_episode_entry(sequence) == route else {}


## Explicit host intent is separate from independently preparing a candidate.
func prepare_episode_shop_start(sequence: int) -> bool:
	var choice := next_episode_shop_preview(sequence)
	if choice.is_empty():
		return false
	if _episode_shop != null:
		return (
			_episode_shop_sequence == sequence
			and _episode_shop.candidate_digest() == choice.digest
			and _settle_episode_shop()
		)
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = ticks_executed()
	context["decision"] = sequence
	var agreement := EpisodeShopAgreement.new()
	if not agreement.begin(context, choice):
		return _fail(agreement.error)
	_episode_shop = agreement
	_episode_shop_sequence = sequence
	return _settle_episode_shop()


func propose_episode_shop_start(sequence: int) -> bool:
	if not running() or player_for_view() != 1 or not prepare_episode_shop_start(sequence):
		return false
	if not _episode_shop.propose():
		return _fail(_episode_shop.error)
	return _settle_episode_shop()


func agreed_episode_shop_start(sequence: int) -> Dictionary:
	if not running() or _episode_shop == null or _episode_shop_sequence != sequence:
		return {}
	var choice := next_episode_shop_preview(sequence)
	if choice.is_empty():
		return {}
	if choice.digest != _episode_shop.candidate_digest():
		_fail("episode_shop_source_changed")
		return {}
	return _episode_shop.result()


func _settle_episode_shop() -> bool:
	if not _episode_shop.settle(_connection.transport):
		return _fail(_episode_shop.error)
	changed.emit()
	return running()


func _receive_episode_shop(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := EpisodeShopWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_episode_shop_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var choice := next_episode_shop_preview(message.decision)
	if (
		message.epoch != _pause.epoch
		or message.tick != ticks_executed()
		or choice.is_empty()
		or choice.source_entry != message.entry
		or choice.digest != message.digest
	):
		_fail("episode_shop_context_mismatch")
		return
	if _episode_shop == null:
		if message.kind != "offer" or not prepare_episode_shop_start(message.decision):
			_fail("episode_shop_before_preparation")
			return
	var agreement: RefCounted = _episode_shop
	if (
		_episode_shop_sequence != message.decision
		or agreement.candidate_digest() != choice.digest
		or not agreement.receive(packet)
	):
		_fail("episode_shop_source_changed" if agreement.error.is_empty() else agreement.error)
		return
	_settle_episode_shop()


func next_episode_entry_request(sequence: int) -> Dictionary:
	var route := next_episode_entry(sequence)
	return route.request.duplicate(true) if route.get("stage") == "level" else {}


func prepare_entry_story(sequence: int, background: String) -> bool:
	if not Config.hex_string(background, 64):
		return false
	if _entry_story != null:
		return (
			_entry_story_current(sequence)
			and (background == _entry_story_background or _fail("changed_entry_story_background"))
		)
	var plan := agreed_next_episode(sequence)
	var announcement := announcement_receipt(sequence)
	if plan.is_empty() or announcement.is_empty():
		return false
	var initial := story_context()
	var route := EpisodeEntry.derive(plan, announcement, {}, initial, background)
	if route.get("stage") != "story":
		return false
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = ticks_executed()
	context["decision"] = sequence
	var owner := EntryStory.new()
	if not owner.begin(context, route.story):
		return _fail(owner.error)
	_entry_story = owner
	_entry_story_sequence = sequence
	_entry_story_initial = initial.duplicate()
	_entry_story_background = background
	_entry_story_announcement = announcement.digest
	if not _entry_story_early.is_empty():
		var early := _entry_story_early.duplicate(true)
		_entry_story_early.clear()
		if Time.get_ticks_msec() >= early.time + StoryPages.RENDER_TIMEOUT_MS or not owner.receive(early.packet):
			return _fail("entry_story_timeout" if owner.error.is_empty() else owner.error)
	return _settle_entry_story()


func _entry_story_current(sequence: int) -> bool:
	if not running() or _entry_story == null or _entry_story_sequence != sequence:
		return false
	var owner: RefCounted = _entry_story
	var plan := agreed_next_episode(sequence)
	var announcement := announcement_receipt(sequence)
	if plan.is_empty() or announcement.is_empty() or announcement.digest != _entry_story_announcement:
		return false
	return (
		_entry_story == owner
		and (
			owner.descriptor()
			== StoryScript.prepare(plan.entry, plan.digest, _entry_story_initial, _entry_story_background)
		)
	)


func entry_story_for_view(sequence: int) -> Dictionary:
	return _entry_story.descriptor() if _entry_story_current(sequence) else {}


func entry_story_complete(sequence: int) -> bool:
	return _entry_story_current(sequence) and _entry_story.complete()


func entry_story_receipt(sequence: int) -> Dictionary:
	return _entry_story.receipt() if entry_story_complete(sequence) else {}


func entry_story_committed_page(sequence: int) -> int:
	return _entry_story.pages.committed_page() if _entry_story_current(sequence) else 0


func mark_entry_story_ready(sequence: int, page: int, digest: String) -> bool:
	return _entry_story_action(sequence, "ready", page, digest)


func request_entry_story_advance(sequence: int, page: int, digest: String) -> bool:
	return _entry_story_action(sequence, "advance", page, digest)


func mark_entry_story_finished(sequence: int, context: Dictionary) -> bool:
	return _entry_story_action(sequence, "finish", 1, "", context)


func _entry_story_action(sequence: int, action: String, page: int, digest: String, context := {}) -> bool:
	if not _entry_story_current(sequence):
		return false
	var accepted := false
	match action:
		"ready":
			accepted = _entry_story.ready(page, digest)
		"advance":
			accepted = _entry_story.advance(page, digest)
		"finish":
			accepted = _entry_story.finish(context)
	if not _entry_story.error.is_empty():
		return _fail(_entry_story.error)
	return _settle_entry_story() if accepted else false


func _settle_entry_story() -> bool:
	if not _entry_story.settle(_connection.transport):
		return _fail(_entry_story.error)
	if _entry_story.complete():
		_story_context = _entry_story.pages.final_context()
	changed.emit()
	return running()


func _receive_entry_story(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := EntryStoryWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_entry_story_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var sequence: int = message.sequence >> 16
	if message.epoch != _pause.epoch or message.tick != ticks_executed() or announcement_receipt(sequence).is_empty():
		_fail("entry_story_context_mismatch")
		return
	if _entry_story == null:
		if (
			next_episode_entry(sequence).get("stage") != "story"
			or message.kind != Wire.Kind.STORY_READY
			or (message.sequence & 0xffff) != 1
		):
			_fail("entry_story_before_preparation")
			return
		if _entry_story_early.is_empty():
			_entry_story_early = {"packet": packet.duplicate(), "time": Time.get_ticks_msec()}
		elif _entry_story_early.packet != packet:
			_fail("conflicting_early_entry_story")
		elif Time.get_ticks_msec() >= _entry_story_early.time + StoryPages.RENDER_TIMEOUT_MS:
			_fail("entry_story_timeout")
		return
	var owner: RefCounted = _entry_story
	if not _entry_story_current(sequence) or not owner.receive(packet):
		_fail("entry_story_source_changed" if owner.error.is_empty() else owner.error)
		return
	_settle_entry_story()


func next_episode_after_shop(sequence: int) -> Dictionary:
	var choice := agreed_episode_shop_start(sequence)
	var entry := next_episode_entry(sequence)
	if choice.is_empty() or entry.is_empty():
		return {}
	var initial := story_context()
	var background := ""
	var receipt := {}
	if _after_shop_story != null:
		if not _after_shop_story_current(sequence):
			return {}
		initial = _after_shop_story_initial.duplicate()
		background = _after_shop_story_background
		receipt = _after_shop_story.receipt()
	var route := AfterShop.derive(choice, entry, receipt, initial, background)
	return route if agreed_episode_shop_start(sequence) == choice and next_episode_entry(sequence) == entry else {}


func next_episode_after_shop_request(sequence: int) -> Dictionary:
	var route := next_episode_after_shop(sequence)
	return route.request.duplicate(true) if route.get("stage") == "level" else {}


func prepare_after_shop_story(sequence: int, background: String) -> bool:
	if not Config.hex_string(background, 64):
		return false
	if _after_shop_story != null:
		return (
			_after_shop_story_current(sequence)
			and (background == _after_shop_story_background or _fail("changed_after_shop_story_background"))
		)
	var choice := agreed_episode_shop_start(sequence)
	var entry := next_episode_entry(sequence)
	if choice.is_empty() or entry.is_empty():
		return false
	var initial := story_context()
	var route := AfterShop.derive(choice, entry, {}, initial, background)
	if route.get("stage") != "story":
		return false
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = ticks_executed()
	context["decision"] = sequence
	var owner := AfterShopStory.new()
	if not owner.begin(context, route.story):
		return _fail(owner.error)
	_after_shop_story = owner
	_after_shop_story_sequence = sequence
	_after_shop_story_initial = initial.duplicate()
	_after_shop_story_background = background
	_after_shop_story_entry = entry.digest
	if not _after_shop_story_early.is_empty():
		var early := _after_shop_story_early.duplicate(true)
		_after_shop_story_early.clear()
		if Time.get_ticks_msec() >= early.time + StoryPages.RENDER_TIMEOUT_MS or not owner.receive(early.packet):
			return _fail("after_shop_story_timeout" if owner.error.is_empty() else owner.error)
	return _settle_after_shop_story()


func _after_shop_story_current(sequence: int) -> bool:
	if not running() or _after_shop_story == null or _after_shop_story_sequence != sequence:
		return false
	var owner: RefCounted = _after_shop_story
	var choice := agreed_episode_shop_start(sequence)
	var entry := next_episode_entry(sequence)
	if choice.is_empty() or entry.is_empty() or entry.digest != _after_shop_story_entry:
		return false
	return (
		_after_shop_story == owner
		and (
			owner.descriptor()
			== StoryScript.prepare(
				choice.script, choice.digest, _after_shop_story_initial, _after_shop_story_background
			)
		)
	)


func after_shop_story_for_view(sequence: int) -> Dictionary:
	return _after_shop_story.descriptor() if _after_shop_story_current(sequence) else {}


func after_shop_story_complete(sequence: int) -> bool:
	return _after_shop_story_current(sequence) and _after_shop_story.complete()


func after_shop_story_receipt(sequence: int) -> Dictionary:
	return _after_shop_story.receipt() if after_shop_story_complete(sequence) else {}


func after_shop_story_committed_page(sequence: int) -> int:
	return _after_shop_story.pages.committed_page() if _after_shop_story_current(sequence) else 0


func mark_after_shop_story_ready(sequence: int, page: int, digest: String) -> bool:
	return _after_shop_story_action(sequence, "ready", page, digest)


func request_after_shop_story_advance(sequence: int, page: int, digest: String) -> bool:
	return _after_shop_story_action(sequence, "advance", page, digest)


func mark_after_shop_story_finished(sequence: int, context: Dictionary) -> bool:
	return _after_shop_story_action(sequence, "finish", 1, "", context)


func _after_shop_story_action(sequence: int, action: String, page: int, digest: String, context := {}) -> bool:
	if not _after_shop_story_current(sequence):
		return false
	var accepted := false
	match action:
		"ready":
			accepted = _after_shop_story.ready(page, digest)
		"advance":
			accepted = _after_shop_story.advance(page, digest)
		"finish":
			accepted = _after_shop_story.finish(context)
	if not _after_shop_story.error.is_empty():
		return _fail(_after_shop_story.error)
	return _settle_after_shop_story() if accepted else false


func _settle_after_shop_story() -> bool:
	if not _after_shop_story.settle(_connection.transport):
		return _fail(_after_shop_story.error)
	if _after_shop_story.complete():
		_story_context = _after_shop_story.pages.final_context()
	changed.emit()
	return running()


func _receive_after_shop_story(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := AfterShopWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_after_shop_story_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var sequence: int = message.sequence >> 16
	if (
		message.epoch != _pause.epoch
		or message.tick != ticks_executed()
		or agreed_episode_shop_start(sequence).is_empty()
	):
		_fail("after_shop_story_context_mismatch")
		return
	if _after_shop_story == null:
		if (
			next_episode_after_shop(sequence).get("stage") != "story"
			or message.kind != Wire.Kind.STORY_READY
			or (message.sequence & 0xffff) != 1
		):
			_fail("after_shop_story_before_preparation")
			return
		if _after_shop_story_early.is_empty():
			_after_shop_story_early = {"packet": packet.duplicate(), "time": Time.get_ticks_msec()}
		elif _after_shop_story_early.packet != packet:
			_fail("conflicting_early_after_shop_story")
		elif Time.get_ticks_msec() >= _after_shop_story_early.time + StoryPages.RENDER_TIMEOUT_MS:
			_fail("after_shop_story_timeout")
		return
	var owner: RefCounted = _after_shop_story
	if not _after_shop_story_current(sequence) or not owner.receive(packet):
		_fail("after_shop_story_source_changed" if owner.error.is_empty() else owner.error)
		return
	_settle_after_shop_story()


func _settle_next_episode() -> bool:
	if not _next_episode.settle(_connection.transport):
		return _fail(_next_episode.error)
	changed.emit()
	return running()


func _receive_next_episode(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := NextEpisodeWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_next_episode_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var reward := episode_reward_result(message.decision)
	if (
		reward.is_empty()
		or message.epoch != _pause.epoch
		or message.tick != ticks_executed()
		or message.reward != reward.digest
	):
		_fail("next_episode_context_mismatch")
		return
	if _next_episode == null:
		if message.kind != "offer" or not prepare_next_episode(message.decision):
			_fail("next_episode_before_preparation")
			return
	var agreement: RefCounted = _next_episode
	if _next_episode_sequence != message.decision or not agreement.receive(packet):
		_fail("next_episode_context_mismatch" if agreement.error.is_empty() else agreement.error)
		return
	_settle_next_episode()


func _settle_reward() -> bool:
	if not _reward.settle(_connection.transport):
		return _fail(_reward.error)
	changed.emit()
	return running()


func _receive_reward(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RewardWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_reward_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var ending := _reward_ending(message.decision)
	if (
		ending.is_empty()
		or message.epoch != _pause.epoch
		or message.tick != ticks_executed()
		or message.ending != ending.digest
	):
		_fail("reward_context_mismatch")
		return
	if _reward == null:
		if message.kind != "offer" or not prepare_episode_reward(message.decision):
			_fail("reward_before_preparation")
			return
	var agreement: RefCounted = _reward
	if _reward_sequence != message.decision or not agreement.receive(packet):
		_fail("reward_context_mismatch" if agreement.error.is_empty() else agreement.error)
		return
	_settle_reward()


func _apply_episode_metadata(bundle: Dictionary) -> bool:
	if (
		bundle.size() != 3
		or not bundle.get("level_name") is String
		or not bundle.get("last_level_name") is String
		or not bundle.get("banners") is PackedInt32Array
	):
		return false
	var count := preload("res://scripts/achievements_screen.gd").ACHIEVEMENTS.size()
	var seen := {}
	for id in bundle.banners:
		if id < 0 or id >= count or seen.has(id):
			return false
		seen[id] = true
	for id in bundle.banners:
		if id not in _episode_notifications:
			_episode_notifications.append(id)
	Game.level_name = bundle.level_name
	Game.last_level_name = bundle.last_level_name
	return true


## Presentation-only single-ID transfer. Never reads/writes the local Game queue.
func claim_episode_notification(view: Node) -> PackedInt32Array:
	if is_mini_game():
		return PackedInt32Array()
	if not views_ready() or not is_instance_valid(view) or _episode_notifications.is_empty():
		return PackedInt32Array()
	var native := simulation_for_view()
	if not is_instance_valid(native) or native.level_ended():
		return PackedInt32Array()
	var id := view.get_instance_id()
	if not _view_borrows.has(id) or _view_borrows[id].get_ref() != view:
		return PackedInt32Array()
	if (
		view.get("backend") != self
		or view.get("sim") != native
		or view.get("player") != player_for_view()
		or view.get("_presentation_ready") != true
		or not view.has_method("entry_pending")
		or view.entry_pending()
	):
		return PackedInt32Array()
	return PackedInt32Array([_episode_notifications.pop_front()])


func _settle_episode_effects(notify := true) -> bool:
	var executor: RefCounted = _episode_effects
	if executor == null:
		return false
	if not executor.settle(_connection.transport):
		return _fail(executor.error)
	if notify:
		changed.emit()
	return running()


func _receive_episode_effects(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := EffectWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_episode_effect_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var descriptor := episode_effect_descriptor(message.decision)
	if (
		descriptor.is_empty()
		or not story_complete(message.decision)
		or message.epoch != _pause.epoch
		or message.tick != ticks_executed()
		or message.descriptor != descriptor.digest
	):
		_fail("episode_effect_context_mismatch")
		return
	if _episode_effects == null:
		if message.kind != "ready":
			_fail("episode_effect_before_preparation")
			return
		if not prepare_episode_effects(message.decision):
			return
	if not _episode_effects.receive(message):
		_fail(_episode_effects.error)
		return
	_settle_episode_effects()


func result_for_view() -> RefCounted:
	return _level_result if completion_agreed() else null


func result_elapsed_seconds() -> int:
	return _completion.elapsed_seconds() if completion_agreed() else -1


func mark_result_screen_ready(stage: int) -> bool:
	if not completion_agreed():
		return false
	if not _completion.screen_ready(stage):
		return _fail(_completion.error) if not _completion.error.is_empty() else false
	return _settle_completion()


func request_result_advance(stage: int) -> bool:
	return completion_agreed() and _completion.request_advance(stage, Time.get_ticks_msec()) and _settle_completion()


func result_committed_phase() -> int:
	return _completion.committed_phase() if running() else 0


func _completion_context() -> bool:
	if _completion.epoch == _pause.epoch:
		return true
	if _completion.active():
		return _fail("changed_completion_epoch")
	_completion = Completion.new()
	var context: Dictionary = _gameplay_context()
	if not _completion.configure(context.session, _pause.epoch, context.player, configuration().input_delay):
		return _fail(_completion.error)
	return true


func _settle_completion() -> bool:
	if not _completion.error.is_empty():
		return _fail(_completion.error)
	for message in _completion.take_messages():
		if _connection.transport.send_packet(Wire.encode(message)) != OK:
			return _fail("completion_send_failed")
	changed.emit()
	return running()


func _receive_view_ready(packet: PackedByteArray) -> void:
	var context: Dictionary = _gameplay_context()
	var message := Wire.decode(packet, packet.slice(8, 24).hex_encode(), packet.decode_u32(24), 3 - context.player)
	if message.is_empty():
		_fail("invalid_view_ready")
		return
	if message.session != context.session or message.epoch != context.epoch:
		return
	if (
		message.tick != 0
		or message.sequence != 1
		or message.digest != _configuration_digest()
		or (not _view_remote and ticks_executed() != 0)
	):
		_fail("invalid_view_ready")
		return
	_view_remote = true
	changed.emit()


## Diagnostic valid only at the same untouched observer-consumption boundary.
func diagnostic_digest() -> String:
	if is_mini_game():
		var native := simulation_for_view()
		return native.network_diagnostic_digest() if native != null else ""
	if not running():
		return ""
	return _preparation.get("_preview").network_diagnostic_digest()


func _changed() -> void:
	if _stopping:
		return
	if not _connection.error.is_empty():
		_fail(_connection.error)
		return
	if not _preparation.error.is_empty():
		_fail(_preparation.error)
		return
	if _connection.running and not _activated:
		if not _preparation.verify_preview():
			_fail(_preparation.error)
			return
		var context: Dictionary = _gameplay_context()
		if not _runner.activate(
			_preparation.get("_preview"), _preparation.configuration(), context.session, context.epoch, context.player
		):
			_fail(_runner.error)
			return
		if not ClassDB.class_exists("TyrianNetworkEpisodeObserver"):
			_fail("native_rebuild_required")
			return
		_episode_history = {"initial_episode": configuration().episode, "repeated": false}
		_episode_observer = ClassDB.instantiate("TyrianNetworkEpisodeObserver")
		_begin_episode_observation(_preparation.get("_preview"))
		_activated = true
		_pause = PauseController.new()
		if not _pause.configure(context.session, context.epoch, context.player, configuration().input_delay):
			_fail(_pause.error)
			return
	changed.emit()


func _receive_input(packet: PackedByteArray) -> void:
	if not running():
		_fail("input_before_start")
		return
	if packet.slice(0, 4) == RestoredRewardWire.MAGIC.to_utf8_buffer():
		_receive_restored_reward(packet)
		return
	if packet.slice(0, 4) == RestoredNextWire.MAGIC.to_utf8_buffer():
		_receive_restored_next_episode(packet)
		return
	if packet.slice(0, 4) == ReplayEpisodeViewWire.MAGIC.to_utf8_buffer():
		_receive_replay_episode_view_load(packet)
		return
	if packet.slice(0, 4) == ReplayEpisodeLoadWire.MAGIC.to_utf8_buffer():
		_receive_replay_episode_load(packet)
		return
	if packet.slice(0, 4) == RestoredLoadWire.MAGIC.to_utf8_buffer():
		_receive_restored_episode_load(packet)
		return
	if packet.slice(0, 4) == RestoredAfterStoryWire.MAGIC.to_utf8_buffer():
		_receive_restored_after_shop_story(packet)
		return
	if packet.slice(0, 4) == RestoredEpisodeShopWire.MAGIC.to_utf8_buffer():
		_receive_restored_episode_shop(packet)
		return
	if packet.slice(0, 4) == RestoredEntryStoryWire.MAGIC.to_utf8_buffer():
		_receive_restored_entry_story(packet)
		return
	if packet.slice(0, 4) == RestoredAnnouncementWire.MAGIC.to_utf8_buffer():
		_receive_restored_announcement(packet)
		return
	if packet.slice(0, 4) == RestoredCreditsWire.MAGIC.to_utf8_buffer():
		_receive_restored_credits(packet)
		return
	if packet.slice(0, 4) == RestoredHighScoreWire.MAGIC.to_utf8_buffer():
		_receive_restored_high_scores(packet)
		return
	if packet.slice(0, 4) == RestoredEffectReceiptWire.MAGIC.to_utf8_buffer():
		_receive_restored_episode_effects(packet)
		return
	if packet.slice(0, 4) == RestoredEffectWire.MAGIC.to_utf8_buffer():
		_receive_restored_effect_comparison(packet)
		return
	if packet.slice(0, 4) == RestoredEndingWire.MAGIC.to_utf8_buffer():
		_receive_restored_ending(packet)
		return
	if packet.slice(0, 4) == ReplayEpisodeShopWire.MAGIC.to_utf8_buffer():
		_receive_replay_episode_shop(packet)
		return
	if packet.slice(0, 4) == ReplayAfterStoryWire.MAGIC.to_utf8_buffer():
		_receive_replay_after_shop_story(packet)
		return
	if packet.slice(0, 4) == ReplayEntryStoryWire.MAGIC.to_utf8_buffer():
		_receive_replay_entry_story(packet)
		return
	if packet.slice(0, 4) == ReplayAnnouncementWire.MAGIC.to_utf8_buffer():
		_receive_replay_announcement(packet)
		return
	if packet.slice(0, 4) == ReplayNextWire.MAGIC.to_utf8_buffer():
		_receive_replay_next_episode(packet)
		return
	if packet.slice(0, 4) == ReplayRewardWire.MAGIC.to_utf8_buffer():
		_receive_replay_reward(packet)
		return
	if packet.slice(0, 4) == ReplayCreditsWire.MAGIC.to_utf8_buffer():
		_receive_replay_credits(packet)
		return
	if packet.slice(0, 4) == ReplayScoreWire.MAGIC.to_utf8_buffer():
		_receive_replay_high_scores(packet)
		return
	if packet.slice(0, 4) == ReplayProfileWire.MAGIC.to_utf8_buffer():
		_receive_replay_profile(packet)
		return
	if packet.slice(0, 4) == ReplayEffectWire.MAGIC.to_utf8_buffer():
		_receive_replay_effect_comparison(packet)
		return
	if packet.slice(0, 4) == ReplayEndingWire.MAGIC.to_utf8_buffer():
		_receive_replay_ending(packet)
		return
	if packet.slice(0, 4) == ReplayShopWire.MAGIC.to_utf8_buffer():
		_receive_replay_shop(packet)
		return
	if packet.slice(0, 4) == ReplayScreenWire.MAGIC.to_utf8_buffer():
		_receive_replay_screens(packet)
		return
	if packet.slice(0, 4) == ReplayTerminalWire.MAGIC.to_utf8_buffer():
		_receive_replay_terminal(packet)
		return
	if packet.slice(0, 4) == ReplayHandoffWire.MAGIC.to_utf8_buffer():
		_receive_replay_handoff(packet)
		return
	if packet.slice(0, 4) == ReplayLoadWire.MAGIC.to_utf8_buffer():
		_receive_replay_preparation(packet)
		return
	if packet.slice(0, 4) == ReplayWire.MAGIC.to_utf8_buffer():
		_receive_restored_replay(packet)
		return
	if packet.slice(0, 4) == RestoredShopWire.MAGIC.to_utf8_buffer():
		_receive_restored_shop(packet)
		return
	if (
		packet.size() >= Wire.HEADER_BYTES
		and int(packet[6]) == Wire.Kind.READY
		and _active_replay_flight == null
		and _replay_handoff != null
		and packet.decode_u32(24) == _pause.epoch + 1
	):
		_stage_replay_view_ready(packet)
		return
	if mini_game_campaign_applied() and packet.slice(0, 4) == "OT2N".to_utf8_buffer():
		_receive_retired_campaign_input(packet)
		return
	if packet.slice(0, 4) == MiniScreenWire.MAGIC.to_utf8_buffer():
		_receive_mini_screens(packet)
		return
	if packet.slice(0, 4) == MiniRestoreWire.MAGIC.to_utf8_buffer():
		_receive_mini_restore(packet)
		return
	if packet.slice(0, 4) == MiniHandoffWire.MAGIC.to_utf8_buffer():
		_receive_mini_handoff(packet)
		return
	if packet.slice(0, 4) == MiniLoadWire.MAGIC.to_utf8_buffer():
		var context := _gameplay_context()
		var message := MiniLoadWire.decode(packet, 3 - context.player)
		if message.is_empty():
			_fail("invalid_mini_game_load_packet")
			return
		if message.session != context.session or message.epoch < _pause.epoch:
			return
		if message.epoch != _pause.epoch or _mini_game_load == null:
			_fail("mini_game_load_before_preparation")
			return
		if not _mini_game_load.receive(packet):
			_fail(_mini_game_load.error)
			return
		_settle_mini_game_load()
		return
	if packet.slice(0, 4) == MiniGameWire.MAGIC.to_utf8_buffer():
		var context := _gameplay_context()
		var message := MiniGameWire.decode(packet, 3 - context.player)
		var expected_epoch: int = _mini_game.get("_context").epoch if _mini_game != null else _pause.epoch
		if message.is_empty():
			_fail("invalid_mini_game_packet")
			return
		if message.session != context.session or message.epoch < expected_epoch:
			return
		if message.epoch != expected_epoch:
			_fail("mini_game_epoch_mismatch")
			return
		if _mini_game == null:
			_fail("mini_game_before_preparation")
			return
		if not _mini_game.receive(packet):
			_fail(_mini_game.error)
			return
		_settle_mini_game()
		return
	if packet.slice(0, 4) == EpisodeLoadWire.MAGIC.to_utf8_buffer():
		_receive_episode_load(packet)
		return
	if packet.slice(0, 4) == AfterShopWire.MAGIC.to_utf8_buffer():
		_receive_after_shop_story(packet)
		return
	if packet.slice(0, 4) == EpisodeShopWire.MAGIC.to_utf8_buffer():
		_receive_episode_shop(packet)
		return
	if packet.slice(0, 4) == EntryStoryWire.MAGIC.to_utf8_buffer():
		_receive_entry_story(packet)
		return
	if packet.slice(0, 4) == AnnouncementWire.MAGIC.to_utf8_buffer():
		_receive_announcement(packet)
		return
	if packet.slice(0, 4) == NextEpisodeWire.MAGIC.to_utf8_buffer():
		_receive_next_episode(packet)
		return
	if packet.slice(0, 4) == RewardWire.MAGIC.to_utf8_buffer():
		_receive_reward(packet)
		return
	if packet.slice(0, 4) == CreditsWire.MAGIC.to_utf8_buffer():
		_receive_credits(packet)
		return
	if packet.slice(0, 4) == EffectWire.MAGIC.to_utf8_buffer():
		_receive_episode_effects(packet)
		return
	if packet.slice(0, 4) == HighScoreWire.MAGIC.to_utf8_buffer():
		_receive_high_scores(packet)
		return
	if packet.size() >= Wire.HEADER_BYTES:
		var context := _gameplay_context()
		if packet.decode_u32(24) < context.epoch:
			var old := Wire.decode(packet, packet.slice(8, 24).hex_encode(), packet.decode_u32(24), 3 - context.player)
			if old.is_empty():
				_fail("invalid_stale_packet")
			return
		if (
			int(packet[6]) == Wire.Kind.READY
			and _replay_episode_load_flow != null
			and packet.decode_u32(24) == _pause.epoch + 1
		):
			_stage_replay_episode_view_ready(packet)
			return
		if (
			int(packet[6]) == Wire.Kind.READY
			and _restored_load_flow != null
			and packet.decode_u32(24) == _pause.epoch + 1
		):
			_stage_restored_episode_view_ready(packet)
			return
		if (
			int(packet[6]) == Wire.Kind.READY
			and not is_mini_game()
			and _mini_handoff != null
			and packet.decode_u32(24) == _pause.epoch + 1
		):
			_stage_mini_view_ready(packet)
			return
		if (
			int(packet[6]) == Wire.Kind.READY
			and _episode_load_agreement != null
			and packet.decode_u32(24) == _pause.epoch + 1
		):
			_stage_episode_view_ready(packet)
			return
		if (
			int(packet[6]) == Wire.Kind.READY
			and _level_load.committed()
			and packet.decode_u32(24) == _level_load.next_epoch
		):
			_stage_next_view_ready(packet)
			return
	if (
		packet.size() >= Wire.HEADER_BYTES
		and int(packet[6]) in [Wire.Kind.STORY_READY, Wire.Kind.STORY_ADVANCE, Wire.Kind.STORY_DONE]
	):
		_receive_story(packet)
		return
	if (
		packet.size() >= Wire.HEADER_BYTES
		and int(packet[6]) in [Wire.Kind.LOAD_SEED, Wire.Kind.LOAD_READY, Wire.Kind.LOAD_ACTIVATE]
	):
		_receive_load(packet)
		return
	if (
		packet.size() >= Wire.HEADER_BYTES
		and int(packet[6]) in [Wire.Kind.CONTINUATION, Wire.Kind.CONTINUATION_ACK, Wire.Kind.CONTINUATION_COMMIT]
	):
		_receive_continuation(packet)
		return
	if (
		packet.size() >= Wire.HEADER_BYTES
		and int(packet[6]) in [Wire.Kind.LEVEL_RESULT, Wire.Kind.LEVEL_READY, Wire.Kind.LEVEL_ADVANCE]
	):
		_receive_completion(packet)
		return
	if packet.size() >= Wire.HEADER_BYTES and int(packet[6]) == Wire.Kind.READY:
		var initial_epoch: int = _gameplay_context().epoch
		if packet.decode_u32(24) == initial_epoch and packet.decode_u32(28) == 0:
			_receive_view_ready(packet)
		else:
			_receive_pause(packet)
		return
	if packet.size() >= Wire.HEADER_BYTES and int(packet[6]) in [Wire.Kind.PAUSE, Wire.Kind.STATE]:
		_receive_pause(packet)
		return
	var result: int = _runner.receive(packet)
	if not _runner.error.is_empty():
		_fail(_runner.error)
	elif result == Buffer.Result.INVALID:
		_fail("invalid_remote_input")


func _receive_pause(packet: PackedByteArray) -> void:
	if not views_ready():
		_fail("pause_before_views")
		return
	var message := Wire.decode(packet, packet.slice(8, 24).hex_encode(), packet.decode_u32(24), 3 - player_for_view())
	if (
		not message.is_empty()
		and (
			_completion.local_reached()
			or (_active_replay_flight != null and _replay_local_return != null)
			or (is_mini_game() and not _mini_terminal.record().is_empty())
		)
	):
		return  # Natural completion supersedes an in-flight future pause target.
	if not _pause.receive(message, ticks_executed(), Time.get_ticks_msec()):
		_fail(_pause.error)
		return
	_settle_pause()


func _receive_completion(packet: PackedByteArray) -> void:
	if not views_ready():
		_fail("completion_before_views")
		return
	var context: Dictionary = _gameplay_context()
	var message := Wire.decode(packet, packet.slice(8, 24).hex_encode(), packet.decode_u32(24), 3 - context.player)
	if message.is_empty():
		_fail("invalid_completion_message")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch:
		_fail("future_completion_epoch")
		return
	if not _completion_context() or not _completion.receive(message, ticks_executed(), Time.get_ticks_msec()):
		if not _completion.error.is_empty():
			_fail(_completion.error)
		return
	_settle_completion()


func _receive_continuation(packet: PackedByteArray) -> void:
	var context: Dictionary = _gameplay_context()
	var message := Wire.decode(packet, packet.slice(8, 24).hex_encode(), packet.decode_u32(24), 3 - context.player)
	if message.is_empty():
		_fail("invalid_continuation_message")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch:
		_fail("future_continuation_epoch")
		return
	if message.sequence == 2 and _story_pending():
		_fail("continuation_before_story")
		return
	if _continuation.has_seen_control(message):
		if not _continuation.receive(message, Time.get_ticks_msec()):
			_fail(_continuation.error)
		else:
			_settle_continuation()
		return
	if not _verify_continuation_state():
		if running():
			_fail("continuation_before_completion")
		return
	if not _continuation_context() or not _continuation.receive(message, Time.get_ticks_msec()):
		if not _continuation.error.is_empty():
			_fail(_continuation.error)
		return
	if message.kind == Wire.Kind.CONTINUATION and not _continuation.has_candidate(message.sequence):
		if not prepare_continuation(message.sequence):
			if running():
				_fail("continuation_derivation_failed")
			return
	_settle_continuation()


func _receive_load(packet: PackedByteArray) -> void:
	var context: Dictionary = _gameplay_context()
	var message := Wire.decode(packet, packet.slice(8, 24).hex_encode(), packet.decode_u32(24), 3 - context.player)
	if message.is_empty():
		_fail("invalid_load_message")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch:
		_fail("future_load_epoch")
		return
	if _level_load.has_seen_control(message):
		if not _level_load.receive(message, Time.get_ticks_msec()):
			_fail(_level_load.error)
		return
	if not _load_context(message.sequence):
		if running():
			_fail("load_before_committed_continuation")
		return
	if _pending_preparation != null and not _pending_preparation.verify_preview():
		_fail(_pending_preparation.error)
		return
	if not _level_load.receive(message, Time.get_ticks_msec()):
		_fail(_level_load.error)
		return
	if message.kind == Wire.Kind.LOAD_SEED and not _prepare_pending_load():
		return
	_settle_load()


func _stage_episode_view_ready(packet: PackedByteArray) -> void:
	var receipt := next_episode_load_receipt(_episode_load_sequence)
	if receipt.is_empty() or _pending_episode == null:
		_fail("episode_view_before_agreement")
		return
	var context := _gameplay_context()
	var message := Wire.decode(packet, context.session, receipt.next_epoch, 3 - context.player)
	if (
		message.is_empty()
		or message.tick != 0
		or message.sequence != 1
		or message.digest != Next.configuration_digest(_pending_episode.configuration())
	):
		_fail("invalid_episode_view_ready")
		return
	_pending_episode_view_ready = true


func _stage_next_view_ready(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := Wire.decode(packet, context.session, _level_load.next_epoch, 3 - context.player)
	if message.is_empty() or _pending_preparation == null:
		_fail("invalid_next_view_ready")
		return
	if (
		message.tick != 0
		or message.sequence != 1
		or message.digest != Next.configuration_digest(_pending_preparation.configuration())
	):
		_fail("invalid_next_view_ready")
		return
	_pending_view_ready = true


func _receive_story(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := Wire.decode(packet, packet.slice(8, 24).hex_encode(), packet.decode_u32(24), 3 - context.player)
	if message.is_empty():
		_fail("invalid_story_message")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch:
		_fail("future_story_epoch")
		return
	var sequence: int = message.sequence >> 16
	if _story_pages.has(sequence):
		var pages: RefCounted = _story_pages[sequence]
		if not pages.has_seen_control(message) and not _verify_continuation_state():
			return
		if not pages.receive(message, Time.get_ticks_msec()):
			_fail(pages.error)
			return
		_settle_story(sequence)
		return
	if _story_early.has(sequence):
		if _story_early[sequence].message != message:
			_fail("conflicting_early_story")
		return
	if not _verify_continuation_state():
		if running():
			_fail("story_before_completion")
		return
	var candidate := committed_continuation(sequence)
	var display_script: Dictionary = candidate.get("script", {})
	if candidate.get("kind") == "episode_end":
		display_script = _episode_score_script(sequence)
	if (
		candidate.is_empty()
		or candidate.get("kind") not in ["level", "shop", "episode_end"]
		or not StoryScript.valid_script(display_script)
		or display_script.screens.is_empty()
		or message.kind != Wire.Kind.STORY_READY
		or message.sequence & 0xffff != 1
		or message.tick != ticks_executed()
		or _load_sequence != 0
	):
		_fail("story_before_preparation")
		return
	if not _story_order_ready(sequence):
		_fail("story_before_previous_completion")
		return
	_story_early[sequence] = {"message": message.duplicate(true), "time": Time.get_ticks_msec()}


func _fail(reason: String) -> bool:
	_clear_mini_game()
	_episode_adoption.clear()
	discard_next_episode_level()
	_episode_history.clear()
	_episode_observer = null
	_episode_observer_failure = ""
	_clear_stories(true)
	_active_context.clear()
	_active_request.clear()
	_view_borrows.clear()
	_awaiting_new_views = false
	_clear_pending_load()
	_continuation = Continuation.new()
	_campaign_cursor = null
	_continuation_candidates.clear()
	_completion = Completion.new()
	_level_result = LevelResult.new()
	_pause = PauseController.new()
	_view_local = false
	_view_remote = false
	_runner.stop()
	_activated = false
	return super._fail(reason)


## Explicit identity agreement hooks only. No activation or simulation adoption.
func prepare_mini_game_checkpoint(checkpoint: RefCounted) -> bool:
	if not running() or checkpoint == null:
		return false
	if not _verify_continuation_state():
		return false
	var saved: Dictionary = checkpoint.descriptor()
	var proposal := committed_continuation(1)
	if saved.is_empty() or proposal.is_empty():
		return false
	if saved.source_result != _level_result.record().get("digest") or saved.source_proposal != proposal.get("digest"):
		return _fail("mini_game_checkpoint_not_owned")
	if _mini_game != null:
		return _mini_game.matches_checkpoint(checkpoint) or _fail("changed_mini_game_checkpoint")
	var context := _gameplay_context()
	context["tick"] = ticks_executed()
	context.epoch = _pause.epoch
	_mini_game = MiniGame.new()
	return _mini_game.begin(context, checkpoint) or _fail(_mini_game.error)


func prepare_mini_game_entry(entry: RefCounted) -> bool:
	if not running() or _mini_game == null:
		return false
	var accepted: bool = _mini_game.prepare_entry(entry)
	if not _mini_game.error.is_empty():
		return _fail(_mini_game.error)
	return _settle_mini_game() if accepted else false


func prepare_mini_game_result(result: RefCounted) -> bool:
	if not running() or _mini_game == null:
		return false
	var accepted: bool = _mini_game.prepare_result(result)
	if not _mini_game.error.is_empty():
		return _fail(_mini_game.error)
	return _settle_mini_game() if accepted else false


func propose_mini_game_agreement() -> bool:
	if not running() or _mini_game == null or not _mini_game.offer():
		return false
	return _settle_mini_game()


func mini_game_receipt(stage: int) -> Dictionary:
	return _mini_game.receipt(stage) if running() and _mini_game != null else {}


func _settle_mini_game() -> bool:
	if not _mini_game.settle(_connection.transport):
		return _fail(_mini_game.error)
	changed.emit()
	return true


func _clear_mini_game() -> void:
	_replay_episode_shop = null
	_replay_episode_shop_early.clear()
	_replay_after_story = null
	_replay_after_binding.clear()
	_replay_after_early.clear()
	_replay_entry_story = null
	_replay_entry_binding.clear()
	_replay_entry_early.clear()
	_replay_announcement = null
	_replay_announcement_early = PackedByteArray()
	_replay_announcement_source.clear()
	_replay_announcement_deadline = 0
	_replay_next_episode = null
	_replay_next_early = PackedByteArray()
	_replay_next_early_source.clear()
	_replay_next_deadline = 0
	_replay_reward = null
	_replay_reward_early = PackedByteArray()
	_replay_reward_early_source.clear()
	_replay_reward_deadline = 0
	_replay_credits = null
	_replay_credits_route.clear()
	_replay_credits_early = PackedByteArray()
	_replay_credits_early_route.clear()
	_replay_credits_deadline = 0
	_replay_scores = null
	_replay_score_early = PackedByteArray()
	_replay_score_controls.clear()
	_replay_score_early_inputs.clear()
	_replay_score_deadline = 0
	_replay_profile = null
	_replay_profile_early = PackedByteArray()
	_replay_profile_deadline = 0
	if _replay_effect_agreement != null:
		_replay_effect_agreement.stop()
	_replay_effect_agreement = null
	_replay_effect_early = PackedByteArray()
	_replay_effect_deadline = 0
	_replay_ending_binding.clear()
	_replay_ending_pages = null
	_replay_ending_source.clear()
	_replay_ending_descriptor.clear()
	_replay_ending_receipt.clear()
	_replay_ending_early = PackedByteArray()
	_replay_ending_deadline = 0
	if _replay_ending_owner != null:
		_replay_ending_owner.clear()
	_replay_ending_owner = null
	if _replay_shop_flow != null:
		_replay_shop_flow.stop()
	_replay_shop_flow = null
	_replay_shop_early = PackedByteArray()
	_replay_shop_deadline = 0
	if _replay_return_route != null:
		_replay_return_route.clear()
	_replay_return_route = null
	_replay_route_hint.clear()
	_replay_application.clear()
	_replay_application_source = null
	_clear_replay_terminal()
	if _active_replay_flight != null:
		_active_replay_flight.clear()
	_active_replay_flight = null
	_replay_handoff = null
	_replay_handoff_early = PackedByteArray()
	_replay_handoff_deadline = 0
	_replay_view_ready = false
	_replay_local_return = null
	_clear_replay_preparation()
	_restored_reward = null
	_restored_reward_source.clear()
	_restored_next_episode = null
	_restored_next_builder = null
	_restored_next_source.clear()
	_drop_replay_episode_level("")
	_drop_restored_episode_level("")
	_restored_after_shop_story = null
	_restored_after_shop_story_initial.clear()
	_restored_after_shop_story_background = ""
	_restored_after_shop_story_entry = ""
	_restored_after_shop_story_early.clear()
	_restored_episode_shop = null
	_restored_entry_story = null
	_restored_entry_story_initial.clear()
	_restored_entry_story_background = ""
	_restored_entry_story_announcement = ""
	_restored_entry_story_early.clear()
	_restored_announcement = null
	_restored_announcement_plan.clear()
	_restored_credits = null
	_restored_credits_route.clear()
	_restored_high_scores = null
	_restored_high_score_source = ""
	_restored_effect_handoff_source = ""
	_restored_effect_offer_early = PackedByteArray()
	_restored_effect_offer_deadline = 0
	_restored_effect_ready_early = PackedByteArray()
	_restored_effect_ready_deadline = 0
	_restored_episode_effects = null
	_restored_effect_agreement = null
	_restored_ending_builder = null
	_restored_ending_plan.clear()
	_restored_ending_descriptor.clear()
	_restored_ending_pages = null
	_restored_ending_early = PackedByteArray()
	_restored_ending_deadline = 0
	_restored_ending_receipt.clear()
	_restored_shop_builder = null
	_restored_shop_menu.clear()
	_restored_shop_choice.clear()
	_restored_shop_flow = null
	_restored_shop_early = PackedByteArray()
	_restored_shop_deadline = 0
	_replay_flow = null
	_replay_checkpoint = null
	_replay_selection = -1
	_replay_early = PackedByteArray()
	_replay_deadline = 0
	_mini_campaign_state.clear()
	_mini_screens = null
	_mini_screen_route = ""
	_mini_elapsed = 0
	_mini_return = null
	_mini_restore_flow = null
	_mini_restore_candidate.clear()
	_mini_restore = null
	_mini_restore_receipt.clear()
	_mini_handoff = null
	_mini_handoff_candidate.clear()
	_mini_early_ready = false
	if _mini_flight != null:
		_mini_flight.clear()
	_mini_flight = null
	_mini_flight_descriptor.clear()
	_mini_view_config.clear()
	if _mini_campaign_controls.has("runner"):
		_mini_campaign_controls.runner.stop()
	_mini_campaign_controls.clear()
	_mini_terminal = MiniTerminal.new()
	if _mini_game_load != null:
		_mini_game_load.stop()
	_mini_game_load = null
	if _mini_game != null:
		_mini_game.stop()
	_mini_game = null


## Full prepared-state identity only. No next-epoch allocation or runner adoption.
func prepare_mini_game_load(prepared: MiniPrepared) -> bool:
	if not running() or _mini_game == null or prepared == null or not _verify_continuation_state():
		return false
	if prepared.get("_source") != _preparation:
		return _fail("mini_game_load_source_not_owned")
	if _mini_game.receipt(2).is_empty():
		return false
	if _mini_game_load != null:
		return _mini_game_load.matches(prepared) or _fail("changed_mini_game_preparation")
	var context := _gameplay_context()
	context["tick"] = ticks_executed()
	context.epoch = _pause.epoch
	_mini_game_load = MiniLoad.new()
	return _mini_game_load.begin(context, prepared, _mini_game) or _fail(_mini_game_load.error)


func propose_mini_game_load() -> bool:
	if not running() or _mini_game_load == null:
		return false
	var accepted: bool = _mini_game_load.offer()
	if not _mini_game_load.error.is_empty():
		return _fail(_mini_game_load.error)
	return _settle_mini_game_load() if accepted else false


func mini_game_load_receipt() -> Dictionary:
	return _mini_game_load.receipt() if running() and _mini_game_load != null else {}


func _settle_mini_game_load() -> bool:
	if not _mini_game_load.settle(_connection.transport):
		return _fail(_mini_game_load.error)
	changed.emit()
	return true


func is_mini_game() -> bool:
	return _active_replay_flight != null or _mini_flight != null


func configuration() -> Dictionary:
	if _active_replay_flight != null:
		return _mini_view_config.duplicate(true)
	if mini_game_campaign_applied():
		return _mini_campaign_state.settings.duplicate(true)
	return _mini_view_config.duplicate(true) if is_mini_game() else super.configuration()


func mini_game_level_for_view() -> Dictionary:
	if _active_replay_flight != null:
		return _active_replay_flight.preparation().get("script", {}).duplicate(true)
	return _mini_flight_descriptor.preparation.intent.script.duplicate(true) if is_mini_game() else {}


func mini_game_input_profile() -> Dictionary:
	if _active_replay_flight != null:
		return _active_replay_flight.preparation().get("profile", {}).duplicate(true)
	return _mini_flight_descriptor.preparation.intent.profile.duplicate(true) if is_mini_game() else {}


func mini_game_guest_active() -> bool:
	var native := simulation_for_view()
	return (
		native != null
		and bool(native.mode_hud().get("galaga", false))
		and bool(native.mode_hud().get("two_player", false))
	)


func prepare_mini_game_handoff() -> bool:
	if not running() or is_mini_game() or not _verify_continuation_state():
		return false
	var receipt := mini_game_load_receipt()
	if receipt.is_empty():
		return false
	var prepared: MiniPrepared = _mini_game_load.get("_prepared")
	if not prepared.verify():
		return _fail("mini_game_handoff_preparation_changed")
	var context := _gameplay_context()
	context["decision"] = 1
	context["tick"] = ticks_executed()
	context.epoch = _pause.epoch
	var candidate := {"load": receipt, "next_epoch": context.epoch + 1, "preparation": prepared.descriptor()}
	candidate["digest"] = StoryScript.digest(candidate)
	if _mini_handoff != null:
		return candidate == _mini_handoff_candidate or _fail("changed_mini_game_handoff")
	_mini_handoff = EpisodeLoadAgreement.new(MiniHandoffWire)
	if not _mini_handoff.begin(context, candidate.digest, candidate.preparation.diagnostic):
		return _fail(_mini_handoff.error)
	_mini_handoff_candidate = candidate
	return true


func propose_mini_game_handoff() -> bool:
	if not prepare_mini_game_handoff() or not _mini_handoff.offer():
		return false
	return _settle_mini_handoff()


func mini_game_handoff_receipt() -> Dictionary:
	if not running() or _mini_handoff == null or _mini_game_load == null:
		return {}
	if _mini_game_load.receipt() != _mini_handoff_candidate.load:
		return {}
	return _mini_handoff.receipt()


func _settle_mini_handoff() -> bool:
	if not _mini_handoff.settle(_connection.transport):
		return _fail(_mini_handoff.error)
	changed.emit()
	return true


func _receive_mini_handoff(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := MiniHandoffWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_mini_game_handoff_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if _mini_handoff == null or not prepare_mini_game_handoff():
		_fail("mini_game_handoff_before_preparation")
		return
	if not _mini_handoff.receive(packet):
		_fail(_mini_handoff.error)
		return
	_settle_mini_handoff()


func _stage_mini_view_ready(packet: PackedByteArray) -> void:
	var receipt := mini_game_handoff_receipt()
	if receipt.is_empty():
		_fail("mini_game_view_before_handoff")
		return
	var context := _gameplay_context()
	var message := Wire.decode(packet, context.session, receipt.next_epoch, 3 - context.player)
	if message.is_empty() or message.tick != 0 or message.sequence != 1 or message.digest != receipt.manifest:
		_fail("invalid_mini_game_view_ready")
		return
	_mini_early_ready = true


func adopt_mini_game() -> bool:
	if not running() or is_mini_game():
		return false
	var receipt := mini_game_handoff_receipt()
	if receipt.is_empty() or not _verify_continuation_state():
		return false
	for id in _view_borrows.keys():
		if _view_borrows[id].get_ref() == null:
			_view_borrows.erase(id)
	if not _view_borrows.is_empty():
		return false
	var prepared: MiniPrepared = _mini_game_load.get("_prepared")
	var descriptor := prepared.descriptor()
	if descriptor != _mini_handoff_candidate.preparation or not prepared.verify():
		return _fail("mini_game_handoff_state_changed")
	var context := _gameplay_context()
	context.epoch = receipt.next_epoch
	var runner := MiniRunner.new()
	var entry = _mini_game.get("_owners")[2]
	if not runner.activate_mini_game(
		prepared.get("_preview"), descriptor.intent.profile, entry, context.session, context.epoch, context.player
	):
		return _fail(runner.error)
	var pause := PauseController.new()
	if not pause.configure(context.session, context.epoch, context.player, descriptor.intent.profile.input_delay):
		return _fail(pause.error)
	if not prepared.consume(descriptor):
		return _fail("mini_game_handoff_consume_failed")
	_mini_campaign_controls = {
		"runner": _runner,
		"pause": _pause,
		"completion": _completion,
		"context": _gameplay_context(),
		"active_request": _active_request.duplicate(true)
	}
	_mini_flight = prepared
	_mini_flight_descriptor = {"preparation": descriptor, "handoff": receipt.manifest}
	_mini_view_config = _preparation.configuration()
	_mini_view_config.mode = "mini_game"
	_mini_view_config.level_file = descriptor.intent.script.lvl_file_num
	_mini_view_config.difficulty = descriptor.intent.request.difficulty
	_mini_view_config.loadout1 = Array(descriptor.intent.script.mini_game.loadout.slice(0, 10))
	var second: PackedInt32Array = descriptor.intent.script.mini_game.loadout2
	_mini_view_config.loadout2 = Array(second) if not second.is_empty() else _mini_view_config.loadout1.duplicate()
	_mini_view_config.dedicated_special = descriptor.intent.profile.dedicated_special
	_mini_view_config.cash1 = "0000000000000000"
	_mini_view_config.cash2 = "0000000000000000"
	_runner = runner
	_pause = pause
	_completion = Completion.new()
	_activated = true
	_active_context = context
	_view_local = false
	_view_remote = _mini_early_ready
	_awaiting_new_views = true
	_mini_game_load.stop()
	_mini_game_load = null
	_mini_handoff = null
	_mini_handoff_candidate.clear()
	changed.emit()
	return true


func note_mini_game_terminal(presented_tick: int, elapsed_seconds := 0) -> bool:
	if _active_replay_flight != null:
		return _note_replay_terminal(presented_tick, elapsed_seconds)
	if not is_mini_game() or not views_ready():
		return false
	if not Config.integer(elapsed_seconds, 0, Wire.MAX_TICK) or (player_for_view() == 2 and elapsed_seconds != 0):
		return _fail("invalid_mini_game_elapsed")
	_mini_elapsed = elapsed_seconds
	var entry = _mini_game.get("_owners")[2]
	if not _mini_terminal.capture(simulation_for_view(), entry, presented_tick):
		return _fail(_mini_terminal.error)
	if not _mini_game.prepare_result(_mini_terminal):
		return _fail(_mini_game.error)
	if player_for_view() == 1 and not _mini_game.offer():
		return _fail(_mini_game.error)
	return _settle_mini_game()


## Held data only. Does not restore campaign state or authorize a scene/load.
func prepare_mini_game_restore() -> bool:
	if _active_replay_flight != null or not _replay_application.is_empty():
		return false
	if not running() or not is_mini_game():
		return false
	var receipt := mini_game_receipt(3)
	if receipt.is_empty():
		return false
	if receipt.identity != _mini_terminal.record().get("digest"):
		return _fail("mini_game_restore_terminal_changed")
	if not _preparation.verify_current():
		return _fail("mini_game_restore_content_changed")
	var source: Node = _preparation.get("_preview")
	if (
		not is_instance_valid(source)
		or source.network_diagnostic_digest() != _mini_flight_descriptor.preparation.source_diagnostic
	):
		return _fail("mini_game_restore_source_changed")
	if _mini_restore != null and receipt != _mini_restore_receipt:
		return _fail("mini_game_restore_receipt_changed")
	var owner: RefCounted = _mini_restore if _mini_restore != null else MiniRestore.new()
	var owners: Dictionary = _mini_game.get("_owners")
	if not owner.capture(owners[1], owners[2], _mini_terminal, receipt.identity):
		return _fail(owner.error)
	_mini_restore = owner
	_mini_restore_receipt = receipt.duplicate(true)
	return true


func mini_game_restore_descriptor() -> Dictionary:
	if not running() or not is_mini_game() or _mini_restore == null:
		return {}
	if mini_game_receipt(3) != _mini_restore_receipt:
		return {}
	return _mini_restore.descriptor()


## Comparison only; a complete receipt does not authorize actual restoration.
func prepare_mini_game_restore_agreement() -> bool:
	if not prepare_mini_game_restore():
		return false
	var candidate := {
		"restore": mini_game_restore_descriptor(),
		"terminal": mini_game_receipt(3),
		"handoff": _mini_flight_descriptor.handoff,
		"epoch": _pause.epoch
	}
	if _mini_restore_flow != null:
		return candidate == _mini_restore_candidate or _fail("changed_mini_game_restore_candidate")
	var context := _gameplay_context()
	context["decision"] = 1
	context.epoch = _pause.epoch
	context["tick"] = candidate.terminal.tick
	_mini_restore_flow = EpisodeLoadAgreement.new(MiniRestoreWire)
	if not _mini_restore_flow.begin(context, StoryScript.digest(candidate), candidate.terminal.identity):
		return _fail(_mini_restore_flow.error)
	_mini_restore_candidate = candidate
	return true


func propose_mini_game_restore_agreement() -> bool:
	if not prepare_mini_game_restore_agreement() or not _mini_restore_flow.offer():
		return false
	return _settle_mini_restore()


func mini_game_restore_receipt() -> Dictionary:
	if not running() or _mini_restore_flow == null:
		return {}
	if (
		mini_game_restore_descriptor() != _mini_restore_candidate.restore
		or mini_game_receipt(3) != _mini_restore_candidate.terminal
		or _pause.epoch != _mini_restore_candidate.epoch
	):
		return {}
	var receipt: Dictionary = _mini_restore_flow.receipt()
	if not receipt.is_empty():
		receipt.erase("next_epoch")
		receipt.erase("digest")
		receipt["held"] = true
		receipt["digest"] = StoryScript.digest(receipt)
	return receipt


func _settle_mini_restore() -> bool:
	if not _mini_restore_flow.settle(_connection.transport):
		return _fail(_mini_restore_flow.error)
	changed.emit()
	return true


func _receive_mini_restore(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := MiniRestoreWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_mini_game_restore_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if _mini_restore_flow == null or not prepare_mini_game_restore_agreement():
		_fail("mini_game_restore_before_preparation")
		return
	if not _mini_restore_flow.receive(packet):
		_fail(_mini_restore_flow.error)
		return
	_settle_mini_restore()


func prepare_mini_game_return() -> bool:
	if _active_replay_flight != null or not _replay_application.is_empty():
		return false
	if not prepare_mini_game_restore_agreement():
		return false
	var comparison := mini_game_restore_receipt()
	if comparison.is_empty():
		return false
	var owner: RefCounted = _mini_return if _mini_return != null else MiniReturn.new(Game.data_dir)
	var owners: Dictionary = _mini_game.get("_owners")
	if not owner.capture(
		owners[1], owners[2], _mini_terminal, comparison, mini_game_receipt(3), _mini_flight_descriptor.handoff
	):
		return _fail(owner.error)
	if not prepare_mini_game_restore_agreement():
		return false
	_mini_return = owner
	return true


func mini_game_return_owner() -> RefCounted:
	if not running() or _mini_return == null or mini_game_restore_receipt().is_empty():
		return null
	return _mini_return


func prepare_mini_game_screens() -> bool:
	if _active_replay_flight != null or not _replay_application.is_empty():
		return false
	if _mini_screens != null:
		return mini_game_screens_prepared() or _fail("changed_mini_game_screen_route")
	if not prepare_mini_game_return():
		return false
	var route: Dictionary = _mini_return.descriptor()
	var context := _gameplay_context()
	var flow := Completion.new()
	if not flow.configure(context.session, _pause.epoch, context.player, 0):
		return _fail(flow.error)
	if not flow.reached(route.policy.terminal.tick, route.digest, _mini_elapsed, Time.get_ticks_msec()):
		return _fail(flow.error)
	_mini_screens = flow
	_mini_screen_route = route.digest
	return true


func mini_game_screens_prepared() -> bool:
	var owner := mini_game_return_owner()
	return (
		owner != null
		and _mini_screens != null
		and owner.descriptor().digest == _mini_screen_route
		and _mini_screens.epoch == _pause.epoch
	)


func propose_mini_game_screens() -> bool:
	return prepare_mini_game_screens() and _settle_mini_screens()


func mini_game_screens_agreed() -> bool:
	if _active_replay_flight != null or not _replay_application.is_empty():
		return false
	return running() and _mini_screens != null and _mini_screens.agreed()


func mini_game_screen_phase() -> int:
	return _mini_screens.committed_phase() if mini_game_screens_agreed() else 0


func mini_game_elapsed_seconds() -> int:
	return _mini_screens.elapsed_seconds() if mini_game_screens_agreed() else 0


func mark_mini_game_screen_ready(stage: int) -> bool:
	if not mini_game_screens_agreed() or not _mini_screens.screen_ready(stage):
		return false
	return _settle_mini_screens()


func request_mini_game_screen_advance(stage: int) -> bool:
	if not mini_game_screens_agreed() or not _mini_screens.request_advance(stage, Time.get_ticks_msec()):
		return false
	return _settle_mini_screens()


func _settle_mini_screens() -> bool:
	if not _mini_screens.error.is_empty():
		return _fail(_mini_screens.error)
	for message in _mini_screens.take_messages():
		if _connection.transport.send_packet(MiniScreenWire.encode(message)) != OK:
			return _fail("mini_game_screen_send_failed")
	changed.emit()
	return running()


func _receive_mini_screens(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := MiniScreenWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_mini_game_screen_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if not prepare_mini_game_screens():
		_fail("mini_game_screen_before_return")
		return
	var route: Dictionary = _mini_return.descriptor()
	if not _mini_screens.receive(message, route.policy.terminal.tick, Time.get_ticks_msec()):
		_fail(_mini_screens.error)
		return
	_settle_mini_screens()


func mini_game_campaign_applied() -> bool:
	return _active_replay_flight == null and not _mini_campaign_state.is_empty()


func mini_game_campaign_state() -> Dictionary:
	return _mini_campaign_state.duplicate(true) if running() else {}


func _mini_return_terminal_current() -> bool:
	var terminal := _mini_terminal.record()
	var native: Node = _mini_flight.get("_preview") if _mini_flight != null else null
	return (
		not terminal.is_empty()
		and is_instance_valid(native)
		and native.level_ended()
		and native.tick() == terminal.tick
		and _runner.ticks_executed == terminal.tick
		and native.network_diagnostic_digest() == terminal.core
	)


## Commit only session-owned values. A route owner must still enter shop/ending.
func apply_mini_game_campaign() -> bool:
	if _active_replay_flight != null or not _replay_application.is_empty():
		return false
	if not running() or mini_game_screen_phase() != 3 or not prepare_mini_game_return():
		return false
	var owners: Dictionary = _mini_game.get("_owners")
	var candidate := MiniCampaign.build(_mini_return, owners[1])
	if candidate.is_empty():
		return _fail("invalid_mini_game_campaign_state")
	if mini_game_campaign_applied():
		return candidate == _mini_campaign_state or _fail("changed_mini_game_campaign_state")
	for id in _view_borrows.keys():
		if _view_borrows[id].get_ref() == null:
			_view_borrows.erase(id)
	if not _view_borrows.is_empty():
		return false
	if not _mini_return_terminal_current():
		return _fail("mini_game_return_terminal_changed")
	# All reads/validation precede ownership changes. Never revive an ended runner.
	_runner.stop()
	if _mini_campaign_controls.has("runner"):
		_mini_campaign_controls.runner.stop()
	_mini_campaign_controls.clear()
	_mini_flight.clear()
	_episode_history = candidate.history.duplicate(true)
	_view_local = false
	_view_remote = false
	_awaiting_new_views = false
	_mini_campaign_state = candidate
	changed.emit()
	return running()


func _receive_retired_campaign_input(packet: PackedByteArray) -> void:
	if packet.size() < Wire.HEADER_BYTES:
		_fail("invalid_input_after_mini_game_return")
		return
	var context := _gameplay_context()
	var message := Wire.decode(packet, packet.slice(8, 24).hex_encode(), packet.decode_u32(24), 3 - context.player)
	if message.is_empty():
		_fail("invalid_input_after_mini_game_return")
		return
	if message.session != context.session:
		return
	if message.epoch > _pause.epoch:
		_fail("future_input_after_mini_game_return")
	elif message.kind == Wire.Kind.LEAVE:
		_fail("remote_left")
	# Valid old/current-epoch flight controls are retired, never applied to source.


func prepare_restored_shop() -> bool:
	if not mini_game_campaign_applied() or not apply_mini_game_campaign():
		return false
	var menu := RestoredShop.menu(_mini_campaign_state)
	if menu.is_empty():
		return false
	if not _restored_shop_menu.is_empty() and _restored_shop_menu != menu:
		return _fail("changed_restored_shop_menu")
	var builder: RefCounted = (
		_restored_shop_builder if _restored_shop_builder != null else RestoredShop.new(Game.data_dir)
	)
	var choice: Dictionary = builder.start(_mini_campaign_state, menu)
	if choice.is_empty():
		return _fail("unsupported_restored_shop_start")
	if _restored_shop_flow != null:
		return choice == _restored_shop_choice or _fail("changed_restored_shop_start")
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["decision"] = 1
	context["tick"] = _mini_terminal.record().tick
	var flow := EpisodeLoadAgreement.new(RestoredShopWire)
	if not flow.begin(context, choice.digest, menu.digest):
		return _fail(flow.error)
	_restored_shop_menu = menu
	_restored_shop_builder = builder
	_restored_shop_choice = choice
	_restored_shop_flow = flow
	if not _restored_shop_early.is_empty():
		var early := _restored_shop_early
		_restored_shop_early = PackedByteArray()
		_restored_shop_deadline = 0
		if not flow.receive(early):
			return _fail(flow.error)
	return _settle_restored_shop()


func restored_shop_menu() -> Dictionary:
	if not running() or _restored_shop_menu.get("source") != _mini_campaign_state.get("digest"):
		return {}
	return _restored_shop_menu.duplicate(true)


func propose_restored_shop_start() -> bool:
	if _replay_flow != null or not _replay_early.is_empty():
		return false
	if not prepare_restored_shop() or not _restored_shop_flow.offer():
		return false
	return _settle_restored_shop()


func restored_shop_start_checkpoint() -> Dictionary:
	if restored_shop_menu().is_empty() or _restored_shop_flow == null:
		return {}
	var receipt: Dictionary = _restored_shop_flow.receipt()
	if receipt.is_empty():
		return {}
	receipt.erase("next_epoch")
	receipt.erase("digest")
	receipt["held"] = true
	receipt["digest"] = StoryScript.digest(receipt)
	var checkpoint := {"choice": _restored_shop_choice.duplicate(true), "agreement": receipt, "held": true}
	checkpoint["digest"] = StoryScript.digest(checkpoint)
	return checkpoint


func _settle_restored_shop() -> bool:
	if not _restored_shop_flow.settle(_connection.transport):
		return _fail(_restored_shop_flow.error)
	changed.emit()
	return true


func _receive_restored_shop(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredShopWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_shop_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if _replay_flow != null or not _replay_early.is_empty():
		_fail("restored_start_after_replay")
		return
	if _restored_shop_flow == null:
		var owner := mini_game_return_owner()
		if (
			message.kind != "offer"
			or message.epoch != _pause.epoch
			or message.tick != _mini_terminal.record().get("tick")
			or mini_game_screen_phase() != 3
			or owner == null
			or owner.descriptor().script.get("stop") != "shop"
		):
			_fail("restored_shop_before_return")
			return
		if not _restored_shop_early.is_empty() and _restored_shop_early != packet:
			_fail("conflicting_early_restored_shop")
			return
		if _restored_shop_early.is_empty():
			_restored_shop_early = packet.duplicate()
			_restored_shop_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
		return
	if not prepare_restored_shop():
		return
	if not _restored_shop_flow.receive(packet):
		_fail(_restored_shop_flow.error)
		return
	_settle_restored_shop()


func _poll_restored_replay() -> void:
	if running() and _replay_flow != null and not _replay_flow.current(_mini_campaign_state, restored_shop_menu()):
		_fail(_replay_flow.error)
	if running() and not _replay_early.is_empty() and Time.get_ticks_msec() >= _replay_deadline:
		_fail("restored_replay_early_timeout")


## Explicit backend selection only; no menu, native or epoch activation.
func prepare_restored_replay(pair_index: int) -> bool:
	if not mini_game_campaign_applied() or not apply_mini_game_campaign():
		return false
	if _replay_flow != null:
		return pair_index == _replay_selection and _replay_flow.current(_mini_campaign_state, restored_shop_menu())
	if not prepare_restored_shop() or _restored_shop_flow.get("_phase") != 0:
		return false
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = _mini_terminal.record().tick
	context["decision"] = 1
	var flow := ReplayAgreement.new(Game.data_dir)
	if not flow.begin(context, _mini_campaign_state, restored_shop_menu(), pair_index):
		return false
	_replay_flow = flow
	# Replay owns this choice; an unused Start comparison must not time out later.
	_restored_shop_flow = null
	_replay_selection = pair_index
	_replay_checkpoint = ReplayCheckpoint.new()
	if not _replay_early.is_empty():
		var early := _replay_early
		_replay_early = PackedByteArray()
		_replay_deadline = 0
		if not flow.receive(early, _mini_campaign_state, restored_shop_menu()):
			return _fail(flow.error)
	return _settle_restored_replay()


func propose_restored_replay(pair_index: int) -> bool:
	if not prepare_restored_replay(pair_index):
		return false
	if not _replay_flow.offer(_mini_campaign_state, restored_shop_menu()):
		return false
	return _settle_restored_replay()


func restored_replay_checkpoint() -> Dictionary:
	if _replay_flow == null or not mini_game_campaign_applied() or not apply_mini_game_campaign():
		return {}
	var menu := restored_shop_menu()
	if not _replay_checkpoint.capture(_replay_flow, _mini_campaign_state, menu):
		return {}
	return _replay_checkpoint.descriptor(_mini_campaign_state, menu)


func _settle_restored_replay() -> bool:
	if not _replay_flow.settle(_connection.transport, _mini_campaign_state, restored_shop_menu()):
		return _fail(_replay_flow.error)
	changed.emit()
	return running()


func _receive_restored_replay(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_replay_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch or message.tick != _mini_terminal.record().get("tick"):
		_fail("invalid_restored_replay_context")
		return
	if _replay_flow == null:
		var owner := mini_game_return_owner()
		if (
			message.kind != "offer"
			or mini_game_screen_phase() != 3
			or owner == null
			or owner.descriptor().script.get("stop") != "shop"
		):
			_fail("restored_replay_before_return")
			return
		if _restored_shop_flow != null and _restored_shop_flow.get("_phase") != 0:
			_fail("restored_replay_after_start")
			return
		if not _replay_early.is_empty() and _replay_early != packet:
			_fail("conflicting_early_restored_replay")
			return
		if _replay_early.is_empty():
			_replay_early = packet.duplicate()
			_replay_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
		return
	if not apply_mini_game_campaign():
		return
	if not _replay_flow.receive(packet, _mini_campaign_state, restored_shop_menu()):
		_fail(_replay_flow.error)
		return
	_settle_restored_replay()


func _clear_replay_preparation() -> void:
	if _replay_prepared != null:
		_replay_prepared.clear()
	_replay_prepared = null
	_replay_load = null
	_replay_seed = ""
	_replay_load_early = PackedByteArray()
	_replay_load_deadline = 0


func _poll_replay_preparation() -> void:
	if running() and _replay_load != null and not _replay_load.poll_deadline():
		_fail(_replay_load.error)
	if running() and not _replay_load_early.is_empty() and Time.get_ticks_msec() >= _replay_load_deadline:
		_fail("replay_preparation_early_timeout")


func prepare_restored_replay_level(seed: String) -> bool:
	if not Config.hex_string(seed, 16):
		return false
	var checkpoint := restored_replay_checkpoint()
	if checkpoint.is_empty():
		return false
	if _replay_prepared != null:
		return seed == _replay_seed and _replay_prepared.verify()
	var prepared := ReplayPrepared.new()
	var replay_owner: RefCounted = _replay_checkpoint
	var replay_flow: RefCounted = _replay_flow
	var menu := restored_shop_menu()
	var current := func():
		if (
			not running()
			or _replay_checkpoint != replay_owner
			or _replay_flow != replay_flow
			or _mini_campaign_state != checkpoint.campaign
			or restored_shop_menu() != menu
		):
			return {}
		return checkpoint.duplicate(true) if replay_flow.current(_mini_campaign_state, menu) else {}
	if not prepared.prepare(_preparation, Callable(self, "restored_replay_checkpoint"), seed, current):
		return _fail(prepared.error)
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = _mini_terminal.record().tick
	context["decision"] = 1
	var flow := ReplayLoad.new()
	if not flow.begin(context, prepared):
		prepared.clear()
		return _fail(flow.error)
	_replay_prepared = prepared
	_replay_load = flow
	_replay_seed = seed
	if not _replay_load_early.is_empty():
		var early := _replay_load_early
		_replay_load_early = PackedByteArray()
		_replay_load_deadline = 0
		if not flow.receive(early):
			return _fail(flow.error)
	return _settle_replay_preparation()


func propose_restored_replay_load(seed: String) -> bool:
	if not running() or _gameplay_context().get("player") != 1:
		return false
	if not prepare_restored_replay_level(seed):
		return false
	if not _replay_load.offer():
		return _fail(_replay_load.error if not _replay_load.error.is_empty() else "replay_preparation_offer_failed")
	return _settle_replay_preparation()


func restored_replay_prepared_checkpoint() -> Dictionary:
	if not running() or _replay_load == null or restored_replay_checkpoint().is_empty():
		return {}
	var flow: RefCounted = _replay_load
	var receipt: Dictionary = flow.receipt()
	if receipt.is_empty() or _replay_prepared == null:
		return {}
	var result := {
		"domain": "restored_replay_prepared_checkpoint",
		"replay": restored_replay_checkpoint(),
		"preparation": _replay_prepared.descriptor(),
		"agreement": receipt,
		"held": true
	}
	if result.replay.is_empty() or result.preparation.is_empty():
		return {}
	result["digest"] = StoryScript.digest(result)
	return result


func _settle_replay_preparation() -> bool:
	var flow: RefCounted = _replay_load
	if not flow.settle(_connection.transport):
		return _fail(flow.error)
	changed.emit()
	return running()


func _receive_replay_preparation(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayLoadWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_preparation_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch or message.tick != _mini_terminal.record().get("tick"):
		_fail("invalid_replay_preparation_context")
		return
	if _replay_load == null:
		if message.kind != "offer" or restored_replay_checkpoint().is_empty():
			_fail("replay_preparation_before_agreement")
			return
		if not _replay_load_early.is_empty() and _replay_load_early != packet:
			_fail("conflicting_early_replay_preparation")
			return
		if _replay_load_early.is_empty():
			_replay_load_early = packet.duplicate()
			_replay_load_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
		return
	var flow: RefCounted = _replay_load
	if not flow.receive(packet):
		_fail(flow.error)
		return
	_settle_replay_preparation()


func _poll_replay_handoff() -> void:
	if running() and _replay_handoff != null and not _replay_handoff.poll_deadline():
		_fail(_replay_handoff.error)
	if running() and not _replay_handoff_early.is_empty() and Time.get_ticks_msec() >= _replay_handoff_deadline:
		_fail("replay_handoff_early_timeout")


func prepare_restored_replay_handoff() -> bool:
	if not running() or _active_replay_flight != null or _replay_load == null or _replay_prepared == null:
		return false
	if _replay_handoff != null:
		return _replay_handoff.poll()
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = _mini_terminal.record().tick
	context["decision"] = 1
	var flow := ReplayHandoff.new()
	if not flow.begin(context, _replay_prepared, _replay_load):
		return false
	_replay_handoff = flow
	if not _replay_handoff_early.is_empty():
		var early := _replay_handoff_early
		_replay_handoff_early = PackedByteArray()
		_replay_handoff_deadline = 0
		if not flow.receive(early):
			return _fail(flow.error)
	return _settle_replay_handoff()


func propose_restored_replay_handoff() -> bool:
	if not running() or player_for_view() != 1 or not prepare_restored_replay_handoff():
		return false
	if not _replay_handoff.offer():
		return false
	return _settle_replay_handoff()


func restored_replay_handoff_receipt() -> Dictionary:
	return _replay_handoff.receipt() if running() and _replay_handoff != null else {}


func _settle_replay_handoff() -> bool:
	var flow: RefCounted = _replay_handoff
	if not flow.settle(_connection.transport):
		return _fail(flow.error)
	changed.emit()
	return running()


func _receive_replay_handoff(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayHandoffWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_handoff_packet")
		return
	# The claimed handoff retains accounting for its old epoch, never new input.
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch or message.tick != _mini_terminal.record().get("tick"):
		_fail("invalid_replay_handoff_context")
		return
	if _replay_handoff == null:
		if message.kind != "offer" or restored_replay_prepared_checkpoint().is_empty():
			_fail("replay_handoff_before_preparation")
			return
		if not _replay_handoff_early.is_empty() and _replay_handoff_early != packet:
			_fail("conflicting_early_replay_handoff")
			return
		if _replay_handoff_early.is_empty():
			_replay_handoff_early = packet.duplicate()
			_replay_handoff_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
		return
	var flow: RefCounted = _replay_handoff
	if not flow.receive(packet):
		_fail(flow.error)
		return
	_settle_replay_handoff()


func _stage_replay_view_ready(packet: PackedByteArray) -> void:
	var receipt := restored_replay_handoff_receipt()
	if receipt.is_empty():
		_fail("replay_view_before_handoff")
		return
	var context := _gameplay_context()
	var message := Wire.decode(packet, context.session, receipt.proposal.next_epoch, 3 - context.player)
	if message.is_empty() or message.tick != 0 or message.sequence != 1 or message.digest != receipt.digest:
		_fail("invalid_replay_view_ready")
		return
	_replay_view_ready = true


func adopt_restored_replay() -> bool:
	if not running() or _active_replay_flight != null:
		return false
	var receipt := restored_replay_handoff_receipt()
	if receipt.is_empty() or _replay_prepared == null:
		return false
	for id in _view_borrows.keys():
		if _view_borrows[id].get_ref() == null:
			_view_borrows.erase(id)
	if not _view_borrows.is_empty():
		return false
	var prepared: RefCounted = _replay_prepared
	var descriptor: Dictionary = prepared.descriptor()
	var state: Dictionary = _mini_campaign_state.duplicate(true)
	var context := _gameplay_context()
	context.epoch = receipt.proposal.next_epoch
	var pause := PauseController.new()
	if not pause.configure(context.session, context.epoch, context.player, descriptor.profile.input_delay):
		return _fail(pause.error)
	var flight := ReplayFlight.new()
	if not flight.adopt(_replay_handoff, prepared):
		return _fail("replay_native_claim_failed")
	var runner := MiniRunner.new()
	if not runner.activate_replay(flight, context.session, context.epoch, context.player):
		flight.clear()
		return _fail(runner.error)
	_runner.stop()
	_runner = runner
	_active_replay_flight = flight
	_replay_prepared = null  # Flight now owns the consumed target.
	_replay_load = null
	_replay_seed = ""
	_replay_load_early = PackedByteArray()
	_replay_load_deadline = 0
	_replay_local_return = null
	_mini_terminal = MiniTerminal.new()
	_mini_elapsed = 0
	_mini_view_config = state.settings.duplicate(true)
	_mini_view_config.mode = "mini_game"
	_mini_view_config.level_file = descriptor.script.lvl_file_num
	_mini_view_config.loadout1 = Array(descriptor.script.mini_game.loadout.slice(0, 10))
	var second: PackedInt32Array = descriptor.script.mini_game.loadout2
	_mini_view_config.loadout2 = Array(second) if not second.is_empty() else _mini_view_config.loadout1.duplicate()
	_mini_view_config.dedicated_special = descriptor.profile.dedicated_special
	_mini_view_config.cash1 = "0000000000000000"
	_mini_view_config.cash2 = "0000000000000000"
	_pause = pause
	_completion = Completion.new()
	_active_context = context
	_activated = true
	_view_local = false
	_view_remote = _replay_view_ready
	_awaiting_new_views = true
	changed.emit()
	return running()


func restored_replay_flight_identity() -> Dictionary:
	return _active_replay_flight.identity() if running() and _active_replay_flight != null else {}


func _note_replay_terminal(presented_tick: int, elapsed_seconds: int) -> bool:
	if (
		not views_ready()
		or not Config.integer(elapsed_seconds, 0, Wire.MAX_TICK)
		or (player_for_view() == 2 and elapsed_seconds != 0)
	):
		return false
	var owner := ReplayReturn.new(Game.data_dir)
	if not owner.capture(Callable(_active_replay_flight, "checkpoint"), simulation_for_view(), presented_tick):
		return _fail(owner.error)
	if _replay_local_return != null:
		if _replay_local_return.descriptor() != owner.descriptor():
			return _fail("changed_replay_terminal")
	else:
		_replay_local_return = owner
		_mini_elapsed = elapsed_seconds
	if not _prepare_replay_terminal_agreement():
		return false
	if player_for_view() == 1 and not _replay_terminal_flow.offer():
		return _fail(_replay_terminal_flow.error)
	return _settle_replay_terminal()


func restored_replay_local_return() -> Dictionary:
	if not _replay_application.is_empty():
		return _replay_application.screens.terminal.route.duplicate(true) if _replay_application_current() else {}
	return _replay_local_return.descriptor() if running() and _replay_local_return != null else {}


func _clear_replay_terminal() -> void:
	_replay_screens = null
	_replay_screen_source.clear()
	if _replay_terminal_flow != null:
		_replay_terminal_flow.stop()
	_replay_terminal_flow = null
	_replay_terminal_early = PackedByteArray()
	_replay_terminal_deadline = 0


func _poll_replay_terminal() -> void:
	if running() and _replay_terminal_flow != null and not _replay_terminal_flow.poll_deadline():
		_fail(_replay_terminal_flow.error)
	if running() and not _replay_terminal_early.is_empty() and Time.get_ticks_msec() >= _replay_terminal_deadline:
		_fail("replay_terminal_early_timeout")


func _prepare_replay_terminal_agreement() -> bool:
	if not running() or _active_replay_flight == null or _replay_local_return == null:
		return false
	if _replay_terminal_flow != null:
		return _replay_terminal_flow.poll()
	var route := restored_replay_local_return()
	if route.is_empty():
		return _fail("missing_replay_terminal_owner")
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = route.terminal.tick
	context["decision"] = 1
	var flow := ReplayTerminal.new()
	if not flow.begin(context, _replay_local_return, Callable(self, "restored_replay_flight_identity")):
		return _fail(flow.error)
	_replay_terminal_flow = flow
	if not _replay_terminal_early.is_empty():
		if Time.get_ticks_msec() >= _replay_terminal_deadline:
			return _fail("replay_terminal_early_timeout")
		var early := _replay_terminal_early
		_replay_terminal_early = PackedByteArray()
		_replay_terminal_deadline = 0
		if not flow.receive(early):
			return _fail(flow.error)
	return true


func _settle_replay_terminal() -> bool:
	var flow: RefCounted = _replay_terminal_flow
	if not flow.settle(_connection.transport):
		return _fail(flow.error)
	changed.emit()
	return running()


func _receive_replay_terminal(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayTerminalWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_terminal_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if not _replay_application.is_empty():
		_receive_retired_replay_terminal(message)
		return
	if _active_replay_flight == null or not views_ready() or message.epoch != _pause.epoch:
		_fail("replay_terminal_before_flight")
		return
	var native := simulation_for_view()
	if native == null or not native.level_ended() or native.tick() != message.tick:
		_fail("replay_terminal_before_final_native")
		return
	if _replay_terminal_flow == null:
		if message.kind != "offer":
			_fail("replay_terminal_before_local_capture")
			return
		if not _replay_terminal_early.is_empty() and _replay_terminal_early != packet:
			_fail("conflicting_early_replay_terminal")
			return
		if _replay_terminal_early.is_empty():
			_replay_terminal_early = packet.duplicate()
			_replay_terminal_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
		return
	var flow: RefCounted = _replay_terminal_flow
	if not flow.receive(packet):
		_fail(flow.error)
		return
	_settle_replay_terminal()


func restored_replay_terminal_checkpoint() -> Dictionary:
	if not _replay_application.is_empty():
		return _replay_application.screens.terminal.duplicate(true) if _replay_application_current() else {}
	if not running() or _replay_terminal_flow == null or _active_replay_flight == null:
		return {}
	var receipt: Dictionary = _replay_terminal_flow.receipt()
	if receipt.is_empty():
		return {}
	var route := restored_replay_local_return()
	var flight := restored_replay_flight_identity()
	if (
		route.is_empty()
		or flight.is_empty()
		or receipt.flight != flight.digest
		or receipt.terminal != route.terminal.digest
		or receipt.get("return") != route.digest
	):
		return {}
	var checkpoint := {
		"domain": "restored_replay_terminal_checkpoint",
		"flight": flight,
		"route": route,
		"agreement": receipt,
		"held": true
	}
	checkpoint["digest"] = StoryScript.digest(checkpoint)
	return checkpoint


func prepare_restored_replay_screens() -> bool:
	var checkpoint := restored_replay_terminal_checkpoint()
	if checkpoint.is_empty():
		return false
	if _replay_screens != null:
		return checkpoint == _replay_screen_source or _fail("changed_replay_screen_source")
	var context := _gameplay_context()
	var flow := Completion.new()
	if not flow.configure(context.session, _pause.epoch, context.player, 0):
		return _fail(flow.error)
	if not flow.reached(checkpoint.route.terminal.tick, checkpoint.digest, _mini_elapsed, Time.get_ticks_msec()):
		return _fail(flow.error)
	_replay_screens = flow
	_replay_screen_source = checkpoint
	return true


func propose_restored_replay_screens() -> bool:
	return prepare_restored_replay_screens() and _settle_replay_screens()


func replay_screens_agreed() -> bool:
	return running() and _replay_screens != null and _replay_screens.agreed()


func replay_screen_phase() -> int:
	return _replay_screens.committed_phase() if replay_screens_agreed() else 0


func replay_elapsed_seconds() -> int:
	return _replay_screens.elapsed_seconds() if replay_screens_agreed() else 0


func replay_statistics_owner() -> RefCounted:
	if not replay_screens_agreed() or not prepare_restored_replay_screens():
		return null
	return _replay_local_return if _replay_screen_source.route.show_statistics else null


func mark_replay_screen_ready(stage: int) -> bool:
	if not replay_screens_agreed() or not prepare_restored_replay_screens() or not _replay_screens.screen_ready(stage):
		return false
	return _settle_replay_screens()


func request_replay_screen_advance(stage: int) -> bool:
	if (
		not replay_screens_agreed()
		or not prepare_restored_replay_screens()
		or not _replay_screens.request_advance(stage, Time.get_ticks_msec())
	):
		return false
	return _settle_replay_screens()


func _settle_replay_screens() -> bool:
	var flow: RefCounted = _replay_screens
	if not flow.error.is_empty():
		return _fail(flow.error)
	for message in flow.take_messages():
		if _connection.transport.send_packet(ReplayScreenWire.encode(message)) != OK:
			return _fail("replay_screen_send_failed")
	changed.emit()
	return running()


func _receive_replay_screens(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayScreenWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_screen_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch or not prepare_restored_replay_screens():
		_fail("replay_screen_before_terminal_agreement")
		return
	if not _replay_screens.receive(message, _replay_screen_source.route.terminal.tick, Time.get_ticks_msec()):
		_fail(_replay_screens.error)
		return
	_settle_replay_screens()


func restored_replay_screens_checkpoint() -> Dictionary:
	if replay_screen_phase() != 3 or not prepare_restored_replay_screens():
		return {}
	var checkpoint := {
		"domain": "restored_replay_screens_checkpoint",
		"terminal": _replay_screen_source.duplicate(true),
		"elapsed_seconds": replay_elapsed_seconds(),
		"phase": 3,
		"held": true
	}
	checkpoint["digest"] = StoryScript.digest(checkpoint)
	return checkpoint


func _replay_source_matches(preparation: Dictionary) -> bool:
	if (
		_preparation == null
		or _preparation.identity() != preparation.get("identity")
		or Next.configuration_digest(_preparation.configuration()) != preparation.get("source_configuration")
	):
		return false
	var source: Node = _preparation.get("_preview")
	return is_instance_valid(source) and source.network_diagnostic_digest() == preparation.get("source_diagnostic")


func _replay_application_current() -> bool:
	if not running() or _replay_application.is_empty():
		return false
	var record := _replay_application.duplicate(true)
	if (
		_preparation != _replay_application_source
		or _mini_campaign_state != record.state
		or _episode_history != record.state.history
		or _active_replay_flight != null
		or not _replay_source_matches(record.preparation)
	):
		return _fail("replay_application_source_changed")
	if not _preparation.verify_current():
		return _fail("replay_application_content_changed")
	var context := _gameplay_context()
	if (
		context.session != record.screens.terminal.flight.session
		or _pause.epoch != record.screens.terminal.flight.epoch
	):
		return _fail("replay_application_context_changed")
	return _replay_source_matches(record.preparation) or _fail("replay_application_source_changed")


## Exact session values only. Returned shop/ending ownership is still pending.
func apply_restored_replay_campaign() -> bool:
	if not running():
		return false
	if not _replay_application.is_empty():
		return _replay_application_current()
	var screens := restored_replay_screens_checkpoint()
	if screens.is_empty() or _active_replay_flight == null:
		return false
	for id in _view_borrows.keys():
		if _view_borrows[id].get_ref() == null:
			_view_borrows.erase(id)
	if not _view_borrows.is_empty():
		return false
	var flight: RefCounted = _active_replay_flight
	var preparation: Dictionary = flight.preparation()
	var retained: Dictionary = flight.checkpoint()
	var candidate := ReplayCampaign.build(screens, retained)
	if candidate.is_empty() or not _replay_source_matches(preparation):
		return _fail("invalid_replay_campaign_application")
	var source: RefCounted = _preparation
	if not source.verify_current():
		return _fail("replay_application_content_changed")
	var native: Node = flight.native_for_binding()
	var terminal: Dictionary = screens.terminal.route.terminal
	if (
		native == null
		or not native.level_ended()
		or native.tick() != terminal.tick
		or _runner.ticks_executed != terminal.tick
		or _runner.get("_sim") != native
		or native.network_diagnostic_digest() != terminal.core
	):
		return _fail("replay_application_terminal_changed")
	if (
		source != _preparation
		or flight != _active_replay_flight
		or screens != restored_replay_screens_checkpoint()
		or not _replay_source_matches(preparation)
	):
		return _fail("replay_application_owner_changed")
	var record := {
		"domain": "restored_replay_campaign_application",
		"screens": screens.duplicate(true),
		"retained": retained.duplicate(true),
		"preparation": preparation.duplicate(true),
		"state": candidate.duplicate(true),
		"applied": true
	}
	record["digest"] = StoryScript.digest(record)
	# All validation precedes mutation; notification follows completed cleanup.
	_runner.stop()
	_replay_application = record
	_replay_application_source = source
	_mini_campaign_state = candidate
	_episode_history = candidate.history.duplicate(true)
	_view_local = false
	_view_remote = false
	_awaiting_new_views = false
	flight.clear()
	_active_replay_flight = null
	_replay_local_return = null
	if _replay_terminal_flow != null:
		_replay_terminal_flow.stop()
	_replay_terminal_flow = null
	_replay_terminal_early = PackedByteArray()
	_replay_terminal_deadline = 0
	_replay_handoff = null
	_replay_handoff_early = PackedByteArray()
	_replay_handoff_deadline = 0
	_replay_view_ready = false
	_replay_flow = null
	_replay_checkpoint = null
	_replay_selection = -1
	_replay_early = PackedByteArray()
	_replay_deadline = 0
	_clear_replay_preparation()
	changed.emit()
	return running()


func restored_replay_campaign_application() -> Dictionary:
	return _replay_application.duplicate(true) if _replay_application_current() else {}


func prepare_restored_replay_route() -> bool:
	if restored_replay_campaign_application().is_empty():
		return false
	if _replay_return_route != null:
		return not _replay_return_route.descriptor().is_empty()
	var owner := ReplayRoute.new(Game.data_dir)
	if not owner.capture(restored_replay_campaign_application):
		return false
	_replay_return_route = owner
	_replay_route_hint = owner.descriptor()
	return not _replay_route_hint.is_empty()


func restored_replay_route() -> Dictionary:
	if not running() or _replay_return_route == null:
		return {}
	return _replay_return_route.descriptor()


## Scheduling/render hint only. Full content checks remain at agreement boundaries.
func restored_replay_route_current(expected: Dictionary) -> bool:
	if (
		not running()
		or _replay_return_route == null
		or _replay_application.is_empty()
		or expected != _replay_route_hint
	):
		return false
	var record := _replay_application
	if (
		_preparation != _replay_application_source
		or _mini_campaign_state != record.state
		or _episode_history != record.state.history
		or _active_replay_flight != null
		or not _replay_source_matches(record.preparation)
	):
		return _fail("replay_application_source_changed")
	var context := _gameplay_context()
	return (
		context.session == record.screens.terminal.flight.session
		and _pause.epoch == record.screens.terminal.flight.epoch
	)


func restored_replay_shop_offer_pending() -> bool:
	return running() and not _replay_shop_early.is_empty()


func restored_replay_shop_start_agreed() -> bool:
	return running() and _replay_shop_flow != null and _replay_shop_flow.complete_hint()


func prepare_restored_replay_shop() -> bool:
	if not prepare_restored_replay_route():
		return false
	var route := restored_replay_route()
	if route.is_empty() or route.kind != "shop":
		return false
	if _replay_shop_flow != null:
		var current: RefCounted = _replay_shop_flow
		return current.poll() or (running() and _fail(current.error))
	var context := {
		"session": route.session, "epoch": route.epoch, "tick": route.tick, "decision": 1, "player": player_for_view()
	}
	var flow := ReplayShopAgreement.new()
	if not flow.begin(context, _replay_return_route):
		return _fail(flow.error)
	_replay_shop_flow = flow
	if not _replay_shop_early.is_empty():
		var packet := _replay_shop_early
		_replay_shop_early = PackedByteArray()
		_replay_shop_deadline = 0
		if not flow.receive(packet):
			return _fail(flow.error)
	return _settle_replay_shop()


func propose_restored_replay_shop_start() -> bool:
	return prepare_restored_replay_shop() and _replay_shop_flow.offer() and _settle_replay_shop()


func restored_replay_shop_start_checkpoint() -> Dictionary:
	if not running() or _replay_shop_flow == null:
		return {}
	var flow: RefCounted = _replay_shop_flow
	var receipt: Dictionary = flow.receipt()
	if not running():
		return {}
	if receipt.is_empty():
		if not flow.error.is_empty():
			_fail(flow.error)
		return {}
	var route := restored_replay_route()
	if route.is_empty():
		return {}
	var checkpoint := {"domain": "restored_replay_shop_checkpoint", "route": route, "agreement": receipt, "held": true}
	checkpoint["digest"] = StoryScript.digest(checkpoint)
	return checkpoint


func _settle_replay_shop() -> bool:
	var flow: RefCounted = _replay_shop_flow
	if not flow.settle(_connection.transport):
		return _fail(flow.error) if running() else false
	changed.emit()
	return running()


func _poll_replay_shop() -> void:
	if running() and _replay_shop_flow != null and not _replay_shop_flow.poll_deadline():
		_fail(_replay_shop_flow.error)
	if running() and not _replay_shop_early.is_empty() and Time.get_ticks_msec() >= _replay_shop_deadline:
		_fail("replay_shop_early_timeout")


func _receive_replay_shop(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayShopWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_shop_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if _replay_shop_flow == null:
		var terminal := restored_replay_terminal_checkpoint()
		if (
			message.kind != "offer"
			or message.epoch != _pause.epoch
			or replay_screen_phase() != 3
			or terminal.is_empty()
			or message.tick != terminal.route.terminal.tick
			or terminal.route.script.get("stop") != "shop"
		):
			_fail("replay_shop_before_return")
			return
		if not _replay_shop_early.is_empty() and _replay_shop_early != packet:
			_fail("conflicting_early_replay_shop")
			return
		if _replay_shop_early.is_empty():
			_replay_shop_early = packet.duplicate()
			_replay_shop_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
		return
	var flow: RefCounted = _replay_shop_flow
	if not flow.receive(packet):
		if running():
			_fail(flow.error)
		return
	_settle_replay_shop()


func _receive_retired_replay_terminal(message: Dictionary) -> void:
	if not _replay_application_current():
		return
	var receipt: Dictionary = _replay_application.screens.terminal.agreement
	for field in ["session", "epoch", "tick", "decision", "manifest", "diagnostic"]:
		if message.get(field) != receipt.get(field):
			_fail("changed_retired_replay_terminal")
			return
	# Final duplicate accounting only. No target, input or application is revived.


## Presentation ledger only. Live page agreement and effect ownership follow.
func prepare_restored_replay_ending() -> bool:
	if not prepare_restored_replay_route():
		return false
	if _replay_ending_owner != null:
		return not _replay_ending_owner.descriptor().is_empty()
	var route := restored_replay_route()
	if route.is_empty():
		return false
	if route.kind == "shop" and restored_replay_shop_start_checkpoint().is_empty():
		return false
	var owner := ReplayEnding.new()
	var provider := restored_replay_shop_start_checkpoint if route.kind == "shop" else Callable()
	if not owner.capture(_replay_return_route, provider):
		return false
	_replay_ending_owner = owner
	return true


func restored_replay_ending_plan() -> Dictionary:
	if not running() or _replay_ending_owner == null:
		return {}
	return _replay_ending_owner.descriptor()


func restored_replay_ending_presentation(background: String) -> Dictionary:
	if not prepare_restored_replay_ending():
		return {}
	return _replay_ending_owner.presentation(_story_context, background)


## One fully validated entry; the renderer may consume only this retained binding.
func prepare_replay_ending_entry() -> Dictionary:
	if not prepare_restored_replay_ending():
		return {}
	var plan: Dictionary = _replay_ending_owner.current_descriptor_hint()
	if plan.is_empty() or not restored_replay_route_current(_replay_route_hint):
		return {}
	var binding := {"domain": "replay_ending_entry", "plan": plan, "route": _replay_route_hint.duplicate(true)}
	binding["digest"] = StoryScript.digest(binding)
	_replay_ending_binding = binding
	return binding.duplicate(true)


func replay_ending_entry_current(binding: Dictionary) -> bool:
	return (
		running()
		and not binding.is_empty()
		and binding == _replay_ending_binding
		and _replay_ending_owner != null
		and restored_replay_route_current(binding.route)
		and _replay_ending_owner.current_descriptor_hint() == binding.plan
	)


func _replay_ending_current() -> bool:
	return (
		running()
		and _replay_ending_owner != null
		and not _replay_ending_source.is_empty()
		and restored_replay_route_current(_replay_route_hint)
		and _replay_ending_source.source_route == _replay_route_hint.get("digest")
		and (_replay_ending_source.source_choice.is_empty() or restored_replay_shop_start_agreed())
	)


func prepare_replay_ending_pages(background: String) -> bool:
	if not Config.hex_string(background, 64) or not prepare_restored_replay_ending():
		return false
	var plan := restored_replay_ending_plan()
	if plan.is_empty():
		return false
	var initial: Dictionary = _replay_ending_descriptor.get("context", _story_context)
	var descriptor: Dictionary = _replay_ending_owner.presentation(initial, background)
	if descriptor.is_empty():
		return false
	if _replay_ending_pages != null:
		return (
			plan == _replay_ending_source and descriptor == _replay_ending_descriptor
			or _fail("changed_replay_ending_presentation")
		)
	var flow := StoryPages.new()
	if not flow.configure(plan.session, plan.epoch, player_for_view(), plan.tick, 1, descriptor):
		return _fail(flow.error)
	_replay_ending_source = plan
	_replay_ending_descriptor = descriptor
	_replay_ending_pages = flow
	if not _replay_ending_early.is_empty():
		var early := _replay_ending_early
		_replay_ending_early = PackedByteArray()
		_replay_ending_deadline = 0
		if not flow.receive(ReplayEndingWire.decode(early, 3 - player_for_view()), Time.get_ticks_msec()):
			return _fail(flow.error)
	return _settle_replay_ending()


func replay_ending_for_view() -> Dictionary:
	return _replay_ending_descriptor.duplicate(true) if _replay_ending_current() else {}


func mark_replay_ending_ready(page: int, digest: String) -> bool:
	if not _replay_ending_current() or _replay_ending_pages == null:
		return false
	if not _replay_ending_pages.ready(page, digest, Time.get_ticks_msec()):
		return _fail(_replay_ending_pages.error)
	return _settle_replay_ending()


func request_replay_ending_advance(page: int, digest: String) -> bool:
	if not _replay_ending_current() or _replay_ending_pages == null:
		return false
	return _replay_ending_pages.request_advance(page, digest, Time.get_ticks_msec()) and _settle_replay_ending()


func mark_replay_ending_finished(context: Dictionary) -> bool:
	if not _replay_ending_current() or _replay_ending_pages == null:
		return false
	if restored_replay_ending_plan() != _replay_ending_source or not running():
		return false
	if context != StoryScript.final_context(_replay_ending_descriptor.script, _replay_ending_descriptor.context):
		return _fail("invalid_replay_ending_context")
	if not _replay_ending_pages.finish(context, Time.get_ticks_msec()):
		return _fail(_replay_ending_pages.error)
	return _settle_replay_ending()


func replay_ending_committed_page() -> int:
	return _replay_ending_pages.committed_page() if _replay_ending_current() and _replay_ending_pages != null else 0


func replay_ending_complete() -> bool:
	return _replay_ending_current() and not _replay_ending_receipt.is_empty()


func restored_replay_ending_checkpoint() -> Dictionary:
	if not replay_ending_complete():
		return {}
	var plan := restored_replay_ending_plan()
	if not running() or plan != _replay_ending_source:
		return {}
	var checkpoint := {
		"domain": "restored_replay_ending_checkpoint",
		"ending": plan,
		"presentation": _replay_ending_descriptor.duplicate(true),
		"receipt": _replay_ending_receipt.duplicate(true),
		"held": true
	}
	checkpoint["digest"] = StoryScript.digest(checkpoint)
	return checkpoint


func _settle_replay_ending() -> bool:
	var flow: RefCounted = _replay_ending_pages
	if not _replay_ending_current() or flow == null:
		return false
	if not flow.error.is_empty():
		return _fail(flow.error)
	for message in flow.take_messages():
		if _connection.transport.send_packet(ReplayEndingWire.encode(message)) != OK:
			return _fail("replay_ending_send_failed")
	if flow.complete():
		if restored_replay_ending_plan() != _replay_ending_source or not running():
			return false
		var context: Dictionary = flow.final_context()
		var receipt := StoryScript.receipt(_replay_ending_descriptor, context)
		if receipt.is_empty():
			return _fail("invalid_replay_ending_receipt")
		_replay_ending_receipt = receipt
		_story_context = context.duplicate()
	changed.emit()
	return running()


func _poll_replay_ending() -> void:
	if running() and _replay_ending_pages != null and not _replay_ending_pages.poll(Time.get_ticks_msec()):
		_fail(_replay_ending_pages.error)
	if running() and not _replay_ending_early.is_empty() and Time.get_ticks_msec() >= _replay_ending_deadline:
		_fail("replay_ending_early_timeout")


func _receive_replay_ending(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayEndingWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_ending_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var plan := _replay_ending_source
	if plan.is_empty():
		if not prepare_restored_replay_ending():
			if running():
				_fail("replay_ending_before_source")
			return
		plan = restored_replay_ending_plan()
	if not running() or plan.is_empty():
		return
	if message.epoch != plan.epoch or message.tick != plan.tick:
		_fail("replay_ending_context_mismatch")
		return
	if _replay_ending_pages == null:
		if message.kind != Wire.Kind.STORY_READY or message.sequence != (1 << 16) + 1:
			_fail("replay_ending_before_presentation")
			return
		if not _replay_ending_early.is_empty() and _replay_ending_early != packet:
			_fail("conflicting_early_replay_ending")
			return
		if _replay_ending_early.is_empty():
			_replay_ending_early = packet.duplicate()
			_replay_ending_deadline = Time.get_ticks_msec() + StoryPages.RENDER_TIMEOUT_MS
		return
	if not _replay_ending_current():
		return
	if message.kind == Wire.Kind.STORY_DONE and restored_replay_ending_plan() != plan:
		if running():
			_fail("replay_ending_source_changed")
		return
	if not running():
		return
	if not _replay_ending_pages.receive(message, Time.get_ticks_msec()):
		_fail(_replay_ending_pages.error)
		return
	_settle_replay_ending()


func prepare_restored_episode_ending_plan() -> bool:
	if not mini_game_campaign_applied() or not apply_mini_game_campaign():
		return false
	var builder: RefCounted = (
		_restored_ending_builder if _restored_ending_builder != null else RestoredEnding.new(Game.data_dir)
	)
	var owners: Dictionary = _mini_game.get("_owners")
	var plan: Dictionary = builder.build(
		_mini_campaign_state, _mini_return, owners[1], restored_shop_start_checkpoint()
	)
	if plan.is_empty():
		return false
	if not _restored_ending_plan.is_empty() and _restored_ending_plan != plan:
		return _fail("changed_restored_ending_plan")
	_restored_ending_builder = builder
	_restored_ending_plan = plan
	return true


func _restored_ending_current() -> bool:
	return (
		running()
		and not _restored_ending_plan.is_empty()
		and _restored_ending_plan.source_campaign == _mini_campaign_state.get("digest")
		and _restored_ending_plan.epoch == _pause.epoch
		and (
			_restored_ending_plan.source_choice.is_empty()
			or _restored_ending_plan.source_choice == restored_shop_start_checkpoint().get("digest")
		)
	)


func restored_episode_ending_plan() -> Dictionary:
	return _restored_ending_plan.duplicate(true) if _restored_ending_current() else {}


func prepare_restored_episode_ending(background: String) -> bool:
	if not Config.hex_string(background, 64) or not prepare_restored_episode_ending_plan():
		return false
	var script := RestoredEnding.presentation(_restored_ending_plan)
	var initial: Dictionary = _restored_ending_descriptor.get("context", _story_context)
	var descriptor := StoryScript.prepare(script, _restored_ending_plan.digest, initial, background)
	if descriptor.is_empty():
		return _fail("invalid_restored_ending_presentation")
	if _restored_ending_pages != null:
		return descriptor == _restored_ending_descriptor or _fail("changed_restored_ending_presentation")
	var plan := _restored_ending_plan
	var flow := StoryPages.new()
	if not flow.configure(plan.session, plan.epoch, player_for_view(), plan.tick, 1, descriptor):
		return _fail(flow.error)
	_restored_ending_descriptor = descriptor
	_restored_ending_pages = flow
	if not _restored_ending_early.is_empty():
		var early := _restored_ending_early
		_restored_ending_early = PackedByteArray()
		_restored_ending_deadline = 0
		if not flow.receive(RestoredEndingWire.decode(early, 3 - player_for_view()), Time.get_ticks_msec()):
			return _fail(flow.error)
	return _settle_restored_ending()


func restored_episode_ending_for_view() -> Dictionary:
	return _restored_ending_descriptor.duplicate(true) if _restored_ending_current() else {}


func mark_restored_ending_ready(page: int, digest: String) -> bool:
	if not _restored_ending_current() or _restored_ending_pages == null:
		return false
	if not _restored_ending_pages.ready(page, digest, Time.get_ticks_msec()):
		return _fail(_restored_ending_pages.error)
	return _settle_restored_ending()


func request_restored_ending_advance(page: int, digest: String) -> bool:
	if not _restored_ending_current() or _restored_ending_pages == null:
		return false
	if not _restored_ending_pages.request_advance(page, digest, Time.get_ticks_msec()):
		return false
	return _settle_restored_ending()


func mark_restored_ending_finished(context: Dictionary) -> bool:
	if _restored_ending_pages == null or not prepare_restored_episode_ending_plan():
		return false
	if context != StoryScript.final_context(_restored_ending_descriptor.script, _restored_ending_descriptor.context):
		return _fail("invalid_restored_ending_context")
	if not _restored_ending_pages.finish(context, Time.get_ticks_msec()):
		return _fail(_restored_ending_pages.error)
	return _settle_restored_ending()


func restored_ending_committed_page() -> int:
	return (
		_restored_ending_pages.committed_page() if _restored_ending_current() and _restored_ending_pages != null else 0
	)


func restored_episode_ending_receipt() -> Dictionary:
	return _restored_ending_receipt.duplicate(true) if _restored_ending_current() else {}


## Retained campaign observation only. No mini-game ticks or local tracker/cache.
## Original retained campaign observation only; replay ticks never contribute.
func _replay_episode_observation(saved: Dictionary, record: Dictionary) -> Dictionary:
	if (
		_episode_observer == null
		or not _episode_observer_failure.is_empty()
		or not RestoredEffects.source_valid(saved, record)
		or _preparation == null
	):
		return {}
	var source: Node = _preparation.get("_preview")
	if not is_instance_valid(source):
		return {}
	var run: Dictionary = _episode_observer.context(source)
	if run.is_empty():
		return {}
	run["source_result"] = record.digest
	run["source_configuration"] = record.config
	return run if running() and RestoredEffects.run_matches(saved, record, run) else {}


func restored_replay_episode_run_context() -> Dictionary:
	if restored_replay_ending_checkpoint().is_empty() or _mini_game == null:
		return {}
	var owners: Dictionary = _mini_game.get("_owners")
	return _replay_episode_observation(owners[1].descriptor(), _level_result.record()) if owners.has(1) else {}


## One full boundary validation, then immutable derivation and current-owner checks.
func restored_replay_episode_effect_descriptor() -> Dictionary:
	var checkpoint := restored_replay_ending_checkpoint()
	if checkpoint.is_empty() or _mini_game == null or _replay_ending_owner == null:
		return {}
	var owners: Dictionary = _mini_game.get("_owners")
	if not owners.has(1):
		return {}
	var owner: RefCounted = _replay_ending_owner
	var observer: RefCounted = _episode_observer
	var saved: Dictionary = owners[1].descriptor()
	var record := _level_result.record()
	var application := _replay_application.duplicate(true)
	var run := _replay_episode_observation(saved, record)
	if run.is_empty():
		return {}
	var result := ReplayEffects.build_verified_snapshot(checkpoint.ending, checkpoint, application, saved, record, run)
	if (
		not running()
		or _replay_ending_owner != owner
		or _episode_observer != observer
		or _replay_application != application
		or _level_result.record() != record
		or owner.current_descriptor_hint() != checkpoint.ending
		or owners[1].descriptor() != saved
		or not restored_replay_route_current(_replay_route_hint)
		or _replay_episode_observation(saved, record) != run
	):
		return {}
	return result


func prepare_replay_episode_effect_comparison() -> bool:
	if not running() or _replay_ending_source.is_empty():
		return false
	if _replay_effect_agreement != null:
		var current: RefCounted = _replay_effect_agreement
		return current.poll() or (running() and _fail(current.error))
	var context := _gameplay_context()
	context.epoch = _pause.epoch
	context["tick"] = _replay_ending_source.tick
	context["decision"] = 1
	var agreement := ReplayEffectAgreement.new()
	if not agreement.begin(context, restored_replay_episode_effect_descriptor):
		return false
	_replay_effect_agreement = agreement
	if not _replay_effect_early.is_empty():
		var packet := _replay_effect_early
		_replay_effect_early = PackedByteArray()
		_replay_effect_deadline = 0
		if not agreement.receive(packet):
			return _fail(agreement.error) if running() else false
		return _settle_replay_effect_comparison()
	return true


func propose_replay_episode_effect_comparison() -> bool:
	if not prepare_replay_episode_effect_comparison():
		return false
	var agreement: RefCounted = _replay_effect_agreement
	return agreement.offer() and _settle_replay_effect_comparison()


func replay_episode_effect_comparison_receipt() -> Dictionary:
	if not running() or _replay_effect_agreement == null:
		return {}
	var agreement: RefCounted = _replay_effect_agreement
	var receipt: Dictionary = agreement.receipt()
	if running() and not agreement.error.is_empty():
		_fail(agreement.error)
	return receipt if running() else {}


func _settle_replay_effect_comparison() -> bool:
	var agreement: RefCounted = _replay_effect_agreement
	if agreement == null:
		return false
	if not agreement.settle(_connection.transport):
		return _fail(agreement.error) if running() else false
	changed.emit()
	return running()


func _poll_replay_effect_comparison() -> void:
	if running() and _replay_effect_agreement != null and not _replay_effect_agreement.poll_deadline():
		_fail(_replay_effect_agreement.error)
	if running() and not _replay_effect_early.is_empty() and Time.get_ticks_msec() >= _replay_effect_deadline:
		_fail("replay_effect_early_timeout")


func _receive_replay_effect_comparison(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayEffectWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_effect_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch:
		_fail("replay_effect_context_mismatch")
		return
	if _replay_effect_agreement == null:
		if context.player != 2 or message.kind != "offer":
			_fail("replay_effect_before_preparation")
			return
		var descriptor := restored_replay_episode_effect_descriptor()
		if not running():
			return
		if (
			descriptor.is_empty()
			or message.tick != descriptor.tick
			or message.manifest != descriptor.digest
			or message.diagnostic != descriptor.presentation
		):
			_fail("replay_effect_inputs_unavailable_or_mismatched")
			return
		if not _replay_effect_early.is_empty() and _replay_effect_early != packet:
			_fail("conflicting_early_replay_effect")
			return
		if _replay_effect_early.is_empty():
			_replay_effect_early = packet.duplicate()
			_replay_effect_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
		return
	var agreement: RefCounted = _replay_effect_agreement
	if not agreement.receive(packet):
		if running():
			_fail(agreement.error)
		return
	_settle_replay_effect_comparison()


## One current comparison/provider validation for each local persistence boundary.
func replay_episode_effect_application_source() -> Dictionary:
	if not running() or _replay_effect_agreement == null:
		return {}
	var agreement: RefCounted = _replay_effect_agreement
	var comparison := replay_episode_effect_comparison_receipt()
	if not running() or comparison.is_empty() or _replay_effect_agreement != agreement:
		return {}
	var descriptor: Dictionary = agreement.descriptor_hint()
	return (
		{"descriptor": descriptor, "comparison": comparison}
		if ReplayProfileExecutor.comparison_matches(comparison, descriptor)
		else {}
	)


# Scheduling hints only. The action APIs revalidate the live source and local file.
func replay_completion_hint() -> String:
	if not running():
		return ""
	if _replay_effect_agreement == null:
		return "compare"
	if not _replay_effect_agreement.complete_hint():
		return ""
	if _replay_profile == null:
		return "profile"
	return _replay_profile.publication_hint()


func announce_replay_publication() -> bool:
	if not running() or _replay_profile == null:
		return false
	var executor: RefCounted = _replay_profile
	if not executor.announce_publication(_connection.transport):
		return _fail(executor.error) if running() and not executor.error.is_empty() else false
	return running() and executor == _replay_profile


func prepare_replay_episode_profile() -> bool:
	if not running():
		return false
	var source := replay_episode_effect_application_source()
	if source.is_empty():
		return false
	if _replay_profile == null:
		var executor := ReplayProfileExecutor.new()
		if not executor.begin(self, source.descriptor, _replay_episode_profile_path()):
			return _fail(executor.error) if running() else false
		_replay_profile = executor
		if not _replay_profile_early.is_empty():
			var packet := _replay_profile_early
			_replay_profile_early = PackedByteArray()
			_replay_profile_deadline = 0
			if not executor.receive(ReplayProfileWire.decode(packet, 3 - player_for_view())):
				return _fail(executor.error) if running() else false
	return _settle_replay_profile()


func _replay_episode_profile_path() -> String:
	return Game.ach_dat_path()


func replay_episode_profile_complete() -> bool:
	return running() and _replay_profile != null and _replay_profile.complete()


func replay_episode_profile_receipt() -> Dictionary:
	if not running() or _replay_profile == null:
		return {}
	return _replay_profile.receipt()


func publish_replay_episode_profile(source: String) -> bool:
	return running() and _replay_profile != null and _replay_profile.publish(source, _apply_episode_metadata)


func replay_episode_publication_checkpoint() -> Dictionary:
	if not running() or _replay_profile == null:
		return {}
	return _replay_profile.publication_checkpoint()


## Read-only boundary: seals alone do not replace current executor/file ownership.
func replay_high_score_inputs() -> Dictionary:
	var publication := replay_episode_publication_checkpoint()
	if publication.is_empty():
		return {}
	var ending := restored_replay_ending_checkpoint()
	var ReplayScores := preload("res://scripts/network_mini_game_replay_high_scores.gd")
	if not running() or not ReplayScores.inputs_valid(ending, publication):
		return {}
	return {"ending": ending.duplicate(true), "publication": publication.duplicate(true)}


func _settle_replay_profile() -> bool:
	var executor: RefCounted = _replay_profile
	if executor == null:
		return false
	if not executor.settle(_connection.transport):
		return _fail(executor.error) if running() else false
	changed.emit()
	return running()


func _poll_replay_profile() -> void:
	if running() and _replay_profile != null and not _replay_profile.poll():
		_fail(_replay_profile.error)
	if running() and not _replay_profile_early.is_empty() and Time.get_ticks_msec() >= _replay_profile_deadline:
		_fail("replay_profile_early_timeout")


func _receive_replay_profile(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayProfileWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_profile_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch:
		_fail("replay_profile_context_mismatch")
		return
	if _replay_profile == null:
		var source := replay_episode_effect_application_source()
		if not running():
			return
		if (
			source.is_empty()
			or message.kind != "ready"
			or message.tick != source.descriptor.tick
			or message.descriptor != source.descriptor.digest
		):
			_fail("replay_profile_before_comparison_or_mismatched")
			return
		if not _replay_profile_early.is_empty() and _replay_profile_early != packet:
			_fail("conflicting_early_replay_profile")
			return
		if _replay_profile_early.is_empty():
			_replay_profile_early = packet.duplicate()
			_replay_profile_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
		return
	var executor: RefCounted = _replay_profile
	if not executor.receive(message):
		if running():
			_fail(executor.error)
		return
	_settle_replay_profile()


func restored_episode_run_context() -> Dictionary:
	if (
		restored_episode_ending_receipt().is_empty()
		or not prepare_restored_episode_ending_plan()
		or _episode_observer == null
		or not _episode_observer_failure.is_empty()
	):
		return {}
	var source: Node = _preparation.get("_preview")
	if not is_instance_valid(source):
		return {}
	var saved: Dictionary = _mini_game.get("_owners")[1].descriptor()
	var record := _level_result.record()
	if not RestoredEffects.source_valid(saved, record):
		return {}
	var run: Dictionary = _episode_observer.context(source)
	if run.is_empty():
		return {}
	run["source_result"] = record.digest
	run["source_configuration"] = record.config
	return run if RestoredEffects.run_matches(saved, record, run) else {}


## Candidate inputs only. Does not prepare a writer, send or apply any effect.
func restored_episode_effect_descriptor() -> Dictionary:
	var run := restored_episode_run_context()
	if run.is_empty():
		return {}
	return RestoredEffects.build(
		_restored_ending_plan,
		restored_episode_ending_receipt(),
		_mini_game.get("_owners")[1].descriptor(),
		_level_result.record(),
		run
	)


## Both local ending fades and verified retained observation are prerequisites.
func prepare_restored_episode_effect_comparison() -> bool:
	_poll_restored_effect_handoff()
	if not running():
		return false
	var descriptor := restored_episode_effect_descriptor()
	if descriptor.is_empty():
		return _fail("changed_restored_effect_inputs") if _restored_effect_agreement != null else false
	if _restored_effect_agreement != null:
		return _restored_effect_agreement.matches(descriptor) or _fail("changed_restored_effect_inputs")
	var context := _gameplay_context()
	context.epoch = descriptor.epoch
	context.tick = descriptor.tick
	context["decision"] = 1
	var agreement := RestoredEffectAgreement.new()
	if not agreement.begin(context, descriptor):
		return _fail(agreement.error)
	_restored_effect_agreement = agreement
	if not _restored_effect_offer_early.is_empty():
		var packet := _restored_effect_offer_early
		_restored_effect_offer_early = PackedByteArray()
		_restored_effect_offer_deadline = 0
		_receive_restored_effect_comparison(packet)
		return running()
	return true


func propose_restored_episode_effect_comparison() -> bool:
	if not prepare_restored_episode_effect_comparison() or not _restored_effect_agreement.offer():
		return false
	return _settle_restored_effect_comparison()


func restored_episode_effect_comparison_receipt() -> Dictionary:
	if not running() or _restored_effect_agreement == null:
		return {}
	if not _restored_effect_agreement.matches(restored_episode_effect_descriptor()):
		_fail("changed_restored_effect_inputs")
		return {}
	return _restored_effect_agreement.receipt()


func _settle_restored_effect_comparison() -> bool:
	if not _restored_effect_agreement.matches(restored_episode_effect_descriptor()):
		return _fail("changed_restored_effect_inputs")
	if not _restored_effect_agreement.settle(_connection.transport):
		return _fail(_restored_effect_agreement.error)
	changed.emit()
	return running()


func _receive_restored_effect_comparison(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredEffectWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_effect_comparison_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if _restored_effect_agreement == null:
		if _can_stage_restored_effect_control() and context.player == 2 and message.kind == "offer":
			if not _stage_restored_effect_control(packet, false):
				_fail("conflicting_early_restored_effect_offer")
			return
		_fail("restored_effect_comparison_before_preparation")
		return
	if not _restored_effect_agreement.matches(restored_episode_effect_descriptor()):
		_fail("changed_restored_effect_inputs")
		return
	if not _restored_effect_agreement.receive(packet):
		_fail(_restored_effect_agreement.error)
		return
	_settle_restored_effect_comparison()


## Explicit persistence entry. A completed input comparison is mandatory.
func prepare_restored_episode_effects() -> bool:
	_poll_restored_effect_handoff()
	if not running():
		return false
	var descriptor := restored_episode_effect_descriptor()
	if descriptor.is_empty() or restored_episode_effect_comparison_receipt().is_empty():
		return false
	if _restored_episode_effects == null:
		var executor := RestoredEffectExecutor.new()
		if not executor.begin(self, descriptor, _restored_episode_profile_path()):
			return _fail(executor.error)
		_restored_episode_effects = executor
		if not _restored_effect_ready_early.is_empty():
			var packet := _restored_effect_ready_early
			_restored_effect_ready_early = PackedByteArray()
			_restored_effect_ready_deadline = 0
			_receive_restored_episode_effects(packet)
			return running()
	return _settle_restored_episode_effects()


func _restored_episode_profile_path() -> String:
	return Game.ach_dat_path()


func restored_episode_effects_complete() -> bool:
	return running() and _restored_episode_effects != null and _restored_episode_effects.complete()


func restored_episode_effect_receipt() -> Dictionary:
	return _restored_episode_effects.receipt() if restored_episode_effects_complete() else {}


func claim_restored_episode_banners(source: String) -> PackedInt32Array:
	return (
		_restored_episode_effects.claim_banners(source) if restored_episode_effects_complete() else PackedInt32Array()
	)


func publish_restored_episode_effects(source: String) -> bool:
	return restored_episode_effects_complete() and _restored_episode_effects.publish(source, _apply_episode_metadata)


func restored_episode_effects_published() -> bool:
	return running() and _restored_episode_effects != null and _restored_episode_effects.published()


func _settle_restored_episode_effects() -> bool:
	var executor: RefCounted = _restored_episode_effects
	if executor == null:
		return false
	if not executor.settle(_connection.transport):
		return _fail(executor.error)
	changed.emit()
	return running()


func _receive_restored_episode_effects(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredEffectReceiptWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_episode_effect_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if _restored_episode_effects == null:
		if _can_stage_restored_effect_control() and message.kind == "ready":
			var descriptor := restored_episode_effect_descriptor()
			if (
				descriptor.is_empty()
				or restored_episode_effect_comparison_receipt().is_empty()
				or message.descriptor != descriptor.digest
			):
				_fail("early_restored_effect_ready_mismatch")
			elif not _stage_restored_effect_control(packet, true):
				_fail("conflicting_early_restored_effect_ready")
			return
		_fail("restored_episode_effects_before_preparation")
		return
	if not _restored_episode_effects.receive(message):
		_fail(_restored_episode_effects.error)
		return
	_settle_restored_episode_effects()


## Session opt-in before rendering. Buffering never constructs a flow or writer.
func enable_restored_episode_effect_handoff(source: String) -> bool:
	if not prepare_restored_episode_ending_plan() or source != _restored_ending_plan.digest:
		return false
	if not _restored_effect_handoff_source.is_empty() and _restored_effect_handoff_source != source:
		return false
	_restored_effect_handoff_source = source
	return true


func _can_stage_restored_effect_control() -> bool:
	return (
		_restored_ending_current()
		and _restored_effect_handoff_source == _restored_ending_plan.digest
		and _restored_ending_pages != null
		and not _restored_ending_pages.get("_local_done").is_empty()
	)


func _stage_restored_effect_control(packet: PackedByteArray, ready: bool) -> bool:
	var sender := 3 - player_for_view()
	var message: Dictionary = (
		RestoredEffectReceiptWire.decode(packet, sender) if ready else RestoredEffectWire.decode(packet, sender)
	)
	if message.is_empty():
		return false
	for field in ["session", "epoch", "tick"]:
		if message[field] != _restored_ending_plan[field]:
			return false
	if ready:
		if not _restored_effect_ready_early.is_empty():
			return _restored_effect_ready_early == packet
		_restored_effect_ready_early = packet.duplicate()
		_restored_effect_ready_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
	else:
		if not _restored_effect_offer_early.is_empty():
			return _restored_effect_offer_early == packet
		_restored_effect_offer_early = packet.duplicate()
		_restored_effect_offer_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
	return true


func _poll_restored_effect_handoff() -> void:
	if not running():
		return
	var now := Time.get_ticks_msec()
	if (
		(not _restored_effect_offer_early.is_empty() and now >= _restored_effect_offer_deadline)
		or (not _restored_effect_ready_early.is_empty() and now >= _restored_effect_ready_deadline)
	):
		_fail("early_restored_effect_control_timeout")


func _restored_high_score_context() -> bool:
	return (
		running()
		and restored_episode_effects_published()
		and prepare_restored_episode_ending_plan()
		and (_restored_high_score_source.is_empty() or _restored_high_score_source == _restored_ending_plan.digest)
	)


func _restored_high_score_path() -> String:
	return preload("res://scripts/high_scores.gd").SCORES_PATH


func prepare_restored_high_scores() -> bool:
	if not _restored_high_score_context():
		return false
	var context := _gameplay_context()
	context.epoch = _restored_ending_plan.epoch
	context["tick"] = _restored_ending_plan.tick
	context["decision"] = 1
	if _restored_high_scores == null:
		_restored_high_scores = RestoredHighScoreConnection.new()
	if not _restored_high_scores.begin_restored(context, _restored_ending_plan, _restored_high_score_path()):
		return _fail(_restored_high_scores.error)
	_restored_high_score_source = _restored_ending_plan.digest
	return _settle_restored_high_scores()


func _settle_restored_high_scores() -> bool:
	if not _restored_high_score_context():
		return _fail("restored_high_score_source_changed")
	if not _restored_high_scores.settle(_connection.transport):
		return _fail(_restored_high_scores.error)
	changed.emit()
	return running()


func _restored_high_score_action(action: String, serial: int, name: String, cancel: bool) -> bool:
	if not _restored_high_score_context():
		return false
	var flow: RefCounted = _restored_high_scores.flow
	var stage: Dictionary = flow.snapshot()
	if stage.is_empty() or serial != stage.serial:
		return false
	var now := Time.get_ticks_msec()
	var accepted := false
	match action:
		"ready":
			accepted = flow.ready(serial, now)
		"edit":
			accepted = flow.edit(name)
		"submit":
			accepted = flow.submit(name, cancel, now)
		"advance":
			accepted = flow.advance(serial, now)
		"finish":
			accepted = flow.finish(now)
	if not flow.error.is_empty():
		return _fail(flow.error)
	return _settle_restored_high_scores() if accepted else false


func _receive_restored_high_scores(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredHighScoreWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_high_score_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if (
		context.player == 2
		and message.kind == "open"
		and message.serial == 1
		and not restored_episode_effects_published()
		and restored_episode_effects_complete()
	):
		var receipt := restored_episode_effect_receipt()
		if not publish_restored_episode_effects(receipt.get("descriptor", "")):
			_fail("restored_high_score_effect_publication_failed")
			return
	if (
		not _restored_high_score_context()
		or message.epoch != _restored_ending_plan.epoch
		or message.tick != _restored_ending_plan.tick
	):
		_fail("restored_high_score_context_mismatch")
		return
	if _restored_high_scores == null:
		if message.kind != "open" or context.player != 2 or message.serial != 1:
			_fail("restored_high_score_before_preparation")
			return
		if not prepare_restored_high_scores():
			return
	if not _restored_high_scores.receive(message):
		_fail(_restored_high_scores.error)
		return
	_settle_restored_high_scores()


## A stage hash is insufficient: require both original high-score finishes.
func restored_post_score_route() -> Dictionary:
	if not _restored_high_score_context() or _restored_high_scores == null or not _restored_high_scores.flow.complete():
		return {}
	return RestoredPostScores.build(_restored_ending_plan, _restored_high_scores.flow.snapshot())


func restored_credits_descriptor() -> Dictionary:
	if _restored_credits != null:
		return (
			_restored_credits.descriptor()
			if _restored_ending_current() and _restored_credits_route.ending == _restored_ending_plan.digest
			else {}
		)
	return restored_post_score_route().get("credits", {}).duplicate(true)


func prepare_restored_credits() -> bool:
	var route := restored_post_score_route()
	if route.is_empty() or not route.credits_required:
		return false
	if _restored_credits != null:
		return route == _restored_credits_route or _fail("restored_credits_source_changed")
	var context := _gameplay_context()
	context.epoch = route.epoch
	context["tick"] = route.tick
	context["decision"] = 1
	var owner := CreditsConnection.new(RestoredCreditsWire)
	if not owner.begin(context, route.credits):
		return _fail(owner.error)
	_restored_credits = owner
	_restored_credits_route = route
	return _settle_restored_credits()


func _restored_credits_current() -> bool:
	return running() and _restored_credits != null and restored_post_score_route() == _restored_credits_route


func restored_credits_for_view() -> Dictionary:
	return restored_credits_descriptor() if running() else {}


func restored_credits_committed_page() -> int:
	return _restored_credits.pages.committed_page() if running() and _restored_credits != null else 0


func restored_credits_complete() -> bool:
	return _restored_credits_current() and _restored_credits.complete()


func restored_credits_receipt() -> Dictionary:
	return _restored_credits.receipt() if restored_credits_complete() else {}


func restored_credits_action(action: String, page: int, digest: String, context := {}) -> bool:
	if not _restored_credits_current():
		return false
	var accepted := false
	match action:
		"ready":
			accepted = _restored_credits.ready(page, digest)
		"advance":
			accepted = _restored_credits.advance(page, digest)
		"finish":
			accepted = _restored_credits.finish(context)
	if not _restored_credits.error.is_empty():
		return _fail(_restored_credits.error)
	return _settle_restored_credits() if accepted else false


func _settle_restored_credits() -> bool:
	if not _restored_credits_current():
		return _fail("restored_credits_source_changed")
	if not _restored_credits.settle(_connection.transport):
		return _fail(_restored_credits.error)
	changed.emit()
	return running()


func _receive_restored_credits(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredCreditsWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_credits_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var route := restored_post_score_route()
	if (
		route.is_empty()
		or not route.credits_required
		or message.epoch != route.epoch
		or message.tick != route.tick
		or (message.sequence >> 16) != 1
	):
		_fail("restored_credits_context_mismatch")
		return
	if _restored_credits == null:
		if message.kind != Wire.Kind.STORY_READY or (message.sequence & 0xffff) != 1:
			_fail("restored_credits_before_preparation")
			return
		if not prepare_restored_credits():
			return
	if not _restored_credits_current() or not _restored_credits.receive(packet):
		_fail("restored_credits_source_changed" if _restored_credits.error.is_empty() else _restored_credits.error)
		return
	_settle_restored_credits()


func restored_reward_context() -> Dictionary:
	var route := restored_post_score_route()
	if route.is_empty():
		return {}
	var credits := restored_credits_receipt() if route.credits_required else {}
	if route.credits_required and credits.is_empty():
		return {}
	return RestoredReward.context(_restored_ending_plan, _mini_campaign_state, route, credits)


func _restored_reward_entropy() -> PackedByteArray:
	return Crypto.new().generate_random_bytes(32)


func _restored_episode_seed() -> PackedByteArray:
	return Crypto.new().generate_random_bytes(8)


func prepare_restored_episode_reward() -> bool:
	var source := restored_reward_context()
	if source.is_empty():
		return false
	if _restored_reward != null:
		return source == _restored_reward_source and _settle_restored_reward()
	var context := _gameplay_context()
	context.epoch = source.ending.epoch
	context["tick"] = source.ending.tick
	context["decision"] = 1
	var agreement := RestoredRewardAgreement.new()
	if not agreement.begin_restored(context, source):
		return _fail(agreement.error)
	_restored_reward = agreement
	_restored_reward_source = source.duplicate(true)
	if context.player == 1:
		var roll := -1
		if source.ending.script.jump_back_to_episode1:
			roll = Reward.roll_from_bytes(_restored_reward_entropy())
			if roll < 0:
				return _fail("restored_reward_entropy_failed")
		if not agreement.propose(roll):
			return _fail(agreement.error)
	return _settle_restored_reward()


func restored_episode_reward_result() -> Dictionary:
	if not running() or _restored_reward == null:
		return {}
	var agreement: RefCounted = _restored_reward
	var source := _restored_reward_source.duplicate(true)
	var current := restored_reward_context()
	if not running() or current != source:
		_fail("restored_reward_source_changed")
		return {}
	return agreement.result()


func _settle_restored_reward() -> bool:
	var agreement: RefCounted = _restored_reward
	var source := _restored_reward_source.duplicate(true)
	var current := restored_reward_context()
	if not running() or agreement == null or current != source:
		return _fail("restored_reward_source_changed")
	if not agreement.settle(_connection.transport):
		return _fail(agreement.error)
	changed.emit()
	return running()


func _receive_restored_reward(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredRewardWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_reward_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var source := restored_reward_context()
	if source.is_empty() or message.epoch != source.ending.epoch or message.tick != source.ending.tick:
		_fail("restored_reward_prerequisite_missing")
		return
	if _restored_reward == null:
		if message.kind != "offer" or not prepare_restored_episode_reward():
			_fail("restored_reward_before_preparation")
			return
	if source != _restored_reward_source or not _restored_reward.receive(packet):
		_fail("restored_reward_source_changed" if _restored_reward.error.is_empty() else _restored_reward.error)
		return
	_settle_restored_reward()


func restored_next_episode_plan(seed: String) -> Dictionary:
	var reward := restored_episode_reward_result()
	var source := restored_reward_context()
	if reward.is_empty() or source.is_empty():
		return {}
	var builder := RestoredNext.new(Game.data_dir)
	var plan := builder.build(source, reward, seed)
	return plan if restored_reward_context() == source else {}


func prepare_restored_next_episode() -> bool:
	var reward := restored_episode_reward_result()
	var source := restored_reward_context()
	if reward.is_empty() or source.is_empty():
		return false
	if _restored_next_episode != null:
		return (
			source == _restored_next_source
			and reward.digest == _restored_next_episode.reward_digest()
			and _settle_restored_next_episode()
		)
	var context := _gameplay_context()
	context.epoch = source.ending.epoch
	context["tick"] = source.ending.tick
	context["decision"] = 1
	var builder := RestoredNext.new(Game.data_dir)
	var agreement := RestoredNextAgreement.new()
	if not agreement.begin_restored(context, source, reward, builder):
		return _fail(agreement.error)
	_restored_next_episode = agreement
	_restored_next_builder = builder
	_restored_next_source = source.duplicate(true)
	if context.player == 1:
		var bytes := _restored_episode_seed()
		if bytes.size() != 8:
			return _fail("restored_next_episode_entropy_failed")
		if not agreement.propose(bytes.hex_encode()):
			return _fail(agreement.error)
	return _settle_restored_next_episode()


func restored_agreed_next_episode() -> Dictionary:
	if not running() or _restored_next_episode == null:
		return {}
	var agreement: RefCounted = _restored_next_episode
	var source := _restored_next_source.duplicate(true)
	var builder: RefCounted = _restored_next_builder
	var reward := restored_episode_reward_result()
	if (
		not running()
		or reward.is_empty()
		or restored_reward_context() != source
		or reward.digest != agreement.reward_digest()
	):
		return {}
	var plan: Dictionary = agreement.result()
	if not agreement.error.is_empty():
		_fail(agreement.error)
		return {}
	if not plan.is_empty() and not builder.valid(plan, source, reward):
		_fail("restored_next_episode_source_changed")
		return {}
	return plan


func _settle_restored_next_episode() -> bool:
	var agreement: RefCounted = _restored_next_episode
	var source := _restored_next_source.duplicate(true)
	var current := restored_reward_context()
	if not running() or agreement == null or current != source:
		return _fail("restored_next_episode_source_changed")
	var reward := restored_episode_reward_result()
	if not running() or reward.get("digest") != agreement.reward_digest():
		return _fail("restored_next_episode_source_changed")
	if not agreement.settle(_connection.transport):
		return _fail(agreement.error)
	changed.emit()
	return running()


func _receive_restored_next_episode(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredNextWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_next_episode_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var source := restored_reward_context()
	if (
		source.is_empty()
		or message.epoch != source.ending.epoch
		or message.tick != source.ending.tick
		or restored_episode_reward_result().is_empty()
	):
		_fail("restored_next_episode_prerequisite_missing")
		return
	if _restored_next_episode == null:
		if message.kind != "offer" or not prepare_restored_next_episode():
			_fail("restored_next_episode_before_preparation")
			return
	if source != _restored_next_source or not _restored_next_episode.receive(packet):
		_fail(
			(
				"restored_next_episode_source_changed"
				if _restored_next_episode.error.is_empty()
				else _restored_next_episode.error
			)
		)
		return
	_settle_restored_next_episode()


func _settle_restored_ending() -> bool:
	if not _restored_ending_pages.error.is_empty():
		return _fail(_restored_ending_pages.error)
	for message in _restored_ending_pages.take_messages():
		if _connection.transport.send_packet(RestoredEndingWire.encode(message)) != OK:
			return _fail("restored_ending_send_failed")
	if _restored_ending_pages.complete():
		var context: Dictionary = _restored_ending_pages.final_context()
		var receipt := StoryScript.receipt(_restored_ending_descriptor, context)
		if receipt.is_empty():
			return _fail("invalid_restored_ending_receipt")
		_restored_ending_receipt = receipt
		_story_context = context.duplicate()
	changed.emit()
	return running()


func _receive_restored_ending(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredEndingWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_ending_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if not _restored_ending_current() and not prepare_restored_episode_ending_plan():
		_fail("restored_ending_before_source")
		return
	if message.epoch != _pause.epoch or message.tick != _restored_ending_plan.tick:
		_fail("restored_ending_context_mismatch")
		return
	if _restored_ending_pages == null:
		if message.kind != Wire.Kind.STORY_READY or message.sequence != (1 << 16) + 1:
			_fail("restored_ending_before_presentation")
			return
		if not _restored_ending_early.is_empty() and _restored_ending_early != packet:
			_fail("conflicting_early_restored_ending")
			return
		if _restored_ending_early.is_empty():
			_restored_ending_early = packet.duplicate()
			_restored_ending_deadline = Time.get_ticks_msec() + StoryPages.RENDER_TIMEOUT_MS
		return
	if message.kind == Wire.Kind.STORY_DONE and not prepare_restored_episode_ending_plan():
		_fail("restored_ending_source_changed")
		return
	if not _restored_ending_pages.receive(message, Time.get_ticks_msec()):
		_fail(_restored_ending_pages.error)
		return
	_settle_restored_ending()


func restored_announcement_descriptor() -> Dictionary:
	var plan := restored_agreed_next_episode()
	return Announcement.build(plan) if not plan.is_empty() else {}


func prepare_restored_announcement() -> bool:
	var plan := restored_agreed_next_episode()
	var source := restored_reward_context()
	if plan.is_empty() or source.is_empty():
		return false
	if _restored_announcement != null:
		return plan == _restored_announcement_plan or _fail("restored_announcement_source_changed")
	var context := _gameplay_context()
	context.epoch = source.ending.epoch
	context["tick"] = source.ending.tick
	context["decision"] = 1
	var owner := AnnouncementConnection.new(RestoredAnnouncementWire)
	if not owner.begin(context, Announcement.build(plan)):
		return _fail(owner.error)
	_restored_announcement = owner
	_restored_announcement_plan = plan
	return _settle_restored_announcement()


func _restored_announcement_current() -> bool:
	var owner: RefCounted = _restored_announcement
	var plan := _restored_announcement_plan.duplicate(true)
	var current := restored_agreed_next_episode()
	return running() and owner != null and not current.is_empty() and current == plan


func restored_announcement_for_view() -> Dictionary:
	return restored_announcement_descriptor() if running() else {}


func restored_announcement_committed_page() -> int:
	return _restored_announcement.pages.committed_page() if running() and _restored_announcement != null else 0


func restored_announcement_complete() -> bool:
	var owner: RefCounted = _restored_announcement
	return _restored_announcement_current() and owner != null and owner.complete()


func restored_announcement_receipt() -> Dictionary:
	var owner: RefCounted = _restored_announcement
	return owner.receipt() if restored_announcement_complete() and owner != null else {}


func restored_announcement_action(action: String, page: int, digest: String, context := {}) -> bool:
	if not _restored_announcement_current():
		return false
	var accepted := false
	match action:
		"ready":
			accepted = _restored_announcement.ready(page, digest)
		"advance":
			accepted = _restored_announcement.advance(page, digest)
		"finish":
			accepted = _restored_announcement.finish(context)
	if not _restored_announcement.error.is_empty():
		return _fail(_restored_announcement.error)
	return _settle_restored_announcement() if accepted else false


func _settle_restored_announcement() -> bool:
	if not _restored_announcement_current():
		return _fail("restored_announcement_source_changed")
	if not _restored_announcement.settle(_connection.transport):
		return _fail(_restored_announcement.error)
	changed.emit()
	return running()


func _receive_restored_announcement(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredAnnouncementWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_announcement_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var source := restored_reward_context()
	var plan := restored_agreed_next_episode()
	if (
		source.is_empty()
		or plan.is_empty()
		or message.epoch != source.ending.epoch
		or message.tick != source.ending.tick
		or (message.sequence >> 16) != 1
	):
		_fail("restored_announcement_context_mismatch")
		return
	if _restored_announcement == null:
		if message.kind != Wire.Kind.STORY_READY or (message.sequence & 0xffff) != 1:
			_fail("restored_announcement_before_preparation")
			return
		if not prepare_restored_announcement():
			return
	if not _restored_announcement_current() or not _restored_announcement.receive(packet):
		_fail(
			(
				"restored_announcement_source_changed"
				if _restored_announcement == null or _restored_announcement.error.is_empty()
				else _restored_announcement.error
			)
		)
		return
	_settle_restored_announcement()


## Held restored entry ledger; no ordinary result identity or native load request.
func restored_episode_entry() -> Dictionary:
	var plan := restored_agreed_next_episode()
	var announcement := restored_announcement_receipt()
	if plan.is_empty() or announcement.is_empty():
		return {}
	var initial := story_context()
	var background := ""
	var receipt := {}
	if _restored_entry_story != null:
		if not _restored_entry_story_current():
			return {}
		initial = _restored_entry_story_initial.duplicate()
		background = _restored_entry_story_background
		receipt = _restored_entry_story.receipt()
	var route := RestoredEntry.derive(plan, announcement, receipt, initial, background)
	return route if restored_agreed_next_episode() == plan and restored_announcement_receipt() == announcement else {}


func prepare_restored_entry_story(background: String) -> bool:
	if not Config.hex_string(background, 64):
		return false
	if _restored_entry_story != null:
		return (
			_restored_entry_story_current()
			and (background == _restored_entry_story_background or _fail("changed_restored_entry_story_background"))
		)
	var plan := restored_agreed_next_episode()
	var announcement := restored_announcement_receipt()
	if plan.is_empty() or announcement.is_empty():
		return false
	var initial := story_context()
	var route := RestoredEntry.derive(plan, announcement, {}, initial, background)
	if route.get("stage") != "story":
		return false
	var context := _gameplay_context()
	var source := restored_reward_context()
	if source.is_empty():
		return false
	context.epoch = source.ending.epoch
	context["tick"] = source.ending.tick
	context["decision"] = 1
	var owner := EntryStory.new(RestoredEntryStoryWire)
	if not owner.begin(context, route.story):
		return _fail(owner.error)
	_restored_entry_story = owner
	_restored_entry_story_initial = initial.duplicate()
	_restored_entry_story_background = background
	_restored_entry_story_announcement = announcement.digest
	if not _restored_entry_story_early.is_empty():
		var early := _restored_entry_story_early.duplicate(true)
		_restored_entry_story_early.clear()
		if Time.get_ticks_msec() >= early.time + StoryPages.RENDER_TIMEOUT_MS or not owner.receive(early.packet):
			return _fail("restored_entry_story_timeout" if owner.error.is_empty() else owner.error)
	return _settle_restored_entry_story()


func _restored_entry_story_current() -> bool:
	if not running() or _restored_entry_story == null:
		return false
	var owner: RefCounted = _restored_entry_story
	var plan := restored_agreed_next_episode()
	var announcement := restored_announcement_receipt()
	if plan.is_empty() or announcement.is_empty() or announcement.digest != _restored_entry_story_announcement:
		return false
	return (
		_restored_entry_story == owner
		and (
			owner.descriptor()
			== StoryScript.prepare(
				plan.entry, plan.digest, _restored_entry_story_initial, _restored_entry_story_background
			)
		)
	)


func restored_entry_story_for_view() -> Dictionary:
	return _restored_entry_story.descriptor() if _restored_entry_story_current() else {}


func restored_entry_story_complete() -> bool:
	return _restored_entry_story_current() and _restored_entry_story.complete()


func restored_entry_story_receipt() -> Dictionary:
	return _restored_entry_story.receipt() if restored_entry_story_complete() else {}


func restored_entry_story_committed_page() -> int:
	return _restored_entry_story.pages.committed_page() if _restored_entry_story_current() else 0


func restored_entry_story_action(action: String, page: int, digest: String, context := {}) -> bool:
	if not _restored_entry_story_current():
		return false
	var accepted := false
	match action:
		"ready":
			accepted = _restored_entry_story.ready(page, digest)
		"advance":
			accepted = _restored_entry_story.advance(page, digest)
		"finish":
			accepted = _restored_entry_story.finish(context)
	if not _restored_entry_story.error.is_empty():
		return _fail(_restored_entry_story.error)
	return _settle_restored_entry_story() if accepted else false


func _settle_restored_entry_story() -> bool:
	if not _restored_entry_story.settle(_connection.transport):
		return _fail(_restored_entry_story.error)
	changed.emit()
	return running()


func _receive_restored_entry_story(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredEntryStoryWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_entry_story_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var source := restored_reward_context()
	if (
		source.is_empty()
		or (message.sequence >> 16) != 1
		or message.epoch != source.ending.epoch
		or message.tick != source.ending.tick
		or restored_announcement_receipt().is_empty()
	):
		_fail("restored_entry_story_context_mismatch")
		return
	if _restored_entry_story == null:
		if (
			restored_episode_entry().get("stage") != "story"
			or message.kind != Wire.Kind.STORY_READY
			or (message.sequence & 0xffff) != 1
		):
			_fail("restored_entry_story_before_preparation")
			return
		if _restored_entry_story_early.is_empty():
			_restored_entry_story_early = {"packet": packet.duplicate(), "time": Time.get_ticks_msec()}
		elif _restored_entry_story_early.packet != packet:
			_fail("conflicting_early_restored_entry_story")
		elif Time.get_ticks_msec() >= _restored_entry_story_early.time + StoryPages.RENDER_TIMEOUT_MS:
			_fail("restored_entry_story_timeout")
		return
	var owner: RefCounted = _restored_entry_story
	if not _restored_entry_story_current() or not owner.receive(packet):
		_fail("restored_entry_story_source_changed" if owner.error.is_empty() else owner.error)
		return
	_settle_restored_entry_story()


func restored_episode_shop_menu() -> Dictionary:
	var source := restored_reward_context()
	var reward := restored_episode_reward_result()
	var plan := restored_agreed_next_episode()
	var route := restored_episode_entry()
	if source.is_empty() or reward.is_empty() or plan.is_empty() or route.is_empty():
		return {}
	return RestoredEpisodeShop.menu(source, reward, plan, route)


func restored_episode_shop_preview() -> Dictionary:
	var source := restored_reward_context()
	var reward := restored_episode_reward_result()
	var plan := restored_agreed_next_episode()
	var route := restored_episode_entry()
	var menu := restored_episode_shop_menu()
	if menu.is_empty():
		return {}
	var choice: Dictionary = _restored_episode_shop_builder().start(source, reward, plan, route, menu)
	return choice if restored_episode_shop_menu() == menu else {}


func _restored_episode_shop_builder() -> RefCounted:
	return RestoredEpisodeShop.new(_preparation.get("_data_dir"))


func prepare_restored_episode_shop_start() -> bool:
	var choice := restored_episode_shop_preview()
	if choice.is_empty():
		return false
	if _restored_episode_shop != null:
		return _restored_episode_shop.candidate_digest() == choice.digest and _settle_restored_episode_shop()
	var source := restored_reward_context()
	if source.is_empty():
		return false
	var context := _gameplay_context()
	context.epoch = source.ending.epoch
	context["tick"] = source.ending.tick
	context["decision"] = 1
	var owner := EpisodeShopAgreement.new(RestoredEpisodeShopWire)
	if not owner.begin(context, choice):
		return _fail(owner.error)
	_restored_episode_shop = owner
	return _settle_restored_episode_shop()


func propose_restored_episode_shop_start() -> bool:
	if not running() or player_for_view() != 1 or not prepare_restored_episode_shop_start():
		return false
	if not _restored_episode_shop.propose():
		return _fail(_restored_episode_shop.error)
	return _settle_restored_episode_shop()


func restored_episode_shop_start_result() -> Dictionary:
	var owner: RefCounted = _restored_episode_shop
	if not running() or owner == null:
		return {}
	var choice := restored_episode_shop_preview()
	if not running():
		return {}
	if choice.is_empty() or choice.digest != owner.candidate_digest():
		_fail("restored_episode_shop_source_changed")
		return {}
	return owner.result()


func _settle_restored_episode_shop() -> bool:
	var owner: RefCounted = _restored_episode_shop
	var choice := restored_episode_shop_preview()
	if not running() or owner == null or choice.is_empty() or choice.digest != owner.candidate_digest():
		return _fail("restored_episode_shop_source_changed")
	if not owner.settle(_connection.transport):
		return _fail(owner.error)
	changed.emit()
	return running()


func _receive_restored_episode_shop(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredEpisodeShopWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_episode_shop_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var source := restored_reward_context()
	var choice := restored_episode_shop_preview()
	if (
		source.is_empty()
		or choice.is_empty()
		or message.epoch != source.ending.epoch
		or message.tick != source.ending.tick
		or message.decision != 1
		or message.entry != choice.source_entry
		or message.digest != choice.digest
	):
		_fail("restored_episode_shop_context_mismatch")
		return
	if _restored_episode_shop == null:
		if message.kind != "offer" or not prepare_restored_episode_shop_start():
			_fail("restored_episode_shop_before_preparation")
			return
	var owner: RefCounted = _restored_episode_shop
	if not owner.receive(packet):
		_fail(owner.error)
		return
	_settle_restored_episode_shop()


func _restored_post_shop_context(entry: Dictionary) -> Dictionary:
	return entry.get("story_receipt", {}).get("context", story_context()).duplicate(true)


func restored_episode_after_shop() -> Dictionary:
	var choice := restored_episode_shop_start_result()
	var entry := restored_episode_entry()
	if choice.is_empty() or entry.is_empty():
		return {}
	var initial := _restored_post_shop_context(entry)
	var background := ""
	var receipt := {}
	if _restored_after_shop_story != null:
		if not _restored_after_shop_story_current():
			return {}
		initial = _restored_after_shop_story_initial.duplicate()
		background = _restored_after_shop_story_background
		receipt = _restored_after_shop_story.receipt()
	var route := RestoredAfterShop.derive(choice, entry, receipt, initial, background)
	return route if restored_episode_shop_start_result() == choice and restored_episode_entry() == entry else {}


func prepare_restored_after_shop_story(background: String) -> bool:
	if not Config.hex_string(background, 64):
		return false
	if _restored_after_shop_story != null:
		return (
			_restored_after_shop_story_current()
			and (
				background == _restored_after_shop_story_background
				or _fail("changed_restored_after_shop_story_background")
			)
		)
	var choice := restored_episode_shop_start_result()
	var entry := restored_episode_entry()
	if choice.is_empty() or entry.is_empty():
		return false
	var initial := _restored_post_shop_context(entry)
	var route := RestoredAfterShop.derive(choice, entry, {}, initial, background)
	if route.get("stage") != "story":
		return false
	var context := _gameplay_context()
	var source := restored_reward_context()
	if source.is_empty():
		return false
	context.epoch = source.ending.epoch
	context["tick"] = source.ending.tick
	context["decision"] = 1
	var owner := EntryStory.new(RestoredAfterStoryWire)
	if not owner.begin(context, route.story):
		return _fail(owner.error)
	_restored_after_shop_story = owner
	_restored_after_shop_story_initial = initial.duplicate()
	_restored_after_shop_story_background = background
	_restored_after_shop_story_entry = entry.digest
	if not _restored_after_shop_story_early.is_empty():
		var early := _restored_after_shop_story_early.duplicate(true)
		_restored_after_shop_story_early.clear()
		if Time.get_ticks_msec() >= early.time + StoryPages.RENDER_TIMEOUT_MS or not owner.receive(early.packet):
			return _fail("restored_after_shop_story_timeout" if owner.error.is_empty() else owner.error)
	return _settle_restored_after_shop_story()


func _restored_after_shop_story_current() -> bool:
	if not running() or _restored_after_shop_story == null:
		return false
	var owner: RefCounted = _restored_after_shop_story
	var choice := restored_episode_shop_start_result()
	var entry := restored_episode_entry()
	if choice.is_empty() or entry.is_empty() or entry.digest != _restored_after_shop_story_entry:
		return false
	return (
		_restored_after_shop_story == owner
		and (
			owner.descriptor()
			== StoryScript.prepare(
				choice.script, choice.digest, _restored_after_shop_story_initial, _restored_after_shop_story_background
			)
		)
	)


func restored_after_shop_story_for_view() -> Dictionary:
	return _restored_after_shop_story.descriptor() if _restored_after_shop_story_current() else {}


func restored_after_shop_story_complete() -> bool:
	return _restored_after_shop_story_current() and _restored_after_shop_story.complete()


func restored_after_shop_story_receipt() -> Dictionary:
	return _restored_after_shop_story.receipt() if restored_after_shop_story_complete() else {}


func restored_after_shop_story_committed_page() -> int:
	return _restored_after_shop_story.pages.committed_page() if _restored_after_shop_story_current() else 0


func restored_after_shop_story_action(action: String, page: int, digest: String, context := {}) -> bool:
	if not _restored_after_shop_story_current():
		return false
	var accepted := false
	match action:
		"ready":
			accepted = _restored_after_shop_story.ready(page, digest)
		"advance":
			accepted = _restored_after_shop_story.advance(page, digest)
		"finish":
			accepted = _restored_after_shop_story.finish(context)
	if not _restored_after_shop_story.error.is_empty():
		return _fail(_restored_after_shop_story.error)
	return _settle_restored_after_shop_story() if accepted else false


func _settle_restored_after_shop_story() -> bool:
	if not _restored_after_shop_story.settle(_connection.transport):
		return _fail(_restored_after_shop_story.error)
	changed.emit()
	return running()


func _receive_restored_after_shop_story(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredAfterStoryWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_after_shop_story_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var source := restored_reward_context()
	if (
		source.is_empty()
		or (message.sequence >> 16) != 1
		or message.epoch != source.ending.epoch
		or message.tick != source.ending.tick
		or restored_episode_entry().is_empty()
		or restored_episode_shop_start_result().is_empty()
	):
		_fail("restored_after_shop_story_context_mismatch")
		return
	if _restored_after_shop_story == null:
		if (
			restored_episode_after_shop().get("stage") != "story"
			or message.kind != Wire.Kind.STORY_READY
			or (message.sequence & 0xffff) != 1
		):
			_fail("restored_after_shop_story_before_preparation")
			return
		if _restored_after_shop_story_early.is_empty():
			_restored_after_shop_story_early = {"packet": packet.duplicate(), "time": Time.get_ticks_msec()}
		elif _restored_after_shop_story_early.packet != packet:
			_fail("conflicting_early_restored_after_shop_story")
		elif Time.get_ticks_msec() >= _restored_after_shop_story_early.time + StoryPages.RENDER_TIMEOUT_MS:
			_fail("restored_after_shop_story_timeout")
		return
	var owner: RefCounted = _restored_after_shop_story
	if not _restored_after_shop_story_current() or not owner.receive(packet):
		_fail("restored_after_shop_story_source_changed" if owner.error.is_empty() else owner.error)
		return
	_settle_restored_after_shop_story()


func restored_episode_load_manifest() -> Dictionary:
	if not running() or _preparation == null:
		return {}
	var source_preparation: RefCounted = _preparation
	if not source_preparation.verify_current():
		return {}
	var source := restored_reward_context()
	var reward := restored_episode_reward_result()
	var plan := restored_agreed_next_episode()
	var entry := restored_episode_entry()
	if source.is_empty() or reward.is_empty() or plan.is_empty() or entry.is_empty():
		return {}
	var choice := {}
	var after := {}
	if entry.get("stage") == "shop":
		choice = restored_episode_shop_start_result()
		after = restored_episode_after_shop()
	var anchor := {
		"identity": source_preparation.identity(),
		"configuration": RestoredLoadSettings.digest(source_preparation.configuration())
	}
	var manifest := RestoredLoad.build(source, reward, plan, entry, choice, after, anchor, story_context())
	return manifest if running() and _preparation == source_preparation and source_preparation.verify_current() else {}


func prepare_restored_episode_level() -> bool:
	return not _prepare_restored_episode_level_snapshot().is_empty()


## A verified snapshot reused only by the same synchronous prepare/offer call.
func _prepare_restored_episode_level_snapshot() -> Dictionary:
	var manifest := restored_episode_load_manifest()
	if manifest.is_empty():
		_drop_restored_episode_level("restored_manifest_unavailable")
		return {}
	if _restored_pending_level != null:
		return restored_episode_level_diagnostic()
	var source: RefCounted = _preparation
	var pending := RestoredLoadPreparation.new()
	if not pending.prepare(source, manifest):
		var reason: String = pending.error
		pending.clear()
		_drop_restored_episode_level(reason if not reason.is_empty() else "restored_target_preparation_failed")
		return {}
	if _preparation != source or restored_episode_load_manifest() != manifest:
		pending.clear()
		_drop_restored_episode_level("restored_preparation_source_changed")
		return {}
	_restored_pending_level = pending
	_restored_pending_manifest = manifest.duplicate(true)
	_restored_load_error = ""
	return restored_episode_level_diagnostic()


func restored_episode_level_diagnostic() -> Dictionary:
	var pending: RefCounted = _restored_pending_level
	if pending == null:
		return {}
	var manifest := restored_episode_load_manifest()
	if (
		not running()
		or _restored_pending_level != pending
		or pending.get("_source") != _preparation
		or manifest.is_empty()
		or manifest != _restored_pending_manifest
	):
		_drop_restored_episode_level("restored_preparation_source_changed")
		return {}
	var diagnostic: Dictionary = pending.diagnostic()
	if diagnostic.is_empty():
		_drop_restored_episode_level(pending.error)
	return diagnostic


func restored_episode_level_error() -> String:
	return _restored_load_error


func discard_restored_episode_level() -> void:
	_drop_restored_episode_level("")


func _drop_restored_episode_level(reason: String) -> void:
	_restored_pending_view_ready = false
	_restored_load_flow = null
	if _restored_pending_level != null:
		_restored_pending_level.clear()
	_restored_pending_level = null
	_restored_pending_manifest.clear()
	_restored_load_error = reason


func _begin_restored_episode_load() -> bool:
	if _restored_load_flow != null:
		return _restored_episode_load_current()
	var diagnostic := _prepare_restored_episode_level_snapshot()
	var source := restored_reward_context()
	if diagnostic.is_empty() or source.is_empty():
		return false
	var context := _gameplay_context()
	context.epoch = source.ending.epoch
	context["tick"] = source.ending.tick
	context["decision"] = 1
	var flow := EpisodeLoadAgreement.new(RestoredLoadWire)
	if not flow.begin(context, diagnostic.manifest, diagnostic.digest):
		return _fail(flow.error)
	_restored_load_flow = flow
	return true


func offer_restored_episode_load() -> bool:
	if player_for_view() != 1 or not _begin_restored_episode_load():
		return false
	if not _restored_load_flow.offer():
		return _fail(_restored_load_flow.error)
	return _settle_restored_episode_load(true)


func _restored_episode_load_current() -> bool:
	var flow: RefCounted = _restored_load_flow
	if not running() or flow == null:
		return false
	var diagnostic := restored_episode_level_diagnostic()
	if diagnostic.is_empty() or _restored_load_flow != flow:
		return false
	if not flow.matches(diagnostic.manifest, diagnostic.digest):
		_drop_restored_episode_level(flow.error if not flow.error.is_empty() else "restored_load_state_changed")
		return false
	return true


func restored_episode_load_receipt() -> Dictionary:
	var flow: RefCounted = _restored_load_flow
	return flow.receipt() if _restored_episode_load_current() and flow != null else {}


func _settle_restored_episode_load(verified_here := false) -> bool:
	var flow: RefCounted = _restored_load_flow
	if flow == null or not running() or (not verified_here and not _restored_episode_load_current()):
		return _fail(_restored_load_error if not _restored_load_error.is_empty() else "restored_load_state_changed")
	if not flow.settle(_connection.transport):
		return _fail(flow.error)
	changed.emit()
	return running()


func _receive_restored_episode_load(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := RestoredLoadWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_restored_load_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var source := restored_reward_context()
	if (
		source.is_empty()
		or message.epoch != source.ending.epoch
		or message.tick != source.ending.tick
		or message.decision != 1
	):
		_fail("restored_load_context_mismatch")
		return
	var prepared_here := _restored_load_flow == null
	if prepared_here:
		if message.kind != "offer" or not _begin_restored_episode_load():
			_fail("restored_load_before_local_preparation")
			return
	var flow: RefCounted = _restored_load_flow
	if (not prepared_here and not _restored_episode_load_current()) or not flow.receive(packet):
		_fail(flow.error if not flow.error.is_empty() else "restored_load_state_changed")
		return
	_settle_restored_episode_load(true)


func adopt_restored_episode() -> bool:
	var receipt := restored_episode_load_receipt()
	if receipt.is_empty() or _restored_pending_level == null:
		return false
	for id in _view_borrows.keys():
		if _view_borrows[id].get_ref() == null:
			_view_borrows.erase(id)
	if not _view_borrows.is_empty():
		return false
	var pending := _restored_pending_level
	var manifest := _restored_pending_manifest.duplicate(true)
	var request: Dictionary = pending.continuation_request()
	var context := _gameplay_context()
	context.epoch = receipt.next_epoch
	var native: Node = pending.get("_preview")
	var runner := Runner.new()
	if not runner.activate_restored_episode(native, request, context.session, context.epoch, context.player):
		return _fail(runner.error)
	var pause := PauseController.new()
	if not pause.configure(context.session, context.epoch, context.player, request.configuration.input_delay):
		return _fail(pause.error)
	var cursor := CampaignCursor.new(pending.get("_data_dir"))
	if not cursor.begin_continuation(request.configuration, request.script, request.entry):
		return _fail(cursor.error)
	if not ClassDB.class_exists("TyrianNetworkEpisodeObserver"):
		return _fail("native_rebuild_required")
	var observer: RefCounted = ClassDB.instantiate("TyrianNetworkEpisodeObserver")
	if not observer.begin_level(native):
		return _fail(observer.get_error())
	if _restored_pending_level != pending or restored_episode_load_receipt() != receipt:
		return false
	if _restored_pending_manifest != manifest:
		return _fail("restored_episode_adoption_source_changed")
	if not pending.consume(manifest):
		return _fail("restored_episode_consume_failed")
	var remote_ready := _restored_pending_view_ready
	var previous := _preparation
	_runner.stop()
	_runner = runner
	_preparation = pending
	_restored_pending_level = null
	_clear_mini_game()
	_active_context = context
	_active_request = request.duplicate(true)
	_episode_history = manifest.history.duplicate(true)
	_episode_observer = observer
	_episode_observer_failure = ""
	_episode_adoption = receipt.duplicate(true)
	_pause = pause
	_campaign_cursor = cursor
	_completion = Completion.new()
	_level_result = LevelResult.new()
	_continuation = Continuation.new()
	_continuation_candidates.clear()
	_view_local = false
	_view_remote = remote_ready
	_awaiting_new_views = true
	_clear_pending_load()
	discard_next_episode_level()
	_clear_stories(false)
	_story_context = request.presentation.duplicate()
	previous.clear()
	changed.emit()
	return running()


func _stage_restored_episode_view_ready(packet: PackedByteArray) -> void:
	var receipt := restored_episode_load_receipt()
	var pending: RefCounted = _restored_pending_level
	if receipt.is_empty() or pending == null:
		_fail("restored_episode_view_before_agreement")
		return
	var context := _gameplay_context()
	var message := Wire.decode(packet, context.session, receipt.next_epoch, 3 - context.player)
	if (
		message.is_empty()
		or message.tick != 0
		or message.sequence != 1
		or message.digest != Next.configuration_digest(pending.configuration())
	):
		_fail("invalid_restored_episode_view_ready")
		return
	_restored_pending_view_ready = true


func restored_episode_adoption_receipt() -> Dictionary:
	return episode_adoption_receipt() if _active_request.get("domain") == "restored_episode_request" else {}


## Scheduling hint only. A current receipt/manifest must still authorize adoption.
func restored_episode_load_complete_hint() -> bool:
	return running() and _restored_load_flow != null and _restored_load_flow.complete()


func _replay_high_score_path() -> String:
	return HighScoreConnection.Scores.SCORES_PATH


func prepare_replay_high_scores() -> bool:
	var inputs := replay_high_score_inputs()
	if inputs.is_empty():
		return false
	var context := _gameplay_context()
	context.epoch = inputs.ending.ending.epoch
	context["tick"] = inputs.ending.ending.tick
	context["decision"] = 1
	if _replay_scores == null:
		_replay_scores = ReplayScoreConnection.new()
	if not _replay_scores.begin_replay(context, replay_high_score_inputs, _replay_high_score_path()):
		return _fail(_replay_scores.error)
	if not _replay_score_early.is_empty():
		if inputs != _replay_score_early_inputs:
			return _fail("replay_high_score_early_source_changed")
		var packets: Array[PackedByteArray] = [_replay_score_early]
		packets.append_array(_replay_score_controls)
		_replay_score_early = PackedByteArray()
		_replay_score_controls.clear()
		_replay_score_early_inputs.clear()
		_replay_score_deadline = 0
		for packet in packets:
			if not _replay_scores.receive_packet(packet):
				return _fail(_replay_scores.error)
	return _settle_replay_high_scores()


func replay_high_scores_for_view() -> Dictionary:
	return _replay_scores.snapshot() if running() and _replay_scores != null else {}


func replay_high_score_checkpoint() -> Dictionary:
	return _replay_scores.checkpoint() if running() and _replay_scores != null else {}


func replay_high_score_action(action: String, serial: int, name := "", cancel := false) -> bool:
	var stage := replay_high_scores_for_view()
	if stage.is_empty() or serial != stage.serial:
		return false
	var flow: RefCounted = _replay_scores.flow
	var now := Time.get_ticks_msec()
	var accepted := false
	match action:
		"ready":
			accepted = flow.ready(serial, now)
		"edit":
			accepted = flow.edit(name)
		"submit":
			accepted = flow.submit(name, cancel, now)
		"advance":
			accepted = flow.advance(serial, now)
		"finish":
			accepted = flow.finish(now)
	if not flow.error.is_empty():
		return _fail(flow.error)
	return _settle_replay_high_scores() if accepted else false


func _settle_replay_high_scores() -> bool:
	if not running() or _replay_scores == null:
		return false
	if not _replay_scores.settle(_connection.transport):
		return _fail(_replay_scores.error)
	changed.emit()
	return running()


func _poll_replay_high_scores() -> void:
	if not running():
		return
	var now := Time.get_ticks_msec()
	if not _replay_score_early.is_empty() and now >= _replay_score_deadline:
		_fail("replay_high_score_early_timeout")
	elif _replay_scores != null and not _replay_scores.flow.poll(now):
		_fail(_replay_scores.flow.error)


func _receive_replay_high_scores(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayScoreWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_high_score_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	if message.epoch != _pause.epoch:
		_fail("replay_high_score_context_mismatch")
		return
	if _replay_scores == null:
		var inputs := replay_high_score_inputs()
		if context.player != 2 or message.serial != 1 or inputs.is_empty():
			_fail("replay_high_score_before_publication")
			return
		if _replay_score_early.is_empty() and message.kind != "open":
			_fail("replay_high_score_open_required")
			return
		if not _replay_score_early.is_empty() and inputs != _replay_score_early_inputs:
			_fail("replay_high_score_early_source_changed")
			return
		var probe := preload("res://scripts/network_mini_game_replay_high_score_flow.gd").new()
		context["tick"] = inputs.ending.ending.tick
		context["decision"] = 1
		var now := Time.get_ticks_msec()
		if not probe.configure_replay(context, inputs, [], now):
			_fail("mismatched_early_replay_high_score")
			return
		if not _replay_score_early.is_empty():
			var retained: Array[PackedByteArray] = [_replay_score_early]
			retained.append_array(_replay_score_controls)
			for previous in retained:
				if not probe.receive(ReplayScoreWire.decode(previous, 1), now):
					_fail("invalid_retained_replay_high_score")
					return
		if not probe.receive(message, now):
			_fail("mismatched_early_replay_high_score")
			return
		if _replay_score_early.is_empty():
			_replay_score_early = packet.duplicate()
			_replay_score_early_inputs = inputs.duplicate(true)
			_replay_score_deadline = now + EpisodeLoadAgreement.TIMEOUT_MS
		elif packet == _replay_score_early or packet in _replay_score_controls:
			return
		elif (
			message.kind not in ["ready", "edit", "finish"]
			or _replay_score_controls.size() >= MAX_EARLY_REPLAY_SCORE_CONTROLS
		):
			_fail("replay_high_score_early_control_limit")
		else:
			_replay_score_controls.append(packet.duplicate())
		return

	if not _replay_scores.receive(message):
		_fail(_replay_scores.error)
		return
	_settle_replay_high_scores()


func replay_post_score_route() -> Dictionary:
	var completion := replay_high_score_checkpoint()
	if completion.is_empty():
		return {}
	return ReplayPostScores.build(replay_high_score_inputs(), completion)


func replay_credits_descriptor() -> Dictionary:
	return replay_post_score_route().get("credits", {}).duplicate(true)


func prepare_replay_credits() -> bool:
	var route := replay_post_score_route()
	if route.is_empty() or not route.credits_required:
		return false
	if _replay_credits != null:
		return route == _replay_credits_route or _fail("replay_credits_source_changed")
	if not _replay_credits_early.is_empty() and route != _replay_credits_early_route:
		return _fail("replay_credits_early_source_changed")
	var context := _gameplay_context()
	context.epoch = route.epoch
	context["tick"] = route.tick
	context["decision"] = 1
	var owner := CreditsConnection.new(ReplayCreditsWire)
	if not owner.begin(context, route.credits):
		return _fail(owner.error)
	_replay_credits = owner
	_replay_credits_route = route.duplicate(true)
	if not _replay_credits_early.is_empty():
		var packet := _replay_credits_early
		_replay_credits_early = PackedByteArray()
		_replay_credits_early_route.clear()
		_replay_credits_deadline = 0
		if not owner.receive(packet):
			return _fail(owner.error)
	return _settle_replay_credits()


func _replay_credits_current() -> bool:
	if not running() or _replay_credits == null:
		return false
	var owner: RefCounted = _replay_credits
	var retained := _replay_credits_route.duplicate(true)
	var current := replay_post_score_route()
	return running() and _replay_credits == owner and not current.is_empty() and current == retained


func replay_credits_committed_page() -> int:
	return _replay_credits.pages.committed_page() if _replay_credits_current() else 0


func replay_credits_receipt() -> Dictionary:
	return _replay_credits.receipt() if _replay_credits_current() else {}


func replay_credits_action(action: String, page: int, digest: String, context := {}) -> bool:
	if not _replay_credits_current():
		return false
	var accepted := false
	match action:
		"ready":
			accepted = _replay_credits.ready(page, digest)
		"advance":
			accepted = _replay_credits.advance(page, digest)
		"finish":
			accepted = _replay_credits.finish(context)
	if not _replay_credits.error.is_empty():
		return _fail(_replay_credits.error)
	return _settle_replay_credits() if accepted else false


func _settle_replay_credits() -> bool:
	if not _replay_credits_current():
		return _fail("replay_credits_source_changed")
	if not _replay_credits.settle(_connection.transport):
		return _fail(_replay_credits.error)
	changed.emit()
	return running()


func _poll_replay_credits() -> void:
	if not running():
		return
	if not _replay_credits_early.is_empty() and Time.get_ticks_msec() >= _replay_credits_deadline:
		_fail("replay_credits_early_timeout")
	elif _replay_credits != null and not _replay_credits.poll():
		_fail(_replay_credits.error)


func _receive_replay_credits(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayCreditsWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_credits_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var route := replay_post_score_route()
	if (
		route.is_empty()
		or not route.credits_required
		or message.epoch != route.epoch
		or message.tick != route.tick
		or (message.sequence >> 16) != 1
	):
		_fail("replay_credits_context_mismatch")
		return
	if _replay_credits == null:
		if message.kind != Wire.Kind.STORY_READY or (message.sequence & 0xffff) != 1:
			_fail("replay_credits_before_preparation")
			return
		var probe := CreditsConnection.new(ReplayCreditsWire)
		context.epoch = route.epoch
		context["tick"] = route.tick
		context["decision"] = 1
		if not probe.begin(context, route.credits) or not probe.receive(packet):
			_fail("mismatched_early_replay_credits")
			return
		if (
			not _replay_credits_early.is_empty()
			and (_replay_credits_early != packet or _replay_credits_early_route != route)
		):
			_fail("conflicting_early_replay_credits")
			return
		if _replay_credits_early.is_empty():
			_replay_credits_early = packet.duplicate()
			_replay_credits_early_route = route.duplicate(true)
			_replay_credits_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
		return
	if not _replay_credits_current() or not _replay_credits.receive(packet):
		_fail("replay_credits_source_changed" if _replay_credits.error.is_empty() else _replay_credits.error)
		return
	_settle_replay_credits()


## Read-only replay reward source; no draw, agreement, mutation or load permission.
func replay_reward_context() -> Dictionary:
	var application := restored_replay_campaign_application()
	if application.is_empty() or _mini_campaign_state != application.state:
		return {}
	var inputs := replay_high_score_inputs()
	var completion := replay_high_score_checkpoint()
	var route := replay_post_score_route()
	if inputs.is_empty() or completion.is_empty() or route.is_empty():
		return {}
	var credits := replay_credits_receipt() if route.credits_required else {}
	var ReplayReward := preload("res://scripts/network_mini_game_replay_reward.gd")
	var source := ReplayReward.context(application, inputs, completion, credits)
	return (
		source if running() and _replay_application == application and _mini_campaign_state == application.state else {}
	)


func _replay_reward_entropy() -> PackedByteArray:
	return Crypto.new().generate_random_bytes(32)


func prepare_replay_episode_reward() -> bool:
	var source := replay_reward_context()
	if source.is_empty():
		return false
	if _replay_reward != null:
		return _settle_replay_reward()
	if not _replay_reward_early.is_empty() and source != _replay_reward_early_source:
		return _fail("replay_reward_early_source_changed")
	var context := _gameplay_context()
	context.epoch = source.original.ending.epoch
	context["tick"] = source.original.ending.tick
	context["decision"] = 1
	var agreement := ReplayRewardAgreement.new()
	if not agreement.begin_replay(context, replay_reward_context):
		return _fail(agreement.error)
	_replay_reward = agreement
	if context.player == 1:
		var roll := -1
		if source.original.ending.script.jump_back_to_episode1:
			roll = Reward.roll_from_bytes(_replay_reward_entropy())
			if roll < 0:
				return _fail("replay_reward_entropy_failed")
		if not agreement.propose(roll):
			return _fail(agreement.error)
	if not _replay_reward_early.is_empty():
		var packet := _replay_reward_early
		_replay_reward_early = PackedByteArray()
		_replay_reward_early_source.clear()
		_replay_reward_deadline = 0
		if not agreement.receive(packet):
			return _fail(agreement.error)
	return _settle_replay_reward()


func replay_episode_reward_result() -> Dictionary:
	var agreement: RefCounted = _replay_reward
	return agreement.result() if running() and agreement != null else {}


func replay_episode_reward_checkpoint() -> Dictionary:
	var agreement: RefCounted = _replay_reward
	return agreement.checkpoint() if running() and agreement != null else {}


func _settle_replay_reward() -> bool:
	var agreement: RefCounted = _replay_reward
	if not running() or agreement == null:
		return false
	if not agreement.settle(_connection.transport):
		return _fail(agreement.error)
	changed.emit()
	return running()


func _poll_replay_reward() -> void:
	if not running():
		return
	if not _replay_reward_early.is_empty() and Time.get_ticks_msec() >= _replay_reward_deadline:
		_fail("replay_reward_early_timeout")
	elif _replay_reward != null and not _replay_reward.poll():
		_fail(_replay_reward.error)


func _receive_replay_reward(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayRewardWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_reward_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var source := replay_reward_context()
	if (
		source.is_empty()
		or message.epoch != source.original.ending.epoch
		or message.tick != source.original.ending.tick
		or message.ending != source.shared.digest
	):
		_fail("replay_reward_prerequisite_missing")
		return
	if _replay_reward == null:
		if message.kind != "offer" or context.player != 2:
			_fail("replay_reward_before_preparation")
			return
		context["tick"] = source.original.ending.tick
		context["decision"] = 1
		var probe := ReplayRewardAgreement.new()
		if not probe.begin_replay(context, replay_reward_context) or not probe.receive(packet):
			_fail("mismatched_early_replay_reward")
			return
		if (
			not _replay_reward_early.is_empty()
			and (_replay_reward_early != packet or _replay_reward_early_source != source)
		):
			_fail("conflicting_early_replay_reward")
			return
		if _replay_reward_early.is_empty():
			_replay_reward_early = packet.duplicate()
			_replay_reward_early_source = source.duplicate(true)
			_replay_reward_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
		return
	var agreement: RefCounted = _replay_reward
	if not agreement.receive(packet):
		_fail(agreement.error)
		return
	_settle_replay_reward()


## Read-only native projection after current local reward agreement; never draws a seed.
func replay_next_episode_plan(seed: String) -> Dictionary:
	var ReplayNext := preload("res://scripts/network_mini_game_replay_next_episode.gd")
	if not ReplayNext.Config.hex_string(seed, 16):
		return {}
	var reward := replay_episode_reward_result()
	var source := replay_reward_context()
	if reward.is_empty() or source.is_empty():
		return {}
	var builder := ReplayNext.new(Game.data_dir)
	var plan: Dictionary = builder.build(source, reward, seed)
	return plan if running() and replay_reward_context() == source and replay_episode_reward_result() == reward else {}


func replay_next_episode_agreement_source() -> Dictionary:
	var value := {
		"source": replay_reward_context(),
		"reward": replay_episode_reward_result(),
		"agreement": replay_episode_reward_checkpoint(),
	}
	return value if running() and ReplayNextAgreement.source_valid(value) else {}


func _replay_episode_seed() -> PackedByteArray:
	return Crypto.new().generate_random_bytes(8)


func prepare_replay_next_episode() -> bool:
	var value := replay_next_episode_agreement_source()
	if value.is_empty():
		return false
	if _replay_next_episode != null:
		return _settle_replay_next_episode()
	if not _replay_next_early.is_empty() and value != _replay_next_early_source:
		return _fail("replay_next_episode_early_source_changed")
	var context: Dictionary = value.agreement.context.duplicate(true)
	var builder := _replay_next_episode_builder()
	var agreement := ReplayNextAgreement.new()
	if not agreement.begin_replay(context, replay_next_episode_agreement_source, builder):
		return _fail(agreement.error)
	_replay_next_episode = agreement
	if context.player == 1:
		var bytes := _replay_episode_seed()
		if bytes.size() != 8:
			return _fail("replay_next_episode_entropy_failed")
		if not agreement.propose(bytes.hex_encode()):
			return _fail(agreement.error)
	if not _replay_next_early.is_empty():
		var packet := _replay_next_early
		_replay_next_early = PackedByteArray()
		_replay_next_early_source.clear()
		_replay_next_deadline = 0
		if not agreement.receive(packet):
			return _fail(agreement.error)
	return _settle_replay_next_episode()


func _replay_next_episode_builder() -> RefCounted:
	return ReplayNextAgreement.ReplayNext.new(Game.data_dir)


func replay_next_episode_result() -> Dictionary:
	var agreement: RefCounted = _replay_next_episode
	return agreement.result() if running() and agreement != null else {}


func replay_next_episode_checkpoint() -> Dictionary:
	var agreement: RefCounted = _replay_next_episode
	return agreement.checkpoint() if running() and agreement != null else {}


func _settle_replay_next_episode() -> bool:
	var agreement: RefCounted = _replay_next_episode
	if not running() or agreement == null:
		return false
	if not agreement.settle(_connection.transport):
		return _fail(agreement.error)
	changed.emit()
	return running()


func _poll_replay_next_episode() -> void:
	if not running():
		return
	if not _replay_next_early.is_empty() and Time.get_ticks_msec() >= _replay_next_deadline:
		_fail("replay_next_episode_early_timeout")
	elif _replay_next_episode != null and not _replay_next_episode.poll():
		_fail(_replay_next_episode.error)


func _receive_replay_next_episode(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayNextWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_next_episode_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var value := replay_next_episode_agreement_source()
	if (
		value.is_empty()
		or message.epoch != value.agreement.context.epoch
		or message.tick != value.agreement.context.tick
		or message.reward != value.reward.digest
	):
		_fail("replay_next_episode_prerequisite_missing")
		return
	if _replay_next_episode == null:
		if message.kind != "offer" or context.player != 2:
			_fail("replay_next_episode_before_preparation")
			return
		if not _replay_next_early.is_empty():
			if _replay_next_early != packet or _replay_next_early_source != value:
				_fail("conflicting_early_replay_next_episode")
			return
		var probe := ReplayNextAgreement.new()
		if (
			not probe.begin_replay(
				value.agreement.context, replay_next_episode_agreement_source, _replay_next_episode_builder()
			)
			or not probe.receive(packet)
		):
			_fail("mismatched_early_replay_next_episode")
			return
		_replay_next_early = packet.duplicate()
		_replay_next_early_source = value.duplicate(true)
		_replay_next_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
		return
	var agreement: RefCounted = _replay_next_episode
	if not agreement.receive(packet):
		_fail(agreement.error)
		return
	_settle_replay_next_episode()


func replay_announcement_source() -> Dictionary:
	var value := {
		"prerequisite": replay_next_episode_agreement_source(),
		"plan": replay_next_episode_result(),
		"agreement": replay_next_episode_checkpoint(),
	}
	return value if running() and ReplayAnnouncement.source_valid(value) else {}


func replay_announcement_descriptor() -> Dictionary:
	var source := replay_announcement_source()
	return Announcement.build(source.plan) if not source.is_empty() else {}


func prepare_replay_announcement() -> bool:
	if _replay_announcement != null:
		return _settle_replay_announcement()
	var source := replay_announcement_source()
	if source.is_empty():
		return false
	if not _replay_announcement_early.is_empty() and _replay_announcement_source != source:
		return _fail("replay_announcement_early_source_changed")
	var owner := ReplayAnnouncement.new()
	if not owner.begin_replay(replay_announcement_source):
		return _fail(owner.error)
	_replay_announcement = owner
	if not _replay_announcement_early.is_empty():
		var packet := _replay_announcement_early
		_replay_announcement_early = PackedByteArray()
		_replay_announcement_source.clear()
		_replay_announcement_deadline = 0
		if not owner.receive(packet):
			return _fail(owner.error)
	return _settle_replay_announcement()


func replay_announcement_for_view() -> Dictionary:
	return _replay_announcement.descriptor() if running() and _replay_announcement != null else {}


func replay_announcement_committed_page() -> int:
	return _replay_announcement.pages.committed_page() if running() and _replay_announcement != null else 0


func replay_announcement_complete() -> bool:
	return running() and _replay_announcement != null and _replay_announcement.complete()


func replay_announcement_receipt() -> Dictionary:
	return _replay_announcement.receipt() if replay_announcement_complete() else {}


func replay_announcement_action(action: String, page: int, digest: String, context := {}) -> bool:
	if not running() or _replay_announcement == null:
		return false
	var owner: RefCounted = _replay_announcement
	var accepted := false
	match action:
		"ready":
			accepted = owner.ready(page, digest)
		"advance":
			accepted = owner.advance(page, digest)
		"finish":
			accepted = owner.finish(context)
	if not owner.error.is_empty():
		return _fail(owner.error)
	return _settle_replay_announcement() if accepted else false


func _settle_replay_announcement() -> bool:
	if not running() or _replay_announcement == null:
		return false
	var owner: RefCounted = _replay_announcement
	if not owner.settle(_connection.transport):
		return _fail(owner.error)
	changed.emit()
	return running()


func _poll_replay_announcement() -> void:
	if not running():
		return
	if not _replay_announcement_early.is_empty() and Time.get_ticks_msec() >= _replay_announcement_deadline:
		_fail("replay_announcement_early_timeout")
	elif _replay_announcement != null and not _replay_announcement.poll():
		_fail(_replay_announcement.error)


func _receive_replay_announcement(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayAnnouncementWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_announcement_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var source := replay_announcement_source()
	if (
		source.is_empty()
		or message.epoch != source.agreement.context.epoch
		or message.tick != source.agreement.context.tick
		or (message.sequence >> 16) != 1
	):
		_fail("replay_announcement_context_mismatch")
		return
	if _replay_announcement == null:
		if message.kind != Wire.Kind.STORY_READY or (message.sequence & 0xffff) != 1:
			_fail("replay_announcement_before_preparation")
			return
		if not _replay_announcement_early.is_empty():
			if _replay_announcement_early != packet or _replay_announcement_source != source:
				_fail("conflicting_early_replay_announcement")
			return
		var probe := ReplayAnnouncement.new()
		if not probe.begin_replay(replay_announcement_source) or not probe.receive(packet):
			_fail("mismatched_early_replay_announcement")
			return
		_replay_announcement_early = packet.duplicate()
		_replay_announcement_source = source.duplicate(true)
		_replay_announcement_deadline = Time.get_ticks_msec() + EpisodeLoadAgreement.TIMEOUT_MS
		return
	var owner: RefCounted = _replay_announcement
	if not owner.receive(packet):
		_fail(owner.error)
		return
	_settle_replay_announcement()


## Read-only initial entry preview; no supplied story receipt or loader authority.
func replay_episode_entry_preview(context: Dictionary = {}, background := "") -> Dictionary:
	var source := replay_announcement_source()
	var announcement := replay_announcement_receipt()
	if source.is_empty() or announcement.is_empty():
		return {}
	var builder: RefCounted = _replay_entry_builder()
	if not builder is ReplayEntryStory.Entry:
		return {}
	var route: Dictionary = builder.derive(source, announcement, {}, context, background)
	return (
		route
		if running() and replay_announcement_source() == source and replay_announcement_receipt() == announcement
		else {}
	)


func _replay_entry_prerequisite() -> Dictionary:
	var source := replay_announcement_source()
	var announcement := replay_announcement_receipt()
	return (
		{"source": source, "announcement": announcement}
		if not source.is_empty() and not announcement.is_empty()
		else {}
	)


func _replay_entry_story_source() -> Dictionary:
	if not running() or _replay_entry_binding.is_empty():
		return {}
	var value := _replay_entry_prerequisite()
	if value.is_empty():
		return {}
	value["context"] = _replay_entry_binding.context.duplicate()
	value["background"] = _replay_entry_binding.background
	return value


func _replay_entry_builder() -> RefCounted:
	return ReplayEntryStory.Entry.new()


func replay_episode_entry() -> Dictionary:
	if not running():
		return {}
	return _replay_entry_story.entry() if _replay_entry_story != null else replay_episode_entry_preview(story_context())


func prepare_replay_entry_story(background: String) -> bool:
	if not running() or not Config.hex_string(background, 64):
		return false
	if _replay_entry_story != null:
		if background != _replay_entry_binding.background:
			return _fail("changed_replay_entry_story_background")
		return _settle_replay_entry_story()
	var value := _replay_entry_prerequisite()
	if value.is_empty():
		return false
	value["context"] = story_context()
	if not _replay_entry_early.is_empty() and _replay_entry_early.source != value:
		return _fail("replay_entry_story_early_source_changed")
	value["background"] = background
	_replay_entry_binding = value.duplicate(true)
	var owner := ReplayEntryStory.new()
	if not owner.begin_replay(_replay_entry_story_source, _replay_entry_builder()):
		return _fail(owner.error)
	_replay_entry_story = owner
	if not _replay_entry_early.is_empty():
		var early := _replay_entry_early.duplicate(true)
		_replay_entry_early.clear()
		if Time.get_ticks_msec() >= early.deadline or not owner.receive(early.packet):
			return _fail("replay_entry_story_early_invalid")
	return _settle_replay_entry_story()


func replay_entry_story_for_view() -> Dictionary:
	return _replay_entry_story.descriptor() if running() and _replay_entry_story != null else {}


func replay_entry_story_committed_page() -> int:
	return _replay_entry_story.pages.committed_page() if running() and _replay_entry_story != null else 0


func replay_entry_story_complete() -> bool:
	return running() and _replay_entry_story != null and _replay_entry_story.complete()


func replay_entry_story_receipt() -> Dictionary:
	return _replay_entry_story.receipt() if replay_entry_story_complete() else {}


func replay_entry_story_action(action: String, page: int, digest: String, context := {}) -> bool:
	if not running() or _replay_entry_story == null:
		return false
	var owner: RefCounted = _replay_entry_story
	var accepted := false
	match action:
		"ready":
			accepted = owner.ready(page, digest)
		"advance":
			accepted = owner.advance(page, digest)
		"finish":
			accepted = owner.finish(context)
	if not owner.error.is_empty():
		return _fail(owner.error)
	return _settle_replay_entry_story() if accepted else false


func _settle_replay_entry_story() -> bool:
	if not running() or _replay_entry_story == null:
		return false
	var owner: RefCounted = _replay_entry_story
	if not owner.settle(_connection.transport):
		return _fail(owner.error)
	changed.emit()
	return running()


func _poll_replay_entry_story() -> void:
	if not running():
		return
	if not _replay_entry_early.is_empty() and Time.get_ticks_msec() >= _replay_entry_early.deadline:
		_fail("replay_entry_story_early_timeout")
	elif _replay_entry_story != null and not _replay_entry_story.poll():
		_fail(_replay_entry_story.error)


func _receive_replay_entry_story(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayEntryStoryWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_entry_story_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var value := _replay_entry_prerequisite()
	if (
		value.is_empty()
		or message.epoch != value.source.agreement.context.epoch
		or message.tick != value.source.agreement.context.tick
		or (message.sequence >> 16) != 1
	):
		_fail("replay_entry_story_context_mismatch")
		return
	if _replay_entry_story == null:
		if message.kind != Wire.Kind.STORY_READY or (message.sequence & 0xffff) != 1:
			_fail("replay_entry_story_before_preparation")
			return
		value["context"] = story_context()
		if not _replay_entry_early.is_empty():
			if _replay_entry_early.packet != packet or _replay_entry_early.source != value:
				_fail("conflicting_early_replay_entry_story")
			return
		var route: Dictionary = _replay_entry_builder().derive(value.source, value.announcement, {}, value.context)
		if route.get("stage") != "story":
			_fail("replay_entry_story_route_missing")
			return
		_replay_entry_early = {
			"packet": packet.duplicate(),
			"source": value.duplicate(true),
			"deadline": Time.get_ticks_msec() + StoryPages.RENDER_TIMEOUT_MS
		}
		return
	var owner: RefCounted = _replay_entry_story
	if not owner.receive(packet):
		_fail(owner.error)
		return
	_settle_replay_entry_story()


func _replay_episode_shop_builder() -> RefCounted:
	var ReplayShop := preload("res://scripts/network_mini_game_replay_episode_shop.gd")
	return ReplayShop.new()


func replay_episode_shop_menu() -> Dictionary:
	var source := replay_announcement_source()
	var announcement := replay_announcement_receipt()
	var route := replay_episode_entry()
	if source.is_empty() or announcement.is_empty() or route.is_empty():
		return {}
	var value: Dictionary = _replay_episode_shop_builder().menu(source, announcement, route)
	return (
		value
		if (
			running()
			and replay_announcement_source() == source
			and replay_announcement_receipt() == announcement
			and replay_episode_entry() == route
		)
		else {}
	)


func replay_episode_shop_preview() -> Dictionary:
	var source := replay_announcement_source()
	var announcement := replay_announcement_receipt()
	var route := replay_episode_entry()
	var menu := replay_episode_shop_menu()
	if menu.is_empty():
		return {}
	var value: Dictionary = _replay_episode_shop_builder().start(source, announcement, route, menu)
	return (
		value
		if (
			running()
			and replay_announcement_source() == source
			and replay_announcement_receipt() == announcement
			and replay_episode_entry() == route
			and replay_episode_shop_menu() == menu
		)
		else {}
	)


func replay_episode_shop_agreement_source() -> Dictionary:
	var source := replay_announcement_source()
	var announcement := replay_announcement_receipt()
	var route := replay_episode_entry()
	return (
		{"source": source, "announcement": announcement, "route": route}
		if running() and not source.is_empty() and not announcement.is_empty() and not route.is_empty()
		else {}
	)


func prepare_replay_episode_shop_start() -> bool:
	if not running():
		return false
	if _replay_episode_shop != null:
		return _settle_replay_episode_shop()
	var source := replay_episode_shop_agreement_source()
	var choice := replay_episode_shop_preview()
	if source.is_empty() or choice.is_empty():
		return false
	if (
		not _replay_episode_shop_early.is_empty()
		and (_replay_episode_shop_early.source != source or _replay_episode_shop_early.candidate != choice)
	):
		return _fail("replay_shop_early_source_changed")
	var owner := ReplayEpisodeShopAgreement.new()
	if not owner.begin_replay(
		source.source.agreement.context, replay_episode_shop_agreement_source, _replay_episode_shop_builder()
	):
		return _fail(owner.error)
	if owner.candidate_digest() != choice.digest or replay_episode_shop_agreement_source() != source:
		return _fail("replay_shop_source_changed")
	_replay_episode_shop = owner
	if not _replay_episode_shop_early.is_empty():
		var early := _replay_episode_shop_early.duplicate(true)
		_replay_episode_shop_early.clear()
		if Time.get_ticks_msec() >= early.deadline or not owner.receive(early.packet):
			return _fail("replay_shop_early_invalid")
	return _settle_replay_episode_shop()


func propose_replay_episode_shop_start() -> bool:
	if not running() or player_for_view() != 1 or not prepare_replay_episode_shop_start():
		return false
	var owner: RefCounted = _replay_episode_shop
	if not owner.propose():
		return _fail(owner.error)
	return _settle_replay_episode_shop()


func replay_episode_shop_start_result() -> Dictionary:
	return _replay_episode_shop.result() if running() and _replay_episode_shop != null else {}


func replay_episode_shop_start_checkpoint() -> Dictionary:
	return _replay_episode_shop.checkpoint() if running() and _replay_episode_shop != null else {}


func _settle_replay_episode_shop() -> bool:
	if not running() or _replay_episode_shop == null:
		return false
	var owner: RefCounted = _replay_episode_shop
	if not owner.settle(_connection.transport):
		return _fail(owner.error)
	changed.emit()
	return running()


func _poll_replay_episode_shop() -> void:
	if not running():
		return
	if not _replay_episode_shop_early.is_empty() and Time.get_ticks_msec() >= _replay_episode_shop_early.deadline:
		_fail("replay_shop_early_timeout")
	elif _replay_episode_shop != null and not _replay_episode_shop.poll():
		_fail(_replay_episode_shop.error)


## Hint only: verified retained offer still requires explicit session preparation.
func replay_episode_shop_start_pending() -> bool:
	return running() and not _replay_episode_shop_early.is_empty()


func _receive_replay_episode_shop(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayEpisodeShopWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_shop_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var source := replay_episode_shop_agreement_source()
	var choice := replay_episode_shop_preview()
	if (
		source.is_empty()
		or choice.is_empty()
		or message.epoch != source.source.agreement.context.epoch
		or message.tick != source.source.agreement.context.tick
		or message.decision != 1
	):
		_fail("replay_shop_prerequisite_missing")
		return
	if _replay_episode_shop == null:
		if context.player != 2 or message.kind != "offer":
			_fail("replay_shop_before_preparation")
			return
		if message.entry != choice.source_entry or message.digest != choice.digest:
			_fail("replay_shop_early_choice_mismatch")
			return
		if not _replay_episode_shop_early.is_empty():
			if (
				_replay_episode_shop_early.packet != packet
				or _replay_episode_shop_early.source != source
				or _replay_episode_shop_early.candidate != choice
			):
				_fail("conflicting_early_replay_shop")
			return
		_replay_episode_shop_early = {
			"packet": packet.duplicate(),
			"source": source.duplicate(true),
			"candidate": choice.duplicate(true),
			"deadline": Time.get_ticks_msec() + ReplayEpisodeShopAgreement.TIMEOUT_MS
		}
		changed.emit()
		return
	var owner: RefCounted = _replay_episode_shop
	if not owner.receive(packet):
		_fail(owner.error)
		return
	_settle_replay_episode_shop()


## Actual ORK1 commitment gates this held preview; no supplied story-finish authority.
func replay_episode_after_shop_preview(context: Dictionary = {}, background := "") -> Dictionary:
	var source := replay_episode_shop_agreement_source()
	var choice := replay_episode_shop_start_result()
	var receipt := replay_episode_shop_start_checkpoint()
	if source.is_empty() or choice.is_empty() or receipt.is_empty():
		return {}
	var ReplayAfter := preload("res://scripts/network_mini_game_replay_episode_after_shop.gd")
	var value: Dictionary = ReplayAfter.new(_replay_episode_shop_builder()).derive(
		source.source, source.announcement, source.route, choice, receipt, {}, context, background
	)
	return (
		value
		if (
			running()
			and replay_episode_shop_agreement_source() == source
			and replay_episode_shop_start_result() == choice
			and replay_episode_shop_start_checkpoint() == receipt
		)
		else {}
	)


func replay_episode_after_shop() -> Dictionary:
	if not running():
		return {}
	return (
		_replay_after_story.destination()
		if _replay_after_story != null
		else replay_episode_after_shop_preview(_restored_post_shop_context(replay_episode_entry()))
	)


func _replay_after_builder() -> RefCounted:
	return ReplayAfterStory.After.new(_replay_episode_shop_builder())


func _replay_after_prerequisite() -> Dictionary:
	var source := replay_episode_shop_agreement_source()
	var choice := replay_episode_shop_start_result()
	var agreement := replay_episode_shop_start_checkpoint()
	return (
		{"source": source, "choice": choice, "agreement": agreement}
		if running() and not source.is_empty() and not choice.is_empty() and not agreement.is_empty()
		else {}
	)


func _replay_after_story_source() -> Dictionary:
	if not running() or _replay_after_binding.is_empty():
		return {}
	var value := _replay_after_prerequisite()
	if value.is_empty():
		return {}
	value["context"] = _replay_after_binding.context.duplicate()
	value["background"] = _replay_after_binding.background
	return value


func prepare_replay_after_shop_story(background: String) -> bool:
	if not running() or not Config.hex_string(background, 64):
		return false
	if _replay_after_story != null:
		if background != _replay_after_binding.background:
			return _fail("changed_replay_after_story_background")
		return _settle_replay_after_shop_story()
	var value := _replay_after_prerequisite()
	if value.is_empty():
		return false
	value["context"] = _restored_post_shop_context(value.source.route)
	if not _replay_after_early.is_empty() and _replay_after_early.source != value:
		return _fail("replay_after_shop_story_early_source_changed")
	value["background"] = background
	_replay_after_binding = value.duplicate(true)
	var owner := ReplayAfterStory.new()
	if not owner.begin_replay(_replay_after_story_source, _replay_after_builder()):
		return _fail(owner.error)
	_replay_after_story = owner
	if not _replay_after_early.is_empty():
		var early := _replay_after_early.duplicate(true)
		_replay_after_early.clear()
		if Time.get_ticks_msec() >= early.deadline or not owner.receive(early.packet):
			return _fail("replay_after_shop_story_early_invalid")
	return _settle_replay_after_shop_story()


func replay_after_shop_story_for_view() -> Dictionary:
	return _replay_after_story.descriptor() if running() and _replay_after_story != null else {}


func replay_after_shop_story_committed_page() -> int:
	return _replay_after_story.pages.committed_page() if running() and _replay_after_story != null else 0


func replay_after_shop_story_complete() -> bool:
	return running() and _replay_after_story != null and _replay_after_story.complete()


func replay_after_shop_story_receipt() -> Dictionary:
	return _replay_after_story.receipt() if replay_after_shop_story_complete() else {}


func replay_after_shop_story_action(action: String, page: int, digest: String, context := {}) -> bool:
	if not running() or _replay_after_story == null:
		return false
	var owner: RefCounted = _replay_after_story
	var accepted := false
	match action:
		"ready":
			accepted = owner.ready(page, digest)
		"advance":
			accepted = owner.advance(page, digest)
		"finish":
			accepted = owner.finish(context)
	if not owner.error.is_empty():
		return _fail(owner.error)
	return _settle_replay_after_shop_story() if accepted else false


func _settle_replay_after_shop_story() -> bool:
	if not running() or _replay_after_story == null:
		return false
	var owner: RefCounted = _replay_after_story
	if not owner.settle(_connection.transport):
		return _fail(owner.error)
	changed.emit()
	return running()


func _poll_replay_after_shop_story() -> void:
	if not running():
		return
	if not _replay_after_early.is_empty() and Time.get_ticks_msec() >= _replay_after_early.deadline:
		_fail("replay_after_shop_story_early_timeout")
	elif _replay_after_story != null and not _replay_after_story.poll():
		_fail(_replay_after_story.error)


func _receive_replay_after_shop_story(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayAfterStoryWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_after_story_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var value := _replay_after_prerequisite()
	if (
		value.is_empty()
		or message.epoch != value.source.source.agreement.context.epoch
		or message.tick != value.source.source.agreement.context.tick
		or (message.sequence >> 16) != 1
	):
		_fail("replay_after_shop_story_context_mismatch")
		return
	if _replay_after_story == null:
		if message.kind != Wire.Kind.STORY_READY or (message.sequence & 0xffff) != 1:
			_fail("replay_after_shop_story_before_preparation")
			return
		value["context"] = _restored_post_shop_context(value.source.route)
		if not _replay_after_early.is_empty():
			if Time.get_ticks_msec() >= _replay_after_early.deadline:
				_fail("replay_after_shop_story_early_timeout")
				return
			if _replay_after_early.packet != packet or _replay_after_early.source != value:
				_fail("conflicting_early_replay_after_story")
			return
		var route: Dictionary = _replay_after_builder().derive(
			value.source.source,
			value.source.announcement,
			value.source.route,
			value.choice,
			value.agreement,
			{},
			value.context
		)
		if route.get("stage") != "story":
			_fail("replay_after_shop_story_route_missing")
			return
		var verified := _replay_after_prerequisite()
		verified["context"] = _restored_post_shop_context(verified.get("source", {}).get("route", {}))
		if verified != value:
			_fail("replay_after_shop_story_early_source_changed")
			return
		_replay_after_early = {
			"packet": packet.duplicate(),
			"source": value.duplicate(true),
			"deadline": Time.get_ticks_msec() + StoryPages.RENDER_TIMEOUT_MS
		}
		return
	var owner: RefCounted = _replay_after_story
	if not owner.receive(packet):
		_fail(owner.error)
		return
	_settle_replay_after_shop_story()


func _replay_episode_load_builder() -> RefCounted:
	var ReplayEpisodeIntent := preload("res://scripts/network_mini_game_replay_episode_load.gd")
	return ReplayEpisodeIntent.new()


## Read-only intent; only current owned receipts may become a replay load manifest.
func replay_episode_load_manifest() -> Dictionary:
	return replay_episode_load_snapshot().get("manifest", {})


## Fresh verified local evidence only; no wire, view or adoption authority.
func replay_episode_load_snapshot() -> Dictionary:
	if not running() or _preparation == null:
		return {}
	var preparation: RefCounted = _preparation
	if not preparation.verify_current():
		return {}
	var source := replay_announcement_source()
	var announcement := replay_announcement_receipt()
	var entry := replay_episode_entry()
	if source.is_empty() or announcement.is_empty() or entry.is_empty():
		return {}
	var choice := {}
	var agreement := {}
	var after := {}
	var menu := {}
	if entry.get("stage") == "shop":
		choice = replay_episode_shop_start_result()
		agreement = replay_episode_shop_start_checkpoint()
		after = replay_episode_after_shop()
		menu = replay_episode_shop_menu()
	var context := story_context()
	var anchor := {
		"identity": preparation.identity(), "configuration": RestoredLoadSettings.digest(preparation.configuration())
	}
	var value: Dictionary = _replay_episode_load_builder().build(
		source, announcement, entry, choice, agreement, after, anchor, context
	)
	if (
		not running()
		or _preparation != preparation
		or not preparation.verify_current()
		or preparation.identity() != anchor.identity
		or RestoredLoadSettings.digest(preparation.configuration()) != anchor.configuration
		or replay_announcement_source() != source
		or replay_announcement_receipt() != announcement
		or replay_episode_entry() != entry
		or story_context() != context
	):
		return {}
	if (
		entry.stage == "shop"
		and (
			replay_episode_shop_start_result() != choice
			or replay_episode_shop_start_checkpoint() != agreement
			or replay_episode_after_shop() != after
			or replay_episode_shop_menu() != menu
		)
	):
		return {}
	if value.is_empty():
		return {}
	return {
		"manifest": value,
		"source": source,
		"announcement": announcement,
		"entry": entry,
		"choice": choice,
		"agreement": agreement,
		"after": after,
		"menu": menu
	}


func prepare_replay_episode_level() -> bool:
	return not _prepare_replay_episode_level_snapshot().is_empty()


## A verified snapshot reused only by the same synchronous prepare/offer call.
func _prepare_replay_episode_level_snapshot() -> Dictionary:
	var manifest := replay_episode_load_manifest()
	if manifest.is_empty():
		_drop_replay_episode_level("replay_episode_manifest_unavailable")
		return {}
	if _replay_episode_pending_level != null:
		return _replay_episode_pending_diagnostic(manifest)
	var source: RefCounted = _preparation
	var pending := ReplayEpisodePreparation.new()
	if not pending.prepare(source, manifest):
		var reason: String = pending.error
		pending.clear()
		_drop_replay_episode_level(reason if not reason.is_empty() else "replay_episode_target_preparation_failed")
		return {}
	if _preparation != source or replay_episode_load_manifest() != manifest:
		pending.clear()
		_drop_replay_episode_level("replay_episode_preparation_source_changed")
		return {}
	_replay_episode_pending_level = pending
	_replay_episode_pending_manifest = manifest.duplicate(true)
	_replay_episode_load_error = ""
	return _replay_episode_pending_diagnostic(manifest)


func replay_episode_level_diagnostic() -> Dictionary:
	if _replay_episode_pending_level == null:
		return {}
	return _replay_episode_pending_diagnostic(replay_episode_load_manifest())


## Only the current synchronous caller may supply its freshly validated manifest.
func _replay_episode_pending_diagnostic(manifest: Dictionary) -> Dictionary:
	var pending: RefCounted = _replay_episode_pending_level
	if pending == null:
		return {}
	if (
		not running()
		or _replay_episode_pending_level != pending
		or pending.get("_source") != _preparation
		or manifest.is_empty()
		or manifest != _replay_episode_pending_manifest
	):
		_drop_replay_episode_level("replay_episode_preparation_source_changed")
		return {}
	var diagnostic: Dictionary = pending.diagnostic()
	if diagnostic.is_empty():
		_drop_replay_episode_level(pending.error)
	return diagnostic


func replay_episode_level_error() -> String:
	return _replay_episode_load_error


func discard_replay_episode_level() -> void:
	_drop_replay_episode_level("")


func _drop_replay_episode_level(reason: String) -> void:
	_replay_episode_view_load = null
	_replay_episode_view_early.clear()
	_replay_episode_pending_view_ready = false
	_replay_episode_load_flow = null
	if _replay_episode_pending_level != null:
		_replay_episode_pending_level.clear()
	_replay_episode_pending_level = null
	_replay_episode_pending_manifest.clear()
	_replay_episode_load_error = reason


func _begin_replay_episode_load() -> bool:
	if _replay_episode_load_flow != null:
		return _replay_episode_load_current()
	var diagnostic := (
		replay_episode_level_diagnostic()
		if _replay_episode_pending_level != null
		else _prepare_replay_episode_level_snapshot()
	)
	var source := replay_announcement_source()
	if diagnostic.is_empty() or source.is_empty():
		return false
	var context := _gameplay_context()
	context.epoch = source.agreement.context.epoch
	context["tick"] = source.agreement.context.tick
	context["decision"] = 1
	var flow := ReplayEpisodeLoadAgreement.new()
	if not flow.begin(context, diagnostic.manifest, diagnostic.digest):
		return _fail(flow.error)
	_replay_episode_load_flow = flow
	return true


func offer_replay_episode_load() -> bool:
	if player_for_view() != 1 or not _begin_replay_episode_load():
		return false
	if not _replay_episode_load_flow.offer():
		return _fail(_replay_episode_load_flow.error)
	return _settle_replay_episode_load(true)


func _replay_episode_load_current() -> bool:
	var flow: RefCounted = _replay_episode_load_flow
	if not running() or flow == null:
		return false
	var diagnostic := replay_episode_level_diagnostic()
	if diagnostic.is_empty() or _replay_episode_load_flow != flow:
		return false
	if not flow.matches(diagnostic.manifest, diagnostic.digest):
		_drop_replay_episode_level(flow.error if not flow.error.is_empty() else "replay_episode_load_state_changed")
		return false
	return true


func replay_episode_load_receipt() -> Dictionary:
	var flow: RefCounted = _replay_episode_load_flow
	return flow.receipt() if _replay_episode_load_current() and flow != null else {}


func _settle_replay_episode_load(verified_here := false) -> bool:
	var flow: RefCounted = _replay_episode_load_flow
	if flow == null or not running() or (not verified_here and not _replay_episode_load_current()):
		return _fail(
			(
				_replay_episode_load_error
				if not _replay_episode_load_error.is_empty()
				else "replay_episode_load_state_changed"
			)
		)
	if not flow.settle(_connection.transport):
		return _fail(flow.error)
	changed.emit()
	return running()


func _receive_replay_episode_load(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayEpisodeLoadWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_episode_load_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var source := replay_announcement_source()
	if (
		source.is_empty()
		or message.epoch != source.agreement.context.epoch
		or message.tick != source.agreement.context.tick
		or message.decision != 1
	):
		_fail("replay_episode_load_context_mismatch")
		return
	var prepared_here := _replay_episode_load_flow == null
	if prepared_here:
		if message.kind != "offer" or _replay_episode_pending_level == null or not _begin_replay_episode_load():
			_fail("replay_episode_load_before_local_preparation")
			return
	var flow: RefCounted = _replay_episode_load_flow
	if (not prepared_here and not _replay_episode_load_current()) or not flow.receive(packet):
		_fail(flow.error if not flow.error.is_empty() else "replay_episode_load_state_changed")
		return
	_settle_replay_episode_load(true)


func adopt_replay_episode() -> bool:
	var receipt := replay_episode_load_receipt()
	if receipt.is_empty() or _replay_episode_pending_level == null:
		return false
	for id in _view_borrows.keys():
		if _view_borrows[id].get_ref() == null:
			_view_borrows.erase(id)
	if not _view_borrows.is_empty():
		return false
	var pending := _replay_episode_pending_level
	var manifest := _replay_episode_pending_manifest.duplicate(true)
	var request: Dictionary = pending.continuation_request()
	var context := _gameplay_context()
	context.epoch = receipt.next_epoch
	var native: Node = pending.get("_preview")
	var runner := Runner.new()
	if not runner.activate_replay_episode(native, request, context.session, context.epoch, context.player):
		return _fail(runner.error)
	var pause := PauseController.new()
	if not pause.configure(context.session, context.epoch, context.player, request.configuration.input_delay):
		return _fail(pause.error)
	var cursor := CampaignCursor.new(pending.get("_data_dir"))
	if not cursor.begin_continuation(request.configuration, request.script, request.entry):
		return _fail(cursor.error)
	if not ClassDB.class_exists("TyrianNetworkEpisodeObserver"):
		return _fail("native_rebuild_required")
	var observer: RefCounted = ClassDB.instantiate("TyrianNetworkEpisodeObserver")
	if not observer.begin_level(native):
		return _fail(observer.get_error())
	if _replay_episode_pending_level != pending or replay_episode_load_receipt() != receipt:
		return false
	if _replay_episode_pending_manifest != manifest:
		return _fail("replay_episode_adoption_source_changed")
	if not pending.consume(manifest):
		return _fail("replay_episode_consume_failed")
	var remote_ready := _replay_episode_pending_view_ready
	var previous := _preparation
	_runner.stop()
	_runner = runner
	_preparation = pending
	_replay_episode_pending_level = null
	_clear_mini_game()
	_active_context = context
	_active_request = request.duplicate(true)
	_episode_history = manifest.history.duplicate(true)
	_episode_observer = observer
	_episode_observer_failure = ""
	_episode_adoption = receipt.duplicate(true)
	_pause = pause
	_campaign_cursor = cursor
	_completion = Completion.new()
	_level_result = LevelResult.new()
	_continuation = Continuation.new()
	_continuation_candidates.clear()
	_view_local = false
	_view_remote = remote_ready
	_awaiting_new_views = true
	_clear_pending_load()
	discard_next_episode_level()
	_clear_stories(false)
	_story_context = request.presentation.duplicate()
	previous.clear()
	changed.emit()
	return running()


func _stage_replay_episode_view_ready(packet: PackedByteArray) -> void:
	var receipt := replay_episode_load_receipt()
	var pending: RefCounted = _replay_episode_pending_level
	if receipt.is_empty() or pending == null:
		_fail("replay_episode_view_before_agreement")
		return
	var context := _gameplay_context()
	var message := Wire.decode(packet, context.session, receipt.next_epoch, 3 - context.player)
	if (
		message.is_empty()
		or message.tick != 0
		or message.sequence != 1
		or message.digest != Next.configuration_digest(pending.configuration())
	):
		_fail("invalid_replay_episode_view_ready")
		return
	_replay_episode_pending_view_ready = true


func replay_episode_adoption_receipt() -> Dictionary:
	return episode_adoption_receipt() if _active_request.get("domain") == "replay_episode_request" else {}


## Scheduling hint only. A current receipt/manifest must still authorize adoption.
func replay_episode_load_complete_hint() -> bool:
	return running() and _replay_episode_load_flow != null and _replay_episode_load_flow.complete()


func _replay_episode_view_context() -> Dictionary:
	var source := replay_announcement_source()
	if not running() or source.is_empty():
		return {}
	var context := _gameplay_context()
	context.epoch = source.agreement.context.epoch
	context["tick"] = source.agreement.context.tick
	context["decision"] = 1
	return context


## Explicit session authority is required by the caller before native preparation.
func prepare_replay_episode_view_load() -> bool:
	if _replay_episode_view_load != null:
		return _replay_episode_view_load_current()
	var diagnostic := _prepare_replay_episode_level_snapshot()
	if diagnostic.is_empty():
		return false
	var owner := ReplayEpisodeViewLoad.new()
	if not owner.begin(_replay_episode_view_context(), diagnostic.manifest, diagnostic.digest):
		return _fail(owner.error)
	if not _replay_episode_view_early.is_empty():
		var early := _replay_episode_view_early.duplicate(true)
		_replay_episode_view_early.clear()
		if (
			Time.get_ticks_msec() >= early.deadline
			or early.manifest != diagnostic.manifest
			or not owner.receive(early.packet)
		):
			return _fail("replay_view_load_early_invalid")
	_replay_episode_view_load = owner
	return true


func _replay_episode_view_load_current() -> bool:
	var owner: RefCounted = _replay_episode_view_load
	if not running() or owner == null:
		return false
	var diagnostic := replay_episode_level_diagnostic()
	if diagnostic.is_empty() or _replay_episode_view_load != owner:
		return false
	if not owner.matches(_replay_episode_view_context(), diagnostic.manifest, diagnostic.digest):
		return _fail(owner.error if not owner.error.is_empty() else "replay_view_load_source_changed")
	return true


func announce_replay_episode_view_load() -> bool:
	if not _replay_episode_view_load_current():
		return false
	return _replay_episode_view_load.announce(_connection.transport) or _fail(_replay_episode_view_load.error)


## Scheduling only. Final handoff requires the fully checked readiness API.
func replay_episode_view_load_ready_hint() -> bool:
	return running() and _replay_episode_view_load != null and _replay_episode_view_load.complete()


func replay_episode_view_load_ready() -> bool:
	return _replay_episode_view_load_current() and _replay_episode_view_load.complete()


func _receive_replay_episode_view_load(packet: PackedByteArray) -> void:
	var context := _gameplay_context()
	var message := ReplayEpisodeViewWire.decode(packet, 3 - context.player)
	if message.is_empty():
		_fail("invalid_replay_view_load_packet")
		return
	if message.session != context.session or message.epoch < _pause.epoch:
		return
	var expected := _replay_episode_view_context()
	for field in ["session", "epoch", "tick", "decision"]:
		if message.get(field) != expected.get(field):
			_fail("replay_view_load_context_mismatch")
			return
	if _replay_episode_view_load != null:
		if not _replay_episode_view_load_current() or not _replay_episode_view_load.receive(packet):
			if running():
				_fail("replay_view_load_state_mismatch")
			return
	else:
		var manifest := replay_episode_load_manifest()
		if manifest.is_empty() or manifest.digest != message.manifest:
			_fail("replay_view_load_prerequisite_missing")
			return
		if not _replay_episode_view_early.is_empty():
			if (
				Time.get_ticks_msec() >= _replay_episode_view_early.deadline
				or _replay_episode_view_early.packet != packet
			):
				_fail("replay_view_load_early_conflict")
			return
		_replay_episode_view_early = {
			"manifest": manifest.digest,
			"packet": packet.duplicate(),
			"deadline": Time.get_ticks_msec() + ReplayEpisodeViewLoad.TIMEOUT_MS
		}
	changed.emit()


func _poll_replay_episode_view_load() -> void:
	if not running():
		return
	if not _replay_episode_view_early.is_empty() and Time.get_ticks_msec() >= _replay_episode_view_early.deadline:
		_fail("replay_view_load_early_timeout")
	elif _replay_episode_view_load != null and not _replay_episode_view_load.poll():
		_fail(_replay_episode_view_load.error)


func set_loading_grace(enabled: bool) -> bool:
	return running() and _connection.transport.set_loading_grace(enabled)

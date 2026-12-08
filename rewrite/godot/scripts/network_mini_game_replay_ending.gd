## Current replay ending ledger; original presentation, no effect/application authority.
extends RefCounted

const Route := preload("res://scripts/network_mini_game_replay_route.gd")
const Ending := preload("res://scripts/network_episode_end.gd")
const Entry := preload("res://scripts/network_episode_entry.gd")
const Original := preload("res://scripts/network_mini_game_ending.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _route: Route
var _start_provider: Callable
var _source := {}
var _start := {}
var _plan := {}
var _generation := 0


func capture(route: Route, start_provider := Callable()) -> bool:
	if not error.is_empty() or route == null:
		return false
	var generation := _generation
	var source := route.descriptor()
	if source.is_empty() or generation != _generation:
		return false
	var start: Dictionary = start_provider.call() if start_provider.is_valid() else {}
	if generation != _generation:
		return false
	var script: Dictionary = source.script
	if source.kind == "shop":
		if not _valid_start(start, source):
			return false
		script = source.start.script
	elif source.kind != "episode_end" or not start.is_empty():
		return false
	var state: Dictionary = source.state
	if (
		not Ending._script_valid(script, state.settings.episode)
		or script.get("autosave", false)
		or not Entry._music_accounted(script)
	):
		return false
	var wrap: bool = script.jump_back_to_episode1
	var plan := {
		"domain": "restored_replay_ending",
		"format_version": 1,
		"source_application": source.application,
		"source_route": source.digest,
		"source_campaign": state.digest,
		"source_restore": state.route,
		"source_choice": start.get("digest", ""),
		"checkpoint": state.checkpoint,
		"terminal": state.terminal,
		"session": source.session,
		"epoch": source.epoch,
		"tick": source.tick,
		"episode": state.settings.episode,
		"settings": state.settings.duplicate(true),
		"script": script.duplicate(true),
		"cash": state.cash.duplicate(),
		"carry": state.carry.duplicate(),
		"history": state.history.duplicate(true),
		"effects":
		{
			"applied": false,
			"completed_names": true,
			"episode_achievement": true,
			"high_score_check": state.settings.episode == state.history.initial_episode and not state.history.repeated,
			"set_repeated": wrap,
			"super_carrot_random_choice_required": wrap,
			"next_episode": script.next_episode,
			"next_section": 1
		}
	}
	plan["digest"] = Data.digest(plan)
	var current := route.descriptor()
	var current_start: Dictionary = start_provider.call() if start_provider.is_valid() else {}
	if generation != _generation or source != current or start != current_start:
		return false
	if not _plan.is_empty() and (_source != source or _start != start or _plan != plan):
		return _fail("conflicting_replay_ending")
	_route = route
	_start_provider = start_provider
	_source = source.duplicate(true)
	_start = start.duplicate(true)
	_plan = plan
	return true


func descriptor() -> Dictionary:
	if not error.is_empty() or _route == null or _plan.is_empty():
		return {}
	var generation := _generation
	var source := _source.duplicate(true)
	var start := _start.duplicate(true)
	var route := _route.descriptor()
	if generation != _generation:
		return {}
	var current: Dictionary = _start_provider.call() if _start_provider.is_valid() else {}
	if generation != _generation:
		return {}
	if route != source or current != start:
		_fail("replay_ending_source_changed")
		return {}
	return _plan.duplicate(true)


## Owned snapshot for an already validated presentation entry, never effect authority.
func current_descriptor_hint() -> Dictionary:
	return _plan.duplicate(true) if error.is_empty() and _route != null else {}


func presentation(context: Dictionary, background: String) -> Dictionary:
	var plan := descriptor()
	if plan.is_empty():
		return {}
	return Data.prepare(Original.presentation(plan), plan.digest, context, background)


func clear() -> void:
	_generation += 1
	_route = null
	_start_provider = Callable()
	_source.clear()
	_start.clear()
	_plan.clear()


func _fail(reason: String) -> bool:
	error = reason
	clear()
	return false


static func _valid_start(start: Dictionary, route: Dictionary) -> bool:
	if (
		start.size() != 5
		or start.get("domain") != "restored_replay_shop_checkpoint"
		or not Original._sealed(start)
		or start.get("held") != true
		or start.get("route") != route
		or not start.get("agreement") is Dictionary
	):
		return false
	var receipt: Dictionary = start.agreement
	var proposal := {"domain": "restored_replay_shop_proposal", "route": route}
	proposal["digest"] = Data.digest(proposal)
	return (
		receipt.size() == 13
		and Original._sealed(receipt)
		and receipt.get("held") == true
		and receipt.get("domain") == "restored_replay_shop_agreement"
		and receipt.get("decision") == 1
		and receipt.get("application") == route.application
		and receipt.get("route") == route.digest
		and receipt.get("menu") == route.menu.digest
		and receipt.get("choice") == route.start.digest
		and receipt.get("manifest") == proposal.digest
		and receipt.get("diagnostic") == route.menu.digest
		and receipt.get("session") == route.session
		and receipt.get("epoch") == route.epoch
		and receipt.get("tick") == route.tick
	)

## Held replay return destination. No peer Start, scene, load or effect authority.
extends RefCounted

const Campaign := preload("res://scripts/network_mini_game_replay_campaign.gd")
const ReturnOwner := preload("res://scripts/network_mini_game_replay_return.gd")
const Shop := preload("res://scripts/network_mini_game_shop.gd")
const Ending := preload("res://scripts/network_episode_end.gd")
const Entry := preload("res://scripts/network_episode_entry.gd")
const Data := preload("res://scripts/network_story_script.gd")
var error := ""
var _shop: RefCounted
var _provider: Callable
var _application := {}
var _descriptor := {}
var _generation := 0


func _init(data_dir: String) -> void:
	_shop = Shop.new(data_dir)


func capture(provider: Callable) -> bool:
	if not error.is_empty() or not provider.is_valid():
		return false
	var generation := _generation
	var application: Dictionary = provider.call()
	if generation != _generation or not _valid_application(application):
		return false
	var state: Dictionary = application.state
	var kind: String = state.script.get("stop", "")
	var menu := {}
	var start := {}
	if kind == "shop":
		menu = Shop.menu(state)
		start = _shop.start(state, menu)
		if menu.is_empty() or start.is_empty():
			return false
	elif kind == "episode_end":
		if (
			not Ending._script_valid(state.script, state.settings.episode)
			or state.script.get("autosave", false)
			or not Entry._music_accounted(state.script)
		):
			return false
	else:
		return false
	var flight: Dictionary = application.screens.terminal.flight
	var descriptor := {
		"domain": "restored_replay_route",
		"application": application.digest,
		"session": flight.session,
		"epoch": flight.epoch,
		"tick": application.screens.terminal.route.terminal.tick,
		"kind": kind,
		"state": state.duplicate(true),
		"script": state.script.duplicate(true),
		"menu": menu,
		"start": start,
		"held": true
	}
	descriptor["digest"] = Data.digest(descriptor)
	var current: Dictionary = provider.call()
	if generation != _generation or current != application:
		return false
	if not _descriptor.is_empty() and (_application != application or _descriptor != descriptor):
		return _fail("conflicting_replay_route")
	_provider = provider
	_application = application.duplicate(true)
	_descriptor = descriptor
	return true


func descriptor() -> Dictionary:
	if not error.is_empty() or _descriptor.is_empty() or not _provider.is_valid():
		return {}
	var generation := _generation
	var expected := _application.duplicate(true)
	var current: Dictionary = _provider.call()
	if generation != _generation:
		return {}
	if current != expected:
		_fail("replay_route_application_changed")
		return {}
	return _descriptor.duplicate(true)


func clear() -> void:
	_generation += 1
	_provider = Callable()
	_application.clear()
	_descriptor.clear()


func _fail(reason: String) -> bool:
	error = reason
	clear()
	return false


static func _valid_application(application: Dictionary) -> bool:
	if (
		application.size() != 7
		or application.get("domain") != "restored_replay_campaign_application"
		or application.get("applied") != true
		or not ReturnOwner._sealed(application)
	):
		return false
	for field in ["screens", "retained", "preparation", "state"]:
		if not application.get(field) is Dictionary:
			return false
	var state := Campaign.build(application.screens, application.retained)
	return not state.is_empty() and application.state == state

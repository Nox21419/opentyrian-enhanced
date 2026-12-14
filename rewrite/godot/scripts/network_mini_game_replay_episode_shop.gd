## Native-validated shared replay shop data; no writer, scene or load authority.
extends RefCounted

const Entry := preload("res://scripts/network_mini_game_replay_episode_entry.gd")
const Original := preload("res://scripts/network_mini_game_episode_shop.gd")
const Data := preload("res://scripts/network_story_script.gd")
var _entry: RefCounted
var _original: RefCounted


func _init(campaign: RefCounted = null) -> void:
	_entry = Entry.new(campaign)
	_original = Original.new(Game.data_dir, campaign)


func _shared_entry(route: Dictionary) -> Dictionary:
	var shared := route.duplicate(true)
	for field in ["digest", "reward_source", "next_agreement"]:
		shared.erase(field)
	shared["digest"] = Data.digest(shared)
	return shared


func menu(source: Dictionary, announcement: Dictionary, route: Dictionary) -> Dictionary:
	var story: Dictionary = route.get("story", {})
	if (
		not _entry.valid(
			route,
			source,
			announcement,
			route.get("story_receipt", {}),
			story.get("context", {}),
			story.get("background", "")
		)
		or route.get("stage") != "shop"
	):
		return {}
	var value := Original._menu_data(
		source.plan,
		_shared_entry(route),
		source.prerequisite.reward,
		source.prerequisite.source.shared.digest,
		"replay_episode_shop"
	)
	return _seal_lineage(value, source.plan)


func start(source: Dictionary, announcement: Dictionary, route: Dictionary, owned_menu: Dictionary) -> Dictionary:
	var expected := menu(source, announcement, route)
	if expected.is_empty() or expected != owned_menu:
		return {}
	return _start(source, route, expected)


# Derive both outputs from one freshly validated entry. Never reuse a caller's menu.
func project_start(source: Dictionary, announcement: Dictionary, route: Dictionary) -> Dictionary:
	var expected := menu(source, announcement, route)
	if expected.is_empty():
		return {}
	var choice := _start(source, route, expected)
	return {"menu": expected, "choice": choice} if not choice.is_empty() else {}


func _start(source: Dictionary, route: Dictionary, expected: Dictionary) -> Dictionary:
	var value: Dictionary = _original._start_data(
		source.plan,
		_shared_entry(route),
		expected,
		source.prerequisite.reward,
		source.prerequisite.source.shared.digest,
		"replay_episode_shop_start"
	)
	return _seal_lineage(value, source.plan)


func _seal_lineage(value: Dictionary, plan: Dictionary) -> Dictionary:
	if value.is_empty():
		return {}
	value.erase("digest")
	for field in ["source_application", "effect_inputs", "campaign_checkpoint"]:
		value[field] = plan[field]
	value["digest"] = Data.digest(value)
	return value

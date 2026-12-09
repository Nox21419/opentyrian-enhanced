## Receipt-gated held replay destination, without loader or scene authority.
extends RefCounted

const Evidence := preload("res://scripts/network_mini_game_replay_announcement_connection.gd")
const HeldEntry := preload("res://scripts/network_mini_game_episode_entry.gd")
var _projection: RefCounted


func _init(campaign: RefCounted = null) -> void:
	_projection = Evidence.NextAgreement.ReplayNext.new(Game.data_dir, campaign)


func derive(
	source: Dictionary, announcement: Dictionary, story_receipt := {}, context := {}, background := ""
) -> Dictionary:
	if not Evidence.source_valid(source, _projection):
		return {}
	var plan: Dictionary = source.plan
	var route := HeldEntry._derive(
		plan, announcement, story_receipt, context, background, "replay_next_episode", "replay_episode_entry"
	)
	if route.is_empty():
		return {}
	route.erase("digest")
	route["reward_source"] = source.prerequisite.source.digest
	route["next_agreement"] = source.agreement.digest
	route["source_application"] = plan.source_application
	route["effect_inputs"] = plan.effect_inputs
	route["campaign_checkpoint"] = plan.campaign_checkpoint
	route["digest"] = Evidence.Data.digest(route)
	return route


func valid(
	route: Dictionary,
	source: Dictionary,
	announcement: Dictionary,
	story_receipt := {},
	context := {},
	background := ""
) -> bool:
	var expected := derive(source, announcement, story_receipt, context, background)
	return not expected.is_empty() and route == expected

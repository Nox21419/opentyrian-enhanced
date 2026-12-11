## Detached held post-Start route. Caller owns actual committed transport receipts.
extends RefCounted

const Shop := preload("res://scripts/network_mini_game_replay_episode_shop.gd")
const Original := preload("res://scripts/network_mini_game_episode_after_shop.gd")
const Data := preload("res://scripts/network_story_script.gd")
var _shop: RefCounted


func _init(builder: RefCounted) -> void:
	_shop = builder if builder is Shop else null


func derive(
	source: Dictionary,
	announcement: Dictionary,
	entry: Dictionary,
	choice: Dictionary,
	agreement: Dictionary,
	receipt: Dictionary = {},
	context: Dictionary = {},
	background := ""
) -> Dictionary:
	if _shop == null or source.is_empty() or choice.is_empty() or agreement.is_empty():
		return {}
	var menu: Dictionary = _shop.menu(source, announcement, entry)
	if menu.is_empty():
		return {}
	var expected: Dictionary = _shop.start(source, announcement, entry, menu)
	if expected.is_empty() or choice != expected:
		return {}
	var proof := {
		"domain": "replay_episode_shop_start_agreement",
		"source": source.prerequisite.source.digest,
		"next_agreement": source.agreement.digest,
		"entry": entry.digest,
		"candidate": choice.digest,
		"context": source.agreement.context.duplicate(true),
		"held": true
	}
	proof["digest"] = Data.digest(proof)
	if agreement != proof:
		return {}
	var value := Original._derive(
		choice,
		_shop._shared_entry(entry),
		receipt,
		context,
		background,
		"replay_episode_shop_start",
		"replay_episode_entry",
		"replay_episode_after_shop"
	)
	if value.is_empty():
		return {}
	value.erase("digest")
	for field in ["source_application", "effect_inputs", "campaign_checkpoint"]:
		value[field] = source.plan[field]
	value["reward_source"] = source.prerequisite.source.digest
	value["next_agreement"] = source.agreement.digest
	value["start_agreement"] = agreement.digest
	value["local_entry"] = entry.digest
	value["held"] = true
	value["digest"] = Data.digest(value)
	return value


func valid(
	value: Dictionary,
	source: Dictionary,
	announcement: Dictionary,
	entry: Dictionary,
	choice: Dictionary,
	agreement: Dictionary,
	receipt: Dictionary = {},
	context: Dictionary = {},
	background := ""
) -> bool:
	var expected := derive(source, announcement, entry, choice, agreement, receipt, context, background)
	return not expected.is_empty() and value == expected

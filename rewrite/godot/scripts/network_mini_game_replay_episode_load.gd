## Native-validated replay load intent only; no preparation/adoption authority.
extends RefCounted

const Original := preload("res://scripts/network_mini_game_episode_load.gd")
const Entry := preload("res://scripts/network_mini_game_replay_episode_entry.gd")
const Shop := preload("res://scripts/network_mini_game_replay_episode_shop.gd")
const After := preload("res://scripts/network_mini_game_replay_episode_after_shop.gd")
const Data := preload("res://scripts/network_story_script.gd")
const EXTRA := ["source_application", "effect_inputs", "campaign_checkpoint"]
const FIELDS := Original.FIELDS + EXTRA
var _entry: RefCounted
var _shop: RefCounted
var _after: RefCounted


func _init(campaign: RefCounted = null) -> void:
	_entry = Entry.new(campaign)
	_shop = Shop.new(campaign)
	_after = After.new(_shop)


func build(
	source: Dictionary,
	announcement: Dictionary,
	entry: Dictionary,
	choice: Dictionary,
	agreement: Dictionary,
	after: Dictionary,
	anchor: Dictionary,
	context := {}
) -> Dictionary:
	# The shop path validates the entry inside the fresh native Start projection.
	if entry.get("stage") != "shop":
		var story: Dictionary = entry.get("story", {})
		if not _entry.valid(
			entry,
			source,
			announcement,
			entry.get("story_receipt", {}),
			story.get("context", {}),
			story.get("background", "")
		):
			return {}
	if entry.get("stage") == "shop":
		var after_story: Dictionary = after.get("story", {})
		if (
			not _after.valid(
				after,
				source,
				announcement,
				entry,
				choice,
				agreement,
				after.get("story_receipt", {}),
				after_story.get("context", {}),
				after_story.get("background", "")
			)
			or after.get("stage") != "level"
		):
			return {}
	elif entry.get("stage") != "level" or not choice.is_empty() or not agreement.is_empty() or not after.is_empty():
		return {}
	var shared_after := after.duplicate(true)
	if not shared_after.is_empty():
		for field in ["digest", "reward_source", "next_agreement", "start_agreement", "local_entry"]:
			shared_after.erase(field)
		shared_after["digest"] = Data.digest(shared_after)
	var plan: Dictionary = source.plan
	var value := Original._build_intent(
		plan,
		_shop._shared_entry(entry),
		choice,
		shared_after,
		source.prerequisite.reward,
		anchor,
		context,
		{
			"previous_history": source.prerequisite.source.original.campaign.history,
			"prerequisite": source.prerequisite.source.shared.digest,
			"source_campaign": plan.source_campaign,
			"manifest_domain": "replay_episode_load",
			"request_domain": "replay_episode_request"
		}
	)
	if value.is_empty():
		return {}
	value.erase("digest")
	for field in EXTRA:
		value[field] = plan[field]
	value["digest"] = Data.digest(value)
	return value if valid_manifest(value) else {}


static func valid_manifest(value: Dictionary) -> bool:
	if value.size() != FIELDS.size() or not Original.Shop._sealed(value):
		return false
	var common := value.duplicate(true)
	common.erase("digest")
	for field in EXTRA:
		if not Original.Config.hex_string(common.get(field), 64):
			return false
		common.erase(field)
	common["digest"] = Data.digest(common)
	return Original._valid_manifest(common, "replay_episode_load", "replay_episode_request")


static func valid_request(value: Variant) -> bool:
	return Original._valid_request(value, "replay_episode_request")

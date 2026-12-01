## Orchestrates existing agreements; never samples or adopts campaign state.
extends RefCounted

const Config := preload("res://scripts/network_configuration.gd")
const TIMEOUT_MS := 30000
var error := ""
var _ending := ""
var _decision := 0
var _deadline := 0
var _reward_requested := false
var _plan_requested := false
var _reward := {}
var _plan := {}


func advance(backend: Node, decision: int, now: int) -> bool:
	if not error.is_empty():
		return false
	if not is_instance_valid(backend) or not backend.running() or not Config.integer(decision, 1, 2):
		return _fail("invalid_episode_transition")
	var ending: Dictionary = backend.episode_end_plan(decision)
	if not Config.hex_string(ending.get("digest"), 64):
		return _fail("episode_transition_source_changed")
	if _ending.is_empty():
		_ending = ending.digest
		_decision = decision
		_deadline = now + TIMEOUT_MS
	if decision != _decision or ending.digest != _ending:
		return _fail("episode_transition_source_changed")
	if _plan.is_empty() and now >= _deadline:
		return _fail("episode_transition_timeout")
	var reward: Dictionary = backend.episode_reward_result(decision)
	if reward.is_empty():
		if not _reward.is_empty():
			return _fail("episode_transition_reward_changed")
		if not _reward_requested:
			_reward_requested = true
			if not backend.prepare_episode_reward(decision):
				return _fail("episode_reward_preparation_failed")
		return false
	if reward.get("ending") != _ending or not Config.hex_string(reward.get("digest"), 64):
		return _fail("episode_transition_reward_changed")
	if not _reward.is_empty() and _reward != reward:
		return _fail("episode_transition_reward_changed")
	_reward = reward.duplicate(true)
	var plan: Dictionary = backend.agreed_next_episode(decision)
	if plan.is_empty():
		if not _plan.is_empty():
			return _fail("episode_transition_plan_changed")
		if not _plan_requested:
			_plan_requested = true
			if not backend.prepare_next_episode(decision):
				return _fail("episode_plan_preparation_failed")
		return false
	if (
		plan.get("ending") != _ending
		or plan.get("reward") != reward.digest
		or plan.get("sequence") != decision
		or not Config.hex_string(plan.get("digest"), 64)
	):
		return _fail("episode_transition_plan_changed")
	if not _plan.is_empty() and _plan != plan:
		return _fail("episode_transition_plan_changed")
	_plan = plan.duplicate(true)
	return true


func plan() -> Dictionary:
	return _plan.duplicate(true) if error.is_empty() else {}


func _fail(reason: String) -> bool:
	error = reason
	return false

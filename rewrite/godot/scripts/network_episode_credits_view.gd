## Original scrolling credits, host requests a shared stop; caller owns agreement.
extends "res://scripts/network_story_view.gd"

const Credits := preload("res://scripts/network_episode_credits.gd")
var _data_dir := ""


func bind_credits(descriptor: Dictionary, role: int, data_dir: String) -> bool:
	if is_inside_tree() or not Credits.valid(descriptor) or not data_dir.is_absolute_path():
		return false
	if not _bind_descriptor(descriptor, role):
		return false
	_data_dir = data_dir
	return true


func bind_script(_script: Dictionary, _source: String, _role: int, _context := {}, _background := "") -> bool:
	return false


func _run() -> void:
	if _data_dir.is_empty() or not Credits.valid(_descriptor):
		return
	_active = true
	_page = 1
	_digest = page_digest(1)
	await play_credits()
	if not _live():
		return
	if not _committed.has(1):
		_fail("credits_finished_before_commit")
		return
	_active = false
	finished.emit(_source)


func _credits_data_dir() -> String:
	return _data_dir


func _credits_ships() -> Array:
	var episode: int = _script.episode_credits.episode
	var key := "episodes_1_3" if episode <= 3 else "episode_%d" % episode
	return TyrianAssets.read_json("items.json")[key]["ships"]


func _credits_rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = _script.episode_credits.seed.hex_to_int()
	return rng


func _credits_available(count: int, lines: PackedStringArray) -> bool:
	return super._credits_available(count, lines) or _fail("missing_credits_assets")


func _credits_ready() -> void:
	if _live():
		_page_ready = true
		page_ready.emit(1, _digest)


func _credits_should_stop() -> bool:
	if _role == 1 and not _requested and _any_button():
		_requested = true
		advance_requested.emit(1, _digest)
	return _committed.has(1)


func _credits_capture_stop() -> bool:
	return false

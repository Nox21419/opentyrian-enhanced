## Detached restored target. Reuses approved native continuation preparation only.
extends "res://scripts/network_preparation.gd"

const RestoredLoad := preload("res://scripts/network_mini_game_episode_load.gd")
const LevelSettings := preload("res://scripts/network_level_configuration.gd")
const StoryData := preload("res://scripts/network_story_script.gd")
var _consumed := false
var _source: RefCounted
var _restored_manifest := {}


func clear() -> void:
	_consumed = false
	_source = null
	_restored_manifest.clear()
	super.clear()


func prepare(source: RefCounted, manifest: Dictionary) -> bool:
	if (
		_consumed
		or _source != null
		or source == null
		or source == self
		or not _valid_load_manifest(manifest)
		or not _source_matches(source, manifest)
	):
		return false
	if not capture(
		source.get("_data_dir"), source.get("_dirs"), source.get("_enabled"), manifest.request.configuration.episode
	):
		return false
	for field in ["native", "client", "engine"]:
		if identity().get(field) != manifest.source_identity.get(field):
			return _fail("restored_target_identity_changed")
	if not _accept_continuation(manifest.request) or not prepare_preview() or not _source_matches(source, manifest):
		return _fail("restored_target_preparation_failed")
	_source = source
	_restored_manifest = manifest.duplicate(true)
	return not diagnostic().is_empty()


static func _source_matches(source: RefCounted, manifest: Dictionary) -> bool:
	return (
		source.verify_current()
		and source.identity() == manifest.source_identity
		and LevelSettings.digest(source.configuration()) == manifest.source_configuration
	)


func diagnostic() -> Dictionary:
	if _consumed:
		return {}
	if (
		_source == null
		or not _valid_load_manifest(_restored_manifest)
		or configuration() != _restored_manifest.request.configuration
		or entry() != _restored_manifest.request.entry
		or not _source_matches(_source, _restored_manifest)
		or not verify_preview()
		or continuation_request() != _restored_manifest.request
	):
		_fail("restored_target_source_or_state_changed")
		return {}
	var result := {
		"manifest": _restored_manifest.digest,
		"request": _next_request.digest,
		"identity": identity(),
		"state": preview_digest()
	}
	result["digest"] = StoryData.digest(result)
	return result


## Transfer the already verified target; retain ordinary content/preview checks.
## No native mutation. The old source is no longer an active-target dependency.
func consume(manifest: Dictionary) -> bool:
	if _consumed or manifest != _restored_manifest or diagnostic().is_empty():
		return false
	_consumed = true
	_source = null
	_restored_manifest.clear()
	return true


func _valid_load_manifest(manifest: Dictionary) -> bool:
	return RestoredLoad.valid_manifest(manifest)

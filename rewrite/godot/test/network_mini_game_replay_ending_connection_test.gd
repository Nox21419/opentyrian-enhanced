## Actual ENet/native replay with original ending owner; previous campaign/fades are fixtures.
extends "res://test/network_mini_game_replay_shop_connection_test.gd"

const ActualReplayEnding := preload("res://scripts/network_mini_game_replay_ending_owner.gd")
const ReplayEndingData := preload("res://scripts/network_story_script.gd")


class FastReplayEnding:
	extends "res://scripts/network_mini_game_replay_ending_owner.gd"
	var hold_entry := false
	var hold_final := false
	var final_fade_entered := false

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame

	func _wait_with_warning(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame

	func fade_black(steps: int, surf := VGA_SCREEN) -> void:
		if _entry_active:
			while hold_entry and _live():
				await get_tree().process_frame
		elif _page == _script.screens.size():
			final_fade_entered = true
			while hold_final and _live():
				await get_tree().process_frame
		await super.fade_black(steps, surf)


func test_live_replay_original_ending_waits_for_guest_entry_and_both_final_fades() -> void:
	var result := await _replay_application_pair()
	if result.is_empty():
		return
	var pair: Array = result.pair
	var peers: Array = pair[0]
	for peer in peers:
		assert_bool(peer.apply_restored_replay_campaign()).is_true()
	assert_bool(peers[0].propose_restored_replay_shop_start()).is_true()
	assert_bool(peers[1].prepare_restored_replay_shop()).is_true()
	if not await _until_replay(
		func(): return peers[0].restored_replay_shop_start_agreed() and peers[1].restored_replay_shop_start_agreed(),
		peers
	):
		return
	var owners := []
	for i in 2:
		var owner: Node = auto_free(load("res://scenes/network_mini_game_replay_ending_owner.tscn").instantiate())
		assert_object(owner.get_script()).is_same(ActualReplayEnding)
		owner.set_script(FastReplayEnding)
		owner.hold_entry = i == 1
		owner.hold_final = i == 1
		assert_bool(owner.bind(peers[i], 2)).is_false()
		assert_bool(owner.bind(peers[i], 1)).is_true()
		owners.append(owner)
		add_child(owner)
	if not await _until_replay(func(): return not peers[1].get("_replay_ending_early").is_empty(), peers):
		return
	assert_int(peers[0].replay_ending_committed_page()).is_equal(0)
	assert_dict(peers[0].restored_replay_ending_checkpoint()).is_empty()
	owners[1].hold_entry = false
	var deadline := Time.get_ticks_msec() + 90000
	while Time.get_ticks_msec() < deadline:
		var final_page: int = owners[0].get("_script").screens.size()
		if (
			final_page > 0
			and owners[0].get("_page") == final_page
			and owners[0].get("_page_ready")
			and owners[1].get("_page") == final_page
			and owners[1].get("_page_ready")
		):
			break
		if owners[0].get("_page_ready") and owners[0].get("_page") < final_page:
			owners[0]._input(TyrianControls.key_event(KEY_ENTER))
		await get_tree().process_frame
	var final_page: int = owners[0].get("_script").screens.size()
	assert_int(owners[1].get("_page")).is_equal(final_page)
	assert_bool(peers[1].request_replay_ending_advance(final_page, owners[1].page_digest(final_page))).is_false()
	assert_int(peers[0].replay_ending_committed_page()).is_equal(final_page - 1)
	var descriptor: Dictionary = peers[0].replay_ending_for_view()
	assert_int(owners[0].vga.image(0).save_png("res://../../build/replay-live-ending.png")).is_equal(OK)
	owners[0]._input(TyrianControls.key_event(KEY_ENTER))
	if not await _until_replay(func(): return owners[0].get("_local_finished") and owners[1].final_fade_entered, peers):
		return
	assert_dict(peers[0].restored_replay_ending_checkpoint()).is_empty()
	assert_dict(peers[1].restored_replay_ending_checkpoint()).is_empty()
	owners[1].hold_final = false
	if not await _until_replay(
		func(): return peers[0].replay_ending_complete() and peers[1].replay_ending_complete(), peers
	):
		return
	var checkpoint: Dictionary = peers[0].restored_replay_ending_checkpoint()
	assert_dict(checkpoint).is_equal(peers[1].restored_replay_ending_checkpoint())
	assert_bool(checkpoint.held).is_true()
	assert_bool(checkpoint.ending.effects.applied).is_false()
	assert_bool(checkpoint.has("next_epoch")).is_false()
	(
		assert_bool(ReplayEndingData.valid_receipt(checkpoint.receipt, descriptor.script, checkpoint.ending.digest))
		. is_true()
	)
	for peer in peers:
		assert_object(peer.simulation_for_view()).is_null()
		assert_bool(peer.advance()).is_false()
		assert_bool(peer.prepare_restored_episode_ending_plan()).is_false()
	owners[0].release()
	assert_bool(peers[0].changed.is_connected(owners[0]._sync)).is_false()
	var source: Node = peers[0].get("_preparation").get("_preview")
	source.step(0, 0)
	assert_dict(peers[0].restored_replay_ending_checkpoint()).is_empty()
	assert_str(peers[0].error).is_equal("replay_application_source_changed")
	for owner in owners:
		owner.release()
		if owner.is_inside_tree():
			remove_child(owner)
	_clear_screen_pair(pair)

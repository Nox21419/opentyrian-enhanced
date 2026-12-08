## Native scripts and queued OTR7; application/presentation authority is structural.
extends "res://test/network_mini_game_replay_shop_agreement_test.gd"

const ReplayEndingOwner := preload("res://scripts/network_mini_game_replay_ending.gd")
const EndingScore := preload("res://scripts/network_episode_score.gd")


func _owned_replay_ending(direct := false, ep := 4, shop := 39, section := 40, terminal_tick := 47) -> Array:
	var host := _shop_peer(1, ep, shop, section, direct, terminal_tick)
	var checkpoint := {}
	if not direct:
		var guest := _shop_peer(2, ep, shop, section, false, terminal_tick)
		for peer in [host, guest]:
			assert_bool(peer[0].begin(peer[4], peer[1])).is_true()
		assert_bool(host[0].offer()).is_true()
		var pair := [host, guest]
		for turn in 5:
			var sender: Array = pair[turn % 2]
			assert_bool(sender[0].settle(sender[3])).is_true()
			assert_bool(pair[1 - turn % 2][0].receive(sender[3].packets[0])).is_true()
			sender[3].packets.clear()
		checkpoint = {
			"domain": "restored_replay_shop_checkpoint",
			"route": host[1].descriptor(),
			"agreement": host[0].receipt(),
			"held": true
		}
		checkpoint["digest"] = ReturnData.digest(checkpoint)
	var owner := ReplayEndingOwner.new()
	var provider := (func(): return checkpoint.duplicate(true)) if not direct else Callable()
	assert_bool(owner.capture(host[1], provider)).is_true()
	return [owner, host, checkpoint, provider]


func test_direct_and_all_post_shop_endings_preserve_original_scripts_values_and_shared_cosmetic_hint() -> void:
	for path in [[true, 4, 39, 40], [false, 1, 40, 41], [false, 4, 44, 45], [false, 4, 39, 40]]:
		var parts := _owned_replay_ending(path[0], path[1], path[2], path[3])
		var plan: Dictionary = parts[0].descriptor()
		assert_dict(plan).is_not_empty()
		if plan.is_empty():
			return
		var route: Dictionary = parts[1][1].descriptor()
		assert_array(plan.cash).is_equal(route.state.cash)
		assert_dict(plan.settings).is_equal(route.state.settings)
		assert_dict(plan.history).is_equal(route.state.history)
		assert_bool(plan.effects.applied).is_false()
		assert_bool(plan.source_choice.is_empty()).is_equal(path[0])
		assert_dict(plan.script).is_equal(route.script if path[0] else route.start.script)
		seed(372123)
		var expected := randi()
		seed(372123)
		var descriptor: Dictionary = parts[0].presentation({}, "cd".repeat(32))
		assert_int(randi()).is_equal(expected)
		assert_dict(descriptor).is_not_empty()
		assert_bool(EndingScore.valid_script(descriptor.script)).is_true()
		assert_array(descriptor.script.screens.slice(0, -1)).is_equal(plan.script.screens)
		assert_array(Array(descriptor.script.songs)).is_equal(Array(plan.script.songs))
		assert_str(EndingScore.lines(descriptor.script)[1]).is_equal(
			"%s 9223372036854775808" % TyrianText.L("miscText_49")
		)
		assert_dict(parts[0].presentation({}, "cd".repeat(32))).is_equal(descriptor)
		plan.cash.clear()
		assert_int(parts[0].descriptor().cash.size()).is_equal(2)
		parts[0].clear()
		assert_dict(parts[0].descriptor()).is_empty()


func test_missing_resealed_cross_domain_receipts_and_provider_drift_revoke_ending() -> void:
	var parts := _owned_replay_ending()
	var route: RefCounted = parts[1][1]
	assert_bool(ReplayEndingOwner.new().capture(route)).is_false()
	for field in ["manifest", "application", "choice", "session", "epoch", "tick", "domain"]:
		var checkpoint: Dictionary = parts[2].duplicate(true)
		checkpoint.agreement[field] = 99 if field in ["epoch", "tick"] else "ee".repeat(32)
		checkpoint.agreement.erase("digest")
		checkpoint.agreement["digest"] = ReturnData.digest(checkpoint.agreement)
		checkpoint.erase("digest")
		checkpoint["digest"] = ReturnData.digest(checkpoint)
		assert_bool(ReplayEndingOwner.new().capture(route, func(): return checkpoint)).is_false()
	parts[2].clear()
	assert_dict(parts[0].descriptor()).is_empty()
	assert_str(parts[0].error).is_equal("replay_ending_source_changed")
	parts = _owned_replay_ending(true)
	parts[1][1].clear()
	assert_dict(parts[0].descriptor()).is_empty()


class ReplayScorePage:
	extends "res://scripts/network_episode_score_view.gd"
	var pressed := false

	func _run() -> void:
		vga.clear(0, 0)
		vga.load_palette(0)
		vga.set_palette(0, 255)
		_active = true
		_page = _script.screens.size()  # Earlier original story pages are validated as retained script data.
		_digest = page_digest(_page)
		await _screen("]M", _script.screens.back().text)
		_active = false

	func _wait_with_warning(_units: int) -> void:
		await get_tree().process_frame

	func _any_button() -> bool:
		return pressed

	func wait_units(_units: int) -> void:
		if is_inside_tree():
			await get_tree().process_frame


func _wait_replay_score(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 6000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func test_both_roles_bind_original_replay_score_hint_and_only_host_requests_advance() -> void:
	var parts := _owned_replay_ending(true)
	var descriptor: Dictionary = parts[0].presentation({}, "cd".repeat(32))
	for role in [1, 2]:
		var view: Node = auto_free(ReplayScorePage.new())
		var requests := []
		view.advance_requested.connect(func(page: int, digest: String): requests.append([page, digest]))
		assert_bool(view.bind_score(descriptor, role)).is_true()
		assert_dict(view.presentation_descriptor()).is_equal(descriptor)
		add_child(view)
		await _wait_replay_score(func(): return view.get("_page_ready"))
		assert_int(view.vga.image(0).save_png("res://../../build/replay-ending-score-%d.png" % role)).is_equal(OK)
		view.pressed = true  # Controlled button state; original input adapters are tested independently.
		await get_tree().process_frame
		await get_tree().process_frame
		assert_int(requests.size()).is_equal(1 if role == 1 else 0)
		assert_bool(view.commit_page(view.get("_page"), view.page_digest(view.get("_page")))).is_true()
		await _wait_replay_score(func(): return not view.get("_active"))
		remove_child(view)

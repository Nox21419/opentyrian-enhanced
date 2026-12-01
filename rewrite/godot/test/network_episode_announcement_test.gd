extends "res://test/network_story_view_test.gd"

const Announcement := preload("res://scripts/network_episode_announcement.gd")
const AnnouncementView := preload("res://scripts/network_episode_announcement_view.gd")
const Data := preload("res://scripts/network_story_script.gd")


class FastAnnouncement:
	extends "res://scripts/network_episode_announcement_view.gd"
	var fading := false
	var finish_fade := false

	func fade_palette(_steps: int, first := 0, last := 255, _surf := VGA_SCREEN) -> void:
		vga.set_palette(first, last)

	func fade_black(_steps: int, _surf := VGA_SCREEN) -> void:
		fading = true
		while not finish_fade and _live():
			await get_tree().process_frame


class OriginalAnnouncement:
	extends "res://scripts/story_screens.gd"

	func _run() -> void:
		pass

	func fade_palette(_steps: int, first := 0, last := 255, _surf := VGA_SCREEN) -> void:
		vga.set_palette(first, last)

	func fade_black(_steps: int, _surf := VGA_SCREEN) -> void:
		pass

	func _wait_any_button() -> void:
		pass


## Render-only plan envelope; no native loading or campaign authorization.
func _announcement(episode: int) -> Dictionary:
	var plan := {"settings": {"episode": episode}}
	plan["digest"] = Data.digest(plan)
	return Announcement.build(plan)


func test_original_announcement_pixels_match_all_five_episode_names() -> void:
	for episode in range(1, 6):
		var original := OriginalAnnouncement.new()
		_nodes.append(original)
		add_child(original)
		await original._next_episode_announcement(episode)
		var view := FastAnnouncement.new()
		_nodes.append(view)
		assert_bool(view.bind_announcement(_announcement(episode), 2)).is_true()
		add_child(view)
		await _wait(func(): return view.get("_page_ready"))
		assert_bool(view.vga.indices(0) == original.vga.indices(0)).is_true()
		assert_bool(view.vga.image(0).get_data() == original.vga.image(0).get_data()).is_true()
		view.set("_active", false)


func test_only_host_requests_and_final_fade_precedes_finish() -> void:
	var descriptor := _announcement(2)
	var views := []
	var requests := []
	var finished := []
	for i in 2:
		var view := FastAnnouncement.new()
		_nodes.append(view)
		views.append(view)
		assert_bool(view.bind_announcement(descriptor, i + 1)).is_true()
		view.advance_requested.connect(func(_page: int, _digest: String): requests.append(i))
		view.finished.connect(func(_source: String): finished.append(i))
		add_child(view)
		await _wait(func(): return view.get("_page_ready"))
	views[1]._input(TyrianControls.key_event(KEY_SPACE))
	await get_tree().process_frame
	assert_array(requests).is_empty()
	views[0]._input(TyrianControls.key_event(KEY_SPACE))
	await _wait(func(): return requests.size() == 1)
	for view in views:
		assert_bool(view.commit_page(1, view.page_digest(1))).is_true()
	await _wait(func(): return views[0].fading and views[1].fading)
	assert_array(finished).is_empty()
	views[0].finish_fade = true
	await _wait(func(): return finished.size() == 1)
	remove_child(views[1])
	views[1].finish_fade = true
	await get_tree().process_frame
	assert_array(finished).is_equal([0])


func test_changed_descriptor_and_early_commit_are_rejected() -> void:
	var descriptor := _announcement(2)
	descriptor.script.episode_announcement.episode = 5
	var rejected := FastAnnouncement.new()
	_nodes.append(rejected)
	assert_bool(rejected.bind_announcement(descriptor, 1)).is_false()
	var early := FastAnnouncement.new()
	_nodes.append(early)
	assert_bool(early.bind_announcement(_announcement(2), 1)).is_true()
	assert_bool(early.commit_page(1, early.page_digest(1))).is_false()

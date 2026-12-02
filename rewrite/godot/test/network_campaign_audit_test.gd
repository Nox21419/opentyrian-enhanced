extends GdUnitTestSuite

const Audit := preload("res://test/fixtures/network_campaign_audit.gd")


func test_section_counter_rejects_truncated_records_and_counts_exact_markers() -> void:
	assert_int(Audit.section_count(PackedByteArray())).is_equal(0)
	assert_int(Audit.section_count(PackedByteArray([1]))).is_equal(-1)
	assert_int(Audit.section_count(PackedByteArray([2, 1]))).is_equal(-1)
	assert_int(Audit.section_count(PackedByteArray([0, 1, 42 ^ 204, 1, 65 ^ 204]))).is_equal(1)
	assert_int(Audit.contexts().size()).is_equal(72)


func test_shipped_native_script_matrix_produces_complete_read_only_audit() -> void:
	var before := [Game.episode, Game.campaign_active, Game.ach_pending.duplicate(), Game.loadout.duplicate()]
	var campaign: RefCounted = ClassDB.instantiate("TyrianCampaign")
	assert_int(campaign.load(Game.data_dir)).is_equal(5)
	var native: Node = ClassDB.instantiate("TyrianSim")
	var build: String = native.network_build_id()
	native.free()
	var report := Audit.collect(Game.data_dir, campaign, build)
	assert_dict(report).is_not_empty()
	assert_int(report.episodes.size()).is_equal(5)
	var sections := 0
	for episode in report.episodes:
		sections += episode.section_count
		assert_int(episode.sections.size()).is_equal(episode.section_count)
		assert_int(episode.default_chains.size()).is_equal(72)
		assert_int(episode.sha256.length()).is_equal(64)
		for row in episode.sections:
			var covered := 0
			for variant in row.variants:
				assert_array(variant.holds).not_contains("unplayed_songs")
				covered += variant.contexts.size()
			assert_int(covered).is_equal(72)
	assert_int(report.calls).is_equal(sections * 72)
	var file := FileAccess.open("res://../../build/network-campaign-route-audit.json", FileAccess.WRITE)
	assert_object(file).is_not_null()
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	assert_array([Game.episode, Game.campaign_active, Game.ach_pending, Game.loadout]).is_equal(before)
	print(
		(
			"Campaign audit: %d sections, %d native calls, 72 contexts; build/network-campaign-route-audit.json"
			% [sections, report.calls]
		)
	)


func after() -> void:
	Music.release_streams()
	Sfx.release_streams()

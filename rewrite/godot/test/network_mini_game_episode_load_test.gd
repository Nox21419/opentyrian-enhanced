## Real source/target content and native nodes; earlier completion authority is controlled.
extends "res://test/network_mini_game_after_shop_story_test.gd"

const RestoredLoadModel := preload("res://scripts/network_mini_game_episode_load.gd")
const PendingPreparation := preload("res://scripts/network_mini_game_episode_preparation.gd")
const SourcePreparation := preload("res://scripts/network_preparation.gd")
const SourceRules := preload("res://scripts/network_initial_configuration.gd")
const SourceFixture := preload("res://test/fixtures/network_setup.gd")
const RestoredLoadSettings := preload("res://scripts/network_level_configuration.gd")
const LoadFlow := preload("res://scripts/network_episode_load_agreement.gd")
const LoadWire := preload("res://scripts/network_mini_game_episode_load_protocol.gd")
const OrdinaryLoadWire := preload("res://scripts/network_episode_load_protocol.gd")
var _load_contexts: Array[RefCounted] = []


func after_test() -> void:
	for context in _load_contexts:
		context.clear()
	_load_contexts.clear()
	await super.after_test()


func _real_load_source() -> RefCounted:
	var source := SourcePreparation.new()
	_load_contexts.append(source)
	var config := SourceFixture.configuration()
	config.episode = 4
	var first := SourceRules.new(Game.data_dir).first_level(4, config.initial_difficulty)
	config.level_file = first.lvl_file_num
	assert_bool(source.capture(Game.data_dir, PackedStringArray(), {}, 4)).is_true()
	assert_bool(source.validate(config)).is_true()
	assert_bool(source.prepare_preview()).is_true()
	return source


func _attach_load_sources(peers: Array) -> void:
	for peer in peers:
		peer.set("_preparation", _real_load_source())


func test_restored_load_native_target_matches_independent_preparation_and_keeps_source_untouched() -> void:
	var peers := await _after_peers(false)
	_attach_load_sources(peers)
	var source: RefCounted = peers[0].get("_preparation")
	var source_node: Node = source.get("_preview")
	var source_state: String = source_node.network_diagnostic_digest()
	var manifest: Dictionary = peers[0].restored_episode_load_manifest()
	assert_bool(RestoredLoadModel.valid_manifest(manifest)).is_true()
	assert_bool(manifest.has("source_core")).is_false()
	assert_bool(manifest.has("source_result")).is_false()
	assert_bool(peers[0].prepare_restored_episode_level()).is_true()
	var pending: RefCounted = peers[0].get("_restored_pending_level")
	var diagnostic: Dictionary = peers[0].restored_episode_level_diagnostic()
	assert_dict(diagnostic).is_not_empty()
	assert_int(pending.get("_episode")).is_equal(manifest.request.configuration.episode)
	assert_int(pending.get("_episode")).is_not_equal(source.get("_episode"))
	assert_dict(pending.configuration()).is_equal(manifest.request.configuration)
	assert_dict(pending.continuation_request()).is_equal(manifest.request)
	assert_bool(peers[0].prepare_restored_episode_level()).is_true()
	assert_object(peers[0].get("_restored_pending_level")).is_same(pending)
	var independent := SourcePreparation.new()
	_load_contexts.append(independent)
	(
		assert_bool(independent.capture(Game.data_dir, PackedStringArray(), {}, manifest.request.configuration.episode))
		. is_true()
	)
	assert_bool(independent._accept_continuation(manifest.request)).is_true()
	assert_bool(independent.prepare_preview()).is_true()
	assert_dict(independent.identity()).is_equal(diagnostic.identity)
	assert_str(independent.preview_digest()).is_equal(diagnostic.state)
	assert_str(source_node.network_diagnostic_digest()).is_equal(source_state)
	assert_object(peers[0].simulation_for_view()).is_same(source_node)
	assert_dict(peers[0].restored_episode_load_receipt()).is_empty()
	var target: Node = pending.get("_preview")
	peers[0].discard_restored_episode_level()
	assert_bool(is_instance_valid(target)).is_false()
	assert_bool(source.verify_preview()).is_true()
	for peer in peers:
		peer.stop()


func test_restored_load_real_enet_five_message_receipt_stays_held_and_target_drift_revokes_it() -> void:
	var peers := await _after_peers(false)
	_attach_load_sources(peers)
	var epoch: int = peers[0].get("_pause").epoch
	assert_bool(peers[1].offer_restored_episode_load()).is_false()
	assert_object(peers[1].get("_restored_pending_level")).is_null()
	assert_bool(peers[0].offer_restored_episode_load()).is_true()
	assert_dict(peers[0].restored_episode_load_receipt()).is_empty()
	await _until_load(
		func():
			return (
				not peers[0].restored_episode_load_receipt().is_empty()
				and not peers[1].restored_episode_load_receipt().is_empty()
			)
	)
	var receipt: Dictionary = peers[0].restored_episode_load_receipt()
	assert_dict(receipt).is_not_empty()
	if receipt.is_empty():
		for peer in peers:
			peer.stop()
		return
	assert_dict(receipt).is_equal(peers[1].restored_episode_load_receipt())
	assert_int(receipt.next_epoch).is_equal(epoch + 1)
	for peer in peers:
		assert_int(peer.get("_pause").epoch).is_equal(epoch)
		assert_object(peer.simulation_for_view()).is_same(peer.get("_preparation").get("_preview"))
		assert_bool(peer.advance()).is_false()
	var pending: RefCounted = peers[1].get("_restored_pending_level")
	var target: Node = pending.get("_preview")
	target.step(0, 0)
	assert_dict(peers[1].restored_episode_load_receipt()).is_empty()
	assert_bool(is_instance_valid(target)).is_false()
	assert_bool(peers[1].get("_preparation").verify_preview()).is_true()
	for peer in peers:
		peer.stop()


func test_restored_load_strict_manifest_and_direct_entry_keep_restored_lineage() -> void:
	var source := _reward_source()
	var reward := RestoredReward.build(source, -1)
	var plan := _entry_plan(source, "level", false)
	var entry := RestoredEntry.derive(plan, _announcement_for(plan))
	var preparation := _real_load_source()
	var anchor := {
		"identity": preparation.identity(), "configuration": RestoredLoadSettings.digest(preparation.configuration())
	}
	var manifest := RestoredLoadModel.build(source, reward, plan, entry, {}, {}, anchor)
	assert_dict(manifest).is_not_empty()
	assert_str(manifest.source_choice).is_empty()
	assert_dict(manifest.request.configuration).is_equal(
		plan.settings.merged({"level_file": plan.entry.lvl_file_num}, true)
	)
	assert_array(Array(manifest.request.carry)).is_equal(Array(plan.carry))
	for field in RestoredLoadModel.FIELDS:
		var changed := manifest.duplicate(true)
		changed.erase(field)
		assert_bool(RestoredLoadModel.valid_manifest(changed)).is_false()
	for field in ["domain", "source_identity", "source_configuration", "request", "history", "source_choice"]:
		var changed := manifest.duplicate(true)
		changed[field] = {} if field in ["source_identity", "request", "history"] else "invalid"
		_reseal(changed)
		assert_bool(RestoredLoadModel.valid_manifest(changed)).is_false()
	var pending := PendingPreparation.new()
	_load_contexts.append(pending)
	assert_bool(pending.prepare(preparation, manifest)).is_true()
	assert_dict(pending.diagnostic()).is_not_empty()


func _until_load(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 60000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func test_restored_load_pending_configuration_identity_source_owner_and_saved_source_changes_free_target() -> void:
	var peers := await _after_peers(false)
	_attach_load_sources(peers)
	var source: RefCounted = peers[0].get("_preparation")
	for mode in ["configuration", "identity", "owner", "source"]:
		assert_bool(peers[0].prepare_restored_episode_level()).is_true()
		var pending: RefCounted = peers[0].get("_restored_pending_level")
		var native: Node = pending.get("_preview")
		match mode:
			"configuration":
				pending.get("_config").seed = "aa".repeat(8)
			"identity":
				pending.get("_identity").client = "aa".repeat(32)
			"owner":
				peers[0].set("_preparation", peers[1].get("_preparation"))
			"source":
				peers[0].available = false
		assert_dict(peers[0].restored_episode_level_diagnostic()).is_empty()
		assert_bool(is_instance_valid(native)).is_false()
		assert_dict(peers[0].restored_episode_load_receipt()).is_empty()
		assert_bool(source.verify_preview()).is_true()
		peers[0].set("_preparation", source)
	for peer in peers:
		peer.stop()


func test_restored_load_story_manifest_requires_both_finish_receipts_before_preparation() -> void:
	var peers := await _after_peers(true)
	_attach_load_sources(peers)
	assert_dict(peers[0].restored_episode_load_manifest()).is_empty()
	assert_bool(peers[0].prepare_restored_episode_level()).is_false()
	for peer in peers:
		assert_bool(peer.prepare_restored_after_shop_story("ab".repeat(32))).is_true()
	var descriptor: Dictionary = peers[0].restored_after_shop_story_for_view()
	for page in range(1, descriptor.pages.size() + 1):
		for peer in peers:
			assert_bool(peer.restored_after_shop_story_action("ready", page, descriptor.pages[page - 1])).is_true()
		assert_bool(peers[0].restored_after_shop_story_action("advance", page, descriptor.pages[page - 1])).is_true()
		await _until_comparison(
			func():
				return (
					peers[0].restored_after_shop_story_committed_page() == page
					and peers[1].restored_after_shop_story_committed_page() == page
				)
		)
	var final := ReturnData.final_context(descriptor.script, descriptor.context)
	assert_bool(peers[0].restored_after_shop_story_action("finish", 1, "", final)).is_true()
	assert_dict(peers[0].restored_episode_load_manifest()).is_empty()
	assert_bool(peers[1].restored_after_shop_story_action("finish", 1, "", final)).is_true()
	await _until_comparison(
		func(): return peers[0].restored_after_shop_story_complete() and peers[1].restored_after_shop_story_complete()
	)
	var manifest: Dictionary = peers[0].restored_episode_load_manifest()
	assert_bool(RestoredLoadModel.valid_manifest(manifest)).is_true()
	assert_dict(manifest.request.story_receipts.script).is_equal(peers[0].restored_after_shop_story_receipt())
	assert_dict(manifest.request.presentation).is_equal(final)
	for peer in peers:
		peer.stop()


func test_restored_load_protocol_send_barriers_context_mismatch_send_failure_and_timeout() -> void:
	var context := {"session": "ab".repeat(16), "epoch": 2, "tick": 10, "decision": 1, "player": 1}
	var flows := [LoadFlow.new(LoadWire), LoadFlow.new(LoadWire)]
	var transports := [auto_free(Packets.new()), auto_free(Packets.new())]
	for i in 2:
		context.player = i + 1
		assert_bool(flows[i].begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
	assert_bool(flows[1].offer()).is_false()
	assert_bool(flows[0].offer()).is_true()
	var offer := PackedByteArray()
	for i in 5:
		assert_dict(flows[0].receipt()).is_empty()
		var sender := i % 2
		assert_bool(flows[sender].settle(transports[sender])).is_true()
		var packet: PackedByteArray = transports[sender].packets.pop_front()
		assert_dict(OrdinaryLoadWire.decode(packet, sender + 1)).is_empty()
		assert_dict(LoadWire.decode(packet.slice(0, 95), sender + 1)).is_empty()
		if i == 0:
			offer = packet
		assert_bool(flows[1 - sender].receive(packet)).is_true()
	assert_bool(flows[1].settle(transports[1])).is_true()
	assert_dict(flows[0].receipt()).is_equal(flows[1].receipt())
	var changed := LoadFlow.new(LoadWire)
	context.player = 2
	assert_bool(changed.begin(context, "aa".repeat(32), "cc".repeat(32))).is_true()
	assert_bool(changed.receive(offer)).is_false()
	assert_dict(changed.receipt()).is_empty()
	context.player = 1
	var failed := LoadFlow.new(LoadWire)
	assert_bool(failed.begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
	assert_bool(failed.offer()).is_true()
	assert_bool(failed.settle(auto_free(RejectShopSend.new()))).is_false()
	assert_dict(failed.receipt()).is_empty()
	var expired := LoadFlow.new(LoadWire)
	assert_bool(expired.begin(context, "aa".repeat(32), "bb".repeat(32))).is_true()
	expired.set("_deadline", 0)
	assert_bool(expired.poll()).is_false()
	assert_dict(expired.receipt()).is_empty()


func test_restored_load_first_offer_cannot_fill_missing_local_story_receipts() -> void:
	var peers := await _after_peers(true)
	_attach_load_sources(peers)
	assert_bool(peers[1].prepare_restored_episode_level()).is_false()
	var source: Dictionary = peers[0].supplied.ending
	var message := {
		"kind": "offer",
		"player": 1,
		"session": source.session,
		"epoch": source.epoch,
		"tick": source.tick,
		"decision": 1,
		"manifest": "aa".repeat(32),
		"diagnostic": "bb".repeat(32)
	}
	assert_int(peers[0].get("_connection").transport.send_packet(LoadWire.encode(message))).is_equal(OK)
	await _until_load(func(): return not peers[1].error.is_empty())
	assert_str(peers[1].error).is_equal("restored_load_before_local_preparation")
	assert_object(peers[1].get("_restored_pending_level")).is_null()
	assert_dict(peers[1].restored_episode_load_receipt()).is_empty()
	for peer in peers:
		peer.stop()

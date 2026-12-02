## Earned ending/context are explicit fixtures; native preparation and ENet are real.
extends "res://test/network_episode_preparation_test.gd"


class LoadPeer:
	extends PreparedBackend
	var role := 1

	func _ready() -> void:
		super._ready()
		# Supply RUNNING authority rather than claiming a naturally earned ending.
		_connection.transport.changed.disconnect(_connection._connection_changed)
		_connection.startup = Startup.new(role, {}, func(_config): return true)
		_connection.startup.phase = Startup.Phase.RUNNING
		_pause.epoch = 2

	func _changed() -> void:
		changed.emit()

	func running() -> bool:
		return error.is_empty() and _connection.error.is_empty() and _connection.transport.connected

	func _gameplay_context() -> Dictionary:
		return {"session": "ab".repeat(16), "epoch": 2, "player": role}

	func ticks_executed() -> int:
		return 47


func _until_load(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 30000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func _new_load_peer() -> Node:
	return LoadPeer.new()


func _load_pair() -> Array:
	var peers := []
	for i in 2:
		var owned := _prepared_source()
		var peer: Node = _new_load_peer()
		peer.role = i + 1
		peer.set("_preparation", owned[0])
		peer.supplied = owned[1].duplicate(true)
		peer.set("_episode_history", owned[1].previous_history.duplicate(true))
		var observer: RefCounted = ClassDB.instantiate("TyrianNetworkEpisodeObserver")
		assert_bool(observer.begin_level(owned[0].get("_preview"))).is_true()
		peer.set("_episode_observer", observer)
		_nodes.push_front(peer)
		add_child(peer)
		peers.append(peer)
	assert_dict(peers[0].supplied).is_equal(peers[1].supplied)
	assert_int(peers[0]._connection.transport.host(27769)).is_equal(OK)
	assert_int(peers[1]._connection.transport.join("127.0.0.1", 27769)).is_equal(OK)
	await _until_load(func(): return peers[0].running() and peers[1].running())
	return peers


func test_real_enet_agrees_native_digests_without_adopting_and_revokes_changed_pending_state() -> void:
	var peers := await _load_pair()
	var sources := [peers[0].get("_preparation").get("_preview"), peers[1].get("_preparation").get("_preview")]
	var observers := [peers[0].get("_episode_observer"), peers[1].get("_episode_observer")]
	var before: Dictionary = peers[0].supplied.previous_history.duplicate(true)
	assert_bool(peers[1].offer_next_episode_load(1)).is_false()
	assert_dict(peers[0].next_episode_load_receipt(1)).is_empty()
	assert_bool(peers[0].offer_next_episode_load(1)).is_true()
	await _until_load(
		func():
			return (
				peers[0].get("_episode_load_agreement") != null
				and peers[1].get("_episode_load_agreement") != null
				and peers[0].get("_episode_load_agreement").complete()
				and peers[1].get("_episode_load_agreement").complete()
			)
	)
	var receipt: Dictionary = peers[0].next_episode_load_receipt(1)
	assert_dict(receipt).is_not_empty()
	assert_dict(peers[1].next_episode_load_receipt(1)).is_equal(receipt)
	assert_int(receipt.next_epoch).is_equal(3)
	var pending := []
	for i in 2:
		var peer: Node = peers[i]
		pending.append(peer.get("_pending_episode").get("_preview"))
		assert_bool(peer.get("_preparation").get("_preview") == sources[i]).is_true()
		assert_str(sources[i].network_diagnostic_digest()).is_equal(peer.supplied.source_core)
		assert_int(pending[i].tick()).is_equal(0)
		assert_dict(peer.episode_history()).is_equal(before)
		assert_bool(peer.get("_episode_observer") == observers[i]).is_true()
		assert_dict(peer.get("_active_context")).is_empty()
		assert_int(peer.get("_pause").epoch).is_equal(2)
	assert_bool(peers[0].offer_next_episode_load(1)).is_true()
	assert_bool(peers[0].get("_pending_episode").get("_preview") == pending[0]).is_true()
	receipt.next_epoch = 99
	assert_int(peers[0].next_episode_load_receipt(1).next_epoch).is_equal(3)
	pending[0].step(0, 0)
	assert_dict(peers[0].next_episode_load_receipt(1)).is_empty()
	assert_bool(peers[0].running()).is_false()
	assert_bool(is_instance_valid(pending[0])).is_false()
	assert_bool(is_instance_valid(sources[0])).is_false()
	peers[1].stop()
	assert_bool(is_instance_valid(pending[1])).is_false()


func test_real_enet_disagreed_manifest_cannot_release_permission() -> void:
	var peers := await _load_pair()
	peers[1].supplied.history.repeated = false
	peers[1].supplied = _sealed(peers[1].supplied)
	assert_bool(peers[0].offer_next_episode_load(1)).is_true()
	await _until_load(func(): return not peers[1].running())
	assert_str(peers[1].error).is_equal("episode_load_state_mismatch")
	assert_dict(peers[1].next_episode_load_receipt(1)).is_empty()
	assert_object(peers[1].get("_pending_episode")).is_null()
	peers[0].stop()
	assert_dict(peers[0].next_episode_load_receipt(1)).is_empty()


func test_backend_poll_timeout_and_source_loss_clear_pending_permission() -> void:
	for reason in ["timeout", "source"]:
		var peers := await _load_pair()
		assert_bool(peers[0].offer_next_episode_load(1)).is_true()
		var native: Node = peers[0].get("_pending_episode").get("_preview")
		if reason == "timeout":
			peers[0].get("_episode_load_agreement").set("_deadline", Time.get_ticks_msec() - 1)
			peers[0]._process(0)
			assert_str(peers[0].error).is_equal("episode_load_timeout")
		else:
			peers[0].supplied = {}
			assert_dict(peers[0].next_episode_load_receipt(1)).is_empty()
			assert_str(peers[0].error).is_equal("episode_load_source_changed")
		assert_bool(is_instance_valid(native)).is_false()
		assert_object(peers[0].get("_episode_load_agreement")).is_null()
		peers[1].stop()

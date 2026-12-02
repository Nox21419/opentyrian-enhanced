## Real ENet/startup/gameplay packet routing; campaign authority/terminal are fixtures.
extends "res://test/network_mini_game_agreement_test.gd"


class MiniPeer:
	extends "res://scripts/network_gameplay_connection.gd"
	var role := 1
	var supplied := {}
	var verified := true

	func _ready() -> void:
		super._ready()
		_connection.transport.changed.disconnect(_connection._connection_changed)
		_connection.startup = Startup.new(role, {}, func(_config): return true)
		_connection.startup.phase = Startup.Phase.RUNNING
		_pause.epoch = 2

	func _changed() -> void:
		changed.emit()

	func _process(_delta: float) -> void:
		if running() and _mini_game != null and not _mini_game.poll():
			_fail(_mini_game.error)

	func running() -> bool:
		return error.is_empty() and _connection.transport.connected

	func _gameplay_context() -> Dictionary:
		return {"session": "ab".repeat(16), "epoch": 2, "player": role}

	func _verify_continuation_state() -> bool:
		return running() and verified

	func committed_continuation(_sequence := 1) -> Dictionary:
		return {"digest": supplied.get("source_proposal", ""), "kind": "shop"}

	func ticks_executed() -> int:
		return 47


func _until_mini(condition: Callable) -> void:
	var deadline := Time.get_ticks_msec() + 10000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(condition.call()).is_true()


func _enet_pair() -> Array:
	var peers := []
	var sources := [_restore_source(), _restore_source()]
	for i in 2:
		var peer: Node = auto_free(MiniPeer.new())
		peer.role = i + 1
		peer.supplied = sources[i][0].descriptor()
		add_child(peer)
		var native := FinishedSimulation.new()
		native.values = peer.supplied.stats.duplicate(true)
		native.cash = [peer.supplied.stats.cash, peer.supplied.stats.cash2]
		assert_bool(peer.get("_level_result").capture(native, peer.supplied.configuration, "TYRIAN", 47)).is_true()
		native.free()
		peers.append(peer)
	assert_int(peers[0].get("_connection").transport.host(27813)).is_equal(OK)
	assert_int(peers[1].get("_connection").transport.join("127.0.0.1", 27813)).is_equal(OK)
	await _until_mini(func(): return peers[0].running() and peers[1].running())
	return [peers, sources]


func test_real_enet_routes_all_three_identity_stages_without_runner_adoption() -> void:
	var pair := await _enet_pair()
	var peers: Array = pair[0]
	var sources: Array = pair[1]
	peers[0].verified = false
	assert_bool(peers[0].prepare_mini_game_checkpoint(sources[0][0])).is_false()
	peers[0].verified = true
	for i in 2:
		assert_bool(peers[i].prepare_mini_game_checkpoint(sources[i][0])).is_true()
		assert_bool(peers[i].prepare_mini_game_checkpoint(sources[i][0])).is_true()
	assert_bool(peers[0].propose_mini_game_agreement()).is_true()
	await _until_mini(
		func(): return not peers[0].mini_game_receipt(1).is_empty() and not peers[1].mini_game_receipt(1).is_empty()
	)
	# Host prepares and offers before the guest derives its local entry.
	assert_bool(peers[0].prepare_mini_game_entry(sources[0][1])).is_true()
	assert_bool(peers[0].propose_mini_game_agreement()).is_true()
	await _until_mini(func(): return not peers[1].get("_mini_game").get("_pending").is_empty())
	assert_bool(peers[1].prepare_mini_game_entry(sources[1][1])).is_true()
	await _until_mini(
		func(): return not peers[0].mini_game_receipt(2).is_empty() and not peers[1].mini_game_receipt(2).is_empty()
	)
	for i in 2:
		assert_bool(peers[i].prepare_mini_game_result(sources[i][2])).is_true()
	assert_bool(peers[0].propose_mini_game_agreement()).is_true()
	await _until_mini(
		func(): return not peers[0].mini_game_receipt(3).is_empty() and not peers[1].mini_game_receipt(3).is_empty()
	)
	assert_dict(peers[0].mini_game_receipt(3)).is_equal(peers[1].mini_game_receipt(3))
	for peer in peers:
		assert_bool(peer.get("_activated")).is_false()
		assert_bool(peer.mini_game_receipt(3).has("next_epoch")).is_false()
		peer.stop()
		assert_dict(peer.mini_game_receipt(3)).is_empty()


func test_real_enet_changed_identity_fails_and_disconnect_hides_receipts() -> void:
	var pair := await _enet_pair()
	var peers: Array = pair[0]
	for i in 2:
		assert_bool(peers[i].prepare_mini_game_checkpoint(pair[1][i][0])).is_true()
	assert_bool(peers[0].propose_mini_game_agreement()).is_true()
	await _until_mini(
		func(): return not peers[0].mini_game_receipt(1).is_empty() and not peers[1].mini_game_receipt(1).is_empty()
	)
	var message := _context(1)
	message["decision"] = 1
	message["kind"] = "offer"
	message["manifest"] = "ee".repeat(32)
	message["diagnostic"] = pair[1][0][0].descriptor().source_proposal
	assert_int(peers[0].get("_connection").transport.send_packet(MiniWire.encode(message))).is_equal(OK)
	await _until_mini(func(): return not peers[1].error.is_empty())
	assert_dict(peers[1].mini_game_receipt(1)).is_empty()
	peers[0].get("_connection").transport.close()
	assert_dict(peers[0].mini_game_receipt(1)).is_empty()
	for peer in peers:
		peer.stop()

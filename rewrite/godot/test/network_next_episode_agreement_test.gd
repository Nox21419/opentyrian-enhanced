extends "res://test/network_next_episode_test.gd"

const PlanAgreement := preload("res://scripts/network_next_episode_agreement.gd")
const PlanWire := preload("res://scripts/network_next_episode_protocol.gd")
const SEED := "1234567890abcdef"


## Eligible-phase contract fixture. Production preparation/dispatch/result methods,
## actual startup adapter and ENet; prerequisite ownership is supplied explicitly.
class EligibleBackend:
	extends "res://scripts/network_gameplay_connection.gd"
	var role := 1
	var source := []
	var outcome := {}
	var eligible := true
	var earned_reward_supplied := true
	var entry_parser: RefCounted
	var alive := true

	func _ready() -> void:
		_level_result.set("_record", source[1].duplicate(true))
		_preparation.set("_data_dir", Game.data_dir)
		_pause.epoch = 2
		if entry_parser != null:
			_campaign_cursor = CampaignCursor.new(Game.data_dir)
			_campaign_cursor.set("_campaign", entry_parser)
		super._ready()
		# This fixture supplies the eligible RUNNING phase rather than negotiating it.
		_connection.transport.changed.disconnect(_connection._connection_changed)
		_connection.startup = Startup.new(role, {}, func(_config): return true)
		_connection.startup.phase = Startup.Phase.RUNNING

	func _changed() -> void:
		changed.emit()

	func _process(_delta: float) -> void:
		if running() and _next_episode != null and not _next_episode.poll():
			_fail(_next_episode.error)

	func running() -> bool:
		return alive and _connection.transport.connected

	func _gameplay_context() -> Dictionary:
		return {"session": "ab".repeat(16), "epoch": 2, "player": role}

	func configuration() -> Dictionary:
		return source[0].duplicate(true)

	func committed_continuation(_sequence := 0) -> Dictionary:
		return source[2].duplicate(true)

	func ticks_executed() -> int:
		return source[1].tick

	func episode_history() -> Dictionary:
		return source[3].duplicate(true) if running() else {}

	func episode_end_plan(_sequence := 1) -> Dictionary:
		return EpisodeEnd.build(source[0], source[1], source[2], source[3]) if eligible else {}

	func _reward_ending(sequence: int) -> Dictionary:
		return episode_end_plan(sequence)

	func episode_reward_result(_sequence: int) -> Dictionary:
		if not earned_reward_supplied:
			return super.episode_reward_result(_sequence)
		return outcome.duplicate(true) if eligible else {}

	func _fail(reason: String) -> bool:
		error = reason
		alive = false
		return false


func _plan_flow(player: int, source: Array, parser: RefCounted = null) -> RefCounted:
	var flow := PlanAgreement.new()
	var context := {
		"session": "ab".repeat(16), "epoch": 2, "tick": source[1].tick, "decision": source[2].sequence, "player": player
	}
	(
		assert_bool(
			flow.begin(
				context,
				source[0],
				source[1],
				source[2],
				source[3],
				_reward_for(source),
				NextEpisode.new(Game.data_dir, parser)
			)
		)
		. is_true()
	)
	return flow


func _exchange(flows: Array, wires: Array) -> void:
	assert_bool(flows[0].propose(SEED)).is_true()
	assert_bool(flows[0].settle(wires[0])).is_true()
	assert_bool(flows[1].receive(wires[0].packets[-1])).is_true()
	assert_bool(flows[1].settle(wires[1])).is_true()
	assert_bool(flows[0].receive(wires[1].packets[-1])).is_true()
	assert_bool(flows[0].settle(wires[0])).is_true()
	assert_bool(flows[1].receive(wires[0].packets[-1])).is_true()
	assert_bool(flows[1].settle(wires[1])).is_true()


func test_agreement_retains_seed_and_owns_complete_native_entry() -> void:
	var source := _wrap_source()
	var flows := [_plan_flow(1, source), _plan_flow(2, source)]
	_exchange(flows, [_transport(), _transport()])
	var plan: Dictionary = flows[0].result()
	assert_dict(plan).is_not_empty()
	assert_dict(flows[1].result()).is_equal(plan)
	assert_bool(flows[0].propose(SEED)).is_true()
	var original := plan.duplicate(true)
	plan.entry.stop = "eof"
	plan.history.initial_episode = 5
	plan.settings.loadout1[4] = 99
	assert_dict(flows[0].result()).is_equal(original)
	assert_bool(flows[0].propose("ffffffffffffffff")).is_false()
	assert_dict(flows[0].result()).is_empty()


func test_send_boundaries_reject_premature_ack_commit_and_failed_commit() -> void:
	var source := _wrap_source()
	var host := _plan_flow(1, source)
	assert_bool(host.propose(SEED)).is_true()
	var offer: Dictionary = host.get("_outbox")[0].duplicate()
	var ack := offer.duplicate()
	ack.player = 2
	ack.kind = "ack"
	assert_bool(host.receive(PlanWire.encode(ack))).is_false()
	assert_str(host.error).is_equal("next_episode_ack_before_offer_send")
	var guest := _plan_flow(2, source)
	assert_bool(guest.receive(PlanWire.encode(offer))).is_true()
	var commit := offer.duplicate()
	commit.kind = "commit"
	assert_bool(guest.receive(PlanWire.encode(commit))).is_false()
	assert_str(guest.error).is_equal("next_episode_commit_before_ack_send")
	host = _plan_flow(1, source)
	guest = _plan_flow(2, source)
	var wires := [_transport(), _transport()]
	assert_bool(host.propose(SEED)).is_true()
	assert_bool(host.result().is_empty()).is_true()
	assert_bool(host.settle(wires[0])).is_true()
	assert_bool(guest.receive(wires[0].packets[-1])).is_true()
	assert_bool(guest.settle(wires[1])).is_true()
	assert_bool(host.receive(wires[1].packets[-1])).is_true()
	assert_bool(host.complete()).is_false()
	wires[0].failed = true
	assert_bool(host.settle(wires[0])).is_false()
	assert_dict(host.result()).is_empty()
	assert_dict(guest.result()).is_empty()


func test_codec_roles_context_stale_duplicates_and_deadlines() -> void:
	var source := _wrap_source()
	var host := _plan_flow(1, source)
	var wire := _transport()
	assert_bool(host.propose(SEED)).is_true()
	assert_bool(host.propose(SEED)).is_true()
	assert_bool(host.settle(wire)).is_true()
	assert_int(wire.packets.size()).is_equal(1)
	var packet: PackedByteArray = wire.packets[0]
	assert_int(packet.size()).is_equal(104)
	assert_dict(PlanWire.decode(packet, 2)).is_empty()
	assert_dict(PlanWire.decode(packet.slice(1), 1)).is_empty()
	var malformed := packet.duplicate()
	malformed[7] = 1
	assert_dict(PlanWire.decode(malformed, 1)).is_empty()
	var offer := PlanWire.decode(packet, 1)
	var guest := _plan_flow(2, source)
	var deadline: int = guest.get("_deadline")
	for field in ["session", "epoch"]:
		var stale := offer.duplicate()
		stale[field] = "ff".repeat(16) if field == "session" else 1
		assert_bool(guest.receive(PlanWire.encode(stale))).is_true()
		assert_dict(guest.get("_outcome")).is_empty()
	assert_bool(guest.receive(packet)).is_true()
	assert_bool(guest.receive(packet)).is_true()
	assert_int(guest.get("_outbox").size()).is_equal(1)
	assert_int(guest.get("_deadline")).is_equal(deadline)
	for field in ["reward", "digest", "tick", "epoch", "decision"]:
		guest = _plan_flow(2, source)
		var changed := offer.duplicate()
		changed[field] = (
			"ff".repeat(32) if field in ["reward", "digest"] else (2 if field == "decision" else offer[field] + 1)
		)
		assert_bool(guest.receive(PlanWire.encode(changed))).is_false()
		assert_dict(guest.result()).is_empty()
	guest = _plan_flow(2, source)
	guest.set("_deadline", Time.get_ticks_msec())
	assert_bool(guest.poll()).is_false()
	assert_bool(host.propose("bad")).is_false()


func test_independent_native_route_and_late_source_changes_fail_closed() -> void:
	var source := _wrap_source()
	var parsers := [ScriptFixture.new(), ScriptFixture.new()]
	parsers[1].response.lvl_file_num = 2
	var host := _plan_flow(1, source, parsers[0])
	var guest := _plan_flow(2, source, parsers[1])
	var wire := _transport()
	assert_bool(host.propose(SEED)).is_true()
	assert_bool(host.settle(wire)).is_true()
	assert_bool(guest.receive(wire.packets[0])).is_false()
	assert_str(guest.error).is_equal("next_episode_outcome_mismatch")
	parsers[1].response.lvl_file_num = 1
	var flows := [_plan_flow(1, source, parsers[0]), _plan_flow(2, source, parsers[1])]
	_exchange(flows, [_transport(), _transport()])
	parsers[0].response.autosave = true
	assert_dict(flows[0].result()).is_empty()
	assert_str(flows[0].error).is_equal("next_episode_source_changed")
	assert_dict(flows[1].result()).is_not_empty()


func test_real_enet_agrees_plan_without_native_or_game_mutation() -> void:
	var native: Node = ClassDB.instantiate("TyrianSim")
	_nodes.append(native)
	Mods.attach(native)
	(
		assert_bool(
			native.prepare_network_continuation(
				Game.data_dir, Fixture.configuration(), PackedInt32Array([3, 4, 5, 6, 1, 3, 2]), false
			)
		)
		. is_true()
	)
	var core: String = native.network_diagnostic_digest()
	var source := _wrap_source()
	var flows := [_plan_flow(1, source), _plan_flow(2, source)]
	var lobbies := [Lobby.new(), Lobby.new()]
	for i in 2:
		_nodes.append(lobbies[i])
		add_child(lobbies[i])
		lobbies[i].packet_received.connect(
			func(packet: PackedByteArray): assert_bool(flows[i].receive(packet)).is_true()
		)
	assert_int(lobbies[0].host(27753)).is_equal(OK)
	assert_int(lobbies[1].join("127.0.0.1", 27753)).is_equal(OK)
	var deadline := Time.get_ticks_msec() + 5000
	while not (lobbies[0].connected and lobbies[1].connected) and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(lobbies[0].connected and lobbies[1].connected).is_true()
	assert_bool(flows[0].propose(SEED)).is_true()
	while Time.get_ticks_msec() < deadline:
		for i in 2:
			assert_bool(flows[i].settle(lobbies[i])).is_true()
		if flows[0].complete() and flows[1].complete():
			break
		await get_tree().process_frame
	assert_bool(flows[0].complete() and flows[1].complete()).is_true()
	assert_dict(flows[0].result()).is_equal(flows[1].result())
	assert_dict(flows[0].result()).is_not_empty()
	assert_str(native.network_diagnostic_digest()).is_equal(core)


func test_real_backend_agrees_retained_seed_and_clears_on_stop() -> void:
	var source := _wrap_source()
	var peers := [EligibleBackend.new(), EligibleBackend.new()]
	for i in 2:
		peers[i].role = i + 1
		peers[i].source = source.duplicate(true)
		peers[i].outcome = _reward_for(source)
		_nodes.append(peers[i])
		add_child(peers[i])
	assert_int(peers[0]._connection.transport.host(27754)).is_equal(OK)
	assert_int(peers[1]._connection.transport.join("127.0.0.1", 27754)).is_equal(OK)
	var deadline := Time.get_ticks_msec() + 5000
	while not (peers[0].running() and peers[1].running()) and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	assert_bool(peers[0].running() and peers[1].running()).is_true()
	assert_bool(peers[0].prepare_next_episode(1)).is_true()
	var retained: String = peers[0].get("_next_episode").get("_outcome").settings.seed
	assert_bool(peers[0].prepare_next_episode(1)).is_true()
	while Time.get_ticks_msec() < deadline:
		if not peers[0].agreed_next_episode(1).is_empty() and not peers[1].agreed_next_episode(1).is_empty():
			break
		await get_tree().process_frame
	for peer in peers:
		assert_str(peer.error).is_empty()
		assert_str(peer._connection.error).is_empty()
	var plan: Dictionary = peers[0].agreed_next_episode(1)
	assert_dict(plan).is_not_empty()
	assert_dict(peers[1].agreed_next_episode(1)).is_equal(plan)
	assert_str(plan.settings.seed).is_equal(retained)
	assert_bool(peers[0].prepare_next_episode(1)).is_true()
	assert_dict(peers[0].agreed_next_episode(1)).is_equal(plan)
	peers[0].eligible = false
	assert_dict(peers[0].agreed_next_episode(1)).is_empty()
	peers[0].eligible = true
	peers[0].source[3].repeated = true
	assert_dict(peers[0].agreed_next_episode(1)).is_empty()
	assert_str(peers[0].error).is_equal("next_episode_source_changed")
	for peer in peers:
		peer.stop()
		assert_object(peer.get("_next_episode")).is_null()


func test_backend_announcement_requires_agreed_plan_and_both_finish_receipts() -> void:
	var source := _wrap_source()
	var peers := [EligibleBackend.new(), EligibleBackend.new()]
	for i in 2:
		peers[i].role = i + 1
		peers[i].source = source.duplicate(true)
		peers[i].outcome = _reward_for(source)
		_nodes.append(peers[i])
		add_child(peers[i])
	assert_int(peers[0]._connection.transport.host(27756)).is_equal(OK)
	assert_int(peers[1]._connection.transport.join("127.0.0.1", 27756)).is_equal(OK)
	var deadline := Time.get_ticks_msec() + 5000
	while not (peers[0].running() and peers[1].running()) and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	for peer in peers:
		assert_dict(peer.next_episode_entry(1)).is_empty()
		assert_dict(peer.next_episode_entry_request(1)).is_empty()
		assert_bool(peer.prepare_episode_announcement(1)).is_false()
		assert_dict(peer.announcement_receipt(1)).is_empty()
	assert_bool(peers[0].prepare_next_episode(1)).is_true()
	while Time.get_ticks_msec() < deadline:
		if not peers[0].agreed_next_episode(1).is_empty() and not peers[1].agreed_next_episode(1).is_empty():
			break
		await get_tree().process_frame
	var descriptor: Dictionary = peers[0].episode_announcement_descriptor(1)
	assert_dict(descriptor).is_not_empty()
	for peer in peers:
		assert_bool(peer.prepare_episode_announcement(1)).is_true()
		assert_bool(peer.announcement_action(1, "ready", 1, descriptor.pages[0])).is_true()
	assert_bool(peers[1].announcement_action(1, "advance", 1, descriptor.pages[0])).is_false()
	assert_bool(peers[0].announcement_action(1, "advance", 1, descriptor.pages[0])).is_true()
	while (
		not (peers[0].announcement_committed_page(1) == 1 and peers[1].announcement_committed_page(1) == 1)
		and Time.get_ticks_msec() < deadline
	):
		await get_tree().process_frame
	var context: Dictionary = descriptor.context
	assert_bool(peers[0].announcement_action(1, "finish", 1, "", context)).is_true()
	assert_bool(peers[0].announcement_complete(1)).is_false()
	assert_dict(peers[0].announcement_receipt(1)).is_empty()
	assert_dict(peers[0].next_episode_entry(1)).is_empty()
	assert_bool(peers[1].announcement_action(1, "finish", 1, "", context)).is_true()
	while (
		not (peers[0].announcement_complete(1) and peers[1].announcement_complete(1))
		and Time.get_ticks_msec() < deadline
	):
		await get_tree().process_frame
	assert_bool(peers[0].announcement_complete(1) and peers[1].announcement_complete(1)).is_true()
	assert_dict(peers[0].announcement_receipt(1)).is_equal(peers[1].announcement_receipt(1))
	assert_dict(peers[0].announcement_receipt(1)).is_not_empty()
	var route: Dictionary = peers[0].next_episode_entry(1)
	assert_dict(route).is_not_empty()
	assert_dict(route).is_equal(peers[1].next_episode_entry(1))
	if route.stage != "level":
		assert_dict(peers[0].next_episode_entry_request(1)).is_empty()
	peers[0].eligible = false
	assert_dict(peers[0].next_episode_entry(1)).is_empty()
	assert_dict(peers[0].next_episode_entry_request(1)).is_empty()
	assert_dict(peers[0].announcement_receipt(1)).is_empty()
	for peer in peers:
		peer.stop()
		assert_object(peer.get("_announcement")).is_null()

## Replay local profile receipt barrier. Ordinary/restored domains remain separate.
extends "res://scripts/network_episode_effect_flow.gd"

const ReplayModel := preload("res://scripts/network_mini_game_replay_effects.gd")
const ReplayWire := preload("res://scripts/network_mini_game_replay_profile_wire.gd")

var remote_published := false
var publication_sent := false
var _publication_deadline := 0


func _start_publication_wait(now: int) -> void:
	if _publication_deadline == 0:
		_publication_deadline = now + TIMEOUT_MS


func poll(now: int) -> bool:
	if not super.poll(now):
		return false
	if _publication_deadline > 0 and now >= _publication_deadline and not (publication_sent and remote_published):
		return _fail("replay_publication_timeout")
	return true


func receive(message: Dictionary, now: int) -> bool:
	if not super.receive(message, now):
		return false
	if message.kind == "published":
		if not complete() or message.receipt != _remote_receipt:
			return _fail("invalid_replay_publication_receipt")
		_start_publication_wait(now)
		remote_published = true
	return true


func announce(transport: Node, now: int) -> bool:
	if not poll(now) or not complete():
		return false
	if publication_sent:
		return true
	var packet := ReplayWire.encode(_message("published", _local_receipt))
	if packet.is_empty() or not is_instance_valid(transport) or transport.send_packet(packet) != OK:
		return _fail("replay_publication_send_failed")
	_start_publication_wait(now)
	publication_sent = true
	return true


func _descriptor_valid(descriptor: Dictionary) -> bool:
	return ReplayModel.valid(descriptor)


func _message_valid(message: Dictionary) -> bool:
	return ReplayWire.valid(message)

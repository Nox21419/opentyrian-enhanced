## Pure saved-value application proposal; caller must validate live phase/owners.
extends RefCounted

const Data := preload("res://scripts/network_story_script.gd")
const ReturnOwner := preload("res://scripts/network_mini_game_replay_return.gd")
const Shop := preload("res://scripts/network_mini_game_shop.gd")
const Config := preload("res://scripts/network_configuration.gd")
const Wire := preload("res://scripts/network_protocol.gd")


static func build(screens: Dictionary, retained: Dictionary) -> Dictionary:
	if (
		screens.size() != 6
		or screens.get("domain") != "restored_replay_screens_checkpoint"
		or screens.get("phase") != 3
		or screens.get("held") != true
		or not ReturnOwner._sealed(screens)
		or not Config.integer(screens.get("elapsed_seconds"), 0, Wire.MAX_TICK)
		or retained.size() != 6
		or retained.get("held") != true
		or retained.get("domain") != "restored_replay_checkpoint"
		or not ReturnOwner._sealed(retained)
		or not screens.get("terminal") is Dictionary
		or not retained.get("campaign") is Dictionary
		or not retained.get("intent") is Dictionary
	):
		return {}
	var terminal: Dictionary = screens.get("terminal", {})
	if (
		terminal.get("domain") != "restored_replay_terminal_checkpoint"
		or terminal.get("held") != true
		or not ReturnOwner._sealed(terminal)
	):
		return {}
	for field in ["route", "flight", "agreement"]:
		if not terminal.get(field) is Dictionary:
			return {}
	var route: Dictionary = terminal.get("route", {})
	var flight: Dictionary = terminal.get("flight", {})
	var receipt: Dictionary = terminal.get("agreement", {})
	if not ReturnOwner._sealed(route) or not ReturnOwner._sealed(flight) or not ReturnOwner._sealed(receipt):
		return {}
	for field in ["terminal", "script_inputs", "script", "debrief"]:
		if not route.get(field) is Dictionary:
			return {}
	var proposal := {"domain": "restored_replay_terminal_proposal", "flight": flight, "return": route}
	proposal["digest"] = Data.digest(proposal)
	if (
		route.get("domain") != "restored_replay_return"
		or route.get("held") != true
		or flight.get("domain") != "restored_replay_flight"
		or receipt.get("domain") != "restored_replay_terminal_agreement"
		or receipt.get("held") != true
		or route.get("checkpoint") != retained.digest
		or route.get("campaign") != retained.get("campaign")
		or flight.get("checkpoint") != retained.digest
		or flight.get("entry") != retained.get("intent", {}).get("digest")
		or receipt.get("flight") != flight.digest
		or receipt.get("handoff") != flight.get("handoff")
		or receipt.get("checkpoint") != retained.digest
		or receipt.get("terminal") != route.get("terminal", {}).get("digest")
		or receipt.get("return") != route.digest
		or receipt.get("manifest") != proposal.digest
		or receipt.get("diagnostic") != route.get("terminal", {}).get("core")
		or receipt.get("session") != flight.get("session")
		or receipt.get("epoch") != flight.get("epoch")
		or receipt.get("tick") != route.get("terminal", {}).get("tick")
		or not ReturnOwner._sealed(route.terminal)
		or route.terminal.get("checkpoint") != retained.digest
		or route.terminal.get("entry") != retained.intent.get("digest")
	):
		return {}
	var saved: Dictionary = retained.campaign
	if not Shop._valid_state(saved):
		return {}
	var state := saved.duplicate(true)
	state.route = route.digest
	state.checkpoint = retained.digest
	state.comparison = screens.digest
	state.terminal = route.terminal.digest
	state.input_epoch = flight.epoch
	state.script_inputs = route.script_inputs.duplicate(true)
	state.script = route.script.duplicate(true)
	state.debrief = route.debrief.duplicate(true)
	state.erase("digest")
	state["digest"] = Data.digest(state)
	return state if Shop._valid_state(state) else {}

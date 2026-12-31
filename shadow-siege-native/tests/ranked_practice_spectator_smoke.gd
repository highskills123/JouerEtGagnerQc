extends SceneTree
class SoundProbe extends Node:
	var events:Array[String]=[]
	func play_event(kind:String)->void:events.append(kind)
func _initialize()->void:call_deferred("run")
func play(lobby:SiegeRankedLobby,size:int,probe:SoundProbe)->void:
	var entry:=lobby.practice_two_button if size==2 else lobby.practice_four_button
	entry.pressed.emit();await process_frame;await process_frame
	lobby.practice_map_buttons[SiegeRankedDuel.RULESET].pressed.emit();await process_frame;await process_frame
	# Deliberately leave our own board undefended; other independent
	# bots really continue their waves and can be watched read-only.
	lobby.ready_button.pressed.emit()
	for i in range(1800):
		lobby.advance_team_practice(.25)
		if not lobby.in_match:break
		if lobby.team_practice.game.board_for(0).phase=="build":lobby.ready_button.pressed.emit()
		if not lobby.practice_active_allies().is_empty():break
		if i%30==0:await process_frame
	assert(lobby.in_match and lobby.team_practice.game.board_for(0).phase=="lost")
	assert(lobby.team_aid_button.text=="WATCH ALLY" and not lobby.team_aid_button.disabled)
	assert(lobby.get_viewport_rect().encloses(lobby.team_aid_button.get_global_rect()))
	var before_switch:=probe.events.size()
	lobby.team_aid_button.pressed.emit();await process_frame
	assert(probe.events.size()==before_switch)
	var seat:int=lobby.practice_spectator_seat
	assert(seat>0 and seat<size and int(lobby.arena.state.seat)==seat)
	assert(lobby.team_practice_sound_seat==seat)
	assert(lobby.action_summary.text.contains("READ ONLY") and lobby.action_summary.text.contains("ALLY BOT"))
	assert(lobby.resource_values.SHRINE.text=="%d/10"%int(lobby.team_practice.game.board_for(seat).lives))
	var own_gold:int=lobby.team_practice.game.board_for(0).gold
	var other_gold:int=lobby.team_practice.game.board_for(seat).gold
	var own_seq:int=lobby.team_practice.game.next_sequence(0)
	var other_seq:int=lobby.team_practice.game.next_sequence(seat)
	var touch:=InputEventScreenTouch.new();touch.pressed=true;touch.position=lobby.arena.point(Vector2(1,3))
	lobby.arena._gui_input(touch);touch.pressed=false;lobby.arena._gui_input(touch)
	assert(not lobby.battle_action("place",{"x":1,"y":3,"kind":"spirit"}))
	assert(lobby.team_practice.game.next_sequence(0)==own_seq and lobby.team_practice.game.next_sequence(seat)==other_seq)
	assert(lobby.team_practice.game.board_for(0).gold==own_gold and lobby.team_practice.game.board_for(seat).gold==other_gold)
	var saw:=false;var heard:=false
	for i in range(900):
		lobby.advance_team_practice(.25)
		if not lobby.in_match:break
		if lobby.practice_spectator_seat<0 and not lobby.practice_active_allies().is_empty():lobby.team_aid_button.pressed.emit()
		if lobby.practice_spectator_seat>=0 and not lobby.arena.state.projectiles.is_empty():
			assert(int(lobby.arena.state.seat)==lobby.practice_spectator_seat)
			saw=true
		if probe.events.size()>before_switch and lobby.practice_spectator_seat>=0:
			var last:=probe.events[-1]
			for event in lobby.arena.state.get("sounds",[]):
				if str(event.kind)==last:heard=true
		if saw and heard:break
		if i%20==0:await process_frame
	assert(saw and heard)
	var audio_count:=probe.events.size()
	lobby.refresh_match();lobby.refresh_match()
	assert(probe.events.size()==audio_count)
	for i in range(size):
		if lobby.practice_spectator_seat<0:break
		lobby.team_aid_button.pressed.emit();await process_frame
	assert(lobby.practice_spectator_seat<0 and int(lobby.arena.state.seat)==0 and lobby.team_practice_sound_seat==0)
	assert(probe.events.size()==audio_count)
	for i in range(1400):
		lobby.advance_team_practice(.25)
		if not lobby.in_match:break
		if i%30==0:await process_frame
	assert(lobby.team_practice_result_open and lobby.team_practice.game.finished and lobby.team_practice.recorded)
	assert(lobby.client.ws==null and lobby.client.identity.is_empty())
	lobby.request_leave();await process_frame
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var old:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame
	var lobby:SiegeRankedLobby=scene.ranked_lobby;lobby.set_process(false)
	var probe:=SoundProbe.new();scene.add_child(probe);lobby.audio_bus=probe
	await play(lobby,2,probe);await play(lobby,4,probe)
	assert(scene.campaign.export_backup()==old)
	scene.queue_free();await process_frame
	print("NATIVE_PRACTICE_SPECTATOR PASS actual 2v2/4v4 elimination, live teammate projectiles, read-only touch and commands, own return, genuine result and unchanged campaign")
	quit()

extends SceneTree
var server:SiegeRankedServer
var clients:Array[SiegeRankedClient]=[]
var lobby:SiegeRankedLobby
var scene
class SoundProbe extends Node:
	var events:Array[String]=[]
	func play_event(kind:String)->void:events.append(kind)
var probe:SoundProbe
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1800)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Missing actual online team UI observation")
func play(size:int,group:Array[SiegeRankedClient])->void:
	if not lobby.team_mixed_choice:lobby.team_mixed_button.pressed.emit()
	var queue:Button=lobby.team_two_button if size==2 else lobby.team_four_button
	queue.pressed.emit()
	await until(func():return lobby.client.team_queued==size,true)
	for c in group:
		if c!=lobby.client:assert(c.request_team_queue(size,true))
	await until(func():return lobby.in_match and group.all(func(c):return not c.team_match_id.is_empty()),true)
	var seats:Dictionary={}
	for c in group:seats[int(c.team_state.seat)]=c
	var mid:String=lobby.client.team_match_id
	var game:SiegeRankedTeamMatch=server.team_matches[mid].game
	assert(int(lobby.client.team_state.seat)==0 and game.ruleset==SiegeRankedDuel.CLOCKWORK_RULESET)
	assert(lobby.client.team_watchable().is_empty())
	for seat in range(1,size):
		for row in [[3,2,"frost"],[4,2,"spirit"],[1,1,"spirit"],[6,4,"tide"],[0,4,"spirit"],[4,5,"blade"],[8,1,"prism"]]:
			assert(seats[seat].team_action("place",{"kind":row[2],"x":row[0],"y":row[1]}))
			await until(func():return not seats[seat].team_pending,true)
	lobby.ready_button.pressed.emit()
	for i in range(SiegeRankedDuel.MAX_TICKS):
		await pump(true)
		if lobby.client.team_state.get("phase")=="build" and not lobby.client.team_pending:lobby.ready_button.pressed.emit()
		if not lobby.client.team_watchable().is_empty():break
	assert(lobby.in_match and game.board_for(0).phase=="lost" and lobby.team_aid_button.text=="WATCH ALLY" and not lobby.team_aid_button.disabled)
	assert(lobby.get_viewport_rect().encloses(lobby.team_aid_button.get_global_rect()))
	var own_seq:=game.next_sequence(0);var ally_seq:=game.next_sequence(1);var own_gold:int=game.board_for(0).gold;var ally_gold:int=game.board_for(1).gold
	probe.events.clear()
	# Exercise an actual Control press across incoming live snapshots,
	# rather than relying only on a synthetic pressed signal. Previously
	# every refresh disabled and immediately re-enabled this button,
	# cancelling a held touch even when the ally remained eligible.
	await process_frame;await process_frame
	lobby.team_aid_button.grab_focus()
	assert(lobby.team_aid_button.has_focus())
	var touch_down:=InputEventAction.new();touch_down.action="ui_accept";touch_down.pressed=true;touch_down.strength=1.0
	root.push_input(touch_down,true);await process_frame
	assert(lobby.team_aid_button.is_pressed(),"actual observer press did not start")
	for i in range(12):await pump(true)
	assert(lobby.team_aid_button.is_pressed() and not lobby.team_aid_button.disabled,"live snapshot cancelled an eligible held press")
	var touch_up:=InputEventAction.new();touch_up.action="ui_accept";touch_up.pressed=false
	root.push_input(touch_up,true);await process_frame
	await until(func():return int(lobby.arena.state.get("seat",-1))==1,true)
	assert(lobby.action_summary.text.contains("READ ONLY") and lobby.action_summary.text.contains("WATCH UI"))
	await process_frame;await process_frame
	assert(lobby.online_watch_badge.is_visible_in_tree() and lobby.online_watch_badge_text.text=="ALLY 2 • READ ONLY")
	assert(lobby.arena_camera.get_global_rect().encloses(lobby.online_watch_badge.get_global_rect()) and lobby.online_watch_badge.mouse_filter==Control.MOUSE_FILTER_IGNORE and lobby.arena.online_observer)

	assert(lobby.resource_values.GOLD.text==str(ally_gold) and lobby.resource_values.SHRINE.text=="%d/10"%game.board_for(1).lives)
	assert(lobby.arena.state.towers.size()==7 and lobby.client.team_state.towers.is_empty())
	assert(lobby.ready_button.disabled and lobby.move_button.disabled and lobby.spell_button.disabled and lobby.upgrade_button.disabled and lobby.sell_button.disabled and lobby.priority_button.disabled)
	for card in lobby.roster.values():assert(card.disabled)
	var e:=InputEventScreenTouch.new();e.pressed=true;e.position=lobby.arena.point(Vector2(4,2));lobby.arena._gui_input(e)
	assert(not lobby.battle_action("place",{"x":4,"y":2,"kind":"spirit"}) and lobby.arena.selected==Vector2i(-1,-1))
	assert(game.next_sequence(0)==own_seq and game.next_sequence(1)==ally_seq and game.board_for(0).gold==own_gold and game.board_for(1).gold==ally_gold)
	assert(probe.events.is_empty())
	# Real ally launches a wave and the actual live ally board animates.
	var ally:SiegeRankedClient=seats[1]
	if ally.team_state.phase=="build":assert(ally.team_action("ready"))
	await until(func():return int(lobby.arena.state.get("seat",-1))==1 and not lobby.arena.state.projectiles.is_empty(),true,2200)
	await until(func():return not probe.events.is_empty(),true,300)
	var heard:=probe.events.size()
	lobby.refresh_match();lobby.refresh_match()
	assert(probe.events.size()==heard)
	lobby.arena_zoom_button.pressed.emit();await process_frame
	assert(lobby.arena_camera.zoom>1.0 and lobby.arena_camera.minimap.visible and int(lobby.arena.state.seat)==1)
	lobby.request_leave();await process_frame
	assert(lobby.arena_camera.zoom==1.0 and int(lobby.arena.state.seat)==1 and not is_instance_valid(lobby.leave_dialog))
	# Watch another teammate in 4v4 after the genuine rate window.
	if size==4:
		for i in range(SiegeRankedServer.TEAM_WATCH_SWITCH_TICKS):await pump(true)
		assert(lobby.team_aid_button.text=="NEXT ALLY")
		lobby.team_aid_button.pressed.emit()
		await until(func():return int(lobby.arena.state.get("seat",-1))==2,true)
		assert(lobby.action_summary.text.contains("READ ONLY") and lobby.client.team_state.seat==0.0 and lobby.online_watch_badge_text.text=="ALLY 3 • READ ONLY")
	lobby.request_leave()
	await until(func():return int(lobby.arena.state.get("seat",-1))==0 and lobby.client.team_watch_target==-1,true)
	assert(not is_instance_valid(lobby.leave_dialog) and lobby.resource_values.GOLD.text==str(own_gold) and not lobby.online_watch_badge.visible and not lobby.arena.online_observer)
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if group.all(func(c):return not c.team_result.is_empty()):break
		for c in group:
			if c.team_state.get("phase")=="build" and not c.team_pending:c.team_action("ready")
	assert(not lobby.in_match and lobby.team_screen and lobby.client.team_state.seat==0.0 and lobby.client.team_watch_state.is_empty())
	assert(group.all(func(c):return not c.team_result.is_empty() and c.profile.rating==1000))
	print("ONLINE_WATCH_UI ",size," actual read-only ally, actual audio/projectiles and safe Back")
func run()->void:
	scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var before:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame
	lobby=scene.ranked_lobby;lobby.set_process(false)
	probe=SoundProbe.new();root.add_child(probe);lobby.audio_bus=probe
	server=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://online-watch-ui.json"));assert(server.start(0)==OK)
	lobby.server_port=server.port();clients.append(lobby.client);lobby.connect_button.pressed.emit()
	for i in range(7):
		var c:=SiegeRankedClient.new("user://online-watch-ui-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	lobby.name_field.text="Watch UI Human";lobby.register_button.pressed.emit()
	for i in range(1,8):assert(clients[i].register_player("Watch UI Ally %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.team_advertised))
	for i in range(1,8):assert(clients[i].enable_teams())
	lobby.team_button.pressed.emit()
	await until(func():return lobby.team_screen and clients.all(func(c):return c.team_available))
	var four:Array[SiegeRankedClient]=[];four.assign(clients.slice(0,4))
	await play(2,four)
	await play(4,clients)
	assert(scene.campaign.export_backup()==before and server.team_ladder.matches.size()==2 and server.ladder.matches.is_empty())
	for c in clients:c.close()
	server.stop();scene.queue_free();await process_frame
	print("NATIVE_ONLINE_WATCH_UI PASS actual ranked 2v2 and 4v4, live authenticated ally after own loss, real read-only field/resources/projectiles/sounds, no action mutation, zoom Back and own field, actual team outcomes and untouched campaign")
	quit()

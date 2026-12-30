extends SceneTree
var server:SiegeTowerWarsLabServer
var lobby:SiegeSharedLobby
var peers:Array[SiegeTowerWarsLabClient]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();lobby.client.poll()
	for c in peers:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=2500)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"missing actual Tower Wars UI network state")
func action(c:SiegeSharedLabClient,op:String,extra:Dictionary={})->void:
	assert(c.shared_action(op,extra));await until(func():return not c.shared_pending,true)
func choose(c:SiegeSharedLabClient)->Vector2i:
	var geo:=c.shared_geometry;var center:=Vector2i(int(geo.shrine[0]),int(geo.shrine[1]));var seat:=int(c.shared_state.seat);var n:=int(geo.team_size)
	var blocked:Dictionary={}
	for route in geo.routes:
		for p in route:blocked[Vector2i(int(p[0]),int(p[1]))]=true
	for tower in c.shared_state.towers:blocked[Vector2i(int(tower.cell[0]),int(tower.cell[1]))]=true
	var best:=Vector2i(-1,-1);var score:float=-1
	for x in range(int(geo.extent[0])):
		for y in range(int(geo.extent[1])):
			var cell:=Vector2i(x,y);var owner:=SiegeSharedBoard.sector_at(cell,center,n)
			if blocked.has(cell) or (owner!=seat and owner>=0):continue
			var reach:float=0
			for p in geo.routes[seat]:
				if Vector2(cell).distance_to(Vector2(float(p[0]),float(p[1])))<=2.65:reach+=1
			if reach>score:best=cell;score=reach
	assert(score>0);return best
func tap(cell:Vector2i)->void:
	var e:=InputEventScreenTouch.new();e.index=0;e.position=lobby.arena.point(Vector2(cell));e.pressed=true;lobby.arena._gui_input(e);e.pressed=false;lobby.arena._gui_input(e)
func play(size:int)->void:
	var local:=lobby.client;var group:Array[SiegeSharedLabClient]=[local]
	for i in range(size*2-1):group.append(peers[i])
	if size==2:lobby.two_button.pressed.emit()
	else:lobby.four_button.pressed.emit()
	for c in group.slice(1):assert(c.request_shared_queue(size))
	await until(func():return lobby.in_match and group.all(func(c):return not c.shared_match_id.is_empty()),true)
	await process_frame;await process_frame
	var mid:=local.shared_match_id;var m:SiegeTowerWarsMatch=server.shared_matches[mid].game
	var own_side:=int(local.shared_state.team);var own_seat:=int(local.shared_state.seat)
	assert(lobby.tower_wars_mode and not lobby.practice_mode and lobby.arena.extent==(Vector2i(17,13) if size==2 else Vector2i(21,21)) and lobby.send_button.disabled)
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280));assert(view.encloses(lobby.arena.get_global_rect()) and view.encloses(lobby.ready_button.get_global_rect()))
	var rival:SiegeSharedLabClient
	for c in group:
		for i in range(4):
			var before:int=c.shared_state.towers.size();var cell:=choose(c)
			if c==local:tap(cell)
			else:assert(c.shared_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}))
			await until(func():return not c.shared_pending and c.shared_state.towers.size()>before,true)
		if c!=local and int(c.shared_state.team)!=own_side and rival==null:rival=c
		if c==local:lobby.ready_button.pressed.emit()
		else:assert(c.shared_action("ready"))
	await until(func():return m.phase=="build" and m.boards[own_side].wave==1,true,5500)
	await until(func():return not lobby.send_button.disabled,true)
	var gold:=int(local.shared_state.gold)
	lobby.send_button.pressed.emit();await process_frame;await process_frame
	assert(lobby.send_panel.visible and view.encloses(lobby.send_kind_buttons.hound.get_global_rect()))
	lobby.send_gate_buttons[size-1].pressed.emit();lobby.send_kind_buttons.hound.pressed.emit()
	await until(func():return local.shared_state.tower_wars.last.get("kind","")=="hound",true)
	assert(int(local.shared_state.gold)==gold-145 and int(local.shared_state.tower_wars.last.gate)==size-1 and lobby.send_info.text.contains("hound"))
	var before_queue:Array=local.shared_state.pending_lanes.duplicate()
	assert(before_queue.size()==m.boards[own_side].upcoming_lane_counts().size())
	for lane in range(size):assert(int(before_queue[lane])==m.boards[own_side].upcoming_lane_counts()[lane])
	for lane in range(size):
		assert(lobby.gate_buttons[lane].text=="%d →%d"%[lane+1,int(before_queue[lane])])
	await action(rival,"send",{"kind":"scout","gate":0})
	await until(func():return local.shared_state.tower_wars.incoming[0]>0,true)
	assert(lobby.arena.raid_queued_lanes[0]==1 and lobby.arena.raid_live_lanes[0]==0)
	assert(lobby.rival_label.text.contains("RAID W2 • G1+1") and lobby.gate_buttons[0].text=="1 +1")
	assert(lobby.gate_buttons[0].tooltip_text.contains("1 incoming next wave"))
	for lane in range(size):assert(int(local.shared_state.pending_lanes[lane])==m.boards[own_side].upcoming_lane_counts()[lane])
	assert(int(local.shared_state.pending_lanes[0])==int(before_queue[0])+1)
	var total:=0
	for n in local.shared_state.pending_lanes:total+=int(n)
	assert(lobby.status_label.text.contains("NEXT WAVE: %d enemies"%total))
	assert(lobby.gate_buttons[0].tooltip_text.contains("%d enemies queued (includes raids)"%int(local.shared_state.pending_lanes[0])))
	var marks:=lobby.minimap.forecast_markers()
	assert(marks.size()==size and marks[0].raid==1 and marks[0].waiting==int(local.shared_state.pending_lanes[0]) and marks[0].caption=="+1")
	lobby.arena.set_zoom(0)
	var markers:=lobby.arena.queued_raid_markers()
	assert(markers.size()==1 and markers[0].lane==0 and markers[0].count==1)
	assert(Rect2(Vector2.ZERO,lobby.arena.size).has_point(markers[0].point))
	assert(lobby.arena.focus_gate(0))
	markers=lobby.arena.queued_raid_markers()
	assert(markers.size()==1 and markers[0].lane==0 and markers[0].count==1)
	lobby.arena.set_zoom(0)
	await process_frame;assert(view.encloses(lobby.gate_buttons[0].get_global_rect()) and view.encloses(lobby.ready_button.get_global_rect()))
	for c in group:
		if c==local:lobby.ready_button.pressed.emit()
		else:assert(c.shared_action("ready"))
	var seen_sent:=false;var seen_rival:=false
	for i in range(12000):
		if group.all(func(c):return not c.shared_result.is_empty()):break
		if m.phase=="build":
			for c in group:
				if c.shared_match_id.is_empty() or c.shared_pending:continue
				var seat:int=int(c.shared_state.team)*size+int(c.shared_state.seat)
				if m.ready.has(seat):continue
				if c==local:lobby.ready_button.pressed.emit()
				else:c.shared_action("ready")
		await pump(true)
		for e in local.shared_state.get("enemies",[]):
			if e.get("sent",false) and e.kind=="scout" and int(e.lane)==0:
				seen_sent=true
				assert(lobby.arena.raid_live_lanes[0]>0 and lobby.arena.raid_queued_lanes[0]==0 and lobby.rival_label.text.contains("RAID LIVE"))
				assert(lobby.arena.queued_raid_markers().is_empty())
				assert(lobby.minimap.marker_rows().any(func(row):return row.get("sent",false)))
		for e in rival.shared_state.get("enemies",[]):
			if e.get("sent",false) and e.kind=="hound" and int(e.lane)==size-1:seen_rival=true
	assert(seen_sent and seen_rival and not lobby.in_match and local.shared_result.ruleset==SiegeTowerWarsMatch.RULESET and int(local.shared_result.team_sent[0])==1 and int(local.shared_result.team_sent[1])==1)
	assert(server.ladder.matches.is_empty() and server.team_ladder.matches.is_empty())
	await process_frame;await process_frame
	var debrief:=lobby.match_debrief;var end:=local.shared_result;var side:=int(local.shared_state.team)
	assert(is_instance_valid(debrief) and debrief.result_mode=="TOWER WARS" and not is_instance_valid(debrief.replay_button))
	assert(debrief.own_label.text=="%dW  •  %dHP  •  %dKO"%end.team_scores[side] and debrief.rival_label.text=="%dW  •  %dHP  •  %dKO"%end.team_scores[1-side])
	assert(view.encloses(debrief.get_global_rect()) and view.encloses(debrief.copy_button.get_global_rect()) and view.encloses(lobby.room_button.get_global_rect()))
	assert(debrief.result_text.contains("PRIVATE TEST") and not debrief.result_text.contains("Wars UI Peer") and not debrief.result_text.contains("Personal offline"))

	print("TOWER WARS LOCAL UI REAL ",size,"v",size," actual user paid send, rival actual gate and result ",local.shared_result)
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeTowerWarsLabServer.new(catalog,SiegeRankedLadder.new("user://wars-ui-local-accounts.json"));assert(server.start(0)==OK)
	lobby=SiegeSharedLobby.new();lobby.setup(catalog,server.port(),"user://wars-ui-local-human.json",false,false,true);root.add_child(lobby);lobby.size=Vector2(720,1280);await process_frame
	lobby.connect_button.pressed.emit()
	for i in range(7):
		var c:=SiegeTowerWarsLabClient.new("user://wars-ui-local-peer-%d.json"%i);peers.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and peers.all(func(c):return c.connected))
	lobby.name_field.text="Wars UI Player";lobby.register_button.pressed.emit()
	for i in range(7):assert(peers[i].register_player("Wars UI Peer %d"%i))
	await until(func():return lobby.client.shared_enabled and peers.all(func(c):return c.authenticated and c.wars_advertised))
	for c in peers:assert(c.enable_shared())
	await until(func():return peers.all(func(c):return c.shared_enabled))
	await play(2);await play(4)
	for c in peers:c.close()
	lobby.queue_free();await process_frame;server.stop()
	print("NATIVE_TOWER_WARS_NETWORK_LOBBY PASS actual local native 2v2/4v4 touch UI, genuine paid sends and rival gate, unranked")
	quit()

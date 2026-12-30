extends SceneTree
var server:SiegeSharedLabServer
var lobby:SiegeSharedLobby
var others:Array[SiegeSharedLabClient]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network()
	lobby.client.poll()
	for c in others:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1800)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Missing native shared UI network state")
func choose(c:SiegeSharedLabClient)->Vector2i:
	var g:=c.shared_geometry;var center:=Vector2i(int(g.shrine[0]),int(g.shrine[1]));var seat:=int(c.shared_state.seat)
	var blocked:Dictionary={}
	for route in g.routes:
		for p in route:blocked[Vector2i(int(p[0]),int(p[1]))]=true
	for t in c.shared_state.towers:blocked[Vector2i(int(t.cell[0]),int(t.cell[1]))]=true
	var best:=Vector2i(-1,-1);var best_score:float=-1
	for x in range(int(g.extent[0])):
		for y in range(int(g.extent[1])):
			var cell:=Vector2i(x,y);var owner:=SiegeSharedBoard.sector_at(cell,center,int(g.team_size))
			if blocked.has(cell) or (owner>=0 and owner!=seat):continue
			var n:float=0
			for p in g.routes[seat]:
				if Vector2(cell).distance_to(Vector2(float(p[0]),float(p[1])))<=2.65:n+=1
			if n>best_score:best_score=n;best=cell
	assert(best_score>0);return best
func touch(cell:Vector2i)->void:
	var p:=lobby.arena.point(Vector2(cell))
	var event:=InputEventScreenTouch.new();event.index=0;event.position=p;event.pressed=true;lobby.arena._gui_input(event)
	event.pressed=false;lobby.arena._gui_input(event)
func play(size:int)->void:
	var group:Array[SiegeSharedLabClient]=[lobby.client]
	for i in range(size*2-1):group.append(others[i])
	if size==2:lobby.two_button.pressed.emit()
	else:lobby.four_button.pressed.emit()
	for c in group.slice(1):assert(c.request_shared_queue(size))
	await until(func():return lobby.in_match and group.all(func(c):return not c.shared_match_id.is_empty()),true)
	await process_frame;await process_frame
	assert(lobby.arena.extent==(Vector2i(17,13) if size==2 else Vector2i(21,21)) and lobby.gate_buttons.size()==size)
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(view.encloses(lobby.ready_button.get_global_rect()) and view.encloses(lobby.arena.get_global_rect()) and view.encloses(lobby.scroll.get_global_rect()))
	assert(lobby.shrine_label.text.contains("%d/%d"%[size*10,size*10]))
	assert(lobby.gold_label.text.contains("720") and lobby.roster_buttons.size()==8)
	var local:=lobby.client;var team:=int(local.shared_state.team);var seat:=int(local.shared_state.seat)
	# Native player chips focus actual personal lanes without a shared
	# command or spending. Every roster guardian must fully page into view.
	var no_spend:=int(local.shared_state.gold);var no_towers:int=local.shared_state.towers.size()
	for member in local.shared_state.members:
		var chip:Button=lobby.member_labels[int(member.seat)]
		assert(view.encloses(chip.get_global_rect()) and chip.tooltip_text.contains(member.name))
		if int(member.seat)!=seat:assert(chip.text.contains(str(member.name).left(8)))
	for i in range(size):
		lobby.member_labels[i].pressed.emit()
		var route:Array=local.shared_geometry.routes[i];var mid:Array=route[roundi(float(route.size()-1)*.55)]
		assert(lobby.arena.zoom_index>=1 and lobby.arena.visible_cell(Vector2i(mid[0],mid[1])) and lobby.signal_gate==i)
	assert(local.shared_state.gold==no_spend and local.shared_state.towers.size()==no_towers and not local.shared_pending)
	lobby.member_labels[seat].pressed.emit()
	assert(lobby.arena.placement_guide_enabled and not lobby.arena.placement_guide_cells().is_empty() and lobby.selection_label.text.contains("Route-side hints"))
	assert(local.shared_state.gold==no_spend and not local.shared_pending)
	lobby.arena.set_zoom(0)
	assert(lobby.arena.placement_guide_cells().is_empty())
	var roster_controls:=lobby.scroll.get_parent().get_children();var prev:Button=roster_controls[0];var next:Button=roster_controls[-1]
	var seen:Dictionary={}
	for i in range(20):
		await process_frame
		for id in lobby.roster_buttons:
			if lobby.scroll.get_global_rect().encloses(lobby.roster_buttons[id].get_global_rect()):seen[id]=true
		var old:=lobby.scroll.scroll_horizontal;next.pressed.emit();await process_frame
		if old==lobby.scroll.scroll_horizontal:break
	assert(seen.size()==lobby.roster_buttons.size())
	for i in range(20):
		var old:=lobby.scroll.scroll_horizontal;prev.pressed.emit();await process_frame
		if old==lobby.scroll.scroll_horizontal:break
	assert(lobby.scroll.scroll_horizontal==0)
	# True UI zoom and gate focus use the continuous actual terrain. Return
	# to overview, then deploy legally via native release-to-select tap.
	lobby.zoom_button.pressed.emit();assert(lobby.arena.zoom_index==1)
	lobby.gate_buttons[size-1].pressed.emit();var gate:Array=local.shared_geometry.routes[size-1][0]
	assert(lobby.arena.visible_cell(Vector2i(int(gate[0]),int(gate[1]))))
	assert(lobby.signal_button.visible and lobby.signal_gate==size-1)
	lobby.signal_button.pressed.emit();await process_frame;assert(lobby.signal_panel.visible)
	var before_ping:int=int(local.shared_state.gold)
	lobby.signal_buttons["help"].pressed.emit()
	await until(func():return not local.shared_pending and local.shared_state.pings.size()==1,true)
	assert(local.shared_state.pings[0].gate==size-1 and local.shared_state.pings[0].kind=="help" and lobby.signal_label.visible and lobby.signal_label.text.contains("HELP G%d"%size) and int(local.shared_state.gold)==before_ping)
	for peer in group:
		if int(peer.shared_state.team)!=team:assert(peer.shared_state.pings.is_empty())
	# The selected real gate marker and map remain camera-only.
	lobby.arena.set_zoom(0)
	var placed_cell:=choose(local);touch(placed_cell)
	await until(func():return not local.shared_pending and local.shared_state.towers.size()==1,true)
	assert(lobby.member_labels[seat].text.contains("1/12") and lobby.gold_label.text.contains("595") and lobby.upgrade_button.visible and lobby.upgrade_button.icon==SiegeGuardianTierFX.badge_icon(2))
	lobby.upgrade_button.pressed.emit()
	await until(func():return not local.shared_pending and int(local.shared_state.towers[0].level)==2,true)
	assert(lobby.selection_label.text.contains("Tier 2") and lobby.upgrade_button.icon==SiegeGuardianTierFX.badge_icon(3))
	var range_view:=lobby.arena.current_selected_range()
	assert(range_view.id==int(local.shared_state.towers[0].id) and range_view.owner==seat and range_view.level==2 and is_equal_approx(range_view.range,float(local.shared_state.towers[0].range)) and lobby.selection_label.text.contains("R "))
	assert(range_view.lane_counts.size()==size and not lobby.arena.placement_guide_enabled and lobby.arena.placement_guide_cells().is_empty())
	var priority_wallet:int=local.shared_state.gold
	assert(lobby.priority_button.visible and not lobby.priority_button.disabled)
	var priorities:Array[String]=["strong","near","weak","shielded","boss","support","etched","first"]
	for priority in priorities:
		lobby.priority_button.pressed.emit()
		await until(func():return not local.shared_pending and local.shared_state.towers[0].priority==priority,true)
		assert(int(local.shared_state.gold)==priority_wallet and lobby.priority_button.text=="TGT "+priority.to_upper())

	# Other genuine clients deploy, and UI sees same ally owner and not the
	# other team's actual pieces. Own control cannot sell their guardian.
	var ally:SiegeSharedLabClient
	for c in group.slice(1):
		if int(c.shared_state.team)==team:ally=c;break
	assert(ally!=null);var ally_pad:=choose(ally)
	assert(ally.shared_action("place",{"kind":"spirit","x":ally_pad.x,"y":ally_pad.y}))
	await until(func():return local.shared_state.towers.size()==2,true)
	var before_inspect:int=int(local.shared_state.gold)
	touch(ally_pad);assert(not lobby.upgrade_button.visible and not lobby.sell_button.visible and not lobby.priority_button.visible)
	var observed:=lobby.arena.current_selected_range()
	var row:=lobby.selected_tower()
	assert(not lobby.arena.placement_guide_enabled and lobby.arena.placement_guide_cells().is_empty())
	assert(not observed.is_empty() and observed.owner==int(ally.shared_state.seat) and observed.id==int(row.id) and is_equal_approx(observed.range,float(row.range)) and int(local.shared_state.gold)==before_inspect)
	for c in group:
		if int(c.shared_state.team)!=team:assert(c.shared_state.towers.is_empty())
	# Actual affordable remaining UI placements and all participating allies.
	lobby.select_kind("spirit")
	for i in range(3):
		var before:int=local.shared_state.towers.size()
		touch(choose(local));await until(func():return not local.shared_pending and local.shared_state.towers.size()>before,true)
	for c in group.slice(1):
		if int(c.shared_state.team)!=team:continue
		var already:=0
		for t in c.shared_state.towers:
			if int(t.owner)==int(c.shared_state.seat):already+=1
		for i in range(5-already):
			var before:int=c.shared_state.towers.size();var cell:=choose(c)
			assert(c.shared_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}))
			await until(func():return not c.shared_pending and c.shared_state.towers.size()>before,true)
	var saw_live:=false
	for i in range(SiegeSharedMatch.MAX_TICKS+100):
		for c in group:
			if c.shared_match_id.is_empty() or c.shared_state.get("phase")!="build" or c.shared_pending or c.shared_state.members[int(c.shared_state.seat)].ready:continue
			if c==local:lobby.ready_button.pressed.emit()
			else:c.shared_action("ready")
		await pump(true)
		if not lobby.in_match and group.all(func(c):return not c.shared_result.is_empty()):break
		if lobby.in_match and not lobby.arena.state.get("enemies",[]).is_empty():saw_live=true
	assert(saw_live and not lobby.in_match and int(local.shared_result.winner)==team and local.profile.rating==1000)
	assert(lobby.two_button.visible and lobby.four_button.visible and server.team_ladder.matches.is_empty())
	print("SHARED_LOBBY_REAL ",size,"v",size," actual UI purchase/upgrade, ally owner read-only, correct live result ",local.shared_result)
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeSharedLabServer.new(catalog,SiegeRankedLadder.new("user://shared-lobby-isolated.json"));assert(server.start(0)==OK)
	lobby=SiegeSharedLobby.new();lobby.setup(catalog,server.port(),"user://shared-lobby-ui.json");root.add_child(lobby);lobby.size=Vector2(720,1280);await process_frame
	lobby.connect_button.pressed.emit()
	for i in range(7):
		var c:=SiegeSharedLabClient.new("user://shared-lobby-peer-%d.json"%i);others.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and others.all(func(c):return c.connected))
	lobby.name_field.text="Shared UI Player";lobby.register_button.pressed.emit()
	for i in range(7):assert(others[i].register_player("Shared UI Peer %d"%i))
	await until(func():return lobby.client.shared_enabled and others.all(func(c):return c.authenticated and c.shared_advertised))
	for c in others:assert(c.enable_shared())
	await until(func():return others.all(func(c):return c.shared_enabled))
	await play(2);await play(4)
	for c in others:c.close()
	lobby.queue_free();await process_frame;server.stop()
	print("NATIVE_SHARED_LOBBY PASS actual native UI on genuine local 2v2/4v4 sockets, real controls, owner restrictions, unranked result")
	quit()

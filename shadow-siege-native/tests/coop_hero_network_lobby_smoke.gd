extends SceneTree
var server:SiegeCoopHeroLabServer
var lobby:SiegeCoopHeroNetworkLobby
var peers:Array[SiegeCoopHeroLabClient]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();lobby.client.poll()
	for c in peers:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1800)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"missing actual co-op lobby network state")
func tap(cell:Vector2i)->void:
	var e:=InputEventScreenTouch.new();e.index=0;e.position=lobby.arena.point(Vector2(cell));e.pressed=true;lobby.arena._gui_input(e);e.pressed=false;lobby.arena._gui_input(e)
func action(c:SiegeCoopHeroLabClient,op:String,args:Dictionary={})->void:
	assert(c.action_coop(op,args));await until(func():return not c.coop_pending)
func play(size:int,hard:bool)->void:
	lobby.hero_buttons.yuki.pressed.emit();lobby.size_buttons[size].pressed.emit();lobby.hard_buttons[hard].pressed.emit();lobby.queue_button.pressed.emit()
	var ids:Array[String]=["akira","ren","mira"];var group:Array[SiegeCoopHeroLabClient]=[lobby.client]
	for i in range(size-1):group.append(peers[i]);assert(peers[i].queue_coop(size,ids[i],hard))
	await until(func():return lobby.in_match and group.all(func(c):return not c.coop_match_id.is_empty()),true)
	await process_frame;await process_frame
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(view.encloses(lobby.arena.get_global_rect()) and view.encloses(lobby.start_button.get_global_rect()) and view.encloses(lobby.spell_button.get_global_rect()))
	var local:=lobby.client;var row:Dictionary=server.coop_matches[local.coop_match_id];var match_game:SiegeCoopHeroMatch=row.game
	var g:=match_game.game;var own_seat:int=local.coop_state.seat
	assert(local.coop_state.own.id=="yuki" and lobby.arena.state.heroes.size()==size)
	assert(int(local.coop_state.team_xp)==g.earned_xp and int(local.coop_state.xp_per_level)==SiegeHeroDefenseBattle.XP_PER_LEVEL)
	assert(lobby.solo_stats.level.meter.visible and lobby.solo_stats.level.label.text=="TEAM LV %d"%g.hero_level and lobby.solo_stats.shrine.meter.value==1.0)
	for card in lobby.solo_stats.values():assert(view.encloses(card.panel.get_global_rect()))
	var old_frame:=local.coop_state.duplicate(true);old_frame.erase("team_xp")
	lobby.refresh_battle_hud(old_frame);assert(not lobby.solo_stats.level.meter.visible)
	lobby.refresh_battle_hud(local.coop_state);assert(lobby.solo_stats.level.meter.visible)
	for kind in ["edge","focus"]:
		lobby.gear_buttons[kind].pressed.emit();await until(func():return not local.coop_pending)
	assert(g.seat_state(own_seat).gold==40)
	for c in group.slice(1):
		await action(c,"equip",{"kind":"edge"});await action(c,"equip",{"kind":"focus"});await action(c,"ready")
	lobby.start_button.pressed.emit();await until(func():return not local.coop_pending);await until(func():return g.phase=="wave",true)
	var human_moves:=0;var human_casts:=0
	for tick in range(10000):
		if group.all(func(c):return not c.coop_result.is_empty()):break
		if match_game.finished:
			await pump(true);continue
		if g.phase=="build":
			for c in group:
				if c==local:
					for kind in ["edge","focus","stride"]:
						if not lobby.gear_buttons[kind].disabled:lobby.gear_buttons[kind].pressed.emit();await until(func():return not local.coop_pending)
					lobby.start_button.pressed.emit();await until(func():return not local.coop_pending)
				else:
					for kind in ["edge","focus","stride"]:await action(c,"equip",{"kind":kind})
					await action(c,"ready")
		elif not g.enemies.is_empty():
			var enemy:Dictionary=g.enemies[0]
			for e in g.enemies:
				if e.progress>enemy.progress:enemy=e
			var cell:=Vector2i(g.point(enemy).round())
			for c in group:
				var seat:int=c.coop_state.seat;var s:=g.seat_state(seat)
				if s.move_cd<=0 and g.path_cells.has(cell) and s.cell!=[cell.x,cell.y]:
					if c==local:tap(cell);await until(func():return not local.coop_pending);human_moves+=1
					else:await action(c,"move",{"x":cell.x,"y":cell.y})
				if s.skill_cd<=0 and (g.enemies.size()>=2 or g.wave>=4):
					if c==local:
						if not lobby.spell_button.disabled:lobby.spell_button.pressed.emit();tap(cell);await until(func():return not local.coop_pending);human_casts+=1
					else:await action(c,"cast",{"x":cell.x,"y":cell.y})
		await pump(true)
	assert(not lobby.in_match and group.all(func(c):return c.coop_result.get("won",false)) and human_moves>0 and human_casts>0 and g.seat_state(own_seat).casts>0)
	assert(server.ladder.matches.is_empty() and server.team_ladder.matches.is_empty())
	print("COOP LOCAL UI REAL ",size," clients, actual user taps / casts ",human_moves," / ",human_casts," ",local.coop_result)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeCoopHeroLabServer.new(data,SiegeRankedLadder.new("user://coop-lobby-net-accounts.json"));assert(server.start(0)==OK)
	lobby=SiegeCoopHeroNetworkLobby.new();lobby.setup_network(data,"yuki",server.port(),"user://coop-lobby-human.json");root.add_child(lobby);lobby.size=Vector2(720,1280);await process_frame
	lobby.connect_button.pressed.emit()
	for i in range(3):
		var c:=SiegeCoopHeroLabClient.new("user://coop-lobby-peer-%d.json"%i);peers.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and peers.all(func(c):return c.connected))
	lobby.name_field.text="Real Coop UI";lobby.register_button.pressed.emit()
	for i in range(3):assert(peers[i].register_player("Real Coop Peer %d"%i))
	await until(func():return lobby.client.coop_enabled and peers.all(func(c):return c.authenticated and c.coop_advertised))
	for c in peers:assert(c.enable_coop())
	await until(func():return peers.all(func(c):return c.coop_enabled))
	await play(2,false);await play(4,true)
	for c in peers:c.close()
	lobby.queue_free();await process_frame;server.stop()
	print("NATIVE_COOP_HERO_NETWORK_LOBBY PASS actual real 2/4 peer native lobby, user touch gear/move/spells, same genuine result and no RP")
	quit()

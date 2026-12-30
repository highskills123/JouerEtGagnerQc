extends SceneTree
var server:SiegeCoopHeroLabServer
var clients:Array[SiegeCoopHeroLabClient]=[]
func _initialize()->void:call_deferred("run")
func pump(ticking:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if ticking:server.advance_tick()
	OS.delay_msec(1)
func until(check:Callable,ticking:bool=false,limit:int=2500)->void:
	for i in range(limit):
		pump(ticking)
		if check.call():return
	print("COOP DEBUG ",server.coop_queue," matches ",server.coop_matches.keys()," tick ",server.server_tick)
	for c in clients:print("CLIENT ",c.coop_enabled," queued ",c.coop_queue_size," id ",c.coop_match_id," status ",c.status)
	for row in server.coop_matches.values():
		for i in range(row.game.game.team_size):
			var f:Dictionary=JSON.parse_string(JSON.stringify(row.game.frame(i)));print("FRAME ",i," valid ",clients[i].frame_valid(f)," ",f)
	assert(false,"Missing cooperative network state")
func send_action(c:SiegeCoopHeroLabClient,op:String,fields:Dictionary={})->void:
	assert(c.action_coop(op,fields))
	until(func():return not c.coop_pending)
func play(size:int,hard:bool)->void:
	var ids:Array[String]=["akira","yuki","ren","mira"];var group:=clients.slice(0,size)
	for i in range(size):assert(group[i].queue_coop(size,ids[i],hard))
	until(func():return group.all(func(c):return not c.coop_match_id.is_empty()),true)
	var expected:Dictionary={}
	for i in range(size):expected[group[i].identity.id]=ids[i]
	group.sort_custom(func(a,b):return int(a.coop_state.seat)<int(b.coop_state.seat))
	for i in range(size):ids[i]=expected[group[i].identity.id]
	var mid:String=group[0].coop_match_id
	var row:Dictionary=server.coop_matches[mid];var game:SiegeCoopHeroMatch=row.game
	assert(game.game.team_size==size)
	for i in range(size):
		var c:SiegeCoopHeroLabClient=group[i]
		assert(c.coop_match_id==mid and c.coop_state.seat==i and c.coop_state.own.id==ids[i])
		send_action(c,"equip",{"kind":"edge"});send_action(c,"equip",{"kind":"focus"})
		assert(game.game.seat_state(i).gold==40)
	var original:=game.game.seat_state(1)
	# Client fields cannot impersonate an ally or submit a result.
	assert(group[0].send({"op":"coop_action","match_id":mid,"command":{"op":"equip","seq":2,"kind":"edge","seat":1}}))
	until(func():return game.next_seq[0]==2)
	assert(game.game.seat_state(1)==original)
	for c in group:send_action(c,"ready")
	until(func():return game.game.phase=="wave",true)
	# Genuine separate reconnect, authenticated by the same saved token;
	# the actual shared wave pauses until the peer returns.
	var reconnect:SiegeCoopHeroLabClient=group[1];var tick_before:=game.tick
	reconnect.close();until(func():return row.offline.has(1),true)
	var paused_tick:=game.tick
	for i in range(6):pump(true)
	assert(game.tick==paused_tick and paused_tick>=tick_before)
	assert(reconnect.reconnect()==OK)
	until(func():return reconnect.coop_enabled and reconnect.coop_match_id==mid and not row.offline.has(1),true)
	assert(reconnect.coop_state.own.id==ids[1] and reconnect.coop_seq==3)
	var saw_ice:=false;var saw_live:=false
	for step in range(9000):
		if group.all(func(c):return not c.coop_result.is_empty()):break
		if game.finished:
			pump(true);continue
		var b:=game.game
		if b.phase=="build":
			for i in range(size):
				var c:SiegeCoopHeroLabClient=group[i]
				for kind in ["edge","focus","stride"]:send_action(c,"equip",{"kind":kind})
				send_action(c,"ready")
		elif not b.enemies.is_empty():
			saw_live=true
			var enemy:Dictionary=b.enemies[0]
			for e in b.enemies:
				if e.progress>enemy.progress:enemy=e
			var cell:=Vector2i(b.point(enemy).round())
			for i in range(size):
				var c:SiegeCoopHeroLabClient=group[i];var own:Dictionary=b.seat_state(i)
				if own.move_cd<=0 and b.path_cells.has(cell) and own.cell!=[cell.x,cell.y]:send_action(c,"move",{"x":cell.x,"y":cell.y})
				if own.skill_cd<=0 and (b.enemies.size()>=2 or b.wave>=4):send_action(c,"cast",{"x":cell.x,"y":cell.y})
		pump(true)
		for c in group:
			for p in c.coop_state.get("projectiles",[]):
				if p.get("hero_ice",false):saw_ice=true
	assert(saw_live and saw_ice and game.finished and group.all(func(c):return not c.coop_result.is_empty() and c.coop_result.won and c.coop_result.size==size))
	assert(server.ladder.matches.is_empty() and server.team_ladder.matches.is_empty())
	for c in group:assert(c.profile.rating==1000 and c.coop_result==group[0].coop_result)
	print("COOP NETWORK REAL ",size," independent WebSocket clients; reconnect, ",group[0].coop_result)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeCoopHeroLabServer.new(data,SiegeRankedLadder.new("user://coop-network-isolated.json"));assert(server.start(0)==OK)
	for i in range(4):
		var c:=SiegeCoopHeroLabClient.new("user://coop-network-peer-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	until(func():return clients.all(func(c):return c.connected))
	for i in range(4):assert(clients[i].register_player("Coop Peer %d"%i))
	until(func():return clients.all(func(c):return c.authenticated and c.coop_advertised))
	for c in clients:assert(c.enable_coop())
	until(func():return clients.all(func(c):return c.coop_enabled))
	play(2,false);play(4,true)
	for c in clients:c.close()
	server.stop()
	print("NATIVE_COOP_HERO_NETWORK PASS real local 2/4-peer co-op, authentic reconnect, exact common result, no ranked points")
	quit()

extends SceneTree
var server:SiegeRuneDraftLabServer
var clients:Array[SiegeRuneDraftLabClient]=[]
func _initialize()->void:call_deferred("run")
func pump(ticking:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if ticking:server.advance_tick()
	OS.delay_msec(1)
func until(check:Callable,ticking:bool=false,limit:int=3000)->void:
	for i in range(limit):
		pump(ticking)
		if check.call():return
	print("DRAFT NETWORK DIAG ",server.draft_queue," matches ",server.draft_matches.keys())
	for c in clients:print(c.authenticated," ",c.draft_enabled," queued ",c.queued," ",c.draft_match_id," ",c.status)
	for row in server.draft_matches.values():
		for seat in range(2):
			var f:Dictionary=JSON.parse_string(JSON.stringify(row.game.frame(seat)));f.rival_offline_ticks=0
			print("FRAME VALID ",SiegeRuneDraftWire.frame(f)," ",JSON.stringify(f).left(1500))
	assert(false,"Missing real draft network state")
func send_action(c:SiegeRuneDraftLabClient,op:String,fields:Dictionary={})->void:
	var m:SiegeRuneDraftMatch=server.draft_matches[c.draft_match_id].game;var seat:=int(c.draft_state.player_seat)
	if m.count[seat]>=m.ACTIONS_PER_TICK and m.last_tick[seat]==m.tick:pump(true)
	assert(c.action_draft(op,fields));until(func():return not c.draft_pending)
func best(b:SiegeRuneDraftBattle,kind:String)->Vector2i:
	var reach:=float(b.data.towers[kind].range);var cell:=Vector2i(-1,-1);var score:=0.0
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var p:=Vector2i(x,y)
			if b.path_cells.has(p) or not b.tower_at(p).is_empty():continue
			var n:=0.0
			for at in b.path:
				if Vector2(p).distance_to(at)<=reach:n+=1.0
			if n>score:score=n;cell=p
	return cell
func buy(c:SiegeRuneDraftLabClient,b:SiegeRuneDraftBattle,kind:String)->void:
	if b.gold<int(b.data.towers[kind].cost) or b.towers.size()>=b.guardian_capacity:return
	var p:=best(b,kind);var g:=b.gold;var n:=b.towers.size()
	assert(p.x>=0);send_action(c,"build",{"kind":kind,"x":p.x,"y":p.y})
	assert(b.gold==g-int(b.data.towers[kind].cost) and b.towers.size()==n+1)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRuneDraftLabServer.new(data,SiegeRankedLadder.new("user://draft-network-isolated.json"));assert(server.start(0)==OK)
	for i in range(2):
		var c:=SiegeRuneDraftLabClient.new("user://draft-network-peer-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	until(func():return clients.all(func(c):return c.connected))
	for i in range(2):assert(clients[i].register_player("Draft Peer %d"%i))
	until(func():return clients.all(func(c):return c.authenticated and c.draft_advertised))
	for c in clients:assert(c.enable_draft())
	until(func():return clients.all(func(c):return c.draft_enabled))
	assert(clients[0].queue_draft(738,false) and clients[1].queue_draft(15,false))
	until(func():return clients.all(func(c):return c.queued),true)
	assert(server.draft_matches.is_empty())
	assert(clients[1].leave_draft());until(func():return not clients[1].queued)
	assert(clients[1].queue_draft(738,false))
	until(func():return clients.all(func(c):return not c.draft_match_id.is_empty()),true)
	clients.sort_custom(func(a,b):return int(a.draft_state.player_seat)<int(b.draft_state.player_seat))
	var mid:=clients[0].draft_match_id;assert(clients[1].draft_match_id==mid)
	var row:Dictionary=server.draft_matches[mid];var m:SiegeRuneDraftMatch=row.game
	assert(clients[0].draft_state.offers==clients[1].draft_state.offers and clients[0].draft_state.gold==clients[1].draft_state.gold)
	var rival_before:=m.boards[1].gold
	assert(clients[0].send({"op":"draft_action","match_id":mid,"command":{"op":"build","seq":0,"kind":"blade","x":2,"y":3,"seat":1}}))
	for i in range(10):pump()
	assert(m.boards[1].gold==rival_before and m.next_seq[0]==0)
	var checked_reconnect:=false;var waves:=0;var saw_arrow:=false
	for step in range(14000):
		if clients.all(func(c):return not c.draft_result.is_empty()):break
		if m.finished:pump(true);continue
		if m.phase=="build":
			for seat in range(2):
				var b:=m.boards[seat];var c:=clients[seat]
				if m.ready.has(seat):continue
				var kind:=b.offers[seat%b.offers.size()]
				send_action(c,"draft",{"kind":kind})
				for id in [kind,"spirit","blade"]:buy(c,b,id)
				while b.towers.size()<8 and b.gold>=125:buy(c,b,"spirit")
				send_action(c,"ready")
			pump(true);waves+=1
			if not checked_reconnect:
				var c:=clients[1]
				c.close();until(func():return row.offline.has(1),true)
				var stopped:=m.tick
				for i in range(8):pump(true)
				assert(m.tick==stopped and clients[0].draft_state.rival_offline_ticks>0)
				assert(c.reconnect()==OK)
				until(func():return c.draft_enabled and c.draft_match_id==mid and not row.offline.has(1),true)
				assert(c.draft_state.player_seat==1 and c.draft_seq==m.next_seq[1])
				checked_reconnect=true
		else:
			for seat in range(2):
				var b:=m.boards[seat]
				if b.phase=="wave" and b.skill_cd<=0 and not b.enemies.is_empty():
					var p:=Vector2i(b.point(b.enemies[0]).round())
					send_action(clients[seat],"cast",{"x":p.x,"y":p.y})
			pump(true)
			for c in clients:
				if not c.draft_state.get("projectiles",[]).is_empty():saw_arrow=true
	assert(checked_reconnect and saw_arrow and waves==8 and m.finished)
	var normalized:Dictionary=JSON.parse_string(JSON.stringify(m.result))
	assert(clients.all(func(c):return not c.draft_result.is_empty() and c.draft_result==normalized))
	for c in clients:
		var bad:=c.draft_state.duplicate(true);bad.rival_gold=99999
		assert(not SiegeRuneDraftWire.frame(bad))
		var wrong:=normalized.duplicate(true);wrong.winner=1-int(normalized.winner)
		assert(not SiegeRuneDraftWire.result(wrong,c.draft_state))
	assert(m.result.score[0][0]==8 and m.result.score[1][0]==8 and m.result.drafted[0]!=m.result.drafted[1])
	assert(server.ladder.matches.is_empty() and server.team_ladder.matches.is_empty())
	for c in clients:assert(c.profile.rating==1000)
	# A second real private match proves a disconnect expiry is a forfeit,
	# with no ladder change and no claim of completed gameplay.
	for c in clients:assert(c.queue_draft(15,true))
	until(func():return clients.all(func(c):return not c.draft_match_id.is_empty()),true)
	clients.sort_custom(func(a,b):return int(a.draft_state.player_seat)<int(b.draft_state.player_seat))
	var mid2:=clients[0].draft_match_id;var row2:Dictionary=server.draft_matches[mid2]
	clients[1].close();until(func():return row2.offline.has(1),true)
	until(func():return clients[0].draft_match_id.is_empty(),true,SiegeRankedServer.RECONNECT_TICKS+100)
	assert(clients[0].draft_result.winner==0 and clients[0].draft_result.reason=="opponent_disconnected")
	assert(server.ladder.matches.is_empty() and server.team_ladder.matches.is_empty())
	for c in clients:c.close()
	server.stop()
	print("NATIVE_RUNE_DRAFT_NETWORK PASS actual two authenticated independent WebSockets, same seed, different legal paid draft, reconnect pause, true eight-wave result, unchanged RP ",m.result)
	quit()

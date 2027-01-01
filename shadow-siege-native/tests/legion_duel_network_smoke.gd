extends SceneTree
var server:SiegeLegionLabServer
var clients:Array[SiegeLegionLabClient]=[]
var acks:Array[Dictionary]=[]
var errors:Array[String]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1500)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"missing actual solo Legion network state")
func action(c:SiegeLegionLabClient,op:String,args:Dictionary={},accepted:bool=true)->void:
	var before:=acks.size()
	assert(c.action_legion(op,args));await until(func():return not c.legion_pending)
	assert(acks.size()==before+1 and acks.back().ok==accepted)
	if op=="send" and accepted:assert(SiegeLegionWire.raid_receipt(acks.back().receipt,1,int(c.legion_state.team),6))
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeLegionLabServer.new(data,SiegeRankedLadder.new("user://legion-duel-net.json"));assert(server.start(0)==OK)
	for i in range(2):
		var c:=SiegeLegionLabClient.new("user://legion-duel-client-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
		c.event_received.connect(func(e):
			if e.get("event")=="error":errors.append(str(e.reason))
			if e.get("event")=="legion_ack":acks.append(e.response))
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(2):assert(clients[i].register_player("Duel Seat %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.advertised and c.duel_advertised))
	# Exactly the old 4v4 capability request; cannot negotiate a solo room.
	clients[1].duel_advertised=false;clients[0].recap_advertised=false
	for c in clients:assert(c.enable_legion())
	await until(func():return clients.all(func(c):return c.enabled))
	assert(clients[0].duel_enabled and not clients[1].duel_enabled and not clients[0].recap_enabled and clients[1].recap_enabled)
	assert(not clients[1].queue_legion("DUEL",1,"free",6,1))
	assert(clients[1].send({"op":"legion_queue","room":"DUEL","team":1,"policy":"free","rounds":6,"size":1}))
	await until(func():return "legion_duel_unavailable" in errors)
	assert(clients[0].queue_legion("DUEL",0,"free",6,1));await until(func():return not clients[0].queued.is_empty())
	assert(clients[1].queue_legion("DUEL",1,"free",6))
	await until(func():return "legion_room_rules" in errors)
	assert(server.legion_matches.is_empty())
	clients[1].duel_advertised=true;assert(clients[1].enable_legion());await until(func():return clients[1].duel_enabled)
	assert(clients[1].queue_legion("DUEL",1,"free",6,1))
	await until(func():return clients.all(func(c):return not c.legion_match_id.is_empty()),true)
	var mid:=clients[0].legion_match_id;var m:SiegeLegionMatch=server.legion_matches[mid].game
	assert(m.team_size==1 and clients.all(func(c):return int(c.legion_geometry.team_size)==1 and c.legion_geometry.combined.map(func(v):return int(v))==[29,23]))
	for c in clients:
		for pair in [[10,"bulwark"],[20,"ranger"],[30,"arcanist"],[40,"vanguard"]]:await action(c,"recruit",{"slot":pair[0],"kind":pair[1]})
		await action(c,"worker");await action(c,"ready")
	await until(func():return m.phase=="wave",true)
	var second:=clients[1];second.close()
	for i in range(20):await pump(true)
	assert(second.connect_local(server.port())==OK)
	await until(func():return second.enabled and second.duel_enabled and second.legion_match_id==mid,true)
	assert(int(second.legion_state.team)==1 and int(second.legion_state.seat)==0)
	var planned:=0;var sent:=false
	for tick in range(18000):
		if m.finished:
			await pump()
			if clients.all(func(c):return not c.legion_result.is_empty()):break
		elif m.phase=="build" and m.boards[0].wave>planned:
			planned=m.boards[0].wave;await until(func():return clients.all(func(c):return int(c.legion_state.wave)==planned and c.legion_state.phase=="build"),true)
			assert(not clients[0].legion_state.has("round_recap") and int(clients[1].legion_state.round_recap.wave)==planned)
			assert(int(clients[1].legion_state.round_recap.lumber_earned)==int(m.recap(1).lumber_earned))
			for c in clients:
				var f:=c.legion_state;var cash:=int(f.gold);var owned:int=f.own_fighters.size()
				if int(f.lumber)>=110:
					await action(c,"send",{"kind":"armor","gate":1},false)
					await action(c,"send",{"kind":"armor","gate":0});sent=true
				for pad in [45,55,60,65]:
					if owned>=8 or cash<100:break
					if f.own_fighters.any(func(r):return int(r.pad)==pad):continue
					await action(c,"recruit",{"slot":pad,"kind":"vanguard"});owned+=1;cash-=100
				await action(c,"ready")
		for i in range(3):server.advance_tick()
		await pump()
	assert(m.finished and sent and m.boards[0].wave==6 and m.boards[1].wave==6 and clients[0].legion_result==clients[1].legion_result and not clients[0].legion_result.is_empty() and server.ladder.matches.is_empty())
	for c in clients:c.close()
	server.stop()
	print("LEGION_DUEL_NETWORK PASS true 2-client private 1v1, capability & size mismatch rejected, reconnect, exact paid raid, six waves and common host result, no RP")
	quit()

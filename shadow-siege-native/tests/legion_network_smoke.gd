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
	assert(false,"missing actual Legion Camps network state")
func action(c:SiegeLegionLabClient,op:String,args:Dictionary={},accepted:bool=true)->void:
	var before:=acks.size()
	assert(c.action_legion(op,args));await until(func():return not c.legion_pending)
	assert(acks.size()==before+1 and acks.back().ok==accepted,"actual host action %s %s"%[op,acks.back()])
	if op=="send" and accepted:
		var f:=c.legion_state;var n:=int(c.legion_geometry.team_size);var receipt:Dictionary=acks.back().receipt
		assert(SiegeLegionWire.raid_receipt(receipt,n,int(f.team)*n+int(f.seat),int(f.rounds)))
		assert(receipt.kind==args.kind and int(receipt.gate)==int(args.gate))
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeLegionLabServer.new(data,SiegeRankedLadder.new("user://legion-network-accounts.json"));assert(server.start(0)==OK)
	for i in range(8):
		var c:=SiegeLegionLabClient.new("user://legion-network-peer-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
		c.event_received.connect(func(e):
			if e.get("event")=="error":errors.append(str(e.reason))
			if e.get("event")=="legion_ack":acks.append(e.response))
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(8):
		if not clients[i].authenticated:assert(clients[i].register_player("Legion Seat %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.advertised))
	# Authenticated older client cannot join without explicit negotiation.
	assert(clients[7].send({"op":"legion_queue","room":"CAMPS","team":1,"policy":"random","rounds":6}))
	await until(func():return "legion_unavailable" in errors)
	for c in clients:assert(c.enable_legion())
	await until(func():return clients.all(func(c):return c.enabled))
	assert(clients[0].queue_legion("CAMPS",0,"random",6))
	await until(func():return not clients[0].queued.is_empty())
	assert(clients[7].queue_legion("CAMPS",1,"free",6))
	await until(func():return "legion_room_rules" in errors)
	assert(clients[7].queue_legion("CAMPS",1,"random",30))
	var prev:=errors.size();await until(func():return errors.size()>prev)
	assert(server.legion_matches.is_empty() and server.legion_queue.size()==1)
	assert(clients[0].send({"op":"ranked_queue"}));await until(func():return "legion_lab_only" in errors)
	for i in range(1,8):
		assert(clients[i].queue_legion("CAMPS",i/4,"random",6))
		await until(func():return not clients[i].queued.is_empty())
	await until(func():return clients.all(func(c):return not c.legion_match_id.is_empty()),true)
	var mid:=clients[0].legion_match_id;var m:SiegeLegionMatch=server.legion_matches[mid].game
	var seed_choices:Array=clients[0].legion_state.choices.duplicate()
	assert(clients.all(func(c):return c.legion_match_id==mid and c.legion_geometry.combined.map(func(v):return int(v))==[57,36]))
	for i in range(8):
		var c:=clients[i];assert(int(c.legion_state.team)==i/4 and int(c.legion_state.seat)==i%4 and c.legion_state.choices==clients[(i+4)%8].legion_state.choices)
		var cash:=int(c.legion_state.gold);var bought:=0
		for pad in [10,20,30,40]:
			var picks:Array=c.legion_state.choices.duplicate()
			if pad==10:picks=picks.filter(func(k):return k in SiegeLegionDraft.FRONTLINE)
			if pad==20:picks=picks.filter(func(k):return k in SiegeLegionDraft.RANGED)
			picks.sort_custom(func(a,b):return int(SiegeVanguardBoard.role_spec(a).cost)<int(SiegeVanguardBoard.role_spec(b).cost))
			var price:=int(SiegeVanguardBoard.role_spec(picks[0]).cost)
			if cash-price<60:break
			await action(c,"recruit",{"slot":pad,"kind":picks[0]});cash-=price;bought+=1
		assert(bought>=3 and cash>=60)
		await action(c,"worker")
		await action(c,"ready")
	await until(func():return m.phase=="wave",true)
	# Actual reconnection preserves account, seat, geometry and private sequence.
	var rejoin:=clients[6];var old_seq:=rejoin.legion_seq;rejoin.close()
	for i in range(20):await pump(true)
	assert(rejoin.connect_local(server.port())==OK)
	await until(func():return rejoin.enabled and not rejoin.legion_match_id.is_empty() and int(rejoin.legion_state.tick)>20,true)
	assert(rejoin.legion_match_id==mid and int(rejoin.legion_state.seat)==2 and int(rejoin.legion_state.team)==1 and rejoin.legion_seq==old_seq)
	var planned:=0;var sent:=false
	# Tick only host; each of eight actual WebSocket peers receives and
	# chooses purchases using its own snapshot, never the server wallets.
	for tick in range(16000):
		if m.finished:
			await pump()
			if clients.all(func(c):return not c.legion_result.is_empty()):break
		elif m.phase=="build" and m.boards[0].wave>planned:
			planned=m.boards[0].wave
			await until(func():return clients.all(func(c):return c.legion_state.phase=="build" and int(c.legion_state.wave)==planned),true)
			if planned==1:
				var changed:Array=clients[0].legion_state.choices.duplicate();changed.sort();seed_choices.sort();assert(changed!=seed_choices)
			for c in clients:
				var f:=c.legion_state
				assert(not f.camps[1-int(f.team)].has("gold") and not f.camps[1-int(f.team)].has("choices"))
				var cash:=int(f.gold)
				if int(f.lumber)>=110:
					await action(c,"send",{"kind":"armor","gate":(int(f.seat)+1)%4});sent=true
				var options:Array=f.choices.duplicate();options.sort_custom(func(a,b):return int(SiegeVanguardBoard.role_spec(a).cost)<int(SiegeVanguardBoard.role_spec(b).cost))
				var kind:String=options[0];var cost:=int(SiegeVanguardBoard.role_spec(kind).cost)
				var count:int=f.own_fighters.size()
				for pad in [10,20,30,40,45,55,60,65]:
					if count>=8 or cash<cost:break
					if f.own_fighters.any(func(r):return int(r.pad)==pad):continue
					await action(c,"recruit",{"slot":pad,"kind":kind});cash-=cost;count+=1
				await action(c,"ready")
		# Faster simulation while continuing to pump real receivers often.
		for i in range(3):server.advance_tick()
		await pump()
	assert(m.finished and sent and clients.all(func(c):return c.legion_result==clients[0].legion_result and not c.legion_result.is_empty()))
	assert(m.score(m.boards[0])[0]==6 and m.score(m.boards[1])[0]==6 and server.ladder.matches.is_empty())
	for c in clients:c.close()
	server.stop()
	print("LEGION_NETWORK PASS eight authenticated independent loopback WebSocket clients, mirrored drafts, mismatched room denied, reconnect same seat, paid fighters, lumber raids, full six waves and common result; no ranked RP")
	quit()

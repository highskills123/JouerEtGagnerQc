extends SceneTree
var server:SiegeRankedServer
var a:SiegeRankedClient
var b:SiegeRankedClient
var raw:=WebSocketPeer.new()
var events:Array[Dictionary]=[]
var raw_events:Array[Dictionary]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();a.poll();b.poll();raw.poll()
	while raw.get_available_packet_count()>0:
		var value=JSON.parse_string(raw.get_packet().get_string_from_utf8())
		if value is Dictionary:raw_events.append(value)
	if tick:server.advance_tick()
	OS.delay_msec(1)
func until(check:Callable,tick:bool=false,limit:int=2500)->void:
	for i in range(limit):
		pump(tick)
		if check.call():return
	assert(false,"Missing real Moonbridge network state")
func raw_event(name:String)->Dictionary:
	for e in raw_events:
		if e.get("event")==name:return e
	return {}
func action(c:SiegeRankedClient,op:String,fields:Dictionary={})->void:
	assert(c.action(op,fields))
	until(func():return not c.pending,true)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var ladder:=SiegeRankedLadder.new("user://moonbridge-network-ladder.json")
	server=SiegeRankedServer.new(data,ladder);assert(server.start(0)==OK)
	a=SiegeRankedClient.new("user://moon-a.json");b=SiegeRankedClient.new("user://moon-b.json")
	a.event_received.connect(func(e):if e.get("event") in ["match_start","match_end","opponent_reconnected"]:events.append(e))
	assert(a.connect_local(server.port())==OK and b.connect_local(server.port())==OK and raw.connect_to_url("ws://127.0.0.1:%d"%server.port())==OK)
	until(func():return a.connected and b.connected and raw.get_ready_state()==WebSocketPeer.STATE_OPEN)
	assert(a.register_player("Moon Defender A") and b.register_player("Moon Defender B"))
	raw.send_text(JSON.stringify({"op":"register","name":"Legacy Rival","ruleset":SiegeRankedDuel.RULESET}))
	until(func():return a.moonbridge_acknowledged and b.moonbridge_acknowledged and not raw_event("registered").is_empty())
	var saved:=FileAccess.get_file_as_string("user://moonbridge-network-ladder.json")
	assert(a.create_room(SiegeRankedDuel.MOONBRIDGE_RULESET))
	until(func():return not a.room_code.is_empty())
	assert(a.room_ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET)
	var code:=a.room_code
	raw.send_text(JSON.stringify({"op":"join_room","code":code}))
	until(func():return raw_event("error").get("reason")=="arena_update_required")
	assert(server.rooms.has(code) and server.matches.is_empty() and raw_event("match_start").is_empty())
	assert(b.join_room(code));until(func():return not a.match_id.is_empty() and a.match_id==b.match_id)
	var mid:=a.match_id
	assert(a.state.ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET and b.state.ruleset==a.state.ruleset and not a.match_ranked and not b.match_ranked)
	assert(server.matches[mid].duel.boards[0].map.name=="Moonbridge")
	# Real valid placements use Moonbridge, not Crossroads. A blocked road
	# remains illegal; both clients' actual gold and towers stay independent.
	action(a,"place",{"kind":"spirit","x":9,"y":0})
	assert(a.state.towers.is_empty())
	for t in [[3,2,"spirit"],[4,5,"spirit"],[6,3,"frost"],[6,4,"spirit"],[7,2,"prism"],[5,1,"blade"]]:
		action(a,"place",{"kind":t[2],"x":t[0],"y":t[1]})
	until(func():return a.state.towers.size()==6,true)
	assert(b.state.towers.is_empty())
	# Old software holding valid credentials cannot resume this map or send
	# actions, and its disconnect does not extend the original grace.
	var creds:=b.identity.duplicate()
	b.close();until(func():return server.peer_for(creds.id)<0,true)
	var seat:=int(b.state.seat);var deadline:int=server.matches[mid].offline[seat]
	raw.close();until(func():return raw.get_ready_state()==WebSocketPeer.STATE_CLOSED)
	raw=WebSocketPeer.new();raw_events.clear()
	assert(raw.connect_to_url("ws://127.0.0.1:%d"%server.port())==OK)
	until(func():return raw.get_ready_state()==WebSocketPeer.STATE_OPEN)
	raw.send_text(JSON.stringify({"op":"auth","ruleset":SiegeRankedDuel.RULESET,"id":creds.id,"token":creds.token}))
	until(func():return not raw_event("authenticated").is_empty(),true)
	raw.send_text(JSON.stringify({"op":"action","command":{"op":"ready","seq":0}}))
	until(func():return raw_event("error").get("reason")=="arena_update_required",true)
	assert(raw_event("match_start").is_empty() and raw_event("state").is_empty() and server.matches[mid].offline[seat]==deadline)
	raw.close();until(func():return server.peer_for(creds.id)<0,true)
	assert(server.matches[mid].offline[seat]==deadline)
	assert(b.reconnect()==OK);until(func():return b.moonbridge_acknowledged and b.state.ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET and not server.matches[mid].offline.has(seat),true)
	assert(b.match_id==mid and int(b.state.seat)==seat)
	action(a,"ready");action(b,"ready")
	var projectile:=false
	var prepared:Array[int]=[]
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		pump(true)
		if not a.state.get("projectiles",[]).is_empty():projectile=true
		if a.match_id.is_empty() and b.match_id.is_empty():break
		if a.state.phase=="build" and int(a.state.wave)>0 and int(a.state.wave) not in prepared:
			prepared.append(int(a.state.wave))
			if int(a.state.wave)==1:action(a,"place",{"kind":"flame","x":8,"y":4})
			if int(a.state.wave)==2:action(a,"place",{"kind":"glacier","x":8,"y":5})
			action(a,"ready")
		if b.state.phase=="build" and not b.pending:b.action("ready")
	assert(projectile and a.match_id.is_empty() and b.match_id.is_empty())
	var result:Dictionary={}
	for e in events:
		if e.get("event")=="match_end":result=e
	assert(not result.is_empty() and not result.ranked and result.score.ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET and result.result.winner==result.seat)
	assert(a.profile.rating==1000 and b.profile.rating==1000 and ladder.matches.is_empty() and FileAccess.get_file_as_string("user://moonbridge-network-ladder.json")==saved)
	a.close();b.close();server.stop()
	print("NATIVE_MOONBRIDGE_NETWORK PASS real two-client unranked arena, rejected legacy join and resume, unchanged reconnect deadline, exact authoritative map and projectile combat, genuine victory and no Elo change")
	quit()

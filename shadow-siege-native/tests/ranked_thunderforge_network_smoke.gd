extends SceneTree
var server:SiegeRankedServer
var a:SiegeRankedClient
var b:SiegeRankedClient
var old:=WebSocketPeer.new()
var old_events:Array[Dictionary]=[]
var ends:Array[Dictionary]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();a.poll();b.poll();old.poll()
	while old.get_available_packet_count()>0:
		var e=JSON.parse_string(old.get_packet().get_string_from_utf8())
		if e is Dictionary:old_events.append(e)
	if tick:server.advance_tick()
	OS.delay_msec(1)
func until(check:Callable,tick:bool=false,limit:int=2200)->void:
	for i in range(limit):
		pump(tick)
		if check.call():return
	assert(false,"Missing Thunderforge WebSocket evidence")
func old_event(kind:String)->Dictionary:
	for e in old_events:
		if e.get("event")==kind:return e
	return {}
func action(c:SiegeRankedClient,op:String,fields:Dictionary={})->void:
	assert(c.action(op,fields));until(func():return not c.pending,true)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var ladder:=SiegeRankedLadder.new("user://thunderforge-friend-ladder.json")
	server=SiegeRankedServer.new(data,ladder);assert(server.start(0)==OK)
	a=SiegeRankedClient.new("user://thunderforge-a.json");b=SiegeRankedClient.new("user://thunderforge-b.json")
	a.event_received.connect(func(e):if e.get("event")=="match_end":ends.append(e))
	assert(a.connect_local(server.port())==OK and b.connect_local(server.port())==OK and old.connect_to_url("ws://127.0.0.1:%d"%server.port())==OK)
	until(func():return a.connected and b.connected and old.get_ready_state()==WebSocketPeer.STATE_OPEN)
	assert(a.register_player("Forge Defender") and b.register_player("Forge Rival"))
	old.send_text(JSON.stringify({"op":"register","name":"Moon Legacy","ruleset":SiegeRankedDuel.RULESET}))
	until(func():return a.thunderforge_acknowledged and b.thunderforge_acknowledged and not old_event("registered").is_empty())
	old.send_text(JSON.stringify({"op":"arena_support","ruleset":SiegeRankedDuel.MOONBRIDGE_RULESET}))
	until(func():return not old_event("arena_support").is_empty())
	var saved:=FileAccess.get_file_as_string("user://thunderforge-friend-ladder.json")
	assert(a.create_room(SiegeRankedDuel.THUNDERFORGE_RULESET))
	until(func():return not a.room_code.is_empty())
	var code:=a.room_code;assert(a.room_ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET)
	old.send_text(JSON.stringify({"op":"join_room","code":code}))
	until(func():return old_event("error").get("reason")=="arena_update_required")
	assert(server.rooms.has(code) and old_event("match_start").is_empty())
	assert(b.join_room(code));until(func():return not a.match_id.is_empty() and a.match_id==b.match_id)
	var mid:=a.match_id
	assert(a.state.ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET and b.state.ruleset==a.state.ruleset and not a.match_ranked and not b.match_ranked)
	assert(a.state.gold==820 and b.state.gold==820 and server.matches[mid].duel.boards[0].map.name=="Thunderforge")
	action(a,"move",{"x":8,"y":3})
	for t in [[3,2,"spirit"],[4,2,"frost"],[7,2,"spirit"],[7,3,"tide"],[4,4,"spirit"],[6,5,"frost"],[8,1,"prism"]]:
		action(a,"place",{"kind":t[2],"x":t[0],"y":t[1]})
	until(func():return a.state.towers.size()==7,true)
	assert(b.state.towers.is_empty())
	action(a,"ready");action(b,"ready")
	var started:Array[int]=[]
	var grounded:=0
	var max_grounded:=0
	var saw_tempest:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		pump(true)
		if a.match_id.is_empty() and b.match_id.is_empty():break
		if server.matches.has(mid):
			var board:SiegeBattle=server.matches[mid].duel.boards[int(a.state.seat)]
			max_grounded=maxi(max_grounded,board.tempest_grounded)
		for e in a.state.get("enemies",[]):
			if e.kind=="tempest":
				saw_tempest=true;assert(e.has("tempest_pose") and e.tempest_fx.size()==3)
				if float(e.tempest_fx[2])>0.0:grounded+=1
		if a.state.phase=="build" and int(a.state.wave)>0 and int(a.state.wave) not in started:
			started.append(int(a.state.wave))
			if int(a.state.wave)==1:action(a,"place",{"x":3,"y":4,"kind":"flame"})
			if int(a.state.wave)==2:
				action(a,"place",{"x":9,"y":3,"kind":"glacier"})
				action(a,"upgrade",{"x":7,"y":2})
			action(a,"ready")
		if b.state.phase=="build" and not b.pending:b.action("ready")
	assert(saw_tempest and grounded>0 and max_grounded==2 and a.match_id.is_empty() and b.match_id.is_empty())
	assert(ends.size()==1 and not ends[0].ranked and ends[0].result.winner==ends[0].seat)
	assert(a.profile.rating==1000 and b.profile.rating==1000 and ladder.matches.is_empty() and FileAccess.get_file_as_string("user://thunderforge-friend-ladder.json")==saved)
	a.close();b.close();old.close();server.stop()
	print("NATIVE_THUNDERFORGE_NETWORK PASS two independent actual friend clients, old Moonbridge-only client rejected without consuming room, genuine Tempest boss grounded twice and actual victory, no rank mutation")
	quit()

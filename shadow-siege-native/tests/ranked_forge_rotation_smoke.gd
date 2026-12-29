extends SceneTree
var server:SiegeRankedServer
var a:SiegeRankedClient
var b:SiegeRankedClient
var old:=WebSocketPeer.new()
var old_events:Array[Dictionary]=[]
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
	assert(false,"Missing ranked forge evidence")
func old_event(kind:String)->Dictionary:
	for e in old_events:
		if e.get("event")==kind:return e
	return {}
func action(c:SiegeRankedClient,op:String,fields:Dictionary={})->void:
	assert(c.action(op,fields));until(func():return not c.pending,true)
func start_duel(forge_a:bool,forge_b:bool,ruleset:String)->void:
	assert(a.request_queue_mixed(forge_a) and b.request_queue_mixed(forge_b))
	until(func():return not a.match_id.is_empty() and a.match_id==b.match_id,true)
	assert(a.match_ranked and b.match_ranked and a.state.ruleset==ruleset and b.state.ruleset==ruleset)
	assert(a.state.gold==b.state.gold and a.state.lives==10 and b.state.lives==10)
func complete()->void:
	action(a,"ready");action(b,"ready")
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		pump(true)
		if a.match_id.is_empty() and b.match_id.is_empty():break
	assert(a.match_id.is_empty() and b.match_id.is_empty())
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRankedServer.new(data,SiegeRankedLadder.new("user://ranked-forge-ladder.json"));assert(server.start(0)==OK)
	a=SiegeRankedClient.new("user://ranked-forge-a.json");b=SiegeRankedClient.new("user://ranked-forge-b.json")
	assert(a.connect_local(server.port())==OK and b.connect_local(server.port())==OK)
	until(func():return a.connected and b.connected)
	assert(a.register_player("Ranked Forge A") and b.register_player("Ranked Forge B"))
	until(func():return a.ranked_forge_available and b.ranked_forge_available)
	start_duel(true,true,SiegeRankedDuel.THUNDERFORGE_RULESET)
	assert(a.state.gold==820)
	var mid:=a.match_id;var seat:=int(b.state.seat);var creds:=b.identity.duplicate()
	b.close();until(func():return server.peer_for(creds.id)<0,true)
	var deadline:int=server.matches[mid].offline[seat]
	assert(old.connect_to_url("ws://127.0.0.1:%d"%server.port())==OK)
	until(func():return old.get_ready_state()==WebSocketPeer.STATE_OPEN)
	old.send_text(JSON.stringify({"op":"auth","ruleset":SiegeRankedDuel.RULESET,"id":creds.id,"token":creds.token}))
	until(func():return not old_event("authenticated").is_empty(),true)
	old.send_text(JSON.stringify({"op":"arena_support","ruleset":SiegeRankedDuel.THUNDERFORGE_RULESET}))
	until(func():return not old_event("arena_support").is_empty(),true)
	assert(old_event("arena_support").ranked_forge==false and old_event("match_start").is_empty() and old_event("state").is_empty())
	old.send_text(JSON.stringify({"op":"action","command":{"op":"ready","seq":0}}))
	until(func():return old_event("error").get("reason")=="arena_update_required",true)
	old.close();until(func():return server.peer_for(creds.id)<0,true)
	assert(server.matches[mid].offline[seat]==deadline)
	assert(b.reconnect()==OK);until(func():return b.ranked_forge_available and b.match_id==mid and not server.matches[mid].offline.has(seat),true)
	action(a,"move",{"x":8,"y":3})
	for t in [[3,2,"spirit"],[4,2,"frost"],[7,2,"spirit"],[7,3,"tide"],[4,4,"spirit"],[6,5,"frost"],[8,1,"prism"]]:
		action(a,"place",{"kind":t[2],"x":t[0],"y":t[1]})
	action(a,"ready");action(b,"ready")
	var prepared:Array[int]=[];var grounded:=0
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		pump(true)
		if a.match_id.is_empty() and b.match_id.is_empty():break
		if server.matches.has(mid):grounded=maxi(grounded,server.matches[mid].duel.boards[int(a.state.seat)].tempest_grounded)
		if a.state.phase=="build" and int(a.state.wave)>0 and int(a.state.wave) not in prepared:
			prepared.append(int(a.state.wave))
			if int(a.state.wave)==1:action(a,"place",{"x":3,"y":4,"kind":"flame"})
			elif int(a.state.wave)==2:
				action(a,"place",{"x":9,"y":3,"kind":"glacier"});action(a,"upgrade",{"x":7,"y":2})
			action(a,"ready")
		if b.state.phase=="build" and not b.pending:b.action("ready")
	assert(a.match_id.is_empty() and b.match_id.is_empty() and grounded==2 and a.profile.rating==1016 and b.profile.rating==984)
	assert(a.request_history());until(func():return not a.history.is_empty())
	assert(a.history.rows[0].arena=="Thunderforge" and a.history.rows[0].delta==16)
	start_duel(true,true,SiegeRankedDuel.MOONBRIDGE_RULESET);complete()
	start_duel(true,true,SiegeRankedDuel.RULESET);complete()
	assert(server.forge_rotation==3 and server.mixed_rotation==0)
	start_duel(true,false,SiegeRankedDuel.MOONBRIDGE_RULESET);complete()
	assert(server.forge_rotation==3 and server.mixed_rotation==1)
	assert(int(a.profile.rating)+int(b.profile.rating)==2000 and server.ladder.matches.size()==4)
	a.close();b.close();server.stop()
	print("NATIVE_RANKED_FORGE_ROTATION PASS actual third-arena opt-in boss ranked victory +16 and two real groundings, actual 3-map rotation, old friend-only downgrade blocked and two-map fallback, zero-sum Elo")
	quit()

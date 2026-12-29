extends SceneTree
var server:SiegeRankedServer
var clients:Array[SiegeRankedClient]=[]
var events:Dictionary={}
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1)
func wait_until(check:Callable,limit:int=1500,tick:bool=false)->void:
	for i in range(limit):
		pump(tick)
		if check.call():return
	assert(false,"Missing expected actual friend network event")
func new_client(name:String)->SiegeRankedClient:
	var c:=SiegeRankedClient.new("user://friend-"+name+".json")
	clients.append(c);events[c]=[]
	c.event_received.connect(func(e):events[c].append(e))
	assert(c.connect_local(server.port())==OK)
	wait_until(func():return c.connected)
	assert(c.register_player(name));wait_until(func():return c.authenticated)
	return c
func latest(c:SiegeRankedClient,kind:String)->Dictionary:
	for i in range(events[c].size()-1,-1,-1):
		if events[c][i].get("event")==kind:return events[c][i]
	return {}
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var store:=SiegeRankedLadder.new("user://friend-ladder.json")
	server=SiegeRankedServer.new(data,store);assert(server.start(0)==OK)
	var a:=new_client("Friend Alpha");var b:=new_client("Friend Beta");var c:=new_client("Friend Gamma")
	var saved:=FileAccess.get_file_as_string("user://friend-ladder.json")
	assert(a.create_room());wait_until(func():return a.room_code.length()==12)
	var first_code:=a.room_code
	assert(a.request_queue());wait_until(func():return not latest(a,"error").is_empty())
	assert(latest(a,"error").reason=="not_available" and server.queue.is_empty())
	assert(a.leave_room());wait_until(func():return a.room_code.is_empty())
	assert(b.join_room(first_code));wait_until(func():return not latest(b,"error").is_empty())
	assert(latest(b,"error").reason=="room_unavailable")
	assert(a.create_room());wait_until(func():return a.room_code.length()==12)
	var expiring:=a.room_code
	for i in range(SiegeRankedServer.ROOM_TICKS):server.advance_tick()
	wait_until(func():return a.room_code.is_empty())
	assert(not server.rooms.has(expiring) and not latest(a,"room_expired").is_empty())
	assert(a.create_room());wait_until(func():return a.room_code.length()==12)
	var code:=a.room_code
	assert(b.join_room(code.to_lower()));wait_until(func():return not a.match_id.is_empty() and not b.match_id.is_empty(),1500,true)
	assert(a.match_id==b.match_id and not a.match_ranked and not b.match_ranked and a.room_code.is_empty())
	assert(a.state.gold==720 and b.state.gold==720 and a.state.lives==10 and b.state.lives==10)
	assert(c.join_room(code));wait_until(func():return not latest(c,"error").is_empty())
	assert(latest(c,"error").reason=="room_unavailable" and c.match_id.is_empty())
	var expected_towers:=0
	for cell in [Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		expected_towers+=1
		assert(a.action("place",{"kind":"spirit","x":cell.x,"y":cell.y}))
		wait_until(func():return not a.pending and a.state.towers.size()==expected_towers,1500,true)
		assert(latest(a,"action_ack").response.ok)
	assert(a.state.gold==95 and a.state.towers.size()==5)
	assert(a.action("ready"));wait_until(func():return not a.pending,1500,true)
	assert(b.action("ready"));wait_until(func():return not b.pending,1500,true)
	var live:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		pump(true)
		if not a.state.get("projectiles",[]).is_empty():live=true
		if a.match_id.is_empty() and b.match_id.is_empty():break
	assert(live and a.match_id.is_empty() and b.match_id.is_empty())
	var result:=latest(a,"match_end")
	assert(not result.is_empty() and not result.ranked and result.result.delta_a==0 and result.result.delta_b==0)
	assert(result.result.winner==result.seat and a.profile.rating==1000 and b.profile.rating==1000 and a.profile.wins==0 and b.profile.losses==0)
	assert(store.matches.is_empty() and FileAccess.get_file_as_string("user://friend-ladder.json")==saved)
	assert(a.request_history() and b.request_history())
	wait_until(func():return not a.history.is_empty() and not b.history.is_empty())
	assert(a.history.rows.is_empty() and b.history.rows.is_empty() and a.history.legacy_count==0)
	for client in clients:client.close()
	server.stop()
	print("NATIVE_FRIEND_DUEL PASS real room codes, cancel/expiry, one-use join, actual network combat victory, unchanged persistent Elo and stats")
	quit()

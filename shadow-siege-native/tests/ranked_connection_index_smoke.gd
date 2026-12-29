extends SceneTree
var server:SiegeRankedServer
var clients:Array[SiegeRankedClient]=[]
var replacement:SiegeRankedClient
var skip_client:SiegeRankedClient
var denied:int=0
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network()
	for c in clients:
		if c!=skip_client:c.poll()
	if replacement:replacement.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false)->void:
	for i in range(2200):
		await pump(tick)
		if check.call():return
	assert(false,"Missing real connection lifecycle event")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRankedServer.new(data,SiegeRankedLadder.new("user://peer-index-ladder.json"));assert(server.start(0)==OK)
	for i in range(4):
		var c:=SiegeRankedClient.new("user://peer-index-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(4):assert(clients[i].register_player("Peer Index %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.team_advertised))
	assert(server.account_peer_index.size()==4)
	for c in clients:assert(c.enable_teams())
	await until(func():return clients.all(func(c):return c.team_available))
	for c in clients:assert(c.request_team_queue(2))
	await until(func():return clients.all(func(c):return not c.team_match_id.is_empty()),true)
	var old:SiegeRankedClient=clients[0]
	var account:String=old.identity.id;var token:String=old.identity.token;var mid:=old.team_match_id;var seat:=int(old.team_state.seat)
	var old_peer:=server.peer_for(account)
	assert(old_peer>=0 and int(server.account_peer_index[account])==old_peer)
	replacement=SiegeRankedClient.new("user://peer-index-replacement.json");assert(replacement.connect_local(server.port())==OK)
	replacement.event_received.connect(func(e:Dictionary):if e.get("event")=="error" and e.get("reason")=="auth_denied":denied+=1)
	await until(func():return replacement.connected)
	var creds:Dictionary={"op":"auth","ruleset":SiegeRankedDuel.RULESET,"id":account,"token":token}
	assert(replacement.send(creds));await until(func():return denied==1)
	assert(not replacement.authenticated and server.peer_for(account)==old_peer)
	# Pause polling only the old real client, so its server-side close
	# handshake remains pending as a second real auth request arrives.
	skip_client=old
	server.peers[old_peer].ws.close(1000,"isolated closing test")
	assert(server.peer_for(account)<0 and server.has_account_connection(account))
	assert(replacement.send(creds));await until(func():return denied==2)
	assert(not replacement.authenticated and int(server.account_peer_index[account])==old_peer)
	assert(server.team_matches[mid].offline.is_empty())
	skip_client=null
	await until(func():return not server.peers.has(old_peer),true)
	assert(not server.has_account_connection(account) and server.team_matches[mid].offline.has(seat))
	var deadline:int=server.team_matches[mid].offline[seat]
	assert(replacement.send(creds));await until(func():return replacement.authenticated and replacement.team_advertised,true)
	assert(server.peer_for(account)>=0 and server.peer_for(account)!=old_peer and int(server.team_matches[mid].offline[seat])==deadline)
	assert(replacement.enable_teams());await until(func():return replacement.team_match_id==mid and int(replacement.team_state.seat)==seat,true)
	assert(not server.team_matches[mid].offline.has(seat))
	assert(replacement.team_action("place",{"kind":"spirit","x":1,"y":3}))
	await until(func():return not replacement.team_pending,true)
	await until(func():return replacement.team_state.towers.size()==1,true)
	assert(server.account_peer_index.size()==4 and server.team_matches.size()==1 and server.ladder.matches.is_empty())
	for c in clients:c.close()
	replacement.close();server.stop()
	assert(server.account_peer_index.is_empty())
	print("NATIVE_CONNECTION_INDEX PASS real duplicate-auth denial during open and closing handshake, exact reconnect grace and same match/seat, lawful resumed placement, O(1) mapping cleared")
	quit()

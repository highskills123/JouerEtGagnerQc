extends SceneTree
var service:SiegeRankedServer
var clients:Array[SiegeRankedClient]=[]
func _initialize()->void:call_deferred("run")
func pump()->void:
	service.poll_network()
	for c in clients:c.poll()
	OS.delay_msec(1);await process_frame
func until(check:Callable)->void:
	for i in range(2000):
		await pump()
		if check.call():return
	assert(false,"Missing isolated connection state")
func connect_exact(count:int,invite:String,stem:String)->void:
	for i in range(count):
		var c:=SiegeRankedClient.new("user://%s-%02d.json"%[stem,i]);clients.append(c)
		assert(c.connect_local(service.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(count):
		assert(clients[i].send({"op":"register","name":"%s %02d"%[stem,i],"ruleset":SiegeRankedDuel.RULESET,"invite":invite}))
	await until(func():return clients.all(func(c):return c.authenticated))
	assert(service.private_metrics().peers==count)
	var overflow:=SiegeRankedClient.new("user://%s-overflow.json"%stem)
	assert(overflow.connect_local(service.port())==OK);clients.append(overflow)
	await until(func():return overflow.ws.get_ready_state()==WebSocketPeer.STATE_CLOSED)
	assert(not overflow.authenticated and not overflow.connected and service.private_metrics().peers==count)
	for c in clients:c.close()
	clients.clear();service.stop()
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var invite:="capacity-lab-only-".repeat(3)
	service=SiegeRankedServer.new(data,SiegeRankedLadder.new("user://capacity-default.json"))
	assert(service.peer_limit==16 and not service.configure_private_peer_limit(32))
	assert(service.require_beta_invite(invite))
	assert(not service.configure_private_peer_limit(15) and not service.configure_private_peer_limit(33))
	assert(service.configure_private_peer_limit(16) and service.start(0)==OK and not service.configure_private_peer_limit(32))
	await connect_exact(16,invite,"Cap Default")
	service=SiegeRankedServer.new(data,SiegeRankedLadder.new("user://capacity-enlarged.json"))
	assert(service.require_beta_invite(invite) and service.configure_private_peer_limit(32) and service.peer_limit==32)
	assert(service.start(0)==OK and not service.configure_private_peer_limit(16))
	await connect_exact(32,invite,"Cap Lab")
	assert(service.ladder.players.size()==32 and service.team_ladder.matches.is_empty())
	print("NATIVE_PRIVATE_CAPACITY PASS actual 16/32 independently authenticated invite-gated peers, 17th/33rd refused, bounds and live-reconfiguration rejected")
	quit()

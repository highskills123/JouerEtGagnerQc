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
func linear_peer(account:String)->int:
	for id in service.peers:
		if service.peers[id].account==account and service.peers[id].ws.get_ready_state()==WebSocketPeer.STATE_OPEN:return int(id)
	return -1
func compare_lookup()->void:
	var accounts:Array[String]=[]
	for c in clients:
		accounts.append(str(c.identity.id))
		assert(service.peer_for(c.identity.id)==linear_peer(c.identity.id))
	var old_samples:Array[int]=[];var new_samples:Array[int]=[]
	var checksum_old:=0;var checksum_new:=0
	for sample in range(5):
		var started:=Time.get_ticks_usec()
		for i in range(500):
			for id in accounts:checksum_old+=linear_peer(id)
		old_samples.append(Time.get_ticks_usec()-started)
		started=Time.get_ticks_usec()
		for i in range(500):
			for id in accounts:checksum_new+=service.peer_for(id)
		new_samples.append(Time.get_ticks_usec()-started)
	assert(checksum_old==checksum_new)
	old_samples.sort();new_samples.sort()
	assert(new_samples[2]<old_samples[2])
	print("PEER_INDEX_LOOKUP matched 16000 real-account queries per sample; old median ",old_samples[2],"us, indexed median ",new_samples[2],"us")
func connect_exact(count:int,invite:String,stem:String)->void:
	for i in range(count):
		var c:=SiegeRankedClient.new("user://%s-%02d.json"%[stem,i]);clients.append(c)
		assert(c.connect_local(service.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(count):
		assert(clients[i].send({"op":"register","name":"%s %02d"%[stem,i],"ruleset":SiegeRankedDuel.RULESET,"invite":invite}))
	await until(func():return clients.all(func(c):return c.authenticated))
	assert(service.private_metrics().peers==count)
	if count==32:compare_lookup()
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

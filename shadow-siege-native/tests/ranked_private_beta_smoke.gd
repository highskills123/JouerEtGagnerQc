extends SceneTree
var server:SiegeRankedServer
var ws:=WebSocketPeer.new()
func _initialize()->void:call_deferred("run")
func pump()->void:
	server.poll_network();ws.poll();OS.delay_msec(1)
func event_of(name:String)->Dictionary:
	for i in range(3000):
		pump()
		while ws.get_available_packet_count()>0:
			var raw=JSON.parse_string(ws.get_packet().get_string_from_utf8())
			if raw is Dictionary and raw.get("event")==name:return raw
	assert(false,"missing socket event "+name)
	return {}
func run()->void:
	assert(SiegeRankedClient.valid_secure_endpoint("wss://beta.example.com/pvp"))
	assert(SiegeRankedClient.valid_secure_endpoint("wss://beta.example.com:443/pvp"))
	for bad in ["ws://beta.example.com/pvp","wss://127.0.0.1/pvp","wss://user:pass@beta.example.com/pvp","wss://beta.example.com/pvp?secret=x","wss://beta.example.com/other","wss://beta.example.com:9080/pvp"]:
		assert(not SiegeRankedClient.valid_secure_endpoint(bad))
	var client:=SiegeRankedClient.new("user://beta-client-isolated.json")
	assert(client.connect_endpoint("ws://198.51.100.1:9080",false)==ERR_INVALID_PARAMETER)
	assert(client.connect_secure("ws://beta.example.com/pvp")==ERR_INVALID_PARAMETER and client.ws==null)
	var local_path:=client.identity_path_for("ws://127.0.0.1:9080",false)
	var beta_path:=client.identity_path_for("wss://beta.example.com/pvp",true)
	var other_path:=client.identity_path_for("wss://other.example.com/pvp",true)
	assert(local_path!=beta_path and beta_path!=other_path)
	client.identity={"id":"a".repeat(32),"token":"b".repeat(64)};client.save_identity()
	client.load_identity(beta_path);assert(client.identity.is_empty())
	client.identity={"id":"c".repeat(32),"token":"d".repeat(64)};client.save_identity()
	client.load_identity(local_path);assert(client.identity.id=="a".repeat(32))
	client.load_identity(other_path);assert(client.identity.is_empty())
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRankedServer.new(catalog,SiegeRankedLadder.new("user://beta-ladder-smoke.json"))
	assert(not server.require_beta_invite("short"))
	var invite:="test-only-invite-".repeat(3)
	assert(server.require_beta_invite(invite) and server.start(0)==OK)
	assert(ws.connect_to_url("ws://127.0.0.1:%d"%server.port())==OK)
	for i in range(2000):
		pump()
		if ws.get_ready_state()==WebSocketPeer.STATE_OPEN:break
	assert(ws.get_ready_state()==WebSocketPeer.STATE_OPEN)
	ws.send_text(JSON.stringify({"op":"register","name":"Beta Tester","ruleset":SiegeRankedDuel.RULESET}))
	assert(event_of("error").reason=="invitation_or_registration_invalid")
	ws.send_text(JSON.stringify({"op":"register","name":"Beta Tester","ruleset":SiegeRankedDuel.RULESET,"invite":"incorrect"}))
	assert(event_of("error").reason=="invitation_or_registration_invalid")
	assert(server.ladder.players.is_empty())
	ws.send_text(JSON.stringify({"op":"register","name":"Beta Tester","ruleset":SiegeRankedDuel.RULESET,"invite":invite}))
	var accepted:=event_of("registered")
	assert(accepted.profile.rating==1000 and server.ladder.authenticate(accepted.id,accepted.token))
	assert(not accepted.has("invite") and server.ladder.players.size()==1)
	server.stop();ws.close()
	print("NATIVE_RANKED_PRIVATE_BETA PASS strict WSS URL and per-origin credential separation, local actual invite-gated registration, no client secrets exposed to ladder")
	quit()

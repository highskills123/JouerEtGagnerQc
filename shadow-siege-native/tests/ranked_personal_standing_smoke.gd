extends SceneTree
var server:SiegeRankedServer
var client:SiegeRankedClient
func _initialize()->void:call_deferred("run")
func until(check:Callable)->void:
	for i in range(2000):
		server.poll_network();client.poll();OS.delay_msec(1)
		if check.call():return
	assert(false,"Missing real standing")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var store:=SiegeRankedLadder.new("user://personal-standing.json")
	# Pure exact bound/tie ordering test; no fraudulent external accounts.
	for i in range(105):
		store.players["fixture%d"%i]={"name":"Player %03d"%i,"rating":1000+i,"wins":0,"losses":0,"draws":0}
	var low:=store.personal_standing("fixture0")
	assert(low.position==105 and low.population==105 and low.remaining==150 and low.tier=="BRONZE" and low.next_tier=="SILVER")
	store.players.fixture1.rating=1000
	assert(store.personal_standing("fixture0").position==104 and store.personal_standing("fixture1").position==105)
	assert(store.leaderboard().size()==100)
	store.players.fixture0.rating=2100
	var master:=store.personal_standing("fixture0")
	assert(master.position==1 and master.next_tier=="MASTER" and master.remaining==0)
	assert(not master.has("id") and not master.has("token_hash"))
	# Real WebSocket, actual authenticated profile; no fixture data persisted.
	store=SiegeRankedLadder.new("user://personal-real-network.json")
	server=SiegeRankedServer.new(data,store);assert(server.start(0)==OK)
	client=SiegeRankedClient.new("user://personal-network-client.json")
	assert(client.connect_local(server.port())==OK);until(func():return client.connected)
	assert(client.register_player("Real Standing"));until(func():return client.authenticated)
	assert(client.request_ladder());until(func():return not client.standing.is_empty())
	assert(client.standing.position==1 and client.standing.population==1 and client.standing.remaining==150 and client.standing.played==0 and not client.standing.has("token_hash"))
	client.close();server.stop()
	print("NATIVE_RANKED_STANDING PASS exact global rank outside top 100, tie ordering, tier thresholds and actual authenticated network response")
	quit()

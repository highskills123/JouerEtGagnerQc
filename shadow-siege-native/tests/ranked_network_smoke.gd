extends SceneTree
class TestClient extends RefCounted:
	var ws:=WebSocketPeer.new()
	var events:Array[Dictionary]=[]
	func open(port:int)->void:assert(ws.connect_to_url("ws://127.0.0.1:%d" % port)==OK)
	func pump()->void:
		ws.poll()
		while ws.get_available_packet_count()>0:
			var raw=JSON.parse_string(ws.get_packet().get_string_from_utf8())
			if raw is Dictionary:events.append(raw)
	func send(raw:Dictionary)->void:assert(ws.send_text(JSON.stringify(raw))==OK)
	func find_event(name:String)->Dictionary:
		for i in range(events.size()):
			if events[i].get("event")==name:return events.pop_at(i)
		return {}
var server:SiegeRankedServer
var clients:Array[TestClient]=[]
func _initialize()->void:call_deferred("run")
func pump(do_tick:bool=false)->void:
	server.poll_network()
	for c in clients:c.pump()
	if do_tick:server.advance_tick()
	OS.delay_msec(1)
func wait_event(c:TestClient,name:String,max_polls:int=3000)->Dictionary:
	for i in range(max_polls):
		pump()
		var e:=c.find_event(name)
		if not e.is_empty():return e
	assert(false,"missing socket event: "+name)
	return {}
func wait_open(c:TestClient)->void:
	for i in range(3000):
		pump()
		if c.ws.get_ready_state()==WebSocketPeer.STATE_OPEN:return
	assert(false,"real websocket not connected")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var store:=SiegeRankedLadder.new("user://network-ladder-smoke.json")
	server=SiegeRankedServer.new(data,store)
	assert(server.start(0)==OK and server.port()>0)
	var a:=TestClient.new();var b:=TestClient.new();clients=[a,b]
	a.open(server.port());b.open(server.port());wait_open(a);wait_open(b)
	a.send({"op":"queue"});assert(wait_event(a,"error").reason=="auth_required")
	a.send({"op":"history"});assert(wait_event(a,"error").reason=="auth_required")
	a.send({"op":"register","name":"Aki Socket","ruleset":SiegeRankedDuel.RULESET})
	b.send({"op":"register","name":"Yuki Socket","ruleset":SiegeRankedDuel.RULESET})
	var ac:=wait_event(a,"registered");var bc:=wait_event(b,"registered")
	assert(ac.id!=bc.id and ac.token.length()==64 and bc.token.length()==64)
	a.send({"op":"queue"});b.send({"op":"queue"});wait_event(a,"queued");wait_event(b,"queued")
	pump(true)
	var am:=wait_event(a,"match_start");var bm:=wait_event(b,"match_start")
	assert(am.match_id==bm.match_id and am.state.seat!=bm.state.seat)
	assert(am.state.gold==720 and bm.state.gold==720 and am.state.lives==10 and bm.state.lives==10)
	a.send({"op":"submit_score","score":99999});assert(wait_event(a,"error").reason=="unknown_action")
	var seq:=0
	var placed:=0
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4),Vector2i(7,3)]:
		pump(true)
		var cmd:={"seq":seq,"op":"place","kind":"spirit","x":cell.x,"y":cell.y}
		a.send({"op":"action","command":cmd})
		var ack:=wait_event(a,"action_ack")
		if ack.response.ok:placed+=1
		seq=int(ack.response.seq)
	assert(placed>=4)
	a.send({"op":"action","command":{"seq":seq-1,"op":"ready"}})
	assert(wait_event(a,"action_ack").response.reason=="sequence")
	a.send({"op":"action","command":{"seq":seq,"op":"ready"}})
	assert(wait_event(a,"action_ack").response.ok)
	b.send({"op":"action","command":{"seq":0,"op":"ready"}})
	assert(wait_event(b,"action_ack").response.ok)
	# A real connection is closed, reopened, and authenticated; same seat,
	# exact state sequence, and opponent score are retained.
	b.ws.close()
	for i in range(200):pump()
	var dropped:=wait_event(a,"opponent_disconnected")
	assert(dropped.grace_ticks==SiegeRankedServer.RECONNECT_TICKS)
	# A server snapshot, not a client wall-clock guess, supplies grace time.
	a.events=a.events.filter(func(e):return e.get("event")!="state")
	for i in range(4):pump(true)
	var offline:Dictionary=wait_event(a,"state").state
	assert(int(offline.opponent_offline_ticks)>0 and int(offline.opponent_offline_ticks)<SiegeRankedServer.RECONNECT_TICKS)
	var reconnect:=TestClient.new();clients=[a,reconnect];reconnect.open(server.port());wait_open(reconnect)
	reconnect.send({"op":"auth","id":bc.id,"token":bc.token,"ruleset":SiegeRankedDuel.RULESET})
	var resume:=wait_event(reconnect,"match_start")
	assert(resume.reconnected and resume.match_id==bm.match_id and resume.state.seat==bm.state.seat and resume.state.next_seq==1)
	wait_event(reconnect,"authenticated")
	assert(wait_event(a,"opponent_reconnected").match_id==am.match_id)
	a.events=a.events.filter(func(e):return e.get("event")!="state")
	for i in range(4):pump(true)
	assert(int(wait_event(a,"state").state.opponent_offline_ticks)==0)
	var finish_a:Dictionary={}
	var finish_b:Dictionary={}
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		pump(true)
		# Consume snapshots as actual clients would; no board mutation.
		var snapshot:=a.find_event("state")
		if not snapshot.is_empty():assert(snapshot.state.gold<=10000)
		reconnect.find_event("state")
		if finish_a.is_empty():finish_a=a.find_event("match_end")
		if finish_b.is_empty():finish_b=reconnect.find_event("match_end")
		if not finish_a.is_empty() and not finish_b.is_empty():break
	assert(not finish_a.is_empty() and not finish_b.is_empty())
	assert(finish_a.result.winner==am.state.seat and finish_a.result.match_id==finish_b.result.match_id)
	assert(finish_a.result.delta_a+finish_a.result.delta_b==0)
	a.send({"op":"ladder"});var ladder:=wait_event(a,"ladder")
	assert(ladder.rows.size()==2 and ladder.rows[0].name=="Aki Socket" and ladder.rows[0].rating==1016)
	assert(not ladder.rows[0].has("token_hash") and not ladder.rows[0].has("id"))
	# Real authenticated history contains only own results and no credentials.
	a.send({"op":"history","id":bc.id});assert(wait_event(a,"error").reason=="bad_fields")
	a.send({"op":"history"});reconnect.send({"op":"history"})
	var ah:Dictionary=wait_event(a,"history").history
	var bh:Dictionary=wait_event(reconnect,"history").history
	assert(ah.rows.size()==1 and bh.rows.size()==1 and ah.legacy_count==0)
	assert(ah.rows[0].opponent=="Yuki Socket" and ah.rows[0].outcome=="win" and ah.rows[0].delta==16 and ah.rows[0].rating_after==1016)
	assert(bh.rows[0].opponent=="Aki Socket" and bh.rows[0].outcome=="loss" and bh.rows[0].delta==-16 and bh.rows[0].rating_after==984)
	assert(ah.rows[0].own_score==bh.rows[0].opponent_score)
	for row in [ah.rows[0],bh.rows[0]]:
		assert(row.size()==8 and row.arena=="Sakura Crossroads" and not row.has("id") and not row.has("ordinal") and not row.has("match_id") and not row.has("token_hash"))
	# Second ranked match: a real disconnect expires without forged client score.
	a.send({"op":"queue"});reconnect.send({"op":"queue"})
	wait_event(a,"queued");wait_event(reconnect,"queued");pump(true)
	var am2:=wait_event(a,"match_start");wait_event(reconnect,"match_start")
	reconnect.ws.close()
	for i in range(200):pump()
	wait_event(a,"opponent_disconnected")
	var forfeited:Dictionary={}
	for i in range(SiegeRankedServer.RECONNECT_TICKS+100):
		pump(true);a.find_event("state")
		if forfeited.is_empty():forfeited=a.find_event("match_end")
		if not forfeited.is_empty():break
	assert(not forfeited.is_empty() and forfeited.score.reason=="disconnect_forfeit" and forfeited.result.winner==am2.state.seat)
	a.send({"op":"history"});var recent:Dictionary=wait_event(a,"history").history
	assert(recent.rows.size()==2 and recent.rows[0].reason=="disconnect_forfeit" and recent.rows[1].reason!="disconnect_forfeit")
	assert(recent.rows[0].rating_after==1016+recent.rows[0].delta)
	server.stop()
	var saved:=SiegeRankedLadder.new("user://network-ladder-smoke.json")
	assert(saved.healthy and saved.public_profile(ac.id).wins==2 and saved.public_profile(bc.id).losses==2)
	var persisted:=saved.personal_history(ac.id)
	assert(persisted.legacy_count==recent.legacy_count and persisted.rows.size()==recent.rows.size())
	for i in range(persisted.rows.size()):
		for key in ["opponent","outcome","delta","rating_after","reason","arena"]:
			assert(persisted.rows[i][key]==recent.rows[i][key])
		for key in ["own_score","opponent_score"]:
			for j in range(3):assert(int(persisted.rows[i][key][j])==int(recent.rows[i][key][j]))
	print("NATIVE_RANKED_NETWORK PASS real loopback WebSocket peers, auth, rating match, real legal actions and score, reconnect, expired disconnect forfeit, persistent Elo and public ladder")
	quit()

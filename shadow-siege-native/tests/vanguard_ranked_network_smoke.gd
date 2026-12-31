extends SceneTree
var server:SiegeVanguardLabServer
var clients:Array[SiegeVanguardLabClient]=[]
var rejected:bool=false
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1)
	await process_frame
func until(check:Callable,tick:bool=false,limit:int=1800)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Vanguard ranked network condition absent")
func action(c:SiegeVanguardLabClient,op:String,fields:Dictionary={})->void:
	assert(c.action_vanguard(op,fields))
	await until(func():return not c.vanguard_pending)
func play(n:int,ranked:bool)->void:
	var group:=clients.slice(0,n*2)
	var variant:=SiegeVanguardBoard.PORTRAIT_DUEL if n==1 else "classic"
	var count:=server.competitive_ladder.ledger.size()
	for i in range(n*2):
		var c:SiegeVanguardLabClient=group[i]
		assert(c.queue_ranked_vanguard(n,variant) if ranked else c.queue_vanguard(n,0 if i<n else 1,"PRIVATE",variant))
	await until(func():return group.all(func(c):return not c.vanguard_match_id.is_empty()),true)
	var mid:String=group[0].vanguard_match_id
	var row:Dictionary=server.vanguard_matches[mid]
	var game:SiegeVanguardMatch=row.game
	assert(row.get("ranked",false)==ranked and game.team_size==n and game.arena_variant==variant)
	assert(group.all(func(c):return c.vanguard_match_id==mid and c.vanguard_match_ranked==ranked))
	for c in group:
		if int(c.vanguard_state.team)==0:
			for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
				await action(c,"recruit",{"slot":pair[0],"kind":pair[1]})
		await action(c,"ready")
	await until(func():return game.phase=="wave",true)
	var planned:=0
	for tick in range(16000):
		if game.finished:
			await until(func():return group.all(func(c):return not c.vanguard_result.is_empty() and c.vanguard_match_id.is_empty()),true)
			break
		if game.phase=="build" and game.boards[0].wave>planned:
			planned=game.boards[0].wave
			await until(func():return group.all(func(c):return c.vanguard_state.get("board_phase")=="build" and int(c.vanguard_state.get("wave",-1))==planned),true)
			for c in group:await action(c,"ready")
		await pump(true)
	assert(game.finished and game.result.winner==0 and game.result.reason=="battle_complete")
	assert(game.result.fighter_hits[0]>0 and group.all(func(c):return c.vanguard_result==group[0].vanguard_result))
	for c in group:
		if not ranked:assert(c.ranking.is_empty());continue
		assert(c.ranking.get("recorded",false) and int(c.ranking.delta)==(16 if int(c.vanguard_state.team)==0 else -16))
		assert(int(c.ranking.profile.rating)==1000+int(c.ranking.delta))
		assert(c.request_vanguard_standings(n))
	await until(func():return not ranked or group.all(func(c):return int(c.standings.get("size",0))==n))
	assert(server.competitive_ladder.ledger.size()==count+(1 if ranked else 0))
	print("VANGUARD_RANKED_NET ",n," ranked=",ranked," actual ",game.result," durable=",server.competitive_ladder.ledger.size())
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeVanguardLabServer.new(data,SiegeRankedLadder.new("user://vanguard-rank-network-accounts.json"))
	assert(not server.competitive_enabled() and server.enable_competitive_lab() and server.start(0)==OK and not server.enable_competitive_lab())
	for i in range(8):
		var c:=SiegeVanguardLabClient.new("user://vanguard-rank-network-peer-%d.json"%i)
		clients.append(c)
		assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(8):assert(clients[i].register_player("Vanguard Rank %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.ranked_lab_advertised))
	for c in clients:assert(c.enable_vanguard())
	await until(func():return clients.all(func(c):return c.ranked_lab_enabled))
	# No user-chosen team, room or claimed score can be attached to a ranked queue.
	clients[0].event_received.connect(func(e):
		if e.get("event")=="error" and e.get("reason")=="vanguard_ranked_unavailable":rejected=true)
	assert(clients[0].send({"op":"vanguard_ranked_queue","size":1,"arena_variant":"classic","team":0}))
	await until(func():return rejected)
	assert(server.competitive_queue.is_empty())
	assert(clients[0].queue_ranked_vanguard(1,"classic"))
	await until(func():return clients[0].queued_ranked)
	assert(clients[0].leave_vanguard())
	await until(func():return clients[0].queued_size==0)
	assert(server.competitive_queue.is_empty())
	await play(1,true);await play(2,true)
	var cohort:Array=[]
	for c in clients.slice(0,4):cohort.append(server.peer_for(c.identity.id))
	var balanced:=server.balanced_group(cohort,2)
	var total:=[0,0]
	for i in range(4):
		total[0 if i<2 else 1]+=int(server.competitive_ladder.profile(2,str(server.peers[balanced[i]].account)).rating)
	assert(total[0]==2000 and total[1]==2000)
	await play(4,true);await play(1,false)
	assert(server.ladder.matches.is_empty() and server.team_ladder.matches.is_empty() and server.competitive_ladder.ledger.size()==3)
	var saved:=SiegeVanguardLadder.new(server.ladder,server.competitive_ladder.path)
	assert(saved.healthy and saved.modes==server.competitive_ladder.modes)
	for c in clients:c.close()
	server.stop()
	print("VANGUARD_RANKED_NETWORK PASS actual 2/4/8 authenticated independent clients, portrait 1v1, exact Elo, private isolation and durable replay")
	quit()

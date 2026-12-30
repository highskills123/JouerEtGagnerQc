extends SceneTree
var server:SiegeTowerWarsLabServer
var clients:Array[SiegeTowerWarsLabClient]=[]
var legacy:SiegeSharedLabClient
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if legacy!=null:legacy.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1)
func until(check:Callable,tick:bool=false,limit:int=2500)->void:
	for i in range(limit):
		pump(tick)
		if check.call():return
	assert(false,"missing actual Tower Wars network state")
func action(c:SiegeTowerWarsLabClient,op:String,params:Dictionary={})->void:
	assert(c.shared_action(op,params))
	until(func():return not c.shared_pending,true)
func choose(c:SiegeTowerWarsLabClient)->Vector2i:
	var geo:=c.shared_geometry;var center:=Vector2i(int(geo.shrine[0]),int(geo.shrine[1]));var seat:=int(c.shared_state.seat);var n:=int(geo.team_size)
	var blocked:Dictionary={}
	for route in geo.routes:
		for p in route:blocked[Vector2i(int(p[0]),int(p[1]))]=true
	for tower in c.shared_state.towers:blocked[Vector2i(int(tower.cell[0]),int(tower.cell[1]))]=true
	var best:=Vector2i(-1,-1);var score:float=-1
	for x in range(int(geo.extent[0])):
		for y in range(int(geo.extent[1])):
			var cell:=Vector2i(x,y);var owner:=SiegeSharedBoard.sector_at(cell,center,n)
			if blocked.has(cell) or (owner!=seat and owner>=0):continue
			var reach:float=0
			for p in geo.routes[seat]:
				if Vector2(cell).distance_to(Vector2(float(p[0]),float(p[1])))<=2.65:reach+=1
			if reach>score:best=cell;score=reach
	assert(score>0);return best
func play(size:int)->void:
	var group:=clients.slice(0,size*2)
	for c in group:assert(c.request_shared_queue(size))
	until(func():return group.all(func(c):return not c.shared_match_id.is_empty()),true)
	var mid:String=group[0].shared_match_id;var row:Dictionary=server.shared_matches[mid];var m:SiegeTowerWarsMatch=row.game
	var seats:Dictionary={}
	for c in group:
		var index:int=int(c.shared_state.team)*size+int(c.shared_state.seat)
		seats[index]=c;assert(c.shared_state.tower_wars.ruleset==SiegeTowerWarsMatch.RULESET)
	assert(seats.size()==size*2)
	for seat in range(size*2):
		var c:SiegeTowerWarsLabClient=seats[seat]
		for i in range(4):
			var before:int=c.shared_state.towers.size();var cell:=choose(c)
			action(c,"place",{"kind":"spirit","x":cell.x,"y":cell.y})
			until(func():return c.shared_state.towers.size()>before,true)
		action(c,"ready")
	until(func():return m.phase=="build" and m.boards[0].wave==1,true,5000)
	var sender:SiegeTowerWarsLabClient=seats[0];var rival:SiegeTowerWarsLabClient=seats[size]
	var a:=int(m.boards[0].seat_gold[0]);var b:=int(m.boards[1].seat_gold[0])
	action(sender,"send",{"kind":"hound","gate":size-1})
	until(func():return sender.shared_state.tower_wars.last.get("kind","")=="hound",true)
	assert(int(sender.shared_state.gold)==a-145 and int(m.boards[1].seat_gold[0])==b)
	assert(sender.shared_state.tower_wars.last.gate==size-1 and int(sender.shared_state.tower_wars.team_sent[0])==1 and int(sender.shared_state.tower_wars.team_sent[1])==0)
	assert(rival.shared_state.tower_wars.last.is_empty() and not rival.shared_state.has("opponent_wallet"))
	action(rival,"send",{"kind":"scout","gate":0})
	until(func():return rival.shared_state.tower_wars.last.get("kind","")=="scout",true)
	assert(int(rival.shared_state.gold)==b-65 and int(m.boards[0].seat_gold[0])==a-145)
	for c in group:action(c,"ready")
	var saw_hound:=false;var saw_scout:=false
	for i in range(12000):
		if group.all(func(c):return not c.shared_result.is_empty()):break
		if m.phase=="build":
			for c in group:
				if not c.shared_match_id.is_empty() and not c.shared_pending:
					var seat:int=int(c.shared_state.team)*size+int(c.shared_state.seat)
					if not m.ready.has(seat):action(c,"ready")
		pump(true)
		for e in sender.shared_state.get("enemies",[]):
			if e.get("sent",false) and e.kind=="scout" and int(e.lane)==0:saw_scout=true
		for e in rival.shared_state.get("enemies",[]):
			if e.get("sent",false) and e.kind=="hound" and int(e.lane)==size-1:saw_hound=true
	assert(saw_hound and saw_scout and m.finished and group.all(func(c):return not c.shared_result.is_empty() and int(c.shared_result.team_sent[0])==1 and int(c.shared_result.team_sent[1])==1 and c.shared_result.ruleset==SiegeTowerWarsMatch.RULESET))
	assert(server.team_ladder.matches.is_empty() and server.ladder.matches.is_empty())
	print("TOWER WARS NETWORK REAL ",size,"v",size," ",size*2," real peers, both paid sends drawn actual gates; ",m.result)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeTowerWarsLabServer.new(data,SiegeRankedLadder.new("user://wars-network-only.json"));assert(server.start(0)==OK)
	legacy=SiegeSharedLabClient.new("user://wars-legacy-client.json")
	assert(legacy.connect_local(server.port())==OK)
	until(func():return legacy.connected);assert(legacy.register_player("Legacy Shared Peer"))
	until(func():return legacy.authenticated)
	assert(legacy.enable_shared())
	until(func():return legacy.status=="Server: tower_wars_update_required")
	assert(not legacy.shared_enabled and server.shared_queue.is_empty())
	legacy.close();until(func():return not legacy.connected);legacy=null
	for i in range(8):
		var c:=SiegeTowerWarsLabClient.new("user://wars-peer-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	until(func():return clients.all(func(c):return c.connected))
	for i in range(8):assert(clients[i].register_player("Wars Peer %d"%i))
	until(func():return clients.all(func(c):return c.authenticated and c.wars_advertised and c.shared_advertised))
	for c in clients:assert(c.enable_shared())
	until(func():return clients.all(func(c):return c.shared_enabled))
	play(2);play(4)
	for c in clients:c.close()
	server.stop();print("NATIVE_TOWER_WARS_NETWORK PASS authentic 4/8 clients, paid sends, enemy gates and shared results, no ladder")
	quit()

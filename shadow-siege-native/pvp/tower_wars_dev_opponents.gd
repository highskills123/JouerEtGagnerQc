extends SceneTree
## CI-only real independent peers; Android is one of the actual seats.
var clients:Array[SiegeTowerWarsLabClient]=[]
var size:int=4
var economy:bool=false
var grand_economy:bool=false
var room_code:String=""
var queued:Dictionary={}
var ended:Dictionary={}
var failed:bool=false
var deadline:int=0
func _initialize()->void:call_deferred("start")
func fail(reason:String)->void:
	if failed:return
	failed=true;push_error(reason);quit(1)
func start()->void:
	Engine.max_fps=60
	var args:=OS.get_cmdline_user_args()
	if args.size() not in [1,3] or not args[0].is_valid_int() or int(args[0]) not in [2,4] or (args.size()==3 and (args[1] not in ["economy","grand_economy"] or not SiegeSharedPrivateRoom.valid_code(args[2]) or (args[1]=="grand_economy" and int(args[0])!=4))):fail("Wars CI size required");return
	economy=args.size()==3
	grand_economy=economy and args[1]=="grand_economy"
	if economy:room_code=args[2]
	size=int(args[0]);deadline=Time.get_ticks_msec()+(720000 if grand_economy else 420000)
	for i in range(size*2-1):
		var c:=SiegeTowerWarsLabClient.new("user://wars-ci-%d-%d.json"%[size,i]);clients.append(c);c.event_received.connect(receive.bind(c,i))
		if c.connect_local(9083)!=OK:fail("Wars peer unable to connect");return
func expected_ruleset()->String:return SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET if grand_economy else (SiegeWarEconomyMatch.ECONOMY_RULESET if economy else SiegeTowerWarsMatch.RULESET)
func enable(c:SiegeTowerWarsLabClient)->void:
	if not c.enable_shared():fail("Wars handshake failed")
func receive(e:Dictionary,c:SiegeTowerWarsLabClient,i:int)->void:
	match str(e.get("event","")):
		"connected":
			if not c.register_player("Wars CI %d-%d"%[size,i]):fail("Wars peer registration failed")
		"registered":enable.call_deferred(c)
		"shared_support":
			if economy:
				if not c.join_private_room(room_code,0 if i<size-1 else 1):fail("Economy room join failed")
			elif not c.request_shared_queue(size):fail("Wars queue failed")
		"shared_queued":
			queued[i]=true
			if queued.size()==clients.size():print("WARS_CI_QUEUED ",size," ",queued.size())
		"shared_room":
			if not economy or not c.private_room.get("grand_economy" if grand_economy else "economy",false) or c.private_room.code!=room_code:fail("Wrong economy invitation");return
			queued[i]=true
			if queued.size()==clients.size():print("WARS_CI_GRAND_ECONOMY_INVITED " if grand_economy else "WARS_CI_ECONOMY_INVITED ",size," ",queued.size())
		"shared_start":
			if c.shared_state.tower_wars.ruleset!=expected_ruleset():fail("Wrong actual wars ruleset");return
			play.call_deferred(c)
		"shared_end":
			if c.shared_result.ruleset!=expected_ruleset():fail("Wrong economy result");return
			ended[i]=true;print("WARS_CI_REAL_RESULT ",size," ",int(c.shared_state.team)," ",int(c.shared_state.seat)," ",int(c.shared_result.winner))
			if ended.size()==clients.size():quit()
		"error":fail("Wars lab peer error "+str(e.get("reason","")))
func choose(c:SiegeTowerWarsLabClient)->Vector2i:
	var g:=c.shared_geometry;var center:=Vector2i(int(g.shrine[0]),int(g.shrine[1]));var seat:=int(c.shared_state.seat)
	var blocked:Dictionary={}
	for route in g.routes:
		for p in route:blocked[Vector2i(int(p[0]),int(p[1]))]=true
	for tower in c.shared_state.towers:blocked[Vector2i(int(tower.cell[0]),int(tower.cell[1]))]=true
	var best:=Vector2i(-1,-1);var score:float=-1
	for x in range(int(g.extent[0])):
		for y in range(int(g.extent[1])):
			var cell:=Vector2i(x,y)
			# Exclusive assigned sector, so real peers cannot contend for
			# the Android player's five independent legal touch positions.
			if blocked.has(cell) or SiegeSharedBoard.sector_at(cell,center,size)!=seat:continue
			var n:float=0
			for p in g.routes[seat]:
				if Vector2(cell).distance_to(Vector2(float(p[0]),float(p[1])))<=2.65:n+=1
			if n>score:score=n;best=cell
	return best
func own_towers(c:SiegeTowerWarsLabClient)->int:
	var count:=0
	for t in c.shared_state.towers:
		if int(t.owner)==int(c.shared_state.seat):count+=1
	return count
# Grand variant peers strengthen one legal guardian and one new paid
# guardian per real build window. Never alter economy, health or timing.
func improve_grand(c:SiegeTowerWarsLabClient,wave:int)->void:
	if wave<2:return
	if own_towers(c)<SiegeSharedBoard.PLAYER_TOWER_CAP and int(c.shared_state.gold)>=125:
		var at:=choose(c);var before:=own_towers(c)
		if at.x>=0 and c.shared_action("place",{"kind":"spirit","x":at.x,"y":at.y}):
			var deadline_local:=Time.get_ticks_msec()+8000
			while not failed and (c.shared_pending or own_towers(c)<=before):
				if Time.get_ticks_msec()>deadline_local:fail("Grand peer placement rejected");return
				await process_frame
	if failed or c.shared_state.phase!="build" or int(c.shared_state.wave)!=wave:return
	for tower in c.shared_state.towers:
		if int(tower.owner)!=int(c.shared_state.seat) or int(tower.upgrade_cost)<=0 or int(c.shared_state.gold)<int(tower.upgrade_cost):continue
		var id:=int(tower.id);var tier:=int(tower.level)
		if not c.shared_action("upgrade",{"x":int(tower.cell[0]),"y":int(tower.cell[1])}):return
		var deadline_local:=Time.get_ticks_msec()+8000
		while not failed and (c.shared_pending or not c.shared_state.towers.any(func(t):return int(t.id)==id and int(t.level)>tier)):
			if Time.get_ticks_msec()>deadline_local:fail("Grand peer upgrade rejected");return
			await process_frame
		break
func play(c:SiegeTowerWarsLabClient)->void:
	# All peers build real defenses. Android queued first, owns team zero
	# seat zero; allied sectors remain exclusive from its touch positions.
	var sent:=false
	var prepared:Array[int]=[]
	for i in range(4):
		var cell:=choose(c);var before:=own_towers(c)
		if cell.x<0 or not c.shared_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}):fail("Wars peer placement unavailable");return
		var until:=Time.get_ticks_msec()+8000
		while not failed and (c.shared_pending or own_towers(c)<=before):
			if Time.get_ticks_msec()>until:fail("Wars peer placement rejected");return
			await process_frame
	while not failed and not c.shared_match_id.is_empty():
		if c.shared_state.phase=="build" and not c.shared_pending and not c.shared_state.members[int(c.shared_state.seat)].ready:
			if int(c.shared_state.wave)==1 and int(c.shared_state.team)==1 and int(c.shared_state.seat)==0 and not sent:
				if not c.shared_action("send",{"kind":"scout","gate":0}):fail("Wars rival send unavailable");return
				sent=true
				var until:=Time.get_ticks_msec()+8000
				while not failed and (c.shared_pending or c.shared_state.tower_wars.last.get("kind","")!="scout"):
					if Time.get_ticks_msec()>until:fail("Wars rival payment rejected");return
					await process_frame
				print("WARS_CI_RIVAL_SEND scout 0 65")
			var current_wave:=int(c.shared_state.wave)
			if grand_economy and current_wave not in prepared:
				prepared.append(current_wave)
				await improve_grand(c,current_wave)
			if failed or c.shared_match_id.is_empty():return
			if c.shared_state.phase=="build" and int(c.shared_state.wave)==current_wave and not c.shared_pending:
				if not c.shared_action("ready"):fail("Wars peer ready unavailable");return
		await process_frame
func _process(_delta:float)->bool:
	for c in clients:c.poll()
	if deadline>0 and Time.get_ticks_msec()>deadline:fail("Wars fixture timed out")
	return false
func _finalize()->void:
	for c in clients:c.close()

extends SceneTree
## CI-only real independent peers; Android is one of the actual seats.
var clients:Array[SiegeSharedLabClient]=[]
var size:int=4
var grand:bool=false
var marathon:bool=false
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
	if args.size() not in [1,2,3] or not args[0].is_valid_int() or int(args[0]) not in [2,4] or (args.size()>=2 and (args[0]!="4" or args[1] not in ["grand","marathon"])) or (args.size()==3 and not SiegeSharedPrivateRoom.valid_code(args[2])):fail("Shared CI size required");return
	grand=args.size()>=2
	marathon=grand and args[1]=="marathon"
	if marathon and args.size()!=3:fail("Marathon invite required");return
	if args.size()==3:room_code=args[2]
	size=int(args[0]);deadline=Time.get_ticks_msec()+420000
	for i in range(size*2-1):
		var c:=SiegeSharedLabClient.new("user://shared-ci-%d-%d.json"%[size,i]);clients.append(c);c.event_received.connect(receive.bind(c,i))
		if c.connect_local(9081)!=OK:fail("Shared peer unable to connect");return
func enable(c:SiegeSharedLabClient)->void:
	if not c.enable_shared():fail("Shared handshake failed")
func receive(e:Dictionary,c:SiegeSharedLabClient,i:int)->void:
	match str(e.get("event","")):
		"connected":
			if not c.register_player("Shared CI %d-%d"%[size,i]):fail("Shared peer registration failed")
		"registered":enable.call_deferred(c)
		"shared_support":
			if not room_code.is_empty():
				if not c.join_private_room(room_code,0 if i<size-1 else 1):fail("Shared invite join failed")
			elif not (c.request_grand_queue() if grand else c.request_shared_queue(size)):fail("Shared queue failed")
		"shared_queued":
			queued[i]=true
			if queued.size()==clients.size():print("SHARED_CI_QUEUED ",size," ",queued.size())
		"shared_room":
			if room_code.is_empty() or c.private_room.code!=room_code or bool(c.private_room.get("marathon",false))!=marathon:fail("Wrong private invite room");return
			queued[i]=true
			if queued.size()==clients.size():print("SHARED_CI_INVITED ",size," ",queued.size())
		"shared_start":
			if bool(c.shared_state.get("grand",false))!=grand or bool(c.shared_state.get("marathon",false))!=marathon:fail("Wrong actual arena queue");return
			play.call_deferred(c)
		"shared_end":
			if c.shared_result.get("arena","")!=("grand_marathon" if marathon else ("grand" if grand else "")):fail("Wrong actual arena result");return
			ended[i]=true;print("SHARED_CI_REAL_RESULT ",size," ",int(c.shared_state.team)," ",int(c.shared_state.seat)," ",int(c.shared_result.winner))
			if ended.size()==clients.size():quit()
		"error":fail("Shared lab peer error "+str(e.get("reason","")))
func choose(c:SiegeSharedLabClient)->Vector2i:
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
func own_towers(c:SiegeSharedLabClient)->int:
	var count:=0
	for t in c.shared_state.towers:
		if int(t.owner)==int(c.shared_state.seat):count+=1
	return count
func play(c:SiegeSharedLabClient)->void:
	# Android queues first, therefore trusted team 0 seat 0. This is an
	# explicitly unranked adversarial fixture, not a real player identity.
	if int(c.shared_state.team)==0:
		if int(c.shared_state.seat)==0:fail("Android should own seat zero");return
		for i in range(5):
			var cell:=choose(c);var before:=own_towers(c)
			if cell.x<0 or not c.shared_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}):fail("Shared peer placement unavailable");return
			var until:=Time.get_ticks_msec()+8000
			while not failed and (c.shared_pending or own_towers(c)<=before):
				if Time.get_ticks_msec()>until:fail("Shared peer placement rejected");return
				await process_frame
	while not failed and not c.shared_match_id.is_empty():
		if c.shared_state.phase=="build" and not c.shared_pending and not c.shared_state.members[int(c.shared_state.seat)].ready:
			if not c.shared_action("ready"):fail("Shared peer ready unavailable");return
		await process_frame
func _process(_delta:float)->bool:
	for c in clients:c.poll()
	if deadline>0 and Time.get_ticks_msec()>deadline:fail("Shared fixture timed out")
	return false
func _finalize()->void:
	for c in clients:c.close()

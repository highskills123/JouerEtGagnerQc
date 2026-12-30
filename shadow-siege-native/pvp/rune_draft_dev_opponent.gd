extends SceneTree
## Independent CI peer. Only sends the same authentic validated client
## actions a local human can send; never references the host battle state.
var client:SiegeRuneDraftLabClient
var data:Dictionary
var route:Array[Vector2i]=[]
var port:int=9084
var seed_id:int=738
var offset:int=1
var name_id:String="Fixture Rival"
var last_tick:int=-1
var last_wave:int=-1
var plan:Array[String]=[]
var failed:bool=false
var deadline:int=0
func _initialize()->void:call_deferred("start")
func fail(reason:String)->void:
	if failed:return
	failed=true;push_error(reason);quit(1)
func start()->void:
	Engine.max_fps=60;deadline=Time.get_ticks_msec()+900000
	var args:=OS.get_cmdline_user_args()
	if args.size()>3:fail("Invalid fixture args");return
	if args.size()>0:port=int(args[0])
	if args.size()>1:seed_id=int(args[1])
	if args.size()>2:offset=int(args[2])
	if port<1024 or port>65535 or seed_id<1 or seed_id>2147483646 or offset not in [0,1,2]:fail("Invalid fixture args");return
	data=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));route=SiegeRuneDraftBattle.draft_route()
	name_id="Draft Fixture %d"%offset
	client=SiegeRuneDraftLabClient.new("user://draft-fixture-peer-%d.json"%offset)
	client.event_received.connect(receive)
	if client.connect_local(port)!=OK:fail("Independent fixture connection failed")
func enable()->void:
	if not client.enable_draft():fail("Fixture capability opt-in failed")
func receive(e:Dictionary)->void:
	match str(e.get("event","")):
		"connected":
			if client.identity.is_empty() and not client.register_player(name_id):fail("Fixture registration failed")
		"registered","authenticated":enable.call_deferred()
		"draft_support":
			if not client.queue_draft(seed_id,false):fail("Fixture queue failed")
		"draft_end":
			if client.draft_result.get("reason")!="battle_complete" or int(client.draft_result.score[int(client.draft_state.player_seat)][0])<8:fail("Fixture did not complete actual eight rounds");return
			print("DRAFT_CI_REAL_RESULT ",int(client.draft_state.player_seat)," ",JSON.stringify(client.draft_result));quit()
		"error":fail("Independent fixture peer error "+str(e.get("reason","")))
func best(f:Dictionary,kind:String)->Vector2i:
	var occupied:Dictionary={}
	for t in f.towers:occupied[Vector2i(int(t.cell[0]),int(t.cell[1]))]=true
	var reach:=float(data.towers[kind].range);var cell:=Vector2i(-1,-1);var score:=0.0
	for x in range(SiegeRuneDraftBattle.EXTENT.x):
		for y in range(SiegeRuneDraftBattle.EXTENT.y):
			var p:=Vector2i(x,y)
			if p in route or occupied.has(p):continue
			var n:=0.0
			for at in route:
				if Vector2(p).distance_to(Vector2(at))<=reach:n+=1.0
			if n>score:score=n;cell=p
	return cell
func act()->void:
	if client.draft_match_id.is_empty() or client.draft_pending or client.draft_state.is_empty():return
	var f:=client.draft_state
	if int(f.tick)==last_tick or int(f.seq)<client.draft_seq or int(f.rival_offline_ticks)>0:return
	last_tick=int(f.tick)
	if f.phase=="build" and not f.ready:
		if f.chosen=="":
			if f.offers.is_empty():return
			client.action_draft("draft",{"kind":f.offers[offset%f.offers.size()]});return
		if int(f.wave)!=last_wave:
			last_wave=int(f.wave);plan=[str(f.chosen),"spirit","blade"]
		while not plan.is_empty():
			var kind:String=plan.pop_front()
			if f.towers.size()>=int(f.capacity) or int(f.gold)<int(data.towers[kind].cost):continue
			var cell:=best(f,kind)
			if cell.x>=0:client.action_draft("build",{"kind":kind,"x":cell.x,"y":cell.y});return
		if f.towers.size()<8 and int(f.gold)>=int(data.towers.spirit.cost):
			var cell:=best(f,"spirit")
			if cell.x>=0:client.action_draft("build",{"kind":"spirit","x":cell.x,"y":cell.y});return
		client.action_draft("ready");return
	if f.phase=="wave" and f.board_phase=="wave" and float(f.skill_cd)<=0 and not f.enemies.is_empty():
		var e:Dictionary=f.enemies[0]
		for other in f.enemies:
			if float(other.progress)>float(e.progress):e=other
		var p:=Vector2i(Vector2(float(e.at[0]),float(e.at[1])).round())
		client.action_draft("cast",{"x":p.x,"y":p.y})
func _process(_dt:float)->bool:
	if client!=null:client.poll();act()
	if deadline>0 and Time.get_ticks_msec()>deadline:fail("Independent draft fixture timed out")
	return false
func _finalize()->void:
	if client:client.close()

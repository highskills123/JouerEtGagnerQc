extends SceneTree
## CI-only three independent authenticated peers for the actual Android seat.
var clients:Array[SiegeCoopHeroLabClient]=[]
var ended:Dictionary={}
var last_tick:Dictionary={}
var failed:bool=false
var deadline:int=0
func _initialize()->void:call_deferred("start")
func fail(reason:String)->void:
	if failed:return
	failed=true;push_error(reason);quit(1)
func start()->void:
	Engine.max_fps=60;deadline=Time.get_ticks_msec()+600000
	for i in range(3):
		var c:=SiegeCoopHeroLabClient.new("user://coop-ci-peer-%d.json"%i);clients.append(c);c.event_received.connect(receive.bind(c,i))
		if c.connect_local(9082)!=OK:fail("Co-op CI peer connection failed");return
func enable(c:SiegeCoopHeroLabClient)->void:
	if not c.enable_coop():fail("Co-op CI handshake failed")
func receive(e:Dictionary,c:SiegeCoopHeroLabClient,i:int)->void:
	match str(e.get("event","")):
		"connected":
			if not c.register_player("Coop CI Ally %d"%i):fail("Registration failed")
		"registered":enable.call_deferred(c)
		"coop_support":
			if not c.queue_coop(4,["akira","ren","mira"][i],false):fail("Co-op queue failed")
		"coop_end":
			if not c.coop_result.get("won",false):fail("Actual co-op match was not won");return
			ended[i]=true;print("COOP_CI_REAL_RESULT 4 ",int(c.coop_state.seat)," ",c.coop_state.own.id," ",int(c.coop_result.lives)," ",int(c.coop_result.kills))
			if ended.size()==clients.size():quit()
		"error":fail("Co-op CI peer error "+str(e.get("reason","")))
func act(c:SiegeCoopHeroLabClient,i:int)->void:
	if c.coop_match_id.is_empty() or c.coop_pending or c.coop_state.is_empty():return
	var f:=c.coop_state;var own:Dictionary=f.own
	if int(f.tick)==int(last_tick.get(i,-1)):return
	last_tick[i]=int(f.tick)
	if f.phase=="build" and not f.ready[int(f.seat)]:
		for kind in ["edge","focus","stride"]:
			var tier:int=own.gear[kind]
			if tier<3 and int(own.gold)>=int(SiegeHeroDefenseBattle.BASE_COSTS[kind])*(tier+1):
				c.action_coop("equip",{"kind":kind});return
		c.action_coop("ready");return
	if f.phase!="wave" or f.enemies.is_empty():return
	# Station genuine allies in distinct sectors, leaving the user meaningful
	# opportunities to move and cast rather than a scripted instant clear.
	var route:=SiegeHeroDefenseBattle.echo_route()
	var anchor:=route[mini(route.size()-3,roundi(float(route.size()-1)*float(int(f.seat))/4.0))]
	var old:=Vector2i(int(own.cell[0]),int(own.cell[1]))
	if own.move_cd<=0 and old!=anchor:
		c.action_coop("move",{"x":anchor.x,"y":anchor.y});return
	var target:Dictionary={}
	for e in f.enemies:
		if Vector2(float(e.at[0]),float(e.at[1])).distance_to(Vector2(anchor))>3.0:continue
		if target.is_empty() or float(e.progress)>float(target.progress):target=e
	if not target.is_empty() and own.skill_cd<=0:
		var cell:=Vector2i(Vector2(float(target.at[0]),float(target.at[1])).round())
		c.action_coop("cast",{"x":cell.x,"y":cell.y})

func _process(_dt:float)->bool:
	for i in range(clients.size()):clients[i].poll();act(clients[i],i)
	if deadline>0 and Time.get_ticks_msec()>deadline:fail("Co-op CI allies timed out")
	return false
func _finalize()->void:
	for c in clients:c.close()

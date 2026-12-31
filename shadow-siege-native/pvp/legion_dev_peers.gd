extends SceneTree
## Seven independent authenticated local test peers. Actual WebSocket
## clients choose and spend using their own received private frames.
var clients:Array[SiegeLegionLabClient]=[]
var initialized:Dictionary={}
var plans:Dictionary={}
var attempts:Dictionary={}
var room:String="APKCAMP"
var policy:String="free"
var rounds:int=6
var port:int=9085
var players:int=4
func _initialize()->void:call_deferred("start")
func start()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size() not in [4,5] or not args[0].is_valid_int() or not SiegeLegionWire.room(args[1]) or not SiegeLegionDraft.valid_policy(args[2]) or not args[3].is_valid_int():quit(1);return
	port=int(args[0]);room=args[1];policy=args[2];rounds=int(args[3])
	if args.size()==5:
		if not args[4].is_valid_int():quit(1);return
		players=int(args[4])
	if rounds not in [6,30] or players not in [1,4]:quit(1);return
	Engine.max_fps=60
	for i in range(players*2-1):
		var c:=SiegeLegionLabClient.new("user://legion-peer-%d.json"%i)
		clients.append(c)
		if c.connect_local(port)!=OK:quit(1);return
func _process(_delta:float)->bool:
	for i in range(clients.size()):
		var c:=clients[i];c.poll()
		if c.connected and not c.authenticated and not initialized.has(i):
			if c.identity.is_empty():c.register_player("Legion Test %d"%i)
			initialized[i]=true
		if c.authenticated and not c.opt_in:c.enable_legion()
		if c.enabled and (players==4 or c.duel_enabled) and c.queued.is_empty() and c.requested.is_empty() and c.legion_match_id.is_empty() and c.legion_result.is_empty():c.queue_legion(room,0 if i<players else 1,policy,rounds,players)
		if c.legion_match_id.is_empty() or c.legion_pending:continue
		var f:=c.legion_state
		if f.is_empty() or f.phase!="build" or f.ready:continue
		# One action per newly confirmed snapshot. This is a genuine client
		# and never reads or mutates the host's model.
		var stamp:=Vector2i(int(f.wave),int(f.next_seq))
		if plans.get(i)==stamp or int(f.next_seq)!=c.legion_seq:continue
		plans[i]=stamp
		var key:=Vector2i(i,int(f.wave));var n:=int(attempts.get(key,0));attempts[key]=n+1
		if n>=5:c.action_legion("ready");continue
		if int(f.wave)>0 and bool(f.raid.available) and int(f.lumber)>=110 and n==0:
			c.action_legion("send",{"kind":"armor","gate":(int(f.seat)+1)%players});continue
		var picks:Array=f.choices.duplicate()
		var owned:int=f.own_fighters.size()
		if owned==0:picks=picks.filter(func(k):return k in SiegeLegionDraft.FRONTLINE)
		elif owned==1:picks=picks.filter(func(k):return k in SiegeLegionDraft.RANGED)
		picks.sort_custom(func(a,b):return int(SiegeVanguardBoard.role_spec(a).cost)<int(SiegeVanguardBoard.role_spec(b).cost))
		if owned>=3 and int(f.workers)==0 and int(f.gold)>=60:c.action_legion("worker");continue
		if owned<8 and not picks.is_empty():
			var kind:String=picks[0]
			if int(f.gold)>=int(SiegeVanguardBoard.role_spec(kind).cost):
				for pad in [10,20,30,40,45,55,60,65]:
					if not f.own_fighters.any(func(r):return int(r.pad)==pad):
						c.action_legion("recruit",{"slot":pad,"kind":kind});break
				continue
		c.action_legion("ready")
	if clients.size()==players*2-1 and clients.all(func(c):return not c.legion_result.is_empty()):
		print(("LEGION_REAL_SEVEN_PEERS_COMPLETED " if players==4 else "LEGION_REAL_DUEL_PEER_COMPLETED "),JSON.stringify(clients[0].legion_result));quit()
	return false
func _finalize()->void:
	for c in clients:c.close()

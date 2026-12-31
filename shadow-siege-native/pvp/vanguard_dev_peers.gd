extends SceneTree
## CI-only independent authenticated local test peers (not in-app AI).
## Each real client uses only its own accepted view and legal commands.
var clients:Array[SiegeVanguardLabClient]=[]
var ended:Dictionary={}
var last_tick:Dictionary={}
var observed_signals:Dictionary={}
var deadline:int=0
var size:int=1
var code:String="VANGUARD"
var port:int=9084
var variant:String="classic"
var failed:bool=false
var ranked:bool=false
func _initialize()->void:call_deferred("start")
func fail(reason:String)->void:
	if failed:return
	failed=true;push_error(reason);quit(1)
func start()->void:
	Engine.max_fps=60;deadline=Time.get_ticks_msec()+900000;var args:=OS.get_cmdline_user_args()
	if args.has("--ranked-lab"):ranked=true;args.remove_at(args.find("--ranked-lab"))
	if args.size() not in [3,4] or not args[0].is_valid_int() or not args[2].is_valid_int():fail("Arguments size code port [arena] required");return
	size=int(args[0]);code=args[1];port=int(args[2]);variant=args[3] if args.size()==4 else "classic"
	if size not in [1,2,4] or not SiegeVanguardLabServer.room_valid(code) or port<1024 or port>65535 or not (SiegeVanguardLabServer.variant_valid(variant,size) if ranked else SiegeVanguardLabServer.private_variant_valid(variant,size)):fail("Invalid args");return
	for i in range(size*2-1):
		var c:=SiegeVanguardLabClient.new("user://vanguard-ci-peer-%d.json"%i);clients.append(c);c.event_received.connect(receive.bind(c,i))
		if c.connect_local(port)!=OK:fail("Vanguard peer connect failed");return
func enable(c:SiegeVanguardLabClient)->void:
	if not c.enable_vanguard():fail("Vanguard handshake failed")
func receive(e:Dictionary,c:SiegeVanguardLabClient,i:int)->void:
	match str(e.get("event","")):
		"connected":
			if not c.register_player("Vanguard CI %d"%i):fail("Vanguard register failed")
		"registered":enable.call_deferred(c)
		"vanguard_support":
			var side:=0 if i<size-1 else 1
			if not (c.queue_ranked_vanguard(size,variant) if ranked else c.queue_vanguard(size,side,code,variant)):fail("Vanguard room queue failed")
		"vanguard_state","vanguard_start":
			for signal_row in c.vanguard_state.get("pings",[]):
				var key:="%d:%d:%d:%s:%d"%[int(c.vanguard_state.team),int(c.vanguard_state.seat),int(signal_row.seat),str(signal_row.kind),int(signal_row.gate)]
				if not observed_signals.has(key):
					observed_signals[key]=true
					print("VANGUARD_CI_PEER_SIGNAL ",int(c.vanguard_state.team)," ",int(c.vanguard_state.seat)," ",int(signal_row.seat)," ",str(signal_row.kind)," ",int(signal_row.gate))
		"vanguard_end":
			if int(c.vanguard_result.get("team_size",-1))!=size or c.vanguard_result.get("arena_variant","classic")!=variant:fail("Invalid Vanguard result");return
			if ranked:
				if not c.vanguard_match_ranked or not c.ranking.get("recorded",false):fail("Missing durable ranked result");return
				print("VANGUARD_CI_RANK_RECEIPT ",int(c.vanguard_state.team)," ",int(c.vanguard_state.seat)," ",JSON.stringify(c.ranking))
			ended[i]=true;print("VANGUARD_CI_REAL_RESULT ",size," ",int(c.vanguard_state.team)," ",int(c.vanguard_state.seat)," ",int(c.vanguard_result.winner)," ",JSON.stringify(c.vanguard_result.team_scores))
			if ended.size()==clients.size():quit()
		"error":fail("Vanguard CI peer error "+str(e.get("reason","")))
func act(c:SiegeVanguardLabClient,i:int)->void:
	if c.vanguard_match_id.is_empty() or c.vanguard_pending or c.vanguard_state.is_empty():return
	var f:=c.vanguard_state;var local:=int(f.seat)
	if int(f.tick)==int(last_tick.get(i,-1)):return
	last_tick[i]=int(f.tick)
	if f.phase!="build" or f.members[local].ready:return
	var v:Dictionary=f.vanguard;var wars:Dictionary=f.tower_wars
	# On the explicitly ranked fixture one independent peer saves
	# Ember in wave 3 instead of sending; this creates a real asymmetric
	# raid count without fabricated score or deterministic forced winner.
	var save_ember:=ranked and i==0 and int(wars.next_wave)==3
	if wars.available and int(wars.used)==0 and int(v.embers)>=65 and not save_ember:
		var kind:="armor" if int(v.embers)>=110 else "scout"
		c.action_vanguard("send",{"kind":kind,"gate":(local+int(wars.next_wave))%size});return
	var roles:=["bulwark","ranger","arcanist","vanguard","ranger","vanguard","arcanist","bulwark"]
	if int(v.owned)>=4 and int(v.workers)<(1 if int(f.wave)<2 else 2) and int(v.worker_cost)>=0 and int(f.gold)>=int(v.worker_cost):
		c.action_vanguard("worker");return
	var count:=int(v.owned)
	if count<8:
		var role:String=roles[count]
		if int(f.gold)<int(SiegeVanguardBoard.ROLES[role].cost):role="vanguard"
		if int(f.gold)>=int(SiegeVanguardBoard.ROLES[role].cost):
			for slot in range(6,c.vanguard_geometry.routes[local].size()-2,2):
				if f.fighters.any(func(row):return int(row.owner)==local and int(row.home)==slot):continue
				c.action_vanguard("recruit",{"slot":slot,"kind":role});return
	for row in f.fighters:
		if int(row.owner)==local and int(row.forge_cost)>=0 and int(f.gold)>=int(row.forge_cost):
			c.action_vanguard("forge",{"slot":int(row.home)});return
	c.action_vanguard("ready")
func _process(_dt:float)->bool:
	for i in range(clients.size()):clients[i].poll();act(clients[i],i)
	if deadline>0 and Time.get_ticks_msec()>deadline:fail("Vanguard CI peers timed out")
	return false
func _finalize()->void:
	for c in clients:c.close()

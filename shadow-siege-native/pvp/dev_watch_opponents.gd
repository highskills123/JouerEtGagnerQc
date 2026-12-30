extends SceneTree
## CI-only independent WebSocket clients. They issue normal legal actions;
## the Android client is the remaining participant. Never used in live queues.
var clients:Array[SiegeRankedClient]=[]
var team_size:int=0
var mixed_mode:bool=false
var deadline:int=0
var queued:Dictionary={}
var started:Dictionary={}
var ended:Dictionary={}
var failed:bool=false
func _initialize()->void:call_deferred("start")
func fail(reason:String)->void:
	if failed:return
	failed=true;push_error(reason);quit(1)
func start()->void:
	Engine.max_fps=60
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or not args[0].is_valid_int():fail("Team fixture size required");return
	mixed_mode=true
	team_size=int(args[0])
	if team_size not in [2,4]:fail("Invalid team fixture size");return
	deadline=Time.get_ticks_msec()+600000
	for i in range(team_size*2-1):
		var c:=SiegeRankedClient.new("user://ci-watch-%d-%d.json"%[team_size,i]);clients.append(c)
		c.event_received.connect(receive.bind(c,i))
		if c.connect_local(9080)!=OK:fail("Team fixture connect failed");return
func receive(e:Dictionary,c:SiegeRankedClient,i:int)->void:
	match str(e.get("event")):
		"connected":
			if not c.register_player("Watch Peer %d-%d"%[team_size,i]):fail("Team fixture registration failed")
		"registered":
			if not c.enable_teams():fail("Team capability unavailable")
		"team_support":
			if not c.request_team_queue(team_size,mixed_mode):fail("Team fixture queue failed")
		"team_queued":
			queued[i]=true
			if queued.size()==clients.size():print("WATCH_CI_QUEUED ",team_size," ",queued.size())
		"team_match_start":
			started[i]=true
			play_board.call_deferred(c)
		"team_match_end":
			ended[i]=true
			print("WATCH_CI_REAL_RESULT ",team_size," ",int(e.seat)," ",int(e.result.winner)," ",int(e.delta))
			if ended.size()==clients.size():quit()
		"error":fail("Team fixture server error "+str(e.get("reason","unknown")))
func play_board(c:SiegeRankedClient)->void:
	var human_team:=-1
	for i in range(c.team_profiles.size()):
		if c.team_profiles[i].name=="Android Watch":
			human_team=0 if i<team_size else 1;break
	if human_team<0:fail("Android human participant missing");return
	var allied:bool=int(c.team_state.team)==human_team
	var clockwork:bool=c.team_state.ruleset==SiegeRankedDuel.CLOCKWORK_RULESET
	if mixed_mode and not clockwork:fail("Fixture expected real Clockwork");return
	if allied:
		if clockwork:
			if not c.team_action("move",{"x":6,"y":2}):fail("Team fixture move failed");return
			while c.team_pending and not failed:await process_frame
		var formation:Array=[[3,2,"frost"],[4,2,"spirit"],[1,1,"spirit"],[6,4,"tide"],[0,4,"spirit"],[4,5,"blade"],[8,1,"prism"]] if clockwork else [[1,3,"spirit"],[2,2,"spirit"],[4,2,"spirit"],[4,4,"spirit"],[5,3,"spirit"],[5,4,"spirit"]]
		for row in formation:
			if not c.team_action("place",{"kind":row[2],"x":row[0],"y":row[1]}):fail("Team fixture action could not be sent");return
			while c.team_pending and not failed:await process_frame
	# Keep allies available for the viewer's authentic loss. The real server
	# still has its ordinary auto-start timer; no board or tick is injected.
	if not allied:
		if not c.team_action("ready"):fail("Team fixture could not start real wave");return
	if clockwork:
		var prepared:Array[int]=[]
		while not c.team_match_id.is_empty() and not failed:
			await process_frame
			var state:=c.team_state
			if state.get("phase")!="build" or int(state.wave) in prepared or c.team_pending:continue
			if allied:
				var human_ended:=false
				for member in state.members:
					if int(member.seat)<c.team_profiles.size() and c.team_profiles[int(member.seat)].name=="Android Watch":
						human_ended=member.phase in ["won","lost"];break
				if not human_ended:continue
			elif int(state.wave)==0:continue
			var wave:=int(state.wave)
			prepared.append(wave)
			# Only actual legal new placements, once each. At later waves
			# do not attempt to place Thunder on its occupied pad again.
			if allied and wave in [1,2]:
				var command:Dictionary={"kind":"flame","x":3,"y":3} if wave==1 else {"kind":"thunder","x":7,"y":2}
				if not c.team_action("place",command):fail("Team fixture later placement failed");return
				while c.team_pending and not failed:await process_frame
				if wave==2 and c.team_state.get("phase")=="build" and int(c.team_state.wave)==wave:
					if not c.team_action("upgrade",{"x":3,"y":2}):fail("Team fixture upgrade failed");return
					while c.team_pending and not failed:await process_frame
			# Only the CI ally chooses to use its ordinary remaining build
			# window; no altered simulation speed, timers, packets or scores.
			# Keep the genuine live field available on slower Android runners.
			if allied and c.team_state.get("phase")=="build" and int(c.team_state.wave)==wave:
				print("WATCH_CI_OBSERVE_WINDOW ",team_size," ",int(c.team_state.seat)," ",wave," ",int(c.team_state.build_ticks))
				while not failed and not c.team_match_id.is_empty() and c.team_state.get("phase")=="build" and int(c.team_state.wave)==wave and int(c.team_state.build_ticks)>4*SiegeRankedDuel.TICK_RATE:
					await process_frame
			if failed or c.team_match_id.is_empty():return
			if c.team_state.get("phase")!="build" or int(c.team_state.wave)!=wave or c.team_pending:continue
			if not c.team_action("ready"):fail("Team fixture later ready failed");return
func _process(_delta:float)->bool:
	for c in clients:c.poll()
	if deadline>0 and Time.get_ticks_msec()>deadline:fail("Team fixture timeout")
	return false
func _finalize()->void:
	for c in clients:c.close()

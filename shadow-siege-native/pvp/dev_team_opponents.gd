extends SceneTree
## CI-only independent WebSocket clients. They issue normal legal actions;
## the Android client is the remaining participant. Never used in live queues.
var clients:Array[SiegeRankedClient]=[]
var team_size:int=0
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
	team_size=int(args[0])
	if team_size not in [2,4]:fail("Invalid team fixture size");return
	deadline=Time.get_ticks_msec()+360000
	for i in range(team_size*2-1):
		var c:=SiegeRankedClient.new("user://ci-team-%d-%d.json"%[team_size,i]);clients.append(c)
		c.event_received.connect(receive.bind(c,i))
		if c.connect_local(9080)!=OK:fail("Team fixture connect failed");return
func receive(e:Dictionary,c:SiegeRankedClient,i:int)->void:
	match str(e.get("event")):
		"connected":
			if not c.register_player("CI Team %d-%d"%[team_size,i]):fail("Team fixture registration failed")
		"registered":
			if not c.enable_teams():fail("Team capability unavailable")
		"team_support":
			if not c.request_team_queue(team_size):fail("Team fixture queue failed")
		"team_queued":
			queued[i]=true
			if queued.size()==clients.size():print("TEAM_CI_QUEUED ",team_size," ",queued.size())
		"team_match_start":
			started[i]=true
			play_board.call_deferred(c)
		"team_match_end":
			ended[i]=true
			print("TEAM_CI_REAL_RESULT ",team_size," ",int(e.seat)," ",int(e.result.winner)," ",int(e.delta))
			if ended.size()==clients.size():quit()
		"error":fail("Team fixture server error "+str(e.get("reason","unknown")))
func play_board(c:SiegeRankedClient)->void:
	var human_team:=-1
	for i in range(c.team_profiles.size()):
		if c.team_profiles[i].name=="Android Team":
			human_team=0 if i<team_size else 1;break
	if human_team<0:fail("Android human participant missing");return
	if int(c.team_state.team)==human_team:
		for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
			if not c.team_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}):fail("Team fixture action could not be sent");return
			while c.team_pending and not failed:await process_frame
	if not c.team_action("ready"):fail("Team fixture could not start real wave")
func _process(_delta:float)->bool:
	for c in clients:c.poll()
	if deadline>0 and Time.get_ticks_msec()>deadline:fail("Team fixture timeout")
	return false
func _finalize()->void:
	for c in clients:c.close()

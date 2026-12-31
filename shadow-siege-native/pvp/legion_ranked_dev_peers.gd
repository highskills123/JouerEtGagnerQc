extends SceneTree
## Actual independent local clients. No access to host model or rating store.
var clients:Array[SiegeLegionLabClient]=[]
var initialized:Dictionary={}
var requested_status:Dictionary={}
var stage:=0
var players:=1
var policy:="free"
var port:=9085
var signal_path:=""
var losing:Array[int]=[]
var start_ms:=0
func _initialize()->void:call_deferred("start")
func start()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=4 or not args[0].is_valid_int() or not args[1].is_valid_int():quit(1);return
	port=int(args[0]);players=int(args[1]);policy=args[2];signal_path=args[3]
	if not SiegeLegionDraft.valid_policy(policy) or players not in [1,4]:quit(1);return
	Engine.max_fps=60;start_ms=Time.get_ticks_msec()
	for i in range(players*2-1):
		var c:=SiegeLegionLabClient.new("user://legion-rank-android-peer-%d.json"%i)
		clients.append(c)
		if c.connect_local(port)!=OK:quit(1);return
func _process(_delta:float)->bool:
	if Time.get_ticks_msec()-start_ms>240000:push_error("Ranked peer proof timed out");quit(1);return false
	for i in range(clients.size()):
		var c:=clients[i]
		c.poll()
		if stage==1 and i in losing:continue
		if c.connected and not c.authenticated and not initialized.has(i):
			if not c.identity.is_empty() or not c.register_player("Ranked APK Peer %d"%i):quit(1);return false
			initialized[i]=true
		if c.authenticated and not c.opt_in:c.enable_legion()
		if stage==0:
			if c.ranked_enabled and c.queued.is_empty() and c.requested.is_empty() and c.legion_match_id.is_empty():c.queue_ranked_legion(players,policy)
			var f:=c.legion_state
			if f.is_empty() or f.phase!="build" or f.ready or c.legion_pending or int(f.next_seq)!=c.legion_seq:continue
			if f.own_fighters.is_empty():
				var choices:Array=f.choices.filter(func(k):return k in SiegeLegionDraft.FRONTLINE)
				if choices.is_empty() or not c.action_legion("recruit",{"slot":10,"kind":choices[0]}):quit(1);return false
			else:c.action_legion("ready")
	# All peers have a real wave, with actual enemies visible. The team
	# missing one peer is the installed Android player's team.
	if stage==0 and clients.size()==players*2-1 and clients.all(func(c):return c.ranked_match and c.legion_state.phase=="wave" and c.legion_state.camps[0].enemies.size()>0 and c.legion_state.camps[1].enemies.size()>0):
		var left:=clients.filter(func(c):return int(c.legion_state.team)==0).size()
		if left not in [players,players-1]:quit(1);return false
		var opponent:=0 if left==players else 1
		for i in range(clients.size()):
			if int(clients[i].legion_state.team)==opponent:losing.append(i);clients[i].close()
		assert(losing.size()==players)
		print("LEGION_RANKED_PEERS_REAL_WAVE_DISCONNECT ",players," ",losing.size())
		stage=1
	if stage==1 and FileAccess.file_exists(signal_path):
		for i in losing:
			if clients[i].connect_local(port)!=OK:push_error("Cannot reconnect after actual receipt");quit(1);return false
		stage=2
	if stage==2:
		for i in range(clients.size()):
			var c:=clients[i]
			if c.ranked_enabled and c.ranked_status.is_empty() and not requested_status.has(i):
				if c.request_ranked_status(players,policy):requested_status[i]=true
		if clients.all(func(c):return not c.ranked_status.is_empty()):
			for i in range(clients.size()):
				var status:=clients[i].ranked_status
				assert(status.history.size()==1 and int(status.profile.rating)==(984 if i in losing else 1016))
			print("LEGION_RANKED_PEERS_REAL_HISTORY ",players," ",losing.size()," ",clients.size())
			quit()
	return false
func _finalize()->void:
	for c in clients:c.close()

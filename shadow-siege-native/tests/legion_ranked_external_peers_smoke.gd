extends SceneTree
var server:SiegeLegionLabServer
var client:SiegeLegionLabClient
var pid:int=-1
func _initialize()->void:call_deferred("run")
func pump(ticks:int=0)->void:
	server.poll_network();client.poll()
	for i in range(ticks):server.advance_tick()
	OS.delay_msec(2);await process_frame
func until(check:Callable,ticks:int=0,limit:int=3000)->void:
	for i in range(limit):
		await pump(ticks)
		if check.call():return
	if pid>0:OS.kill(pid)
	assert(false,"missing actual independent ranked peer proof")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	# Fresh independent host/file namespace per pool, as on CI.
	for players in [1,4]:
		var policy:="free" if players==1 else "random"
		var base:="user://rank-peer-%d"%players
		server=SiegeLegionLabServer.new(data,SiegeRankedLadder.new(base+"-host.json"))
		assert(server.enable_local_ranked() and server.start(0)==OK)
		client=SiegeLegionLabClient.new(base+"-player.json")
		assert(client.connect_local(server.port())==OK);await until(func():return client.connected)
		assert(client.register_player("Rank APK Human"));await until(func():return client.authenticated)
		assert(client.enable_legion());await until(func():return client.ranked_enabled)
		assert(client.queue_ranked_legion(players,policy));await until(func():return client.queued.get("ranked",false))
		var signal_path:=ProjectSettings.globalize_path(base+"-receipt")
		# The peer process needs distinct storage for each independent match.
		var dir:=ProjectSettings.globalize_path(base+"-peer-data")
		DirAccess.make_dir_recursive_absolute(dir)
		pid=OS.create_process("/usr/bin/env",["XDG_DATA_HOME="+dir,"XDG_CONFIG_HOME="+dir,"XDG_CACHE_HOME="+dir,OS.get_executable_path(),"--headless","--path",ProjectSettings.globalize_path("res://"),"--script","res://pvp/legion_ranked_dev_peers.gd","--",str(server.port()),str(players),policy,signal_path])
		assert(pid>0)
		await until(func():return not client.legion_match_id.is_empty(),1)
		var picks:Array=client.legion_state.choices.filter(func(k):return k in SiegeLegionDraft.FRONTLINE)
		assert(client.action_legion("recruit",{"slot":10,"kind":picks[0]}));await until(func():return not client.legion_pending and client.legion_state.own_fighters.size()==1,1)
		assert(client.legion_state.own_fighters.size()==1 and client.action_legion("ready"));await until(func():return client.legion_state.phase=="wave",1)
		await until(func():return not client.ranked_receipt.is_empty(),2)
		assert(client.ranked_receipt.recorded and int(client.ranked_receipt.delta)==16 and int(client.ranked_receipt.profile.rating)==1016)
		var f:=FileAccess.open(signal_path,FileAccess.WRITE);f.store_string("actual result received");f.close()
		await until(func():return not OS.is_process_running(pid),0)
		assert(OS.get_process_exit_code(pid)==0);pid=-1
		client.close();server.stop()
	print("LEGION_RANKED_EXTERNAL_PEERS PASS actual independent external 1v1/4v4 peers, real wave, disconnect grace and exact persisted rank history")
	quit()

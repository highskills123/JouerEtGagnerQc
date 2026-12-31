extends SceneTree
var server:SiegeLegionLabServer
var client:SiegeLegionLabClient
var pid:int=-1
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();client.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=2400)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	if pid>0:OS.kill(pid)
	assert(false,"missing external independent peer state")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeLegionLabServer.new(data,SiegeRankedLadder.new("user://legion-duel-external-host.json"));assert(server.start(0)==OK)
	client=SiegeLegionLabClient.new("user://legion-duel-external-human.json");assert(client.connect_local(server.port())==OK)
	await until(func():return client.connected);assert(client.register_player("Legion Human"))
	await until(func():return client.authenticated);assert(client.enable_legion())
	await until(func():return client.enabled);assert(client.queue_legion("EXTP",1,"free",6,1))
	await until(func():return not client.queued.is_empty())
	pid=OS.create_process(OS.get_executable_path(),["--headless","--path",ProjectSettings.globalize_path("res://"),"--script","res://pvp/legion_dev_peers.gd","--",str(server.port()),"EXTP","free","6","1"])
	assert(pid>0)
	await until(func():return not client.legion_match_id.is_empty(),true)
	var mid:=client.legion_match_id;var m:SiegeLegionMatch=server.legion_matches[mid].game
	assert(int(client.legion_state.team)==1 and int(client.legion_state.seat)==0)
	assert(client.action_legion("recruit",{"kind":"vanguard","slot":10}));await until(func():return not client.legion_pending)
	assert(client.action_legion("ready"))
	await until(func():return m.phase=="wave",true)
	assert(m.team_size==1 and m.boards[0].fighters.size()>=1 and m.boards[1].fighter_count(0)==1)
	client.close();OS.kill(pid);pid=-1;server.stop()
	print("LEGION_EXTERNAL_DUEL_PEER PASS actual external helper process connected one independent authenticated client; native 1v1 host begins genuine wave")
	quit()

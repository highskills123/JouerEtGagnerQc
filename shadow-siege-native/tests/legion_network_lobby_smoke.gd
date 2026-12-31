extends SceneTree
var server:SiegeLegionLabServer
var lobby:SiegeLegionNetworkLobby
var others:Array[SiegeLegionLabClient]=[]
func _initialize()->void:call_deferred("run")
func pump(ticks:int=0)->void:
	server.poll_network()
	for c in others:c.poll()
	for i in range(ticks):server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,ticks:int=0,limit:int=1200)->void:
	for i in range(limit):
		await pump(ticks)
		if check.call():return
	assert(false,"missing actual native Legion network state")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeLegionLabServer.new(data,SiegeRankedLadder.new("user://legion-ui-accounts.json"));assert(server.start(0)==OK)
	lobby=SiegeLegionNetworkLobby.new();lobby.setup_network(data,"free",6,server.port(),"user://legion-ui-local.json");root.add_child(lobby);lobby.size=Vector2(720,1280)
	for i in range(8):await pump()
	assert(Rect2(Vector2.ZERO,lobby.size).encloses(lobby.join_button.get_global_rect()))
	lobby.login_button.pressed.emit();await until(func():return lobby.client.connected)
	lobby.name_field.text="Native Legion";lobby.register_button.pressed.emit();await until(func():return lobby.client.enabled)
	lobby.team_buttons[1].pressed.emit();lobby.code_field.text="UICAMP";lobby.join_button.pressed.emit();await until(func():return not lobby.client.queued.is_empty())
	for i in range(7):
		var c:=SiegeLegionLabClient.new("user://legion-ui-other-%d.json"%i);others.append(c);assert(c.connect_local(server.port())==OK)
		await until(func():return c.connected);assert(c.register_player("Native Peer %d"%i));await until(func():return c.authenticated);assert(c.enable_legion());await until(func():return c.enabled)
		assert(c.queue_legion("UICAMP",0 if i<4 else 1,"free",6));await until(func():return not c.queued.is_empty())
	await until(func():return lobby.active and others.all(func(c):return not c.legion_match_id.is_empty()),1)
	for i in range(5):await pump()
	assert(lobby.arena.extent==Vector2i(57,36) and lobby.arena.camp_terrains.size()==2 and int(lobby.frame.team)==1 and int(lobby.frame.seat)==0)
	assert(not lobby.pause_button.is_visible_in_tree() and not lobby.speed_button.is_visible_in_tree())
	assert(Rect2(Vector2.ZERO,lobby.size).encloses(lobby.ready_button.get_global_rect()))
	var pad:=lobby.arena.world_pad(10);assert(pad.x>30 and lobby.arena.owned_pad_at(Vector2i(pad))==10 and lobby.arena.owned_pad_at(Vector2i(56-int(pad.x),int(pad.y)))==-1)
	lobby.select_pad(Vector2i(pad));lobby.role_buttons.vanguard.pressed.emit();lobby.build_button.pressed.emit()
	await until(func():return lobby.frame.own_fighters.size()==1 and int(lobby.frame.gold)==500,6)
	assert(lobby.arena.builder_pending==10 or lobby.arena.builder_hammer>0)
	lobby.worker_button.pressed.emit();await until(func():return int(lobby.frame.workers)==1 and int(lobby.frame.gold)==440,6)
	lobby.full_button.pressed.emit();assert(lobby.full_open and not lobby.panel.visible);lobby.request_back();assert(not lobby.full_open)
	lobby.ready_button.pressed.emit();await until(func():return lobby.frame.ready,6)
	for c in others:assert(c.action_legion("ready"));await until(func():return not c.legion_pending)
	await until(func():return lobby.frame.phase=="wave",6)
	assert(lobby.arena.camp_actors[1].state.fighters.size()==1 and lobby.frame.camps[0].fighters.is_empty())
	lobby.queue_free()
	for c in others:c.close()
	server.stop()
	print("LEGION_NETWORK_NATIVE_UI PASS real eight-account private room, right side mirror and owned pad, paid host-confirmed tower and worker, actual wave, no offline speed or pause")
	quit()

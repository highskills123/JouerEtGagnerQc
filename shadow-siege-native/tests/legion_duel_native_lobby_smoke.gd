extends SceneTree
var server:SiegeLegionLabServer
var lobby:SiegeLegionNetworkLobby
var rival:SiegeLegionLabClient
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in range(5):await process_frame
func pump(ticks:int=0)->void:
	server.poll_network()
	if rival!=null:rival.poll()
	for i in range(ticks):server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,ticks:int=0,limit:int=1200)->void:
	for i in range(limit):
		await pump(ticks)
		if check.call():return
	assert(false,"missing actual duel native state")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeLegionLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await settle()
	assert(l.players==4 and l.size_buttons.size()==2)
	l.size_buttons[1].pressed.emit();l.mode_buttons.free.pressed.emit();l.length_buttons[6].pressed.emit();await settle()
	assert(l.players==1 and l.play_button.text.contains("1v1") and l.selection_title.text.contains("TWO BUILDING SQUARES") and l.selection_arts[0].texture.resource_path==SiegeLegionTerrain.DUEL_ART)
	assert(Rect2(Vector2.ZERO,l.size).encloses(l.private_button.get_global_rect()))
	l.start(123);l.set_process(false);await settle()
	var a:=l.arena
	assert(a.extent==Vector2i(29,23) and a.camp_terrains[0].art.resource_path==SiegeLegionTerrain.DUEL_ART and l.frame.camps[0].max_lives==320)
	assert(a.camp_actors.size()==2 and a.camp_geometry.squares.size()==1 and l.frame.choices.size()==12)
	var pad:=a.world_pad(10);assert(a.owned_pad_at(Vector2i(pad))==10 and a.owned_pad_at(Vector2i(28-int(pad.x),int(pad.y)))==-1)
	l.select_pad(Vector2i(pad));l.role_buttons.vanguard.pressed.emit();l.build_button.pressed.emit()
	assert(l.frame.gold==500 and l.frame.own_fighters.size()==1 and a.camp_actors[0].state.fighters.size()==1)
	l.worker_button.pressed.emit();l.ready_button.pressed.emit()
	assert(l.frame.workers==1 and l.frame.ready)
	l.queue_free();await settle()
	# Same native Duel UI, two actual independent authenticated clients.
	server=SiegeLegionLabServer.new(data,SiegeRankedLadder.new("user://legion-duel-ui-host.json"));assert(server.start(0)==OK)
	lobby=SiegeLegionNetworkLobby.new();lobby.setup_network(data,"free",6,server.port(),"user://legion-duel-ui-local.json",1);root.add_child(lobby);lobby.size=Vector2(720,1280)
	for i in range(5):await pump()
	lobby.login_button.pressed.emit();await until(func():return lobby.client.connected)
	lobby.name_field.text="Duel Native";lobby.register_button.pressed.emit();await until(func():return lobby.client.enabled and lobby.client.duel_enabled)
	lobby.team_buttons[1].pressed.emit();lobby.code_field.text="DUELUI";lobby.join_button.pressed.emit();await until(func():return not lobby.client.queued.is_empty())
	rival=SiegeLegionLabClient.new("user://legion-duel-ui-rival.json");assert(rival.connect_local(server.port())==OK)
	await until(func():return rival.connected);assert(rival.register_player("Duel Opponent"));await until(func():return rival.authenticated);assert(rival.enable_legion());await until(func():return rival.duel_enabled)
	assert(rival.queue_legion("DUELUI",0,"free",6,1))
	await until(func():return lobby.active and not rival.legion_match_id.is_empty(),1)
	for i in range(5):await pump()
	assert(lobby.arena.extent==Vector2i(29,23) and lobby.players==1 and int(lobby.frame.team)==1 and not lobby.speed_button.is_visible_in_tree() and not lobby.pause_button.is_visible_in_tree())
	# The same real mini-map is present for the private right-side
	# client. Scout the other camp without sending a host action.
	var seq:int=lobby.frame.next_seq;var scout:=lobby.minimap.map_point(Vector2(6,6))
	var press:=InputEventScreenTouch.new();press.index=0;press.position=scout;press.pressed=true;lobby.minimap._gui_input(press)
	press.pressed=false;lobby.minimap._gui_input(press)
	for i in range(5):await pump()
	assert(lobby.arena.focus.x<14 and lobby.frame.next_seq==seq and int(lobby.frame.gold)==600 and not lobby.client.legion_pending)
	lobby.my_square.pressed.emit()
	assert(lobby.arena.focus.x>15)
	var rp:=lobby.arena.world_pad(10)
	assert(rp.x>15 and lobby.arena.owned_pad_at(Vector2i(rp))==10 and lobby.arena.owned_pad_at(Vector2i(28-int(rp.x),int(rp.y)))==-1)
	lobby.select_pad(Vector2i(rp));lobby.role_buttons.vanguard.pressed.emit();lobby.build_button.pressed.emit()
	await until(func():return lobby.frame.own_fighters.size()==1 and int(lobby.frame.gold)==500,6)
	lobby.worker_button.pressed.emit();await until(func():return int(lobby.frame.workers)==1 and int(lobby.frame.gold)==440,6)
	assert(lobby.arena.camp_actors[1].state.fighters.size()==1 and not lobby.gate_button.is_visible_in_tree())
	lobby.ready_button.pressed.emit();await until(func():return lobby.frame.ready,6)
	assert(rival.action_legion("ready"));await until(func():return lobby.frame.phase=="wave",6)
	lobby.queue_free();rival.close();server.stop()
	print("LEGION_DUEL_NATIVE_UI PASS real 1v1 selector and original terrain, both camps, solo paid build/worker, actual private right-side ownership and 2-client wave")
	quit()

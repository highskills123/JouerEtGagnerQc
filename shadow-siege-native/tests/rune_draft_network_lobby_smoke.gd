extends SceneTree
var server:SiegeRuneDraftLabServer
var lobby:SiegeRuneDraftNetworkLobby
var rival:SiegeRuneDraftLabClient
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func pump(ticking:bool=false)->void:
	server.poll_network();lobby.advance(.025);rival.poll()
	if ticking:server.advance_tick()
	OS.delay_msec(1)
func until(check:Callable,ticking:bool=false,limit:int=3000)->void:
	for i in range(limit):
		pump(ticking)
		if check.call():return
	print("DUEL UI DIAG phase ",lobby.in_match," client ",lobby.client.status," rival ",rival.status," ",server.draft_queue," ",server.draft_matches.keys())
	assert(false,"Missing genuine native draft lobby state")
func settled(c:SiegeRuneDraftLabClient)->bool:
	return not c.draft_pending and not c.draft_state.is_empty() and int(c.draft_state.seq)>=c.draft_seq
func touch(p:Vector2i)->void:
	var t:=InputEventScreenTouch.new();t.index=0;t.position=lobby.arena.point(Vector2(p));t.pressed=true;lobby.arena._gui_input(t);t.pressed=false;lobby.arena._gui_input(t)
func best(b:SiegeRuneDraftBattle,kind:String)->Vector2i:
	var reach:=float(b.data.towers[kind].range);var cell:=Vector2i(-1,-1);var score:=0.0
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var p:=Vector2i(x,y)
			if b.path_cells.has(p) or not b.tower_at(p).is_empty():continue
			var n:=0.0
			for at in b.path:
				if Vector2(p).distance_to(at)<=reach:n+=1.0
			if n>score:score=n;cell=p
	return cell
func rival_action(op:String,fields:Dictionary={})->void:
	assert(rival.action_draft(op,fields))
	until(func():return settled(rival),true)
func buy_human(b:SiegeRuneDraftBattle,kind:String)->void:
	if b.gold<int(b.data.towers[kind].cost) or b.towers.size()>=b.guardian_capacity:return
	lobby.roster_buttons[kind].pressed.emit();var p:=best(b,kind)
	assert(p.x>=0);touch(p);assert(not lobby.build_button.disabled)
	var old:=b.gold;lobby.build_button.pressed.emit()
	until(func():return settled(lobby.client),true)
	assert(b.gold==old-int(b.data.towers[kind].cost) and b.tower_at(p).type==kind)
func buy_rival(b:SiegeRuneDraftBattle,kind:String)->void:
	if b.gold<int(b.data.towers[kind].cost) or b.towers.size()>=b.guardian_capacity:return
	var p:=best(b,kind);assert(p.x>=0);rival_action("build",{"kind":kind,"x":p.x,"y":p.y})
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRuneDraftLabServer.new(data,SiegeRankedLadder.new("user://draft-native-server.json"));assert(server.start(0)==OK)
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var campaign_before:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;find_button(scene,"RUNE DRAFT").pressed.emit();await process_frame
	scene.rune_draft_lobby.seed_entry.text="738";find_button(scene,"PRIVATE DUEL").pressed.emit();await process_frame;await process_frame
	lobby=scene.rune_draft_lobby as SiegeRuneDraftNetworkLobby;assert(lobby!=null and lobby.seed_entry.text=="738")
	lobby.port=server.port();lobby.connect_button.pressed.emit()
	rival=SiegeRuneDraftLabClient.new("user://draft-native-rival.json");assert(rival.connect_local(server.port())==OK)
	until(func():return lobby.client.connected and rival.connected)
	lobby.name_field.text="Native Duel Player";lobby.register_button.pressed.emit();assert(rival.register_player("Independent Rival"))
	until(func():return lobby.client.authenticated and rival.authenticated)
	await process_frame;lobby.enable_if_needed();assert(rival.enable_draft())
	until(func():return lobby.client.draft_enabled and rival.draft_enabled)
	lobby.queue_button.pressed.emit();assert(rival.queue_draft(738,false))
	until(func():return lobby.in_match and not rival.draft_match_id.is_empty(),true)
	await process_frame;await process_frame
	assert(lobby.arena.battle==null and scene.get_viewport_rect().encloses(lobby.wave_button.get_global_rect()) and scene.get_viewport_rect().encloses(lobby.draft_row.get_global_rect()))
	var mid:=lobby.client.draft_match_id;var game:SiegeRuneDraftMatch=server.draft_matches[mid].game
	var seat:=int(lobby.client.draft_state.player_seat);var other:=1-seat
	var casts:=0
	for w in range(8):
		assert(game.phase=="build")
		var b:=game.boards[seat];var rb:=game.boards[other];var pick:=b.offers[0];var rpick:=rb.offers[1]
		assert(lobby.draft_buttons.has(pick));lobby.draft_buttons[pick].pressed.emit()
		until(func():return settled(lobby.client),true)
		if w==7:
			await process_frame;await process_frame
			assert(lobby.duel_prev.is_visible_in_tree() and lobby.duel_next.is_visible_in_tree())
			lobby.duel_next.pressed.emit();await process_frame;await process_frame
			assert(lobby.roster.scroll_horizontal>0)
			lobby.duel_generation+=1;await lobby.report_duel_controls(lobby.duel_generation)
			lobby.duel_prev.pressed.emit();await process_frame;await process_frame
			assert(lobby.roster.scroll_horizontal==0)
			lobby.duel_generation+=1;await lobby.report_duel_controls(lobby.duel_generation)
		for kind in [pick,"spirit","blade"]:buy_human(b,kind)
		while b.towers.size()<8 and b.gold>=125:buy_human(b,"spirit")
		assert(not lobby.wave_button.disabled);lobby.wave_button.pressed.emit()
		until(func():return settled(lobby.client),true)
		rival_action("draft",{"kind":rpick})
		for kind in [rpick,"spirit","blade"]:buy_rival(rb,kind)
		while rb.towers.size()<8 and rb.gold>=125:buy_rival(rb,"spirit")
		rival_action("ready");until(func():return game.phase=="wave",true)
		for i in range(15000):
			if game.phase!="wave" or game.finished:break
			if b.phase=="wave" and b.skill_cd<=0 and not b.enemies.is_empty() and not lobby.spell_button.disabled:
				var at:=Vector2i(b.point(b.enemies[0]).round());var previous:=b.skill_cd
				lobby.spell_button.pressed.emit();touch(at);until(func():return settled(lobby.client),true)
				if b.skill_cd>previous:casts+=1
			if rb.phase=="wave" and rb.skill_cd<=0 and not rb.enemies.is_empty():
				var at:=Vector2i(rb.point(rb.enemies[0]).round());rival_action("cast",{"x":at.x,"y":at.y})
			pump(true)
		until(func():return int(lobby.client.draft_state.round)==w+1 and lobby.client.draft_state.phase==game.phase,true)
		print("DRAFT DUEL NATIVE UI ROUND ",w+1," ",game.score(seat)," vs ",game.score(other))
	assert(game.finished and casts>0)
	until(func():return not lobby.in_match and not rival.draft_result.is_empty(),true)
	assert(lobby.client.draft_result==rival.draft_result and game.result.score[0][0]==8 and game.result.score[1][0]==8)
	assert(scene.campaign.export_backup()==campaign_before and server.ladder.matches.is_empty())
	scene.handle_native_back();await process_frame;assert(scene.rune_draft_lobby is SiegeRuneDraftLobby and not scene.rune_draft_lobby is SiegeRuneDraftNetworkLobby)
	rival.close();server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_RUNE_DRAFT_NETWORK_LOBBY PASS actual native menu/connect/hero-less seeded duel, real paid tower touches and spells, both independent peers complete eight waves, true common result, original campaign and ladder untouched")
	quit()

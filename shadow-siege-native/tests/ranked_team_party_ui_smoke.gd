extends SceneTree
var server:SiegeRankedServer
var scene
var lobby:SiegeRankedLobby
var rivals:Array[SiegeRankedClient]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();lobby.client.poll()
	for c in rivals:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1800)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Missing real squad UI state")
func run()->void:
	scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var original:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame;lobby=scene.ranked_lobby
	server=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://party-ui-base.json"));assert(server.start(0)==OK);lobby.server_port=server.port();lobby.connect_button.pressed.emit()
	for i in range(3):
		var c:=SiegeRankedClient.new("user://party-ui-other-%d.json"%i);rivals.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and rivals.all(func(c):return c.connected))
	lobby.name_field.text="Squad UI Player";lobby.register_button.pressed.emit()
	for i in range(3):assert(rivals[i].register_player("Squad UI Rival %d"%i))
	await until(func():return lobby.client.authenticated and lobby.client.team_party_advertised and rivals.all(func(c):return c.authenticated and c.team_party_advertised))
	for c in rivals:assert(c.enable_teams())
	await until(func():return rivals.all(func(c):return c.team_party_available))
	lobby.team_button.pressed.emit();await until(func():return lobby.client.team_party_available and lobby.team_screen)
	assert(lobby.party_button.visible);lobby.party_button.pressed.emit();await process_frame;await process_frame
	assert(lobby.party_open and lobby.party_create_row.visible and lobby.party_code_field.visible)
	var view:Rect2=scene.get_viewport_rect()
	for b in lobby.party_create_row.get_children():assert(view.encloses(b.get_global_rect()))
	lobby.party_create_row.get_child(0).pressed.emit();await until(func():return not lobby.client.team_party.is_empty())
	var code:String=lobby.client.team_party.code
	assert(lobby.party_status.text.contains(code) and lobby.party_queue_button.disabled and lobby.party_copy_button.visible)
	assert(lobby.party_members.get_child_count()==2 and lobby.party_members.get_child(1).text.contains("OPEN INVITE SLOT"))
	assert(lobby.party_members.get_child(0).text.contains("CAPTAIN") and lobby.party_members.get_child(0).has_theme_stylebox_override("normal"))
	assert(rivals[0].join_team_party(code) and rivals[1].create_team_party(2))
	await until(func():return lobby.client.team_party.members.size()==2 and not rivals[1].team_party.is_empty())
	assert(rivals[2].join_team_party(rivals[1].team_party.code))
	await until(func():return rivals[1].team_party.members.size()==2)
	assert(not lobby.party_queue_button.disabled)
	lobby.party_mix_button.pressed.emit();await until(func():return lobby.client.team_party.my_mixed)
	assert(lobby.party_queue_button.disabled and lobby.party_queue_button.text.contains("CONSENT"))
	assert(rivals[0].set_team_party_mixed(true));await until(func():return lobby.client.team_party.mixed_ready)
	assert(not lobby.party_queue_button.disabled and lobby.party_mix_button.text.contains("2/2"))
	assert(rivals[0].set_team_party_mixed(false));await until(func():return not lobby.client.team_party.mixed_ready)
	assert(lobby.party_queue_button.disabled)
	lobby.party_mix_button.pressed.emit();await until(func():return not lobby.client.team_party.my_mixed)
	assert(not lobby.party_queue_button.disabled)
	# A true socket close while this squad leader is in the lobby must not
	# silently leave stale enabled actions. Resume the same authenticated party.
	var old_peer:int=server.peer_for(lobby.client.identity.id)
	server.peers[old_peer].ws.close(1000,"test squad lobby interruption")
	await until(func():return lobby.party_reconnecting)
	assert(lobby.party_queue_button.disabled and lobby.party_leave_button.disabled and lobby.party_status.text.contains("Reconnecting squad"))
	for i in range(1800):
		lobby._process(0.1);await pump()
		if not lobby.party_reconnecting and lobby.client.team_party_available:break
	assert(not lobby.party_reconnecting and lobby.client.team_party.code==code and server.peer_for(lobby.client.identity.id)!=old_peer)
	assert(not lobby.party_queue_button.disabled and not lobby.party_leave_button.disabled)
	lobby.party_copy_button.pressed.emit();assert(lobby.party_copy_button.text=="COPIED ✓")
	lobby.party_queue_button.pressed.emit();await until(func():return lobby.client.team_party.queued,true)
	await until(func():return not lobby.client.team_queue_info.is_empty() and lobby.party_status.text.contains("±100 RP"),true)
	assert(lobby.party_cancel_button.visible and lobby.party_queue_button.disabled and lobby.party_status.text.contains("SEARCHING"))
	var first_card:Control=lobby.party_members.get_child(0)
	await until(func():return int(lobby.client.team_queue_info.get("wait_seconds",0))>=10,true)
	assert(lobby.party_status.text.contains("±150 RP") and lobby.party_members.get_child(0)==first_card)
	assert(view.encloses(lobby.party_status.get_global_rect()))
	lobby.party_cancel_button.pressed.emit();await until(func():return not lobby.client.team_party.queued)
	lobby.party_queue_button.pressed.emit();assert(rivals[1].queue_team_party())
	await until(func():return lobby.in_match and rivals.all(func(c):return not c.team_match_id.is_empty()),true)
	assert(int(lobby.client.team_state.team)==int(rivals[0].team_state.team) and int(rivals[1].team_state.team)!=int(lobby.client.team_state.team))
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		lobby.roster.spirit.pressed.emit();var touch:=InputEventScreenTouch.new();touch.pressed=true;touch.position=lobby.arena.point(Vector2(cell));lobby.arena._gui_input(touch)
		assert(rivals[0].team_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}))
		await until(func():return not lobby.client.team_pending and not rivals[0].team_pending,true)
	lobby.ready_button.pressed.emit()
	for c in rivals:assert(c.team_action("ready"))
	var live:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if not lobby.in_match:break
		if not lobby.arena.state.get("projectiles",[]).is_empty():live=true
	assert(live and not lobby.in_match and lobby.party_open and lobby.client.team_result.delta==16)
	await until(func():return not lobby.client.team_party.active and not lobby.party_queue_button.disabled)
	assert(lobby.client.team_party.code==code and lobby.party_status.text.contains(code) and lobby.client.profile.rating==1000)
	assert(lobby.client.team_result_party_code==code and lobby.party_art.texture.resource_path.ends_with("pvp-team-victory-painted.webp") and lobby.team_victory_banner(2,true))
	assert(lobby.party_members.get_children().any(func(row):return row.text.contains("LAST SQUAD MATCH • VICTORY • +16 RP")))
	assert(lobby.party_members.get_children().any(func(row):return row.text.contains("Waves 4–2") and row.text.contains("KOs 48–8")))
	var share:=lobby.team_result_share_text(lobby.client.team_result)
	assert(not share.contains(code) and not share.contains("Squad UI") and share.contains("+16 TEAM RP"))
	var copy:=lobby.party_members.get_node("CopyTeamResult") as Button
	copy.pressed.emit();assert(copy.text=="COPIED ✓")
	assert(scene.campaign.export_backup()==original)
	lobby.party_leave_button.pressed.emit();await until(func():return lobby.client.team_party.is_empty())
	assert(lobby.party_create_row.visible)
	lobby.party_create_row.get_child(0).pressed.emit();await until(func():return not lobby.client.team_party.is_empty())
	assert(lobby.client.team_party.code!=code and not lobby.party_members.get_children().any(func(row):return row.text.contains("LAST SQUAD MATCH")))
	assert(lobby.party_art.texture.resource_path.ends_with("pvp-team-banner.webp") and not lobby.team_victory_banner(2,true))
	lobby.party_leave_button.pressed.emit();await until(func():return lobby.client.team_party.is_empty())
	# Full four-member private roster and all active controls must fit the mobile
	# viewport, including the active queue and leave controls.
	for c in rivals:assert(c.leave_team_party())
	await until(func():return rivals.all(func(c):return c.team_party.is_empty()))
	lobby.party_create_row.get_child(1).pressed.emit();await until(func():return not lobby.client.team_party.is_empty())
	for c in rivals:assert(c.join_team_party(lobby.client.team_party.code))
	await until(func():return lobby.client.team_party.members.size()==4)
	await process_frame;await process_frame
	assert(lobby.party_members.get_child_count()==4 and not lobby.party_queue_button.disabled)
	assert(lobby.party_members.get_children().all(func(row):return row.text.contains("ONLINE") and row.has_theme_stylebox_override("normal")))
	for control in [lobby.party_status,lobby.party_copy_button,lobby.party_mix_button,lobby.party_queue_button,lobby.party_leave_button]:
		assert(control.is_visible_in_tree() and view.encloses(control.get_global_rect()))
	for row in lobby.party_members.get_children():assert(view.encloses(row.get_global_rect()))
	lobby.party_leave_button.pressed.emit();await until(func():return lobby.client.team_party.is_empty())
	lobby.request_leave();await process_frame
	assert(lobby.team_screen and not lobby.party_open)
	for c in rivals:c.close()
	server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_TEAM_PARTY_UI PASS actual squad room controls, copy/join, cancel and real independent party match, actual lobby disconnect/reconnect, same party retained after victory, complete four-member mobile roster and safe leave")
	quit()

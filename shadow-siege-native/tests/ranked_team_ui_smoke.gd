extends SceneTree
var server:SiegeRankedServer
var rivals:Array[SiegeRankedClient]=[]
var lobby:SiegeRankedLobby
var scene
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
	assert(false,"Missing real team UI state")
func play(size:int,group:Array[SiegeRankedClient])->void:
	var queue_button:=lobby.team_two_button if size==2 else lobby.team_four_button
	assert(queue_button.visible and not queue_button.disabled)
	queue_button.pressed.emit()
	await until(func():return lobby.client.team_queued==size and not lobby.client.team_queue_info.is_empty(),true)
	assert(lobby.team_status.text.contains("0s • ±100 RP") and lobby.team_status.text.contains("%dv%d"%[size,size]))
	# Actual server ticks grow the window; the UI updates one caption, not
	# the ladder nodes (which otherwise break scrolling and selection).
	await process_frame;await process_frame
	var original_queue_row:=lobby.team_rows.get_child(0)
	await until(func():return int(lobby.client.team_queue_info.get("wait_seconds",0))>=10,true)
	assert(lobby.team_status.text.contains("±150 RP") and lobby.team_status.text.contains("10s"))
	assert(lobby.team_rows.get_child(0)==original_queue_row and lobby.get_viewport_rect().encloses(lobby.team_status.get_global_rect()))
	for c in group:assert(c.request_team_queue(size))
	await until(func():return lobby.in_match and lobby.team_battle and group.all(func(c):return not c.team_match_id.is_empty()),true)
	await process_frame;await process_frame
	assert(int(lobby.client.team_state.team_size)==size and int(lobby.client.team_state.seat)==0 and lobby.client.match_id.is_empty())
	assert(lobby.opponent_summary.text.contains("ALLY") and lobby.time_summary.text.contains("ACTIVE") and not lobby.rival_rank_row.visible)
	var viewport:Rect2=scene.get_viewport_rect()
	assert(viewport.encloses(lobby.arena.get_global_rect()) and viewport.encloses(lobby.spell_button.get_global_rect()))
	assert(lobby.team_details_button.visible and viewport.encloses(lobby.team_details_button.get_global_rect()))
	lobby.team_details_button.pressed.emit()
	await process_frame;await process_frame
	assert(is_instance_valid(lobby.team_details) and lobby.team_detail_values.size()==size*2 and lobby.team_detail_values[0].text.contains("(YOU)"))
	assert(lobby.team_detail_clock.text.contains("PREPARE") and lobby.team_detail_clock.text.contains("LEFT"))
	for seat in range(size*2):
		assert(lobby.team_detail_values[seat].text.contains("BUILD 30s") if seat<size else lobby.team_detail_values[seat].text.ends_with("BUILD"))
	assert(viewport.encloses(lobby.team_detail_close.get_global_rect()))
	for value in lobby.team_detail_values.values():assert(viewport.encloses(value.get_global_rect()))
	var tick_before:int=int(lobby.client.team_state.tick)
	for i in range(10):await pump(true)
	assert(int(lobby.client.team_state.tick)>tick_before and lobby.in_match)
	var old_overlay:=lobby.team_details
	if size==2:scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	else:lobby.team_detail_close.pressed.emit()
	assert(not old_overlay.visible and old_overlay.mouse_filter==Control.MOUSE_FILTER_IGNORE)
	await process_frame
	assert(not is_instance_valid(lobby.team_details) and not is_instance_valid(lobby.leave_dialog) and lobby.in_match)

	for card in lobby.roster.values():assert(viewport.encloses(card.get_global_rect()))
	var seats:Dictionary={}
	for c in group:seats[int(c.team_state.seat)]=c
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		var before:=lobby.client.team_next_seq
		lobby.roster.spirit.pressed.emit()
		var touch:=InputEventScreenTouch.new();touch.pressed=true;touch.position=lobby.arena.point(Vector2(cell));lobby.arena._gui_input(touch)
		await until(func():return not lobby.client.team_pending and lobby.client.team_next_seq>before,true)
		for seat in range(1,size):assert(seats[seat].team_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}))
		await until(func():return group.all(func(c):return not c.team_pending),true)
	await until(func():return lobby.client.team_state.towers.size()>=4,true)
	assert(lobby.resource_values.GOLD.text==str(int(lobby.client.team_state.gold)))
	lobby.ready_button.pressed.emit()
	for c in group:assert(c.team_action("ready"))
	var live:=false
	var aided:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if not lobby.in_match:break
		if not lobby.arena.state.get("projectiles",[]).is_empty():live=true
		if not aided and not lobby.eligible_aid_seats().is_empty():
			assert(lobby.team_aid_button.visible and not lobby.team_aid_button.disabled and lobby.team_aid_button.text=="AID 75→60G")
			var target:int=lobby.eligible_aid_seats()[0]
			var authoritative:RefCounted=server.team_matches[lobby.client.team_match_id].game
			var before_gold:int=authoritative.board_for(0).gold
			var before_ally:int=authoritative.board_for(target).gold
			lobby.team_aid_button.pressed.emit()
			if size==4:
				assert(lobby.team_aid_menu.item_count>=2)
				lobby.team_aid_menu.id_pressed.emit(target);lobby.team_aid_menu.hide()
			await until(func():return lobby.client.team_state.support.get("last",{}).get("to",-1)==float(target),true)
			await until(func():return seats[target].team_state.support.get("last",{}).get("from",-1)==0,true)
			assert(int(lobby.client.team_state.gold)==before_gold-75 and int(seats[target].team_state.gold)==before_ally+60)
			assert(lobby.action_summary.text.contains("AID SENT") and lobby.team_aid_button.disabled and lobby.team_aid_button.text=="AID USED")
			aided=true

		var width:=lobby.opponent_summary.get_theme_font("font").get_string_size(lobby.opponent_summary.text,HORIZONTAL_ALIGNMENT_LEFT,-1,lobby.opponent_summary.get_theme_font_size("font_size")).x
		assert(width<=lobby.opponent_summary.size.x)
	assert(live and aided and lobby.team_screen and not lobby.in_match and lobby.client.team_result.result.winner==0 and lobby.client.team_result.delta==16)
	await until(func():return int(lobby.client.team_profile.get("team_size",0))==size and lobby.client.team_ladder_rows.size()==size*2)
	assert(lobby.team_rows.get_child(0).text.contains("TEAM VICTORY") and lobby.team_rows.get_child(0).text.contains("+16 TEAM RP"))
	var share:=lobby.team_result_share_text(lobby.client.team_result)
	assert(share.contains("%dv%d Ranked"%[size,size]) and share.contains("+16 TEAM RP") and share.contains("Waves %d–%d"%[size*2,size]))
	assert(share.contains("WON ON WAVES CLEARED") and lobby.team_decision_text(lobby.client.team_result)=="WON ON WAVES CLEARED")
	assert(not share.contains(lobby.client.identity.id) and not share.contains(lobby.client.identity.token) and not share.contains("CI Team"))
	var copy:=lobby.team_rows.find_child("CopyTeamResult",true,false) as Button
	assert(copy!=null and copy.is_visible_in_tree());copy.pressed.emit();assert(copy.text=="COPIED ✓")
	assert(lobby.layout.get_node("TeamArenaArt").texture.resource_path.ends_with("pvp-team-victory-painted.webp") and lobby.team_victory_banner(size))
	assert(not lobby.team_victory_banner(4 if size==2 else 2))
	var actual_result:=lobby.client.team_result
	var loser:Dictionary=seats[size].team_result
	assert(int(loser.seat)==size and loser.result.winner==0)
	lobby.client.team_result=loser
	assert(lobby.team_result_art_kind(size)=="defeat")
	var result_art:TextureRect=lobby.layout.get_node("TeamArenaArt")
	lobby.update_team_art(result_art,size)
	assert(result_art.texture.resource_path.ends_with("pvp-team-regroup-painted.webp") and result_art.texture.get_size()==Vector2(1536,512))
	lobby.client.team_result=actual_result.duplicate(true);lobby.client.team_result.result.winner=1
	assert(lobby.team_result_art_kind(size)=="neutral" and not lobby.team_victory_banner(size))
	lobby.client.team_result=actual_result.duplicate(true);lobby.client.team_result.result.forfeited_seats=[size]
	assert(not lobby.team_victory_banner(size))
	lobby.client.team_result=actual_result;lobby.update_team_art(result_art,size)

	assert(lobby.client.profile.rating==1000)
	var rank_card:=lobby.team_rows.find_child("TeamRankCard",true,false)
	assert(rank_card!=null and int(lobby.client.team_standing.remaining)==134 and int(lobby.client.team_standing.population)==size*2)
	var summary:=rank_card.find_child("TeamRankSummary",true,false) as Label
	var bar:=rank_card.find_child("TeamRankProgress",true,false) as ProgressBar
	assert(summary!=null and summary.text.contains("134 RP TO SILVER") and bar!=null and absf(bar.value-16.0/150.0)<.001)
	await process_frame;await process_frame
	assert(lobby.team_scroll.get_global_rect().encloses(summary.get_global_rect()))
	assert(lobby.team_scroll.get_global_rect().encloses(copy.get_global_rect()))
	lobby.team_history_button.pressed.emit()
	await until(func():return lobby.team_history_open and int(lobby.client.team_history.get("team_size",0))==size)
	assert(lobby.client.team_history.rows.size()==1 and lobby.client.team_history.rows[0].outcome=="win" and lobby.client.team_history.rows[0].delta==16)
	assert(lobby.client.team_history.rows[0].own_score[0]==size*2 and not lobby.client.team_history.rows[0].has("accounts"))
	# The actual WebSocket JSON wire format represents numbers as floats.
	var streak:Dictionary=lobby.client.team_history.win_streak
	assert(int(streak.current)==1 and int(streak.best)==1 and int(streak.dated_matches)==1 and int(streak.legacy_count)==0)
	var records:Array=lobby.client.team_history.arena_records.rows
	assert(records.size()==1 and records[0].arena=="Sakura Crossroads" and int(records[0].wins)==1 and int(records[0].losses)==0 and int(records[0].draws)==0 and int(records[0].rp)==16)
	var streak_label:=lobby.team_rows.find_child("TeamHistoryWinStreak",true,false) as Label
	var arena_records_label:=lobby.team_rows.find_child("TeamHistoryArenaRecords",true,false) as Label
	assert(streak_label!=null and streak_label.text=="TEAM WIN STREAK 1 • BEST 1")
	assert(arena_records_label!=null and arena_records_label.text=="%dv%d • YOUR ARENA RECORDS"%[size,size])
	var stats_line:=lobby.team_rows.find_child("TeamArenaStat_0",true,false) as Label
	assert(stats_line!=null and stats_line.text=="1W / 0L / 0D • +16 TEAM RP")
	await process_frame;await process_frame
	assert(lobby.team_scroll.get_global_rect().encloses(streak_label.get_global_rect()))
	if not lobby.team_scroll.get_global_rect().encloses(stats_line.get_global_rect()):
		lobby.team_scroll.ensure_control_visible(stats_line);await process_frame;await process_frame
	assert(lobby.team_scroll.get_global_rect().encloses(stats_line.get_global_rect()))



	var visible_history:=false
	for row in lobby.team_rows.get_children():
		if row is Label and row.text.contains("MY RANKED MATCHES"):visible_history=true
	assert(visible_history)
	lobby.request_leave()
	assert(lobby.team_screen and not lobby.team_history_open and lobby.client.team_result==actual_result)

	assert(lobby.client.team_result_party_code.is_empty())
	print("TEAM_UI_ACTUAL ",size,"v",size," ",lobby.client.team_result.result)
func run()->void:
	scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var backup:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame
	lobby=scene.ranked_lobby
	server=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://team-ui-base.json"));assert(server.start(0)==OK);lobby.server_port=server.port()
	lobby.connect_button.pressed.emit()
	for i in range(7):
		var c:=SiegeRankedClient.new("user://team-ui-other-%d.json"%i);rivals.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and rivals.all(func(c):return c.connected))
	lobby.name_field.text="Team UI Player";lobby.register_button.pressed.emit()
	for i in range(7):assert(rivals[i].register_player("Team UI Rival %d"%i))
	await until(func():return lobby.client.authenticated and lobby.client.team_advertised and rivals.all(func(c):return c.authenticated and c.team_advertised))
	for c in rivals:assert(c.enable_teams())
	await until(func():return rivals.all(func(c):return c.team_available))
	assert(lobby.team_button.visible);lobby.team_button.pressed.emit()
	await until(func():return lobby.team_screen and lobby.client.team_available)
	await process_frame;await process_frame
	var team_art:TextureRect=lobby.layout.get_node("TeamArenaArt")
	assert(team_art.texture.resource_path.ends_with("pvp-team-banner.webp") and team_art.texture.get_size()==Vector2(1536,512))
	assert(team_art.is_visible_in_tree() and scene.get_viewport_rect().encloses(team_art.get_global_rect()))

	var three:Array[SiegeRankedClient]=[];three.assign(rivals.slice(0,3))
	await play(2,three)
	await play(4,rivals)
	lobby.request_leave();await process_frame
	assert(not lobby.team_screen and lobby.queue_button.visible and lobby.team_button.visible and scene.campaign.export_backup()==backup)
	for c in rivals:c.close()
	server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_TEAM_UI PASS real 2v2 and 4v4 entry, independent WebSocket teammates/opponents, actual touchscreen defense, team HUD and rank, safe return to 1v1")
	quit()

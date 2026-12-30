extends SceneTree
var server:SiegeRankedServer
var opponent:SiegeRankedClient
var lobby:SiegeRankedLobby
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network()
	lobby.client.poll()
	opponent.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1)
	await process_frame
func until(check:Callable,max_polls:int=1000,tick:bool=false)->void:
	for i in range(max_polls):
		await pump(tick)
		if check.call():return
	assert(false,"missing native network UI state")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var original:String=scene.campaign.export_backup()
	scene.show_mode_menu();await process_frame;await process_frame
	var entry:Button
	for child in scene.root_box.get_children():
		if child is Button and "RANKED PVP" in child.text:entry=child
	assert(is_instance_valid(entry) and Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(entry.get_global_rect()))
	entry.pressed.emit();await process_frame;await process_frame
	lobby=scene.ranked_lobby
	assert(is_instance_valid(lobby) and lobby.client.status=="Disconnected" and scene.battle==null)
	server=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://ranked-ui-server.json"))
	assert(server.start(0)==OK)
	lobby.server_port=server.port()
	opponent=SiegeRankedClient.new("user://ranked-ui-opponent.json")
	lobby.connect_button.pressed.emit();assert(opponent.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and opponent.connected)
	lobby.name_field.text="Arena Alpha";lobby.name_field.grab_focus();await process_frame
	scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await process_frame
	assert(is_instance_valid(scene.ranked_lobby) and lobby.name_field.text=="Arena Alpha" and not lobby.name_field.has_focus())
	lobby.register_button.pressed.emit()
	assert(opponent.register_player("Arena Beta"))
	await until(func():return lobby.client.authenticated and opponent.authenticated)
	assert(lobby.practice_two_button.disabled and lobby.practice_four_button.disabled)
	lobby.start_team_practice(2);assert(lobby.team_practice==null and not lobby.in_match)
	assert(lobby.profile_label.text.contains("1000 RP"))
	assert(lobby.lobby_art.visible and lobby.lobby_art.texture.resource_path.ends_with("ranked-rivals-banner.webp"))
	assert(lobby.lobby_art.texture.get_size()==Vector2(1536,512))
	assert(lobby.queue_button.get_theme_stylebox("normal") is StyleBoxTexture and lobby.queue_button.get_theme_font_size("font_size")==25)
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.queue_button.get_global_rect()))
	await until(func():return not lobby.client.standing.is_empty())
	assert(lobby.rank_summary.visible and lobby.rank_summary.text.contains("150 RP TO SILVER") and is_zero_approx(lobby.rank_progress.value))
	lobby.queue_button.pressed.emit();assert(opponent.request_queue())
	await until(func():return lobby.in_match and not opponent.match_id.is_empty(),1000,true)
	await process_frame;await process_frame
	var board:=lobby.arena
	assert(board.size.x>500 and board.size.y>=410)
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(board.get_global_rect()))
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.spell_button.get_global_rect()))
	for kind in SiegeRankedDuel.KIT:
		var card:Button=lobby.roster[kind]
		assert(card.icon is AtlasTexture and card.icon.region.has_area())
		assert(card.icon.atlas==board.unit_art(kind,-1) and card.get_theme_constant("icon_max_width")==54)
		assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(card.get_global_rect()))
		assert(card.tooltip_text.contains(scene.catalog.towers[kind].name))
	assert(lobby.spell_button.get_theme_stylebox("normal") is StyleBoxTexture)
	assert(lobby.resource_values.GOLD.text=="720" and lobby.resource_values.SHRINE.text=="10/10" and lobby.opponent_summary.text.contains("10/10"))
	assert(lobby.mobile_pad_targets()==[Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)] and lobby.visible_resource_card_count()==4)
	assert(lobby.mobile_tactical_targets()==[Vector2i(4,2),Vector2i(5,2),Vector2i(7,2),Vector2i(7,0),Vector2i(2,3),Vector2i(4,3),Vector2i(5,3),Vector2i(8,0),Vector2i(8,2)])
	for card in lobby.resource_cards.values():
		assert(card.is_visible_in_tree() and Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(card.get_global_rect()))
	assert(lobby.client.opponent_profile=={"name":"Arena Beta","tier":"BRONZE","rating":1000})
	assert(lobby.opponent_summary.text.contains("ARENA BETA") and lobby.time_summary.text.contains("SCORE EVEN"))
	assert(lobby.client.state.opponent_phase=="build" and int(lobby.client.state.opponent_wave)==0 and lobby.time_summary.text.contains("RIVAL BUILD 1"))
	assert(lobby.rival_activity({})=="" and lobby.rival_activity({"opponent_phase":"wave","opponent_wave":4})=="")
	assert(lobby.rival_activity({"opponent_phase":"build","opponent_wave":2.5})=="" and lobby.rival_activity({"opponent_phase":"invalid","opponent_wave":1})=="")

	assert(lobby.rival_rank_row.visible and lobby.rival_rank_crest.texture==lobby.rank_crest("BRONZE") and lobby.rival_rank_text.text=="BRONZE 1000 RP")
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.rival_rank_row.get_global_rect()))
	lobby.refresh_rival_score({"name":"MaximumTwentyCharUsr","tier":"DIAMOND","rating":1830},[3,10,30])
	assert(lobby.opponent_summary.text.contains("…") and lobby.opponent_summary.text.contains("10/10") and lobby.rival_rank_text.text=="DIAMOND 1830 RP")
	await process_frame;await process_frame
	var score_width:float=lobby.opponent_summary.get_theme_font("font").get_string_size(lobby.opponent_summary.text,HORIZONTAL_ALIGNMENT_LEFT,-1,lobby.opponent_summary.get_theme_font_size("font_size")).x
	assert(score_width<=lobby.opponent_summary.size.x and Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.spell_button.get_global_rect()))
	lobby.refresh_rival_score({},[0,10,0]);assert(not lobby.rival_rank_row.visible and lobby.rival_rank_crest.texture==null)
	lobby.refresh_match()
	assert(lobby.rival_rank_row.visible and lobby.rival_rank_text.text=="BRONZE 1000 RP")
	assert(lobby.wave_forecast.visible and lobby.wave_forecast.text.contains("NEXT W1") and lobby.wave_forecast.text.contains("A 4 / B 4") and not lobby.wave_forecast.tooltip_text.is_empty())
	assert(lobby.score_lead([1,9,12],[1,8,50])==1 and lobby.score_lead([1,10,20],[2,1,1])==-1 and lobby.score_lead([1,10,20],[1,10,20])==0)
	lobby.roster.spirit.pressed.emit()
	var e:=InputEventScreenTouch.new();e.pressed=true;e.position=board.point(Vector2(1,3));board._gui_input(e)
	await until(func():return lobby.client.state.towers.size()==1,1000,true)
	assert(lobby.client.state.gold==595 and board.state.towers[0].kind=="spirit")
	var actual:Dictionary=lobby.client.state.towers[0]
	assert(actual.range==server.matches[lobby.client.match_id].duel.boards[int(lobby.client.state.seat)].guardian_range(server.matches[lobby.client.match_id].duel.boards[int(lobby.client.state.seat)].towers[0]))
	assert(is_equal_approx(board.selected_range(),float(actual.range)) and lobby.upgrade_button.text=="UP %d G"%int(actual.upgrade_cost) and lobby.sell_button.text=="SELL +75")
	assert(lobby.action_summary.text.contains("Range") and lobby.upgrade_button.icon==SiegeGuardianTierFX.badge_icon(2))
	var original_icon:=lobby.upgrade_button.icon
	# Identical authoritative snapshots must not invalidate HUD theme or
	# reset the final upgrade/sell/selection labels through intermediate text.
	var theme_changes:=[0]
	for control in [lobby.resource_values.SHRINE,lobby.wave_forecast,lobby.time_summary]:
		control.theme_changed.connect(func():theme_changes[0]+=1)
	var stable_text:=[lobby.action_summary.text,lobby.upgrade_button.text,lobby.upgrade_button.tooltip_text,lobby.sell_button.text]
	for i in range(30):lobby.refresh_match()
	assert(theme_changes[0]==0 and lobby.upgrade_button.icon==original_icon)
	assert(stable_text==[lobby.action_summary.text,lobby.upgrade_button.text,lobby.upgrade_button.tooltip_text,lobby.sell_button.text])
	assert(opponent.state.gold==720 and opponent.state.towers.is_empty())
	assert(scene.campaign.export_backup()==original and scene.battle==null)
	# Real main-level Android Back opens safe native leave confirmation, then cancels.
	scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await process_frame
	assert(is_instance_valid(lobby.leave_dialog) and lobby.in_match)
	scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await process_frame
	assert(not is_instance_valid(lobby.leave_dialog) and lobby.in_match)
	# Place more lawful towers, begin both battles, and observe actual server-owned unit/FX snapshots.
	for cell in [Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		var before_seq:int=lobby.client.next_seq
		var touch:=InputEventScreenTouch.new();touch.pressed=true;touch.position=board.point(Vector2(cell));board._gui_input(touch)
		await until(func():return not lobby.client.pending and lobby.client.next_seq>before_seq,1000,true)
	lobby.ready_button.pressed.emit();assert(opponent.action("ready"))
	var live:=false
	var actual_fx:=false
	var observed_lead:=false
	var observed_rival_wave:=false
	var observed_rival_end:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if not lobby.in_match:break
		if board.state.enemies.size()>0:
			live=true
			assert(lobby.wave_forecast.text.contains("INCOMING") and lobby.wave_forecast.text.contains("FIELD A"))
		if lobby.time_summary.text.contains("SCORE LEAD"):observed_lead=true
		if lobby.client.state.get("opponent_phase")=="wave":
			assert(lobby.time_summary.text.contains("RIVAL WAVE %d"%int(lobby.client.state.opponent_wave)))
			observed_rival_wave=true
		if lobby.client.state.get("opponent_phase")=="lost":
			assert(lobby.time_summary.text.contains("RIVAL ENDED"));observed_rival_end=true
		var time_width:=lobby.time_summary.get_theme_font("font").get_string_size(lobby.time_summary.text,HORIZONTAL_ALIGNMENT_LEFT,-1,lobby.time_summary.get_theme_font_size("font_size")).x
		assert(time_width<=lobby.time_summary.size.x)
		if not board.state.projectiles.is_empty() or not board.state.effects.is_empty():actual_fx=true
	assert(scene.combat_audio.played_total>0)
	assert(live and actual_fx and observed_lead and observed_rival_wave and observed_rival_end and not lobby.in_match and lobby.last_result.result_text.contains("VICTORY"))
	assert(lobby.client.profile.wins==1 and lobby.profile_label.text.contains("1016 RP"))
	await until(func():return lobby.ladder_rows.get_child_count()==2 and lobby.client.standing.get("rating",0)==1016)
	assert(lobby.rank_summary.text.contains("GLOBAL #1 / 2") and lobby.rank_summary.text.contains("134 RP TO SILVER") and is_equal_approx(lobby.rank_progress.value,16.0/150.0))
	assert(lobby.rank_badge.is_visible_in_tree() and lobby.rank_badge_tier=="BRONZE" and lobby.rank_badge.texture==lobby.rank_crest("BRONZE"))
	for i in range(lobby.TIER_CRESTS.size()):
		var crest:AtlasTexture=lobby.rank_crest(lobby.TIER_CRESTS[i])
		assert(crest.region==Rect2(i*256,0,256,256) and crest.atlas.get_size()==Vector2(1536,256))
	assert(lobby.rank_crest("UNKNOWN")==null)
	var first_rank:PanelContainer=lobby.ladder_rows.get_child(0)
	assert(first_rank.get_node("Row/Info/Player").text.contains("YOU") and first_rank.get_node("Row/Position").text=="#1")
	assert(first_rank.get_node("Row/Crest").texture==lobby.rank_crest("BRONZE") and first_rank.get_node("Row/Rating").text.contains("1016 RP"))
	assert(first_rank.get_node("Row/Info/Record").text=="1W / 0L / 0D")
	assert(lobby.result_panel.visible and lobby.result_title.text.begins_with("VICTORY") and lobby.result_detail.text.contains("+16 RP") and lobby.result_detail.text.contains("1016 total"))
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.result_panel.get_global_rect()))
	assert(scene.campaign.export_backup()==original and scene.battle==null)
	# Open private result history through the real native button and wait for
	# the genuine server response. Ladder refreshes must not overwrite it.
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.history_button.get_global_rect()))
	lobby.history_button.pressed.emit()
	await until(func():return not lobby.client.history.is_empty() and lobby.ladder_rows.get_child_count()>=2)
	assert(lobby.history_open and lobby.ladder_rows.get_child(0).get_child(0).text.contains("RECORDED WIN STREAK: 1 • BEST 1"))
	assert(lobby.ladder_rows.get_child(1).get_child(0).get_child(2).text=="ARENA • SAKURA CROSSROADS")
	var card:PanelContainer=lobby.ladder_rows.get_child(1)
	var lines:VBoxContainer=card.get_child(0)
	assert(lines.get_child(0).text.contains("WIN vs Arena Beta") and lines.get_child(0).text.contains("+16 RP") and lines.get_child(0).text.contains("1016 total"))
	assert(lines.get_child(1).text.contains("Shrine"))
	assert(lobby.client.request_ladder())
	for i in range(8):await pump()
	assert(lobby.history_open and lobby.ladder_rows.get_child(0).get_child(0).text.contains("RECORDED WIN STREAK: 1 • BEST 1"))
	scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await process_frame
	await until(func():return not lobby.history_open and lobby.ladder_rows.get_child_count()==2)
	assert(lobby.ladder_rows.get_child(0).get_node("Row/Info/Player").text.contains("YOU"))
	scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await process_frame
	assert(not is_instance_valid(scene.ranked_lobby) and scene.battle==null)
	opponent.close();server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_RANKED_GAME_UI PASS real mode entry, two WebSocket clients, actual touchscreen placement, live server projectiles/impact, safe Back, real victory and Elo ladder, no campaign overwrite")
	quit()

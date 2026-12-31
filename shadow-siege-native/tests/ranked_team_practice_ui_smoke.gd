extends SceneTree
func _initialize()->void:call_deferred("run")
func play(lobby:SiegeRankedLobby,size:int)->void:
	var button:=lobby.practice_two_button if size==2 else lobby.practice_four_button
	assert(button.is_visible_in_tree() and not button.disabled and button.text.contains("AI TEAM") and button.text.contains("NO RP"))
	assert(lobby.get_viewport_rect().encloses(button.get_global_rect()))
	button.pressed.emit();await process_frame;await process_frame
	assert(lobby.practice_picker_open and lobby.practice_map_buttons.size()==4 and not lobby.in_match)
	assert(lobby.practice_bot_level=="standard" and lobby.practice_level_button.text.contains("STANDARD AI"))
	assert(lobby.get_viewport_rect().encloses(lobby.practice_level_button.get_global_rect()))
	lobby.practice_level_button.pressed.emit();assert(lobby.practice_bot_level=="veteran" and lobby.practice_level_button.text.contains("VETERAN AI"))
	lobby.practice_level_button.pressed.emit();assert(lobby.practice_bot_level=="standard")
	for choice in lobby.practice_map_buttons.values():
		assert(choice.is_visible_in_tree() and lobby.get_viewport_rect().encloses(choice.get_global_rect()))
		var art=choice.get_parent().get_node("PracticeArenaArt")
		assert(art.texture.get_size()==Vector2(480,384) and lobby.get_viewport_rect().encloses(art.get_global_rect()))
		assert(art.routes.size()==2 and art.content_rect().has_area())
		for route in art.routes:
			for cell in route:assert(art.content_rect().has_point(art.route_point(Vector2(cell))))
	lobby.practice_map_buttons[SiegeRankedDuel.RULESET].pressed.emit()
	await process_frame;await process_frame
	assert(lobby.in_match and lobby.team_battle and lobby.team_practice!=null and lobby.battle_state().offline_practice)
	assert(lobby.client.ws==null and lobby.client.identity.is_empty() and lobby.client.team_match_id.is_empty())
	assert(lobby.team_profiles_for_battle().size()==size*2 and lobby.get_viewport_rect().encloses(lobby.arena.get_global_rect()))
	var start_tick:int=lobby.team_practice.game.tick
	var draw_count:int=lobby.team_practice_draws
	lobby.advance_team_practice(1.0/30.0)
	assert(lobby.team_practice.game.tick==start_tick+1 and lobby.team_practice_draws==draw_count)
	lobby.advance_team_practice(1.0/30.0)
	assert(lobby.team_practice.game.tick==start_tick+2 and lobby.team_practice_draws==draw_count+1)
	lobby.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	var paused_tick:int=lobby.team_practice.game.tick
	lobby.advance_team_practice(.25)
	assert(lobby.team_practice.game.tick==paused_tick and not lobby.battle_action("ready"))
	lobby.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	lobby.advance_team_practice(1.0/30.0)
	assert(lobby.team_practice.game.tick==paused_tick+1)
	for cell in [Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		lobby.roster.spirit.pressed.emit()
		var touch:=InputEventScreenTouch.new();touch.pressed=true;touch.position=lobby.arena.point(Vector2(cell))
		lobby.arena._gui_input(touch);touch.pressed=false;lobby.arena._gui_input(touch)
		lobby.advance_team_practice(1.0/30.0)
	assert(lobby.battle_state().towers.size()==5 and lobby.resource_values.GOLD.text=="95")
	lobby.team_details_button.pressed.emit();await process_frame
	assert(lobby.team_detail_values.size()==size*2 and lobby.team_detail_values[1].text.contains("Ally bot") and lobby.team_detail_values[size].text.contains("Rival bot"))
	lobby.request_leave();assert(not is_instance_valid(lobby.team_details) and lobby.in_match)
	lobby.ready_button.pressed.emit()
	var live:=false
	for i in range(1400):
		lobby.advance_team_practice(.25)
		if not lobby.in_match:break
		if not lobby.battle_state().projectiles.is_empty():live=true
		var own:SiegeBattle=lobby.team_practice.game.board_for(0)
		if own.phase=="build":lobby.ready_button.pressed.emit()
		if i%30==0:await process_frame
	assert(live and lobby.team_practice_result_open and not lobby.in_match and not lobby.team_battle)
	assert(lobby.team_practice.game.finished and lobby.team_practice.result().ranked==false)
	await process_frame;await process_frame
	assert(lobby.practice_result_members.size()==size*2)
	var sums:Array=[[0,0,0],[0,0,0]]
	for seat in range(size*2):
		var member:Dictionary=lobby.practice_result_members[seat];var score:Array=lobby.team_practice.game.seat_score(seat)
		assert(member.name.text==str(lobby.team_practice.profiles[seat].name).to_upper())
		assert(member.score.text=="%dW • %dHP • %dKO"%[int(score[0]),int(score[1]),int(score[2])])
		assert(lobby.get_viewport_rect().encloses(member.shell.get_global_rect()))
		for j in range(3):sums[int(seat>=size)][j]+=score[j]
	assert(sums==lobby.team_practice.game.result.team_scores)
	var debrief:Dictionary=lobby.team_practice.personal_debrief()
	var advice:Label=lobby.layout.get_node("PracticeFieldDebrief")
	assert(debrief.loss==lobby.team_practice.game.board_for(0).max_lives-lobby.team_practice.game.board_for(0).lives)
	assert(advice.text==lobby.practice_debrief_text(debrief) and lobby.get_viewport_rect().encloses(advice.get_global_rect()))
	for child in lobby.layout.get_children():
		if child is Button:assert(lobby.get_viewport_rect().encloses(child.get_global_rect()))
	assert(lobby.client.team_result.is_empty() and lobby.client.identity.is_empty() and lobby.client.ws==null)
	var has_no_rp:=false
	for node in lobby.layout.get_children():
		if node is Label and node.text.contains("OFFLINE • NO RP"):has_no_rp=true
	assert(has_no_rp)
	lobby.request_leave();await process_frame;await process_frame
	assert(lobby.team_practice==null and not lobby.team_practice_result_open and lobby.practice_two_button.visible)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var old:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame
	var lobby:SiegeRankedLobby=scene.ranked_lobby;lobby.set_process(false)
	await play(lobby,2)
	await play(lobby,4)
	lobby.practice_two_button.pressed.emit();await process_frame
	assert(lobby.practice_picker_open)
	lobby.request_leave();await process_frame
	assert(not lobby.practice_picker_open and lobby.practice_two_button.visible)
	lobby.practice_four_button.pressed.emit();await process_frame
	lobby.practice_level_button.pressed.emit();assert(lobby.practice_bot_level=="veteran")
	lobby.practice_map_buttons[SiegeRankedDuel.CLOCKWORK_RULESET].pressed.emit();await process_frame
	assert(lobby.in_match and lobby.battle_state().ruleset==SiegeRankedDuel.CLOCKWORK_RULESET and int(lobby.battle_state().gold)==900)
	assert(lobby.team_practice.bot_level=="veteran" and lobby.battle_state().bot_level=="veteran")
	lobby.request_leave();assert(is_instance_valid(lobby.leave_dialog) and lobby.leave_dialog.dialog_text.contains("offline rehearsal"))
	var frozen_tick:int=lobby.team_practice.game.tick
	lobby.advance_team_practice(.25);assert(lobby.team_practice.game.tick==frozen_tick)
	lobby.leave_dialog.canceled.emit();await process_frame
	assert(lobby.in_match and lobby.team_practice!=null)
	lobby.request_leave();lobby.leave_dialog.confirmed.emit();await process_frame
	assert(not lobby.in_match and lobby.team_practice==null and scene.campaign.export_backup()==old)
	scene.queue_free();await process_frame
	print("NATIVE_TEAM_PRACTICE_UI PASS disconnected 2v2/4v4 native menu, actual touch towers and projectiles, labeled bots, results no RP, safe Back/leave, saved campaign unchanged")
	quit()

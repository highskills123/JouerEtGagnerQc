extends SceneTree
func _initialize()->void:call_deferred("run")
func play(lobby:SiegeRankedLobby,size:int)->void:
	var entry:=lobby.practice_two_button if size==2 else lobby.practice_four_button
	entry.pressed.emit();await process_frame;await process_frame
	lobby.practice_level_button.pressed.emit()
	assert(lobby.practice_level_button.text.contains("team aid"))
	lobby.practice_map_buttons[SiegeRankedDuel.RULESET].pressed.emit();await process_frame;await process_frame
	for cell in [Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		lobby.roster.spirit.pressed.emit()
		var touch:=InputEventScreenTouch.new();touch.pressed=true;touch.position=lobby.arena.point(Vector2(cell))
		lobby.arena._gui_input(touch);touch.pressed=false;lobby.arena._gui_input(touch);lobby.advance_team_practice(1.0/30.0)
	assert(lobby.battle_state().towers.size()==5)
	lobby.ready_button.pressed.emit()
	var received:=false
	for i in range(1800):
		lobby.advance_team_practice(1.0/30.0)
		if not lobby.in_match:break
		var board:SiegeBattle=lobby.team_practice.game.board_for(0)
		if board.phase=="build":
			for tower in board.towers:
				var cell:=Vector2i(tower.cell);var cost:=board.upgrade_price(cell)
				if cost>0 and cost<=board.gold:assert(lobby.battle_action("upgrade",{"x":cell.x,"y":cell.y}))
			var visual:=lobby.arena.team_aid_visual()
			if not visual.is_empty() and visual.receiving:
				assert(visual.amount==60 and visual.progress<1.0)
				assert(lobby.action_summary.text.contains("ALLY AID • +60 G • Ally bot"))
				assert(lobby.get_viewport_rect().encloses(lobby.action_summary.get_global_rect()))
				received=true;break
		if i%30==0:await process_frame
	assert(received and lobby.team_practice.game.support_received.has(0))
	assert(lobby.client.ws==null and lobby.client.identity.is_empty())
	lobby.request_leave();lobby.leave_dialog.confirmed.emit();await process_frame
	assert(not lobby.in_match and lobby.team_practice==null)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var old:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame
	var lobby:SiegeRankedLobby=scene.ranked_lobby;lobby.set_process(false)
	await play(lobby,2);await play(lobby,4)
	assert(scene.campaign.export_backup()==old)
	scene.queue_free();await process_frame
	print("NATIVE_VETERAN_AID_UI PASS actual 2v2/4v4 teammate aid, named mobile HUD, directional gold effect and no network or campaign mutation")
	quit()

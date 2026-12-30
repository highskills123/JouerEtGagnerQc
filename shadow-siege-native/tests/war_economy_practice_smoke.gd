extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func best(a:SiegeSharedArena)->Vector2i:
	var cell:=Vector2i(-1,-1);var score:float=-1
	for x in range(a.extent.x):
		for y in range(a.extent.y):
			var p:=Vector2i(x,y)
			if not a.build_hint(p):continue
			var n:float=0
			for raw in a.geometry.routes[0]:
				if Vector2(p).distance_to(Vector2(float(raw[0]),float(raw[1])))<=2.65:n+=1
			if n>score:score=n;cell=p
	assert(score>0);return cell
func place(lobby:SiegeSharedLobby)->void:
	var cell:=best(lobby.arena);var touch:=InputEventScreenTouch.new();touch.index=0;touch.position=lobby.arena.point(Vector2(cell));touch.pressed=true;lobby.arena._gui_input(touch)
	touch.pressed=false;lobby.arena._gui_input(touch)
func click(control:Button)->void:
	var p:=control.get_global_rect().get_center()
	var event:=InputEventMouseButton.new();event.button_index=MOUSE_BUTTON_LEFT;event.position=p;event.global_position=p;event.pressed=true
	root.push_input(event,true);event.pressed=false;root.push_input(event,true);await process_frame
func play(lobby:SiegeSharedLobby,size:int)->void:
	assert(lobby.economy_toggle.visible and lobby.economy_selected)
	if size==2:lobby.two_button.pressed.emit()
	else:lobby.four_button.pressed.emit()
	await process_frame;await process_frame
	var c:SiegeTowerWarsPracticeClient=lobby.client
	assert(c.game is SiegeWarEconomyMatch and lobby.wave_label.text=="WAVE\n0/6" and c.ws==null and lobby.tower_wars_mode and lobby.in_match and lobby.send_button.disabled)
	assert(lobby.arena.terrain.art.resource_path==SiegeSharedTerrain.ECONOMY_ART and lobby.arena.terrain.art.get_size()==Vector2(1536,1536))
	for i in range(4):place(lobby)
	assert(c.shared_state.gold==220)
	lobby.ready_button.pressed.emit()
	for i in range(5000):
		c.advance_local(1.0/30.0)
		if c.shared_state.phase=="build" and int(c.shared_state.wave)==1 and not lobby.send_button.disabled:break
	assert(c.game.phase=="build" and c.game.boards[0].wave==1 and not lobby.send_button.disabled)
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	await process_frame;await process_frame
	for action in [lobby.send_button,lobby.ready_button,lobby.signal_button,lobby.pause_button,lobby.upgrade_button,lobby.sell_button,lobby.priority_button]:
		if action.visible:assert(view.encloses(action.get_global_rect()),action.text)
	await click(lobby.send_button);await process_frame;await process_frame
	assert(lobby.send_panel.visible and lobby.arena.get_global_rect().encloses(lobby.send_panel.get_global_rect()))
	assert(lobby.send_info.text.contains("4 payouts left"))
	var preview:=SiegeSharedLobby.economy_send_preview(c.shared_state.tower_wars,"scout",6)
	assert(lobby.send_kind_buttons.scout.text.contains("+%d/W"%int(preview.rate)) and lobby.send_kind_buttons.scout.tooltip_text.contains("Not guaranteed"))
	for gate in lobby.send_gate_buttons:assert(view.encloses(gate.get_global_rect()),gate.text)
	for card in lobby.send_kind_buttons.values():assert(view.encloses(card.get_global_rect()),card.text)
	await click(lobby.send_gate_buttons[size-1]);await process_frame
	assert(lobby.send_panel.visible and view.encloses(lobby.send_kind_buttons.hound.get_global_rect()) and view.encloses(lobby.ready_button.get_global_rect()))
	var gold:=int(c.shared_state.gold);assert(not lobby.send_kind_buttons.hound.disabled)
	lobby.send_kind_buttons.hound.pressed.emit()
	assert(int(c.shared_state.gold)==gold-145 and int(c.shared_state.tower_wars.used)==1 and c.shared_state.tower_wars.last.kind=="hound" and int(c.shared_state.tower_wars.last.gate)==size-1 and int(c.shared_state.tower_wars.income)==20)
	lobby.send_gate_buttons[0].pressed.emit();lobby.send_kind_buttons.scout.pressed.emit()
	assert(int(c.shared_state.gold)==gold-210 and int(c.shared_state.tower_wars.used)==2 and lobby.send_kind_buttons.scout.disabled and int(c.shared_state.tower_wars.income)==32 and lobby.gold_label.text.contains("+32/W"))
	var sent_to_rival:=false;var incoming:=false;var paid_income:=false
	lobby.ready_button.pressed.emit()
	for i in range(SiegeWarEconomyMatch.ECONOMY_TICKS):
		if c.game==null:break
		if c.game.phase=="build" and not c.game.ready.has(0):lobby.ready_button.pressed.emit()
		c.advance_local(1.0/30.0)
		if c.game==null:break
		if c.shared_state.enemies.any(func(e):return e.get("sent",false)):incoming=true
		if c.shared_state.tower_wars.get("income_paid",0)>0:paid_income=true
		for e in c.game.boards[1].enemies:
			if e.get("tower_wars_sent",false) and e.type=="hound" and int(e.lane)==size-1:sent_to_rival=true
	assert(c.game==null and c.shared_result.ruleset==SiegeWarEconomyMatch.ECONOMY_RULESET and incoming and sent_to_rival and paid_income and not lobby.in_match and c.ws==null)
	assert(SiegeSharedWire.result(c.shared_result,c.shared_state) and c.records.get_record("wars:economy:"+str(size)).plays==1 and c.records.get_record("wars:"+str(size)).plays==0)
	await process_frame;await process_frame
	var debrief:=lobby.match_debrief
	assert(is_instance_valid(debrief) and debrief.result_mode=="EMBER EXCHANGE")
	assert(lobby.lobby_art.texture.resource_path==SiegeSharedLobby.ECONOMY_KEYART and lobby.lobby_art.texture.get_size()==Vector2(1536,1024) and view.encloses(lobby.lobby_art.get_global_rect()))
	var r:=c.shared_result;var side:=int(c.shared_state.team)
	var economy_id:="wars:economy:"+str(size)
	var earned_record:=c.records.get_record(economy_id)
	assert(SiegeCustomRecords.max_waves(economy_id)==6 and earned_record.best_waves==6)
	assert(earned_record.fastest_full_win_ticks==(int(r.team_combat_ticks[side]) if r.winner==side else 0))
	var reloaded:=SiegeCustomRecords.new()
	assert(reloaded.get_record(economy_id)==earned_record)
	var imported:=SiegeCustomRecords.new("user://ember-restored-"+str(size)+".json")
	assert(imported.import_backup(c.records.export_backup()).ok and imported.get_record(economy_id)==earned_record)
	assert(debrief.headline.text==("DRAW" if r.winner<0 else ("VICTORY" if r.winner==side else "DEFEAT")))
	assert(debrief.own_label.text=="%dW  •  %dHP  •  %dKO"%r.team_scores[side] and debrief.rival_label.text=="%dW  •  %dHP  •  %dKO"%r.team_scores[1-side])
	assert(debrief.detail_label.text.contains("Your income earned: %dG"%int(c.shared_state.tower_wars.income_paid)) and debrief.detail_label.text.contains("NO RANKED POINTS"))
	for control in [debrief,debrief.copy_button,debrief.replay_button,lobby.two_button,lobby.four_button,lobby.private_wars_button]:
		assert(view.encloses(control.get_global_rect()),str(control.get_global_rect()))
	assert(debrief.result_text.contains("OFFLINE AI") and debrief.result_text.contains("Personal offline"))

	print("TOWER_WARS_UI_REAL ",size,"v",size," actual native paid sends and incoming AI sends, result ",c.shared_result)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var stable:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	var card:=find_button(scene,"TOWER WARS");assert(card!=null and scene.get_viewport_rect().encloses(card.get_global_rect()))
	card.pressed.emit();await process_frame;await process_frame
	var lobby:SiegeSharedLobby=scene.shared_lobby
	assert(lobby.tower_wars_mode and lobby.practice_mode and not lobby.connect_button.visible)
	lobby.economy_toggle.pressed.emit();await process_frame;assert(lobby.economy_selected and lobby.economy_toggle.text.contains("6 WAVES") and lobby.lobby_art.texture.resource_path==SiegeSharedTerrain.ECONOMY_ART)
	await play(lobby,2);await play(lobby,4)
	assert(scene.campaign.export_backup()==stable)
	# Replay chooses the finished ruleset, even if the next-mode selector was
	# changed to Classic, and does not increment the previous record.
	lobby.economy_toggle.pressed.emit();assert(not lobby.economy_selected)
	lobby.match_debrief.replay_button.pressed.emit();await process_frame;await process_frame
	assert(lobby.in_match and lobby.client.game is SiegeWarEconomyMatch and lobby.client.game.team_size==4 and lobby.economy_selected and lobby.client.shared_result.is_empty())
	lobby.client.close();lobby.show_lobby();await process_frame;await process_frame
	assert(lobby.client.records.get_record("wars:economy:4").plays==1)
	assert(is_instance_valid(lobby.private_wars_button) and scene.get_viewport_rect().encloses(lobby.private_wars_button.get_global_rect()))
	lobby.private_wars_button.pressed.emit();await process_frame;await process_frame
	assert(scene.shared_lobby.tower_wars_mode and not scene.shared_lobby.practice_mode and scene.shared_lobby.client is SiegeTowerWarsLabClient and scene.shared_lobby.server_port==9083)
	scene.handle_native_back();await process_frame;assert(scene.shared_lobby.practice_mode and scene.shared_lobby.tower_wars_mode)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_WAR_ECONOMY_PRACTICE PASS actual native economy selection, paid sends and income, genuine result and separate records")
	quit()

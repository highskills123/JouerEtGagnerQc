class_name SiegeRuneDraftNetworkLobby
extends SiegeRuneDraftLobby
## Native private seeded duel lobby. The human sees authoritative own board,
## rival progress, current draft and real timer. No local combat simulation/RP.
var client:SiegeRuneDraftLabClient
var port:int=9084
var identity_path:String="user://rune-draft-lab-identity-v1.json"
var connect_button:Button
var register_button:Button
var name_field:LineEdit
var queue_button:Button
var cancel_button:Button
var status_label:Label
var rival_label:Label
var in_match:bool=false
var retry_left:float=0.0
var reconnect_attempts:int=0
var rendered_offer_key:String=""
var rendered_roster_key:String=""
var duel_prev:Button
var duel_next:Button
var duel_generation:int=0
var duel_state_key:String=""
var duel_phase_key:String=""
var duel_last_spell:int=-100
var last_op:String=""
func setup_network(data:Dictionary,seed_id:int=738,hard:bool=false,local_port:int=9084,path:String="user://rune-draft-lab-identity-v1.json")->void:
	setup(data);seed_value=clampi(seed_id,1,2147483646);heroic=hard;port=local_port;identity_path=path
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	client=SiegeRuneDraftLabClient.new(identity_path);client.event_received.connect(receive_event);show_selection()
func _exit_tree()->void:
	if client!=null:client.close()
func show_selection()->void:
	in_match=false;clear_layout();header("RUNE DRAFT • PRIVATE DUEL")
	var art:=TextureRect.new();art.texture=load(SiegeRuneDraftTerrain.DRAFT_ART);art.custom_minimum_size.y=205;art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;art.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(art)
	layout.add_child(label("PRIVATE LOCAL TEST • Two real players • No RP",21))
	layout.add_child(label("Same seed and resources. Different draft choices. Survive more waves, protect your shrine, then clear faster.",19))
	var row:=HBoxContainer.new();layout.add_child(row)
	connect_button=button(row,"CONNECT LOCAL",connect_local,18,true);register_button=button(row,"REGISTER",register_local,18)
	name_field=LineEdit.new();name_field.placeholder_text="Local profile name";name_field.max_length=24;name_field.custom_minimum_size.y=52;layout.add_child(name_field)
	status_label=label("",18);layout.add_child(status_label)
	row=HBoxContainer.new();layout.add_child(row)
	seed_entry=LineEdit.new();seed_entry.text=str(seed_value);seed_entry.max_length=10;seed_entry.placeholder_text="Shared seed";seed_entry.size_flags_horizontal=Control.SIZE_EXPAND_FILL;seed_entry.custom_minimum_size.y=54;row.add_child(seed_entry)
	button(row,"NEW SEED",func():seed_entry.text=str(randi_range(1,2147483646)),18)
	row=HBoxContainer.new();layout.add_child(row)
	story_button=button(row,"STORY • 15",func():heroic=false;refresh_selection(),18);story_button.toggle_mode=true
	heroic_button=button(row,"HEROIC • 10",func():heroic=true;refresh_selection(),18);heroic_button.toggle_mode=true
	queue_button=button(layout,"JOIN SEEDED DUEL",queue_local,23,true);queue_button.custom_minimum_size.y=65
	cancel_button=button(layout,"CANCEL QUEUE",func():client.leave_draft(),19)
	if not client.draft_result.is_empty():
		var r:=client.draft_result;var seat:=int(client.draft_state.player_seat);var own:Array=r.score[seat];var rival:Array=r.score[1-seat]
		var title:="DRAW" if int(r.winner)<0 else ("VICTORY" if int(r.winner)==seat else "DEFEAT")
		layout.add_child(label("%s • %s\nYOU %d waves / %d shrine • %d ticks\nRIVAL %d waves / %d shrine • %d ticks"%[title,str(r.reason).replace("_"," "),int(own[0]),int(own[1]),int(own[3]),int(rival[0]),int(rival[1]),int(rival[3])],21))
	refresh_selection()
func refresh_selection()->void:
	if not is_instance_valid(status_label):return
	story_button.set_pressed_no_signal(not heroic);heroic_button.set_pressed_no_signal(heroic)
	story_button.disabled=client.queued;heroic_button.disabled=client.queued;seed_entry.editable=not client.queued
	connect_button.disabled=client.connected or (client.ws!=null and client.ws.get_ready_state()==WebSocketPeer.STATE_CONNECTING)
	register_button.disabled=not client.connected or client.authenticated;name_field.editable=client.connected and not client.authenticated
	queue_button.disabled=not client.draft_enabled or client.queued;cancel_button.disabled=not client.queued
	status_label.text="Waiting for a real rival • seed %d"%client.queued_seed if client.queued else ("Authenticated private local host" if client.draft_enabled else client.status)
	if debug_android():report_selection.call_deferred()
func connect_local()->void:client.connect_local(port);refresh_selection()
func register_local()->void:client.register_player(name_field.text.strip_edges());refresh_selection()
func queue_local()->void:
	if not seed_entry.text.strip_edges().is_valid_int():seed_entry.text=str(seed_value)
	seed_value=clampi(int(seed_entry.text),1,2147483646);seed_entry.release_focus();DisplayServer.virtual_keyboard_hide()
	client.queue_draft(seed_value,heroic);refresh_selection()
func enable_if_needed()->void:
	if client.authenticated and client.draft_advertised and not client.draft_opt_in:client.enable_draft()
func advance(delta:float)->void:
	if client==null:return
	client.poll()
	if in_match and not client.connected:
		retry_left-=delta
		if retry_left<=0 and reconnect_attempts<6 and (client.ws==null or client.ws.get_ready_state()==WebSocketPeer.STATE_CLOSED):
			reconnect_attempts+=1;retry_left=2.0;client.reconnect()
		refresh()
func receive_event(e:Dictionary)->void:
	match str(e.get("event","")):
		"registered","authenticated":
			enable_if_needed.call_deferred()
			if in_match:refresh()
			else:refresh_selection()
		"draft_support","draft_queued","draft_left","connected","disconnected","error":
			if in_match:refresh()
			else:refresh_selection()
		"draft_start":show_match()
		"draft_state":
			if in_match:refresh()
		"draft_ack":
			if in_match:
				if debug_android() and last_op=="cast" and e.response.get("ok",false):print("SS_NATIVE_DRAFT_DUEL_SPELL ",client.draft_state.round," ",client.draft_seq)
				last_op=""
				message="Server confirmed action." if e.response.get("ok",false) else ("Action refused: "+str(e.response.get("reason","invalid")))
				refresh()
		"draft_end":
			if debug_android():print("SS_NATIVE_DRAFT_DUEL_RESULT ",JSON.stringify(client.draft_result))
			show_selection()
func show_match()->void:
	in_match=true;reconnect_attempts=0;retry_left=0.0;aiming=false;selected_kind="spirit";cell=Vector2i(-1,-1)
	rendered_offer_key="";rendered_roster_key="";duel_state_key="";duel_phase_key="";duel_generation+=1;duel_last_spell=-100;last_op="";message="Draft one guardian and prepare. Both players start each wave together."
	clear_layout();header("RUNEFORGE DUEL • SEED %d"%int(client.draft_state.seed))
	hud=label("",21);layout.add_child(hud)
	rival_label=label("",20);layout.add_child(rival_label)
	draft_label=label("",19);layout.add_child(draft_label);draft_row=HBoxContainer.new();layout.add_child(draft_row)
	var nav:=HBoxContainer.new();layout.add_child(nav)
	zoom_button=button(nav,"ZOOM +",func():arena.set_zoom((arena.zoom_index+1)%3);refresh(),18)
	arena=SiegeRuneDraftNetworkArena.new();arena.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(arena);(arena as SiegeRuneDraftNetworkArena).setup_seeded();arena.cell_pressed.connect(select_cell);arena.camera_changed.connect(func():
		if is_instance_valid(zoom_button) and is_instance_valid(arena):zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index])
	var row:=HBoxContainer.new();layout.add_child(row)
	duel_prev=button(row,"‹",func():SiegeGuardianRosterPaging.page(roster,-1),22);duel_prev.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	roster=ScrollContainer.new();roster.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;roster.custom_minimum_size.y=78;roster.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(roster)
	roster_row=HBoxContainer.new();roster.add_child(roster_row)
	duel_next=button(row,"›",func():SiegeGuardianRosterPaging.page(roster,1),22);duel_next.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	if debug_android():roster.get_h_scroll_bar().value_changed.connect(func(_v):schedule_duel_controls())
	row=HBoxContainer.new();layout.add_child(row)
	build_button=button(row,"BUILD",buy,20,true);upgrade_button=button(row,"UPGRADE",upgrade,17);sell_button=button(row,"SELL",sell,17)
	SiegeGuardianTierFX.configure_upgrade_button(upgrade_button)
	row=HBoxContainer.new();layout.add_child(row)
	wave_button=button(row,"READY",next_wave,23,true)
	spell_button=button(row,"SPELL",func():aiming=not aiming;message="Tap actual enemies." if aiming else "Aim cancelled.";refresh(),20)
	message_label=label(message,18);layout.add_child(message_label);refresh()
func rebuild_draft()->void:
	for n in draft_row.get_children():draft_row.remove_child(n);n.queue_free()
	draft_buttons.clear()
	for id in client.draft_state.offers:
		var spec:Dictionary=catalog.towers[id]
		var c:=button(draft_row,"%s\n%d G"%[spec.name,int(spec.cost)],func():choose(id),18,true)
		c.custom_minimum_size.y=100;c.icon=arena.actors.guardian_texture({"kind":id,"pose":-1});c.expand_icon=true;c.add_theme_constant_override("icon_max_width",62);draft_buttons[id]=c
func rebuild_roster()->void:
	var old_scroll:=roster.scroll_horizontal
	for n in roster_row.get_children():roster_row.remove_child(n);n.queue_free()
	roster_buttons.clear()
	var kit:Array=["blade","spirit"];kit.append_array(client.draft_state.drafted)
	for id in kit:
		var c:=button(roster_row,"%s\n%d G"%[catalog.towers[id].name,int(catalog.towers[id].cost)],func():selected_kind=id;refresh(),17)
		c.toggle_mode=true;c.custom_minimum_size=Vector2(170,72);c.icon=arena.actors.guardian_texture({"kind":id,"pose":-1});c.expand_icon=true;c.add_theme_constant_override("icon_max_width",50);roster_buttons[id]=c
	roster.set_deferred("scroll_horizontal",old_scroll)
func choose(id:String)->void:
	if client.action_draft("draft",{"kind":id}):selected_kind=id;message="Draft requested."
	refresh()
func select_cell(at:Vector2i)->void:
	cell=at
	if aiming:
		if client.action_draft("cast",{"x":at.x,"y":at.y}):aiming=false;last_op="cast";message="Spell requested."
	else:message="Selected arena cell."
	refresh()
func buy()->void:
	if client.action_draft("build",{"kind":selected_kind,"x":cell.x,"y":cell.y}):message="Build requested."
	refresh()
func upgrade()->void:
	if client.action_draft("upgrade",{"x":cell.x,"y":cell.y}):message="Upgrade requested."
	refresh()
func sell()->void:
	if client.action_draft("sell",{"x":cell.x,"y":cell.y}):message="Sell requested."
	refresh()
func next_wave()->void:
	if client.action_draft("ready"):message="Ready. Waiting for rival."
	refresh()
func refresh()->void:
	if not in_match or not is_instance_valid(arena) or client.draft_state.is_empty():return
	var f:=client.draft_state
	if not (arena as SiegeRuneDraftNetworkArena).apply_draft(f):return
	if f.phase!="wave" or f.board_phase!="wave":aiming=false
	var a:Array=f.score;var b:Array=f.rival_score
	hud.text="YOU • GOLD %d • %d/%d SHRINE • %d/8 CLEARED"%[int(f.gold),int(f.lives),int(f.max_lives),int(a[0])]
	rival_label.text="RIVAL • %d shrine • %d/8 cleared • %d active ticks"%[int(b[1]),int(b[0]),int(b[3])]
	var offer_key:=JSON.stringify(f.offers)
	if offer_key!=rendered_offer_key:rendered_offer_key=offer_key;rebuild_draft()
	var roster_key:=JSON.stringify(f.drafted)
	if roster_key!=rendered_roster_key:rendered_roster_key=roster_key;rebuild_roster()
	var live:bool=client.connected and client.draft_enabled and not client.draft_pending and int(f.seq)>=client.draft_seq and int(f.rival_offline_ticks)==0
	var prep:bool=live and f.phase=="build" and f.board_phase=="build" and not f.ready
	var selecting:bool=f.phase=="build" and f.chosen==""
	draft_row.visible=selecting;draft_label.text="DRAFT • CHOOSE ONE" if selecting else ("YOUR DRAFT • "+str(catalog.towers[f.chosen].name) if f.chosen!="" else "ROUND %d"%int(f.round))
	for c in draft_buttons.values():c.disabled=not prep or not selecting
	for id in roster_buttons:roster_buttons[id].set_pressed_no_signal(id==selected_kind)
	var selected:Dictionary={}
	for t in f.towers:
		if Vector2i(int(t.cell[0]),int(t.cell[1]))==cell:selected=t;break
	var cost:=int(catalog.towers[selected_kind].cost)
	build_button.disabled=not prep or not roster_buttons.has(selected_kind) or not (arena as SiegeRuneDraftNetworkArena).build_hint(cell) or int(f.gold)<cost
	build_button.text="BUILD %d G"%cost
	upgrade_button.disabled=not prep or selected.is_empty() or int(selected.get("upgrade_cost",-1))<0 or int(f.gold)<int(selected.get("upgrade_cost",1000000))
	upgrade_button.text="UPGRADE" if selected.is_empty() or int(selected.get("upgrade_cost",-1))<0 else "UP %d G"%int(selected.upgrade_cost)
	SiegeGuardianTierFX.update_upgrade_icon(upgrade_button,selected.get("level"),int(selected.get("upgrade_cost",-1)),f.phase=="build" and not selected.is_empty())
	sell_button.disabled=not prep or selected.is_empty();sell_button.text="SELL +%d G"%int(selected.sell_value) if not selected.is_empty() else "SELL"
	wave_button.disabled=not prep or selecting
	wave_button.text="READY ✓" if f.ready else ("WAITING FOR RIVAL" if f.phase=="wave" and f.board_phase!="wave" else ("FIGHTING" if f.phase=="wave" else "READY • %ds"%ceili(float(f.build_left)/30.0)))
	spell_button.disabled=not live or f.phase!="wave" or f.board_phase!="wave" or float(f.skill_cd)>0
	spell_button.text="CANCEL" if aiming else ("SPELL %ds"%ceili(float(f.skill_cd)) if float(f.skill_cd)>0 else "SPELL")
	message_label.text="Reconnecting to private host…" if not client.connected else ("Rival reconnecting • %ds"%ceili(float(f.rival_offline_ticks)/30.0) if int(f.rival_offline_ticks)>0 else message)
	if debug_android():report_duel_state(f)
func request_back()->void:
	if not in_match:client.close();back_requested.emit();return
	if is_instance_valid(leave_dialog):return
	leave_dialog=ConfirmationDialog.new();leave_dialog.title="Forfeit private duel?";leave_dialog.dialog_text="Leaving forfeits this private match. No ranked points are affected.";add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():
		leave_dialog.queue_free();leave_dialog=null
		if client.forfeit_draft():message="Forfeit requested.";refresh()
		else:client.close();back_requested.emit())
	leave_dialog.canceled.connect(func():leave_dialog.queue_free();leave_dialog=null)
	leave_dialog.popup_centered()

func report_selection()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if in_match:return
	report_point("DUEL_CONNECT",connect_button);report_point("DUEL_REGISTER",register_button);report_point("DUEL_NAME",name_field)
	report_point("DUEL_SEED",seed_entry);report_point("DUEL_STORY",story_button);report_point("DUEL_HEROIC",heroic_button);report_point("DUEL_QUEUE",queue_button)
	if client.draft_enabled:print("SS_NATIVE_DRAFT_DUEL_ENABLED")
	if client.queued:print("SS_NATIVE_DRAFT_DUEL_QUEUED ",client.queued_seed)
func schedule_duel_controls()->void:
	if not in_match or not is_instance_valid(arena):return
	duel_generation+=1;report_duel_controls.call_deferred(duel_generation)
func recommended_cell()->Vector2i:
	var f:=client.draft_state
	if f.is_empty() or f.phase!="build" or f.ready or int(f.gold)<int(catalog.towers[selected_kind].cost) or f.towers.size()>=int(f.capacity):return Vector2i(-1,-1)
	var best:=Vector2i(-1,-1);var score:=0.0;var reach:=float(catalog.towers[selected_kind].range)
	var route:=SiegeRuneDraftBattle.draft_route()
	for x in range(arena.extent.x):
		for y in range(arena.extent.y):
			var p:=Vector2i(x,y)
			if not arena.build_hint(p) or not arena.visible_cell(p):continue
			var n:=0.0
			for at in route:
				if Vector2(p).distance_to(Vector2(at))<=reach:n+=1.0
			if n>score:score=n;best=p
	return best
func report_duel_controls(token:int)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if token!=duel_generation or not in_match or not is_instance_valid(arena):return
	var f:=client.draft_state
	print("SS_NATIVE_DRAFT_DUEL_CONTROLS ",token," ",int(f.round)," ",f.phase," ",roster.scroll_horizontal)
	report_point("DUEL_BUILD",build_button);report_point("DUEL_READY",wave_button);report_point("DUEL_SPELL",spell_button)
	print("SS_NATIVE_DRAFT_DUEL_SELECTED ",selected_kind," ",cell.x," ",cell.y," ",not build_button.disabled)
	if not build_button.disabled:report_point("DUEL_BUILD_READY",build_button)
	report_point("DUEL_PREV",duel_prev);report_point("DUEL_NEXT",duel_next)
	for id in draft_buttons:report_point("DUEL_OFFER_"+str(id).to_upper(),draft_buttons[id])
	for id in roster_buttons:
		if roster.get_global_rect().encloses(roster_buttons[id].get_global_rect()):report_point("DUEL_ROSTER_"+str(id).to_upper(),roster_buttons[id])
	var best:=recommended_cell()
	if best.x>=0:
		print("SS_NATIVE_DRAFT_DUEL_HINT ",int(f.round)," ",selected_kind," ",f.towers.size()," ",int(f.gold))
		report_point("DUEL_BEST",arena,arena.point(Vector2(best)))
	# The installed fixture must not read a partially emitted generation.
	print("SS_NATIVE_DRAFT_DUEL_CONTROLS_END ",token)
func report_duel_state(f:Dictionary)->void:
	var phase_key:="%s:%s:%d"%[f.phase,f.board_phase,int(f.round)]
	if phase_key!=duel_phase_key:
		duel_phase_key=phase_key;print("SS_NATIVE_DRAFT_DUEL_PHASE ",f.phase," ",f.board_phase," ",int(f.round)," ",int(f.seed)," ",int(f.player_seat));schedule_duel_controls()
	if f.phase=="build":
		var key:="%d:%s:%d:%d:%s:%s:%d:%d:%s:%s"%[int(f.round),selected_kind,f.towers.size(),int(f.gold),f.chosen,str(f.ready),cell.x,cell.y,str(client.draft_pending),str(build_button.disabled)]
		if key!=duel_state_key:
			duel_state_key=key;print("SS_NATIVE_DRAFT_DUEL_STATE ",int(f.round)," ",f.towers.size()," ",int(f.gold)," ",f.chosen if f.chosen!="" else "_");schedule_duel_controls()
	elif f.phase=="wave" and f.board_phase=="wave" and float(f.skill_cd)<=0 and not f.enemies.is_empty() and int(f.tick)-duel_last_spell>=15:
		var target:Dictionary=f.enemies[0]
		for e in f.enemies:
			if float(e.progress)>float(target.progress):target=e
		var p:=Vector2i(Vector2(float(target.at[0]),float(target.at[1])).round());duel_last_spell=int(f.tick)
		if arena.visible_cell(p):report_point("DUEL_SPELL_TARGET",arena,arena.point(Vector2(p)))

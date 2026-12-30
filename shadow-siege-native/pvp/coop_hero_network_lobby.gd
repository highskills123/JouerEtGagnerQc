class_name SiegeCoopHeroNetworkLobby
extends SiegeCoopHeroLobby
## Explicit private local development lobby. No public endpoint or RP.
var client:SiegeCoopHeroLabClient
var port:int=9082
var identity_path:String="user://coop-hero-lab-identity-v1.json"
var connect_button:Button
var register_button:Button
var name_field:LineEdit
var queue_button:Button
var cancel_button:Button
var status_label:Label
var in_match:bool=false
var retry_left:float=0.0
var attempts:int=0
func setup_network(data:Dictionary,hero:String="akira",local_port:int=9082,path:String="user://coop-hero-lab-identity-v1.json")->void:
	setup(data,hero);port=local_port;identity_path=path
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	client=SiegeCoopHeroLabClient.new(identity_path);client.event_received.connect(receive_event);show_selection()
func _exit_tree()->void:
	if client!=null:client.close()
func show_selection()->void:
	in_match=false;clear_layout();header("CO-OP HERO DEFENSE • LAB")
	var art:=TextureRect.new();art.texture=load(SiegeHeroDefenseTerrain.ECHO_ART);art.custom_minimum_size.y=165;art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;layout.add_child(art)
	layout.add_child(label("PRIVATE LOCAL TEST • Host must be running • No ranked points",19))
	var auth:=HBoxContainer.new();layout.add_child(auth)
	connect_button=button(auth,"CONNECT LOCAL",connect_local,17,true);register_button=button(auth,"REGISTER",register_local,17)
	name_field=LineEdit.new();name_field.placeholder_text="Local test profile name";name_field.max_length=24;name_field.custom_minimum_size.y=50;layout.add_child(name_field)
	status_label=label("",18);layout.add_child(status_label)
	hero_title=label("",21);layout.add_child(hero_title)
	var row:=HBoxContainer.new();layout.add_child(row);hero_buttons.clear();var i:=0
	for id in ["akira","yuki","ren","sora","hana","aiko","mira"]:
		if i==4:row=HBoxContainer.new();layout.add_child(row)
		var c:=button(row,str(catalog.heroes[id].name),func():chosen=id;refresh_selection(),17);c.toggle_mode=true;c.custom_minimum_size.y=74;c.icon=load("res://assets/"+str(SiegeSharedActors.HERO_IDLE[id])+".webp");c.expand_icon=true;c.add_theme_constant_override("icon_max_width",60);hero_buttons[id]=c;i+=1
	row=HBoxContainer.new();layout.add_child(row);size_buttons.clear()
	for n in [2,4]:
		var c:=button(row,"%d REAL PLAYERS"%n,func():party_size=n;refresh_selection(),19);c.toggle_mode=true;size_buttons[n]=c
	row=HBoxContainer.new();layout.add_child(row);hard_buttons.clear()
	for hard in [false,true]:
		var c:=button(row,"HEROIC" if hard else "STORY",func():heroic=hard;refresh_selection(),19);c.toggle_mode=true;hard_buttons[hard]=c
	queue_button=button(layout,"JOIN CO-OP QUEUE",func():client.queue_coop(party_size,chosen,heroic),22,true)
	cancel_button=button(layout,"CANCEL QUEUE",func():client.leave_coop(),19)
	if not client.coop_result.is_empty():
		var r:=client.coop_result
		layout.add_child(label(("VICTORY" if r.won else "MATCH ENDED")+" • %d/%d shrine • %d KOs • %s"%[int(r.lives),int(r.max_lives),int(r.kills),str(r.reason).replace("_"," ")],19))
	refresh_selection()
func refresh_selection()->void:
	if not is_instance_valid(status_label):return
	hero_title.text="%s • %s"%[catalog.heroes[chosen].name,catalog.heroes[chosen].skill]
	var queued:=client.coop_queue_size>0
	for id in hero_buttons:hero_buttons[id].set_pressed_no_signal(id==chosen);hero_buttons[id].disabled=queued
	for n in size_buttons:size_buttons[n].set_pressed_no_signal(n==party_size);size_buttons[n].disabled=queued
	for hard in hard_buttons:hard_buttons[hard].set_pressed_no_signal(hard==heroic);hard_buttons[hard].disabled=queued
	connect_button.disabled=client.connected or client.ws!=null and client.ws.get_ready_state()==WebSocketPeer.STATE_CONNECTING
	register_button.disabled=not client.connected or client.authenticated
	name_field.editable=client.connected and not client.authenticated
	queue_button.disabled=not client.coop_enabled or queued;cancel_button.disabled=not queued
	status_label.text="Waiting for %d real players with distinct heroes…"%client.coop_queue_size if queued else ("Authenticated private local host" if client.coop_enabled else client.status)
	if debug_android():report_selection.call_deferred()
func connect_local()->void:
	client.connect_local(port);refresh_selection()
func register_local()->void:
	client.register_player(name_field.text.strip_edges());refresh_selection()
func advance(delta:float)->void:
	if client==null:return
	client.poll()
	if in_match and not client.connected:
		retry_left-=delta
		if retry_left<=0 and attempts<6 and (client.ws==null or client.ws.get_ready_state()==WebSocketPeer.STATE_CLOSED):
			attempts+=1;retry_left=2.0;client.reconnect()
		refresh()
func enable_if_needed()->void:
	if client.authenticated and client.coop_advertised and not client.coop_opt_in:client.enable_coop()
func receive_event(e:Dictionary)->void:
	match str(e.get("event","")):
		"registered","authenticated":
			enable_if_needed.call_deferred();refresh_selection()
		"coop_support","coop_queued","coop_left","connected","disconnected","error":
			if in_match:refresh()
			else:refresh_selection()
		"coop_start":show_match()
		"coop_state","coop_ack":
			if in_match:refresh()
		"coop_end":
			if debug_android():print("SS_NATIVE_COOP_RESULT lab ",JSON.stringify(client.coop_result))
			show_selection()
func show_match()->void:
	in_match=true;attempts=0;retry_left=0.0;aiming=false;last_debug_tick=-99;last_debug_phase="";last_debug_own="";message="Move your hero and buy temporary gear. All heroes defend the same shrine."
	var f:=client.coop_state;chosen=str(f.own.id);party_size=f.heroes.size()
	clear_layout();header("ECHO GATE • %d REAL PLAYERS"%party_size)
	hud=label("",22);layout.add_child(hud);teammates=HBoxContainer.new();layout.add_child(teammates)
	for i in range(party_size):
		var h:Dictionary=f.heroes[i];var c:=PanelContainer.new();c.size_flags_horizontal=Control.SIZE_EXPAND_FILL;c.add_theme_stylebox_override("panel",box(Color("#202c41"),SiegeSharedTerrain.COLORS[i]));teammates.add_child(c)
		var row:=VBoxContainer.new();c.add_child(row);var art:=TextureRect.new()
		art.texture=load("res://assets/"+str(SiegeSharedActors.HERO_IDLE[h.hero_id])+".webp");art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;art.custom_minimum_size.y=65;row.add_child(art)
		row.add_child(label(("YOU" if i==int(f.seat) else "P%d"%[i+1])+" • "+str(catalog.heroes[h.hero_id].name),15))
	var nav:=HBoxContainer.new();layout.add_child(nav)
	zoom_button=button(nav,"ZOOM +",func():arena.set_zoom((arena.zoom_index+1)%3);refresh(),17)
	button(nav,"FOCUS YOUR HERO",func():var p:Array=client.coop_state.own.cell;arena.set_zoom(maxi(1,arena.zoom_index),Vector2(float(p[0]),float(p[1]))),17)
	arena=SiegeCoopHeroArena.new();arena.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(arena);arena.setup_echo();arena.cell_pressed.connect(select_cell);arena.camera_changed.connect(func():
		if is_instance_valid(zoom_button) and is_instance_valid(arena):zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index])
	layout.add_child(label("YOUR RUN EQUIPMENT • PREPARATION ONLY",17))
	var gear:=HBoxContainer.new();layout.add_child(gear);gear_buttons.clear()
	for kind in ["edge","focus","stride"]:
		var c:=button(gear,kind.to_upper(),func():purchase(kind),19);c.custom_minimum_size.y=70;gear_buttons[kind]=c
	var actions:=HBoxContainer.new();layout.add_child(actions)
	start_button=button(actions,"READY",next_wave,22,true)
	spell_button=button(actions,str(catalog.heroes[chosen].skill).to_upper(),func():aiming=not aiming;message="Tap an actual enemy group." if aiming else "Aim cancelled.";refresh(),18,true)
	message_label=label(message,19);layout.add_child(message_label);refresh()
func purchase(kind:String)->void:
	if client.action_coop("equip",{"kind":kind}):message="Purchase requested."
	refresh()
func select_cell(cell:Vector2i)->void:
	if not in_match or client.coop_pending or not client.connected:return
	if aiming:
		if client.action_coop("cast",{"x":cell.x,"y":cell.y}):aiming=false;message="Spell requested."
	elif client.action_coop("move",{"x":cell.x,"y":cell.y}):message="Move requested."
	refresh()
func next_wave()->void:
	if client.action_coop("ready"):message="Ready. Waiting for allies."
	refresh()
func refresh()->void:
	if not in_match or not is_instance_valid(arena) or client.coop_state.is_empty():return
	var f:=client.coop_state;var own:Dictionary=f.own;arena.apply_coop(f)
	hud.text="GOLD %d • SHRINE %d/%d • WAVE %d/5 • LEVEL %d"%[int(own.gold),int(f.lives),int(f.max_lives),int(f.wave),int(own.level)]
	var active:=client.connected and client.authenticated and client.coop_enabled and not client.coop_pending
	var ready:bool=f.ready[int(f.seat)]
	for kind in gear_buttons:
		var tier:int=own.gear[kind];var price:int=int(SiegeHeroDefenseBattle.BASE_COSTS[kind])*(tier+1)
		gear_buttons[kind].text="%s %d\n%s"%[kind.to_upper(),tier,"MAX" if tier>=3 else "%d G"%price]
		gear_buttons[kind].disabled=not active or ready or f.phase!="build" or tier>=3 or own.gold<price
	start_button.disabled=not active or f.phase!="build" or ready
	start_button.text="FIGHTING" if f.phase=="wave" else ("READY ✓" if ready else "READY • %ds"%ceili(float(f.build_left)/30.0))
	spell_button.disabled=not active or f.phase!="wave" or own.skill_cd>0
	spell_button.text="CANCEL AIM" if aiming else (str(catalog.heroes[chosen].skill).to_upper()+(" • %ds"%ceili(float(own.skill_cd)) if own.skill_cd>0 else ""))
	zoom_button.text="OVERVIEW" if arena.zoom_index==2 else "ZOOM +"
	message_label.text=message if client.connected else "Local connection interrupted. Attempting authenticated reconnect…"
	if debug_android():report_frame(f)
func request_back()->void:
	if not in_match:client.close();back_requested.emit();return
	if is_instance_valid(leave_dialog):return
	leave_dialog=ConfirmationDialog.new();leave_dialog.title="Leave private co-op?";leave_dialog.dialog_text="Your allies can wait only through the short reconnection grace.";add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():client.close();back_requested.emit())
	leave_dialog.canceled.connect(func():leave_dialog.queue_free();leave_dialog=null)
	leave_dialog.popup_centered()

func report_selection()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if in_match:return
	for id in hero_buttons:report_point("COOP_PICK_"+str(id).to_upper(),hero_buttons[id])
	for n in size_buttons:report_point("COOP_SIZE_%d"%n,size_buttons[n])
	for hard in hard_buttons:report_point("COOP_HEROIC" if hard else "COOP_STORY",hard_buttons[hard])
	report_point("COOP_CONNECT",connect_button);report_point("COOP_NAME",name_field);report_point("COOP_REGISTER",register_button);report_point("COOP_QUEUE",queue_button)
	if client.coop_enabled:print("SS_NATIVE_COOP_ENABLED")
	if client.coop_queue_size>0:print("SS_NATIVE_COOP_QUEUED ",client.coop_queue_size)

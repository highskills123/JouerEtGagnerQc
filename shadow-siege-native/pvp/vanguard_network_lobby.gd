class_name SiegeVanguardNetworkLobby
extends SiegeVanguardLobby
## Explicit private loopback test UI for real authenticated 1/2/4 teams.
## Same battle presentation and actions as offline; no speed/pause cheats.
var client:SiegeVanguardLabClient
var port:int=9084
var identity_path:String="user://vanguard-local-identity-v1.json"
var connect_button:Button
var register_button:Button
var profile_field:LineEdit
var room_field:LineEdit
var team_buttons:Dictionary={}
var chosen_team:int=0
var queue_button:Button
var cancel_button:Button
var status_label:Label
var active:bool=false
var retry_timer:float=0
var attempts:int=0
var last_connection_diagnostic:String=""
var ranked_choice:bool=false
var rank_controls:HBoxContainer
var ranked_toggle:Button
var ladder_button:Button
var rank_caption:Label
var room_team_row:HBoxContainer
var network_caption:Label
var network_help:Label
var rank_dialog:SiegeVanguardInfoDialog
var awaiting_ladder:bool=false
func setup_network(data:Dictionary,size:int=1,local_port:int=9084,path:String="user://vanguard-local-identity-v1.json")->void:
	setup(data);party_size=size;port=local_port;identity_path=path
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	client=SiegeVanguardLabClient.new(identity_path);client.event_received.connect(receive);show_selection()
func _exit_tree()->void:
	if client!=null:client.close()
func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(arena):arena.cancel_gesture()
		if is_instance_valid(audio_bus):audio_bus.stop_all()
func local_mode()->bool:return false
func mode_name()->String:return "ranked" if client!=null and client.vanguard_match_ranked else "private"
func network_match_caption()->String:return "RANKED LOCAL • NO PUBLIC HOST" if client!=null and client.vanguard_match_ranked else "PRIVATE LOCAL • UNRANKED"
func result_view()->Dictionary:return client.vanguard_result.duplicate(true) if client!=null else {}
func debrief_rank_receipt()->Dictionary:return client.ranking.duplicate(true) if client!=null and client.vanguard_match_ranked else {}
func report_selection()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if active:return
	report_point("VANGUARD_RANKED",ranked_toggle);report_point("VANGUARD_LADDER",ladder_button);report_point("VANGUARD_CONNECT",connect_button);report_point("VANGUARD_REGISTER",register_button);report_point("VANGUARD_NAME",profile_field);report_point("VANGUARD_ROOM",room_field);report_point("VANGUARD_JOIN",queue_button);report_point("VANGUARD_CANCEL",cancel_button)
	for n in size_buttons:report_point("VANGUARD_SIZE_%d"%n,size_buttons[n])
	for side in team_buttons:report_point("VANGUARD_TEAM_%d"%side,team_buttons[side])
	for key in variant_buttons:report_point("VANGUARD_MAP_"+str(key).to_upper().replace("-","_"),variant_buttons[key])
	if client.ranked_lab_enabled:print("SS_NATIVE_VANGUARD_RANKED_SELECTION ",str(ranked_choice)," ",party_size," ",str(client.queued_ranked))
	if is_instance_valid(map_preview):print("SS_NATIVE_VANGUARD_NETWORK_MAP ",party_size," ",arena_variant," ",map_preview.extent.x," ",map_preview.extent.y," ",map_preview.route_cells())
	# The physical keyboard can be absent on an emulator; report only the
	# settled real current registration control after finishing text entry.
	if is_instance_valid(profile_field) and profile_field.visible and not register_button.disabled:
		var p:=register_button.get_screen_transform()*(register_button.size*.5)
		print("SS_NATIVE_VANGUARD_LOGIN_FORM ",str(client.connected)," ",profile_field.text.length()," ",str(profile_field.has_focus())," ",roundi(p.x)," ",roundi(p.y))
func finish_text_entry(field:LineEdit)->void:
	if is_instance_valid(field):field.release_focus()
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):DisplayServer.virtual_keyboard_hide()
	if diagnostic():report_selection.call_deferred()
func current_frame()->Dictionary:return client.vanguard_state if client!=null else {}
func command_available()->bool:return client!=null and client.connected and client.authenticated and client.vanguard_enabled and not client.vanguard_pending
func submit_command(op:String,args:Dictionary={})->bool:return client.action_vanguard(op,args)
func show_selection()->void:
	active=false;practice=null;clear_layout();header("VANGUARD CLASH • LOCAL")
	map_preview=SiegeVanguardMapPreview.new();map_preview.custom_minimum_size.y=180;map_preview.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(map_preview)
	network_caption=label("PRIVATE LOCAL TEST HOST • REAL PLAYERS • UNRANKED",19);layout.add_child(network_caption)
	var auth:=HBoxContainer.new();layout.add_child(auth)
	connect_button=button(auth,"CONNECT LOCAL",connect_local,18,true);register_button=button(auth,"REGISTER",register_local,18)
	profile_field=LineEdit.new();profile_field.placeholder_text="Local test player name";profile_field.max_length=24;profile_field.custom_minimum_size.y=52;layout.add_child(profile_field)
	profile_field.text_changed.connect(func(_name):if diagnostic():report_selection.call_deferred())
	profile_field.text_submitted.connect(func(_name):finish_text_entry(profile_field))
	profile_field.focus_exited.connect(func():if diagnostic():report_selection.call_deferred())
	status_label=label("",18);layout.add_child(status_label)
	rank_controls=HBoxContainer.new();rank_controls.visible=false;layout.add_child(rank_controls)
	ranked_toggle=button(rank_controls,"RANKED LAB",toggle_ranked,18,true);ranked_toggle.toggle_mode=true
	ladder_button=button(rank_controls,"LADDER",show_ladder,18)
	rank_caption=label("",17);rank_caption.visible=false;layout.add_child(rank_caption)
	var row:=HBoxContainer.new();layout.add_child(row);size_buttons.clear()
	for n in [1,2,4]:
		var choice:=button(row,"%dv%d"%[n,n],func():choose_size(n),22,true);choice.toggle_mode=true;choice.custom_minimum_size.y=62;size_buttons[n]=choice
	variant_row=HBoxContainer.new();layout.add_child(variant_row);variant_buttons.clear()
	for option in ["classic",SiegeVanguardBoard.PORTRAIT_DUEL,SiegeVanguardBoard.FOUNDRY_DUEL]:
		var choose:=button(variant_row,"CLASSIC" if option=="classic" else SiegeVanguardBoard.map_name(1,option),func():arena_variant=option;refresh_selection(),19,true)
		choose.toggle_mode=true;variant_buttons[option]=choose
	room_field=LineEdit.new();room_field.placeholder_text="Shared room code (4–12 letters/numbers)";room_field.max_length=12;room_field.custom_minimum_size.y=57;room_field.text="VANGUARD";layout.add_child(room_field)
	room_field.text_submitted.connect(func(_code):finish_text_entry(room_field))
	room_team_row=HBoxContainer.new();layout.add_child(room_team_row);row=room_team_row;team_buttons.clear()
	for side in [0,1]:
		var team:=button(row,"TEAM "+("A" if side==0 else "B"),func():chosen_team=side;refresh_selection(),20,true);team.toggle_mode=true;team_buttons[side]=team
	row=HBoxContainer.new();layout.add_child(row)
	queue_button=button(row,"JOIN ROOM",join_room,22,true);queue_button.custom_minimum_size.y=64
	cancel_button=button(row,"LEAVE QUEUE",func():client.leave_vanguard();refresh_selection(),18);cancel_button.custom_minimum_size.y=64
	network_help=label("Both teams use the same room code, arena and size. Each player needs a distinct local test account. No public service is deployed.",17);layout.add_child(network_help)
	refresh_selection()
	if ranked_choice and client.ranked_lab_enabled:client.request_vanguard_standings(party_size)
func connect_local()->void:
	if client.connected:return
	client.connect_local(port);refresh_selection()
func register_local()->void:
	if client.connected and not client.authenticated:client.register_player(profile_field.text)
	refresh_selection()
func choose_size(n:int)->void:
	super(n)
	if ranked_choice and client!=null and client.ranked_lab_enabled:client.request_vanguard_standings(n)
func toggle_ranked()->void:
	if client==null or not client.ranked_lab_enabled or client.queued_size>0:return
	ranked_choice=not ranked_choice
	if ranked_choice and arena_variant==SiegeVanguardBoard.FOUNDRY_DUEL:arena_variant=SiegeVanguardBoard.PORTRAIT_DUEL
	if ranked_choice:client.request_vanguard_standings(party_size)
	refresh_selection()
func show_ladder()->void:
	if client==null or not client.ranked_lab_enabled:return
	awaiting_ladder=client.request_vanguard_standings(party_size)
func present_ladder()->void:
	if not awaiting_ladder or active:return
	awaiting_ladder=false
	if not is_instance_valid(rank_dialog):
		rank_dialog=SiegeVanguardInfoDialog.new();rank_dialog.evidence_tag="LADDER";rank_dialog.evidence_enabled=diagnostic();rank_dialog.title="VANGUARD • SEASON 1";add_child(rank_dialog)
	var data:=client.standings
	var profile:Dictionary=data.profile
	var size:=int(data["size"])
	var lines:Array[String]=["%dv%d • LOCAL TEST LADDER"%[size,size],"%s • %d RP • %s"%[profile.name,int(profile.rating),profile.tier],"%d W / %d L / %d D"%[int(profile.wins),int(profile.losses),int(profile.draws)]]
	var standing:Dictionary=data.get("standing",{})
	if not standing.is_empty():
		if int(standing.position)==0:lines.append("UNRANKED • play your first ranked match")
		else:
			lines.append("POSITION #%d / %d • %d played"%[int(standing.position),int(standing.population),int(standing.played)])
			var streak:=int(standing.streak)
			var run_text:="WIN STREAK %d"%streak if streak>0 else ("LOSS STREAK %d"%-streak if streak<0 else "NO ACTIVE STREAK")
			lines.append("%s • BEST %d"%[run_text,int(standing.best_streak)])
		if int(standing.remaining)>0:lines.append("%d RP TO %s"%[int(standing.remaining),str(standing.next_tier)])
		else:lines.append("MASTER • HIGHEST TIER")
	lines.append("");lines.append("TOP 10")
	for row in data.rows.slice(0,10):lines.append("%02d   %s   %d RP"%[int(row.position),row.name,int(row.rating)])
	if data.rows.is_empty():lines.append("No completed ranked matches yet.")
	var played:Array=data.get("history",[])
	if not played.is_empty():
		lines.append("");lines.append("YOUR RECENT MATCHES")
		for row in played.slice(0,3):
			lines.append("%s  %d–%d waves  %+d RP"%[str(row.outcome).to_upper(),int(row.own_score[0]),int(row.rival_score[0]),int(row.delta)])
	rank_dialog.dialog_text="\n".join(lines);rank_dialog.popup_centered(Vector2i(640,900))
	report_json_payload("LADDER",data)
static func ladder_diagnostic_parts(data:Dictionary,sequence:int)->PackedStringArray:
	return SiegeVanguardLobby.diagnostic_json_parts("LADDER",data,sequence)
func join_room()->void:
	if ranked_choice and client.ranked_lab_enabled:
		client.queue_ranked_vanguard(party_size,arena_variant);refresh_selection();return
	var code:=room_field.text.strip_edges().to_upper()
	if not SiegeVanguardLabServer.room_valid(code):status_label.text="Use 4–12 letters or numbers.";return
	room_field.text=code;client.queue_vanguard(party_size,chosen_team,code,arena_variant);refresh_selection()
func refresh_selection()->void:
	if active or client==null or not is_instance_valid(queue_button):return
	for n in size_buttons:size_buttons[n].set_pressed_no_signal(int(n)==party_size)
	for side in team_buttons:team_buttons[side].set_pressed_no_signal(int(side)==chosen_team)
	connect_button.disabled=client.connected;register_button.disabled=not client.connected or client.authenticated;profile_field.visible=not client.authenticated
	var queued:=client.queued_size>0
	var ranked_available:=client.ranked_lab_enabled
	if not ranked_available:ranked_choice=false
	rank_controls.visible=ranked_available
	ranked_toggle.disabled=queued;ranked_toggle.set_pressed_no_signal(ranked_choice)
	ladder_button.disabled=queued
	room_field.visible=not ranked_choice;room_team_row.visible=not ranked_choice
	network_caption.text="RANKED LOCAL TEST • REAL PLAYERS • SEPARATE RP" if ranked_choice else "PRIVATE LOCAL TEST HOST • REAL PLAYERS • UNRANKED"
	network_help.text="Teams assigned by the local host. Same arena and resources; separate Vanguard season. Public hosting is not enabled." if ranked_choice else "Both teams use the same room code, arena and size. Each player needs a distinct local test account. No public service is deployed."
	rank_caption.visible=ranked_choice
	var rank_data:=client.standings
	if int(rank_data.get("size",0))==party_size:
		var rank_profile:Dictionary=rank_data.profile
		var standing:Dictionary=rank_data.get("standing",{})
		if not standing.is_empty() and int(standing.position)>0:rank_caption.text="#%d / %d • %s • %d RP"%[int(standing.position),int(standing.population),rank_profile.tier,int(rank_profile.rating)]
		else:rank_caption.text="%s • %d RP • %d W / %d L / %d D"%[rank_profile.tier,int(rank_profile.rating),int(rank_profile.wins),int(rank_profile.losses),int(rank_profile.draws)]
	else:rank_caption.text="Loading mode standings…"
	var unsupported:bool=(arena_variant==SiegeVanguardBoard.PORTRAIT_DUEL and client.authenticated and not client.vanguard_portrait_advertised) or (arena_variant==SiegeVanguardBoard.FOUNDRY_DUEL and client.authenticated and not client.vanguard_foundry_advertised)
	if ranked_choice and arena_variant==SiegeVanguardBoard.FOUNDRY_DUEL:arena_variant=SiegeVanguardBoard.PORTRAIT_DUEL
	if unsupported:arena_variant="classic"
	variant_row.visible=party_size==1
	for key in variant_buttons:
		variant_buttons[key].set_pressed_no_signal(key==arena_variant)
		variant_buttons[key].visible=key!=SiegeVanguardBoard.FOUNDRY_DUEL or not ranked_choice
		variant_buttons[key].disabled=queued or (key==SiegeVanguardBoard.PORTRAIT_DUEL and client.authenticated and not client.vanguard_portrait_advertised) or (key==SiegeVanguardBoard.FOUNDRY_DUEL and (ranked_choice or (client.authenticated and not client.vanguard_foundry_enabled)))
	map_preview.set_map(party_size,arena_variant)
	queue_button.disabled=not client.vanguard_enabled or queued or (arena_variant==SiegeVanguardBoard.FOUNDRY_DUEL and not client.vanguard_foundry_enabled);cancel_button.disabled=not queued
	queue_button.text="WAITING FOR %d PLAYERS"%(party_size*2) if queued else ("JOIN "+SiegeVanguardBoard.map_name(1,arena_variant) if SiegeVanguardBoard.portrait_variant(arena_variant) else "JOIN %dv%d"%[party_size,party_size])
	status_label.text=("Room %s • Team %s"%[client.queued_room,"A" if client.queued_team==0 else "B"]+(" • "+SiegeVanguardBoard.map_name(1,client.queued_variant) if SiegeVanguardBoard.portrait_variant(client.queued_variant) else "")) if queued else ("Ready • local account" if client.vanguard_enabled else str(client.status))
	if ranked_choice:
		queue_button.text="WAITING FOR %d RANKED PLAYERS"%(party_size*2) if queued else "FIND RANKED %dv%d"%[party_size,party_size]
		status_label.text="Ranked queue • host assigns balanced teams" if queued else "Ready • local ranked account"
	if unsupported:status_label.text="Selected arena is unavailable on this local host."
	for b in size_buttons.values():b.disabled=queued
	for b in team_buttons.values():b.disabled=queued
	room_field.editable=not queued
	if diagnostic():
		var key:="%s %s %s %d %d %s"%[str(client.connected),str(client.authenticated),str(client.vanguard_enabled),client.queued_size,client.queued_team,client.queued_room]
		if key!=last_connection_diagnostic:last_connection_diagnostic=key;print("SS_NATIVE_VANGUARD_NETWORK_STATUS ",key)
		report_selection.call_deferred()
func receive(event:Dictionary)->void:
	match str(event.get("event","")):
		"connected","registered","authenticated","vanguard_support":
			if client.authenticated and client.vanguard_advertised and not client.vanguard_opt_in:client.enable_vanguard()
			if not active:refresh_selection()
		"vanguard_queued","vanguard_ranked_queued","vanguard_left","error":
			if not active:
				refresh_selection()
				if event.get("reason")=="vanguard_room_variant":status_label.text="That room uses another arena. Select the same map."
			elif event.get("event")=="error":message="Request rejected by local host.";refresh()
		"vanguard_ranked_standings":
			if not active:refresh_selection();present_ladder()
		"vanguard_start":
			active=true;party_size=int(client.vanguard_state.team_size);arena_variant=str(client.vanguard_geometry.get("arena_variant","classic"));attempts=0;retry_timer=0
			var mode:="RANKED LAB" if client.vanguard_match_ranked else "PRIVATE"
			open_battle_ui(client.vanguard_geometry,("%s • 1v1"%SiegeVanguardBoard.map_name(1,arena_variant) if SiegeVanguardBoard.portrait_variant(arena_variant) else "VANGUARD • %dv%d"%[party_size,party_size])+" • "+mode)
			message="Real local match. Recruit using your own gold and send rival enemies with earned Ember.";refresh()
		"vanguard_state":
			if active:refresh()
		"vanguard_ack":
			if active:
				message="Action confirmed by the host." if event.response.get("ok",false) else "Action rejected: "+str(event.response.get("reason","Unavailable"));refresh()
		"vanguard_end":
			if active:
				var result:=client.vanguard_result;var side:=int(client.vanguard_state.team)
				message=("VICTORY" if int(result.winner)==side else ("DRAW" if int(result.winner)==-1 else "DEFEAT"))+" • "+str(result.reason).replace("_"," ")
				if client.vanguard_match_ranked:
					if diagnostic():print("SS_NATIVE_VANGUARD_RANK_RECEIPT ",JSON.stringify(client.ranking))
					message+=" • %+d RP → %d RP"%[int(client.ranking.delta),int(client.ranking.profile.rating)] if client.ranking.get("recorded",false) else " • Ranking not recorded"
				else:message+=" • Unranked"
				refresh()
		"disconnected":
			if is_instance_valid(audio_bus):audio_bus.stop_all()
			if active and not client.vanguard_state.get("finished",false):retry_timer=.8;attempts=0;message="Disconnected. Attempting local reconnection.";refresh()
			else:refresh_selection()
func advance(delta:float)->void:
	if client==null:return
	client.poll()
	if active and not client.connected and not client.vanguard_state.get("finished",false):
		retry_timer-=clampf(delta,0.0,.25)
		if retry_timer<=0 and attempts<8:
			attempts+=1;retry_timer=1.0;client.reconnect()
func request_back()->void:
	if warrior_info_back() or debrief_back() or raid_guide_back() or squad_back() or full_map_back():return
	if is_instance_valid(rank_dialog) and rank_dialog.visible:rank_dialog.hide();return
	if not active:
		if is_instance_valid(profile_field) and profile_field.has_focus():finish_text_entry(profile_field);return
		if is_instance_valid(room_field) and room_field.has_focus():finish_text_entry(room_field);return
		client.close();back_requested.emit();return
	if client.vanguard_state.get("finished",false):
		show_selection();return
	if ping_back():return
	if camera_back():return
	if is_instance_valid(leave_dialog):return
	leave_dialog=ConfirmationDialog.new();leave_dialog.title="Leave ranked match?" if client.vanguard_match_ranked else "Leave private match?";leave_dialog.dialog_text="The local connection closes. Your team loses your seat after the reconnect grace." + (" A completed ranked result can change your RP." if client.vanguard_match_ranked else "");add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():client.close();back_requested.emit())
	leave_dialog.canceled.connect(func():leave_dialog.queue_free();leave_dialog=null);leave_dialog.popup_centered()

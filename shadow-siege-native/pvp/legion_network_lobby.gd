class_name SiegeLegionNetworkLobby
extends SiegeLegionLobby
## Same real arena and controls, with host-issued snapshots and ACKs only.
## This private local test requires eight genuine accounts, not bots.
var client:SiegeLegionLabClient
var port:int=9085
var identity_path:String="user://legion-local-identity-v1.json"
var active:bool=false
var chosen_team:int=0
var team_buttons:Dictionary={}
var login_button:Button
var register_button:Button
var name_field:LineEdit
var code_field:LineEdit
var status_label:Label
var join_button:Button
var leave_button:Button
var retry_timer:float=0.0
var retry_count:int=0
var pending_action:Dictionary={}
var ranked_choice:bool=false
var ranking_row:HBoxContainer
var team_row:HBoxContainer
var ranked_button:Button
var ladder_button:Button
var ranking_dialog:SiegeVanguardInfoDialog
var ranking_pending:bool=false
var network_heading:Label
var network_hint:Label
var auth_row:HBoxContainer
var round_row:HBoxContainer
var ranked_rounds_label:Label
func setup_network(data:Dictionary,draft:String,count:int,local_port:int=9085,path:String="user://legion-local-identity-v1.json",size_value:int=4)->void:
	setup(data);policy=draft;rounds=count;port=local_port;identity_path=path;players=size_value
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	client=SiegeLegionLabClient.new(identity_path);client.event_received.connect(receive);show_selection()
func _exit_tree()->void:
	if client!=null:client.close()
	super()
func local_mode()->bool:return false
func current_frame()->Dictionary:return client.legion_state if client!=null else {}
func command_available()->bool:return client!=null and client.connected and client.authenticated and client.enabled and not client.legion_pending and not client.legion_match_id.is_empty()
func record_saved()->bool:return false
func ranked_mode()->bool:return client!=null and client.ranked_match
func match_mode_text()->String:
	if not ranked_mode():return "Unranked"
	if not client.ranked_receipt.is_empty():
		if client.ranked_receipt.get("recorded",false):
			var d:=int(client.ranked_receipt.delta)
			return "Ranked local • %s%d RP"%["+" if d>=0 else "",d]
		return "Ranked local • no RP saved"
	return "Ranked local"
func toggle_ranked()->void:
	if not client.ranked_enabled or not client.queued.is_empty():return
	ranked_choice=not ranked_choice
	if ranked_choice:rounds=30
	refresh_selection()
func request_ladder()->void:
	if not client.ranked_enabled:return
	ranking_pending=client.request_ranked_status(players,policy)
func present_ladder()->void:
	if not ranking_pending or active:return
	ranking_pending=false
	var data:=client.ranked_status
	if data.is_empty():return
	if not is_instance_valid(ranking_dialog):
		ranking_dialog=SiegeVanguardInfoDialog.new();ranking_dialog.title="LEGION • LOCAL LADDER";ranking_dialog.evidence_tag="LEGION_LADDER";ranking_dialog.evidence_enabled=diagnostic();ranking_dialog.owner_handles_android_back=true;add_child(ranking_dialog)
	var p:Dictionary=data.profile
	var lines:Array[String]=["%dv%d • %s • FULL 30 WAVES"%[int(data.size),int(data.size),str(data.policy).to_upper()],"%s • %d RP • %s"%[p.name,int(p.rating),p.tier],"%d W / %d L / %d D • Streak %d"%[int(p.wins),int(p.losses),int(p.draws),int(p.streak)],"LOCAL TEST SEASON","TOP 10"]
	for row in data.leaderboard.slice(0,10):lines.append("%02d  %s  %d RP"%[int(row.position),row.name,int(row.rating)])
	if data.leaderboard.is_empty():lines.append("No completed ranked matches yet.")
	lines.append("");lines.append("YOUR RECENT MATCHES")
	for row in data.history:lines.append("%s • %s%d RP • %d–%d waves"%[str(row.outcome).to_upper(),"+" if int(row.delta)>=0 else "",int(row.delta),int(row.own_score[0]),int(row.rival_score[0])])
	ranking_dialog.dialog_text="
".join(lines);ranking_dialog.popup_centered(Vector2i(640,900))
	# Record the exact authenticated profile actually presented by the native dialog.
	# Android's installed test waits for this only after the real host response.
	if diagnostic():
		print("SS_NATIVE_LEGION_LADDER ",int(data.size)," ",str(data.policy)," ",int(p.rating)," ",int(p.wins)," ",int(p.losses)," ",int(p.streak))

func show_selection()->void:
	active=false;clear();network_heading=header("LEGION %dv%d • PRIVATE"%[players,players])
	var art:=TextureRect.new();art.texture=load(SiegeLegionTerrain.DUEL_ART if players==1 else SiegeLegionTerrain.CAMP_ART);art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;art.size_flags_vertical=Control.SIZE_EXPAND_FILL;art.custom_minimum_size.y=145;layout.add_child(art)
	layout.add_child(label("LOCAL TEST HOST • %d REAL PLAYERS • NO PUBLIC SERVICE"%(players*2),19))
	auth_row=HBoxContainer.new();layout.add_child(auth_row)
	login_button=button(auth_row,"CONNECT LOCAL",func():client.connect_local(port);refresh_selection(),18,true)
	register_button=button(auth_row,"REGISTER",func():client.register_player(name_field.text.strip_edges());refresh_selection(),18)
	name_field=LineEdit.new();name_field.placeholder_text="Local test player name";name_field.max_length=20;name_field.custom_minimum_size.y=52;layout.add_child(name_field)
	name_field.text_submitted.connect(func(_t):name_field.release_focus();DisplayServer.virtual_keyboard_hide())
	status_label=label("",18);layout.add_child(status_label)
	ranking_row=HBoxContainer.new();layout.add_child(ranking_row);ranking_row.visible=false
	ranked_button=button(ranking_row,"RANKED LOCAL",toggle_ranked,18,true);ranked_button.toggle_mode=true
	ladder_button=button(ranking_row,"LADDER",request_ladder,18)
	var row:=HBoxContainer.new();layout.add_child(row);mode_buttons.clear()
	for key in ["random","free"]:
		var b:=button(row,"RANDOM 5" if key=="random" else "FREE PICK",func():policy=key;refresh_selection(),18,true);b.toggle_mode=true;mode_buttons[key]=b
	round_row=HBoxContainer.new();layout.add_child(round_row);row=round_row;length_buttons.clear()
	for count in [30,6]:
		var b:=button(row,"%d WAVES"%count,func():rounds=count;refresh_selection(),18);b.toggle_mode=true;length_buttons[count]=b
	ranked_rounds_label=label("FULL • 30 WAVES  |  FAIR MATCHMAKING",18);layout.add_child(ranked_rounds_label)
	code_field=LineEdit.new();code_field.placeholder_text="Room code (4–12 letters/numbers)";code_field.max_length=12;code_field.custom_minimum_size.y=52;layout.add_child(code_field)
	code_field.text_submitted.connect(func(_t):code_field.release_focus();DisplayServer.virtual_keyboard_hide())
	team_row=HBoxContainer.new();layout.add_child(team_row);row=team_row;team_buttons.clear()
	for side in [0,1]:
		var b:=button(row,"LEFT CAMP" if side==0 else "RIGHT CAMP",func():chosen_team=side;refresh_selection(),18,true);b.toggle_mode=true;team_buttons[side]=b
	row=HBoxContainer.new();layout.add_child(row);join_button=button(row,"JOIN ROOM",join_room,20,true);leave_button=button(row,"LEAVE QUEUE",func():client.leave_legion(),16)
	network_hint=label("",17);layout.add_child(network_hint)
	refresh_selection()
func join_room()->void:
	if ranked_choice:
		client.queue_ranked_legion(players,policy);return
	var code:=code_field.text.strip_edges().to_upper()
	if not SiegeLegionWire.room(code):status_label.text="Use 4–12 letters or numbers.";return
	code_field.text=code;client.queue_legion(code,chosen_team,policy,rounds,players)
func refresh_selection()->void:
	if active or not is_instance_valid(join_button):return
	var queued:=not client.queued.is_empty()
	if not client.ranked_enabled:ranked_choice=false
	ranking_row.visible=client.ranked_enabled;ranked_button.disabled=queued;ranked_button.set_pressed_no_signal(ranked_choice);ladder_button.disabled=queued
	network_heading.text="LEGION %dv%d • %s"%[players,players,"RANKED LOCAL" if ranked_choice else "PRIVATE"]
	network_hint.text=("Ranked uses the selected draft and automatically balances teams. Winning or losing affects local RP. No public service." if ranked_choice else "All %d players need the same room code, draft and wave count. Private matches never affect RP. No public service."%(players*2))
	code_field.visible=not ranked_choice;team_row.visible=not ranked_choice;round_row.visible=not ranked_choice;ranked_rounds_label.visible=ranked_choice
	auth_row.visible=not client.authenticated
	join_button.text="FIND RANKED MATCH" if ranked_choice else "JOIN ROOM"
	for k in mode_buttons:mode_buttons[k].set_pressed_no_signal(k==policy);mode_buttons[k].disabled=queued
	for k in length_buttons:length_buttons[k].set_pressed_no_signal(int(k)==rounds);length_buttons[k].disabled=queued or ranked_choice
	for k in team_buttons:team_buttons[k].set_pressed_no_signal(int(k)==chosen_team);team_buttons[k].disabled=queued
	login_button.disabled=client.connected;register_button.disabled=not client.connected or client.authenticated
	name_field.visible=not client.authenticated
	join_button.disabled=not client.enabled or (players==1 and not client.duel_enabled) or queued;leave_button.disabled=not queued;code_field.editable=not queued
	status_label.text=("Finding a balanced %dv%d match…"%[players,players] if client.queued.get("ranked",false) else "Waiting for %d player(s) per camp • "%players+str(client.queued.get("room",""))) if queued else ("Authenticated • "+str(client.profile.get("name","")) if client.enabled else client.status)
	if diagnostic():
		var key:=str([client.connected,client.authenticated,client.enabled,queued,policy,rounds,chosen_team,ranked_choice,client.ranked_enabled])
		if key!=diagnostic_key:diagnostic_key=key;report_selection.call_deferred()
func act(op:String,args:Dictionary={})->void:
	if not command_available() or not client.action_legion(op,args):message="Waiting for the local host.";refresh();return
	pending_action={"op":op,"args":args.duplicate()};message="Waiting for host confirmation…";refresh()
func receive(event:Dictionary)->void:
	match event.get("event"):
		"registered","authenticated":
			if not client.opt_in:client.enable_legion()
		"legion_start":
			pending_action={};retry_count=0;retry_timer=0
			policy=str(client.legion_state.policy);rounds=int(client.legion_state.rounds);players=int(client.legion_geometry.team_size)
			if not active:active=true;start_field(client.legion_geometry)
			else:message="Reconnected to your actual seat.";refresh()
		"legion_state","legion_end":
			if active:
				refresh()
				if diagnostic() and event.get("event")=="legion_end" and client.ranked_receipt.get("recorded",false):
					print("SS_NATIVE_LEGION_RANK_RECEIPT ",int(client.ranked_receipt.delta)," ",int(client.ranked_receipt.profile.rating)," ",int(client.legion_state.wave))
		"legion_ack":
			if active:
				if event.response.ok:
					match pending_action.get("op",""):
						"recruit":message="Host accepted your tower purchase."
						"send":
							message="Host accepted raid for rival %d. Arrives next wave."%(int(pending_action.args.gate)+1)
							report_raid_receipt(event.response.get("receipt",{}))
						"worker":message="Host confirmed worker. Lumber production increased."
						"king_upgrade":message="Host accepted shared King upgrade."
						_:message="Host accepted your action."
				else:message="Host rejected action: "+str(event.response.get("reason","unavailable"))
				pending_action={};refresh()
		"disconnected":
			if active and not client.legion_match_id.is_empty():message="Connection lost. Reconnecting to your seat…";retry_timer=.5;retry_count=0;refresh()
		"legion_support":
			if active and not event.resumable and client.legion_match_id.is_empty():message="The match is no longer resumable.";show_selection()
		"legion_ranked_status":present_ladder()
		"error":
			if active:message="Host: "+str(event.get("reason","unavailable"));refresh()
			elif is_instance_valid(status_label):status_label.text="Host: "+str(event.get("reason","unavailable"));return
	if not active:refresh_selection()
func _process(delta:float)->void:
	if client==null:return
	client.poll()
	if active and not client.connected and not client.legion_match_id.is_empty() and retry_count<5:
		retry_timer-=delta
		if retry_timer<=0:
			retry_timer=1.0;retry_count+=1;client.reconnect()
	if not active:refresh_selection()
func request_back()->void:
	if is_instance_valid(ranking_dialog) and ranking_dialog.visible:
		ranking_dialog.close()
		if diagnostic():
			print("SS_NATIVE_LEGION_MODAL_BACK LADDER");report_selection.call_deferred()
		return
	if close_intel():return
	if full_open and active:toggle_full();return
	if not active:back_requested.emit();return
	if arena.zoom_index>0:arena.set_zoom(0);return
	if picker!="":picker="";refresh();return
	if frame.finished:show_selection();return
	if is_instance_valid(leave_dialog):return
	leave_dialog=ConfirmationDialog.new();leave_dialog.dialog_text="Leave this private match? The host continues without you.";add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():leave_dialog.queue_free();leave_dialog=null;client.close();client.clear_legion();show_selection())
	leave_dialog.canceled.connect(func():leave_dialog.queue_free();leave_dialog=null)
	leave_dialog.popup_centered()

func report_selection()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if active or not is_instance_valid(login_button):return
	for k in mode_buttons:report_point("DRAFT_"+str(k).to_upper(),mode_buttons[k])
	for k in length_buttons:report_point("LENGTH_"+str(k),length_buttons[k])
	for k in team_buttons:report_point("TEAM_"+str(k),team_buttons[k])
	for pair in [["RANKED",ranked_button],["LADDER",ladder_button],["CONNECT",login_button],["REGISTER",register_button],["NAME",name_field],["ROOM",code_field],["JOIN",join_button],["LEAVE",leave_button]]:report_point(pair[0],pair[1])
	print("SS_NATIVE_LEGION_NETWORK_STATUS ",str(client.connected)," ",str(client.authenticated)," ",str(client.enabled)," ",str(not client.queued.is_empty()))
	print("SS_NATIVE_LEGION_RANK_QUEUE ",str(client.ranked_enabled)," ",str(ranked_choice)," ",str(client.queued.get("ranked",false))," ",players," ",policy," ",rounds)

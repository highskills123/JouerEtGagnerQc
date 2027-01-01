class_name SiegeRankedLobby
extends Control
signal exit_requested
signal practice_requested
signal moonbridge_practice_requested
signal thunderforge_practice_requested
signal clockwork_practice_requested
const TEAM_PRACTICE=preload("res://pvp/ranked_team_practice.gd")
const PRACTICE_PREVIEW=preload("res://pvp/practice_map_preview.gd")
const ARENA_CAMERA=preload("res://pvp/ranked_camera.gd")
const TEAM_PRACTICE_RECORD=preload("res://pvp/team_practice_record.gd")
var practice_record:RefCounted
var practice_record_labels:Dictionary={}
var practice_result_members:Dictionary={}
var practice_backup_open:bool=false
var practice_backup_button:Button
var practice_backup_text:TextEdit
var practice_backup_notice:Label
var practice_backup_copy:Button
var practice_backup_restore:Button
var practice_restore_dialog:SiegeConfirmDialog
var team_practice:RefCounted
var team_practice_frame:Dictionary={}
var team_practice_accumulator:float=0.0
var team_practice_sound_id:int=0
var team_practice_sound_seat:int=0
var team_practice_suspended:bool=false
var team_practice_last_draw_tick:int=0
var team_practice_draws:int=0
var team_practice_result_open:bool=false
var practice_picker_open:bool=false
var practice_spectator_seat:int=-1
var practice_spectator_projectile:bool=false
var online_watch_reported:int=-1
var online_watch_projectile:bool=false
var online_watch_button_reported:bool=false
var online_watch_badge:PanelContainer
var online_watch_badge_text:Label
var online_watch_badge_seat:int=-1
var practice_watch_reported:bool=false
var practice_picker_size:int=2
var practice_bot_level:String="standard"
var practice_level_button:Button
var practice_map_buttons:Dictionary={}
var practice_two_button:Button
var practice_four_button:Button
var catalog:Dictionary={}
var client:SiegeRankedClient
var audio_bus:Node
var server_port:int=9080
var visual_quality:String="cinematic"
var identity_path:String="user://pvp-dev-identity-v2.json"
var layout:VBoxContainer
var status_label:Label
var profile_label:Label
var profile_card:PanelContainer
var rank_badge:TextureRect
var rank_badge_tier:String=""
var rank_badge_cache:Dictionary={}
const TIER_CRESTS:Array[String]=["BRONZE","SILVER","GOLD","PLATINUM","DIAMOND","MASTER"]
const TIER_ART=preload("res://assets/pvp-rank-crests.svg")
var rank_summary:Label
var rank_progress:ProgressBar
var result_panel:PanelContainer
var result_title:Label
var result_detail:Label
var result_score_row:HBoxContainer
var result_score_values:Dictionary={}
var result_copy_button:Button
var result_replay_button:Button
var result_promotion_label:Label
var result_time_label:Label
var ladder_scroll:ScrollContainer
var name_field:LineEdit
var connect_button:Button
var secure_toggle:Button
var secure_endpoint:LineEdit
var invite_field:LineEdit
var network_notice:Label
var lobby_art:TextureRect
var secure_mode:bool=false
var register_button:Button
var queue_button:Button
var mixed_queue_button:Button
var clockwork_queue_button:Button
var queue_row:HBoxContainer
var cancel_queue_button:Button
var ladder_button:Button
var history_button:Button
var history_open:bool=false
var friend_button:Button
var team_button:Button
var team_screen:bool=false
var team_battle:bool=false
var team_size_choice:int=2
var team_mixed_choice:bool=false
var team_history_open:bool=false
var team_history_button:Button
var party_open:bool=false
var party_button:Button
var party_status:Label
var party_members:VBoxContainer
var party_create_row:HBoxContainer
var party_code_field:LineEdit
var party_join_button:Button
var party_copy_button:Button
var party_queue_button:Button
var party_cancel_button:Button
var party_leave_button:Button
var party_mix_button:Button
var party_reconnect_button:Button
var party_reconnecting:bool=false
var team_mixed_button:Button
var team_two_button:Button
var team_four_button:Button
var team_cancel_button:Button
var team_aid_button:Button
var team_aid_menu:PopupMenu
var reported_aid_ready_wave:int=-1
var team_details_button:Button
var team_details:Control
var team_detail_clock:Label
var team_ping_status:Label
var team_detail_close:Button
var team_detail_values:Dictionary={}
var team_status:Label
var team_art:TextureRect
var party_art:TextureRect
var team_rows:VBoxContainer
var team_scroll:ScrollContainer
var practice_button:Button
var moonbridge_practice_button:Button
var thunderforge_practice_button:Button
var clockwork_practice_button:Button
var practice_row:GridContainer
var friend_panel:VBoxContainer
var friend_code_field:LineEdit
var friend_invite_label:Label
var friend_create:Button
var friend_moonbridge:Button
var friend_thunderforge:Button
var friend_clockwork:Button
var friend_create_row:GridContainer
var friend_join:Button
var friend_cancel:Button
var friend_copy:Button
var friend_open:bool=false
var ladder_rows:VBoxContainer
var arena:SiegeRankedArena
var arena_camera:Control
var arena_zoom_button:Button
var practice_formation_badge:Label
var team_ping_panel:PanelContainer
var team_ping_banner:Label
var team_ping_buttons:Dictionary={}
var reported_ping_text:String=""
const TEAM_PING_LABELS:Dictionary={"gate_a":"GATE A","gate_b":"GATE B","need_aid":"NEED AID","nice_defense":"NICE DEFENSE"}
var resource_values:Dictionary={}
var resource_cards:Dictionary={}
var opponent_summary:Label
var rival_rank_row:HBoxContainer
var rival_rank_crest:TextureRect
var rival_rank_text:Label
var time_summary:Label
var wave_forecast:Label
var action_summary:Label
var ready_button:Button
var upgrade_button:Button
var sell_button:Button
var priority_button:Button
var move_button:Button
var spell_button:Button
var roster:Dictionary={}
var selected_kind:String="spirit"
var selected_cell:Vector2i=Vector2i(-1,-1)
var mode:String="build"
var in_match:bool=false
var result_presentation_active:bool=false
var leave_dialog:SiegeConfirmDialog
var last_result:Dictionary={}
var reconnect_after:float=0.0
var reconnect_attempts:int=0
var reported_towers:Dictionary={}
var reported_projectile:bool=false
var reported_effect:bool=false
var reported_phase:String=""
var reported_priority:Dictionary={}
var reported_level:Dictionary={}
var reported_boss_hud:Dictionary={}
var reported_rival_rank:bool=false
func report_touch(target:String,control:Control,local:Vector2=Vector2(-1,-1))->void:
	if not OS.is_debug_build() or not OS.has_feature("android"):return
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(.3).timeout
	if not is_instance_valid(control) or not control.is_inside_tree() or not control.is_visible_in_tree():return
	if target=="PVP_ONLINE_WATCH" and (not control is Button or control.disabled):return
	var pos:=control.size*.5 if local.x<0 else local
	var screen:Vector2=control.get_screen_transform()*pos
	print("SS_NATIVE_TOUCH ",target," ",roundi(screen.x)," ",roundi(screen.y))
func report_login_form()->void:
	if not OS.is_debug_build() or not OS.has_feature("android"):return
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(.4).timeout
	if not is_instance_valid(name_field) or not name_field.is_visible_in_tree() or client.authenticated:return
	var target:Button=register_button if client.connected else connect_button
	if not is_instance_valid(target) or not target.is_visible_in_tree() or target.disabled:return
	var point:Vector2=target.get_screen_transform()*(target.size*.5)
	print("SS_NATIVE_PVP_LOGIN_FORM ","connected" if client.connected else "disconnected"," ",name_field.text.strip_edges().length()," ",roundi(point.x)," ",roundi(point.y))
func report_lobby_targets()->void:
	if not is_instance_valid(connect_button):return
	report_touch.call_deferred("PVP_TEAM_PRACTICE_2",practice_two_button);report_touch.call_deferred("PVP_TEAM_PRACTICE_4",practice_four_button)
	for pair in [["PVP_CONNECT",connect_button],["PVP_NAME",name_field],["PVP_REGISTER",register_button],["PVP_QUEUE",queue_button],["PVP_QUEUE_MIXED",mixed_queue_button],["PVP_QUEUE_CLOCKWORK",clockwork_queue_button],["PVP_CANCEL_QUEUE",cancel_queue_button],["PVP_LADDER",ladder_button],["PVP_HISTORY",history_button],["PVP_PRACTICE",practice_button],["PVP_MOONBRIDGE_PRACTICE",moonbridge_practice_button],["PVP_THUNDERFORGE_PRACTICE",thunderforge_practice_button],["PVP_CLOCKWORK_PRACTICE",clockwork_practice_button],["PVP_FRIEND",friend_button],["PVP_TEAM",team_button],["PVP_FRIEND_CODE",friend_code_field],["PVP_FRIEND_JOIN",friend_join],["PVP_FRIEND_CREATE",friend_create],["PVP_FRIEND_MOONBRIDGE",friend_moonbridge],["PVP_FRIEND_THUNDERFORGE",friend_thunderforge],["PVP_FRIEND_CLOCKWORK",friend_clockwork],["PVP_FRIEND_CANCEL",friend_cancel]]:
		report_touch.call_deferred(pair[0],pair[1])
func setup(data:Dictionary,port:int=9080,path:String="user://pvp-dev-identity-v2.json")->void:
	catalog=data;server_port=port;identity_path=path
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	client=SiegeRankedClient.new(identity_path)
	practice_record=TEAM_PRACTICE_RECORD.new()
	client.event_received.connect(on_event)
	show_lobby()
func _process(delta:float)->void:
	client.poll()
	if team_practice!=null:
		if in_match and not is_instance_valid(leave_dialog):advance_team_practice(delta)
		return
	if result_presentation_active:return
	if (in_match or (party_open and party_reconnecting)) and not client.connected and reconnect_attempts<6:
		reconnect_after-=delta
		if reconnect_after<=0 and (client.ws==null or client.ws.get_ready_state()==WebSocketPeer.STATE_CLOSED):
			reconnect_attempts+=1;reconnect_after=2.0
			client.reconnect()
			if party_open:refresh_party_lobby()
func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_PAUSED and is_instance_valid(arena):arena.cancel_camera_gesture()
	if team_practice==null:return
	if what==NOTIFICATION_APPLICATION_PAUSED:
		team_practice_suspended=true;team_practice_accumulator=0.0
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_LOCAL_TEAM_PAUSED ",team_practice.game.tick)
	elif what==NOTIFICATION_APPLICATION_RESUMED:
		team_practice_suspended=false;team_practice_accumulator=0.0
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_LOCAL_TEAM_RESUMED ",team_practice.game.tick)
func _exit_tree()->void:
	if client:client.close()
func label(text:String,pixels:int=24)->Label:
	var node:=Label.new();node.text=text
	node.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	node.add_theme_font_size_override("font_size",pixels)
	node.add_theme_color_override("font_color",Color("#f9e5ca"))
	return node
func button(parent:Control,text:String,callback:Callable)->Button:
	var b:=Button.new();b.text=text;b.custom_minimum_size.y=64
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",20)
	b.pressed.connect(callback);parent.add_child(b);return b
func premium_button_frame(tint:Color)->StyleBoxTexture:
	var frame:=StyleBoxTexture.new()
	frame.texture=preload("res://assets/battle-frame-ornate.webp")
	frame.texture_margin_left=28;frame.texture_margin_right=28
	frame.texture_margin_top=18;frame.texture_margin_bottom=18
	frame.content_margin_left=10;frame.content_margin_right=10
	frame.content_margin_top=4;frame.content_margin_bottom=4
	frame.modulate_color=tint
	return frame
func style_ranked_primary(b:Button)->void:
	b.add_theme_stylebox_override("normal",premium_button_frame(Color(1.35,1.14,.84)))
	b.add_theme_stylebox_override("hover",premium_button_frame(Color(1.54,1.33,.95)))
	b.add_theme_stylebox_override("pressed",premium_button_frame(Color(1.7,1.42,.87)))
	b.add_theme_stylebox_override("disabled",premium_button_frame(Color(.56,.58,.65)))
	b.add_theme_color_override("font_color",Color("#ffe6b0"))
	b.add_theme_font_size_override("font_size",25)
func role_tint(kind:String)->Color:
	match str(catalog.get("roles",{}).get(kind,"damage")):
		"control":return Color("#80d9ef")
		"support":return Color("#9de9b5")
		_:return Color("#f0a466")
func roster_frame(kind:String,state:String)->StyleBoxFlat:
	var hue:=role_tint(kind)
	var frame:=StyleBoxFlat.new()
	frame.bg_color=Color("#1c1b2a").lerp(hue,.12)
	frame.border_color=hue.darkened(.35)
	frame.set_border_width_all(2);frame.border_width_top=4;frame.set_corner_radius_all(7)
	frame.content_margin_left=5;frame.content_margin_right=5
	frame.content_margin_top=3;frame.content_margin_bottom=3
	if state=="pressed":frame.border_color=Color("#ffe09a");frame.bg_color=Color("#463144")
	elif state=="hover":frame.border_color=hue.lightened(.15)
	elif state=="disabled":frame.border_color=hue.darkened(.62);frame.bg_color=Color("#171522")
	return frame
func style_ranked_action(b:Button)->void:
	b.add_theme_stylebox_override("normal",premium_button_frame(Color.WHITE))
	b.add_theme_stylebox_override("hover",premium_button_frame(Color(1.13,1.08,1.0)))
	b.add_theme_stylebox_override("pressed",premium_button_frame(Color(1.28,1.16,.87)))
	b.add_theme_stylebox_override("disabled",premium_button_frame(Color(.56,.58,.65)))
func new_layout()->void:
	team_details=null;team_detail_values.clear();practice_formation_badge=null;team_ping_panel=null;team_ping_banner=null;team_ping_status=null;online_watch_badge=null;online_watch_badge_text=null;online_watch_badge_seat=-1;team_ping_buttons.clear();reported_ping_text=""
	for node in get_children():remove_child(node);node.queue_free()
	layout=VBoxContainer.new();layout.add_theme_constant_override("separation",8)
	add_child(layout);layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func heading(title:String,formation:int=0)->void:
	var head:=HBoxContainer.new();layout.add_child(head)
	var back:=button(head,"‹ BACK",request_leave);back.custom_minimum_size=Vector2(105,56);back.size_flags_horizontal=0
	var name:=label(title,28 if formation>0 else 34);name.size_flags_horizontal=Control.SIZE_EXPAND_FILL;head.add_child(name)
	if formation>0:
		var badge:=PanelContainer.new();badge.custom_minimum_size=Vector2(108,52);head.add_child(badge)
		badge.add_theme_stylebox_override("panel",premium_button_frame(Color(.86,.83,.7)))
		practice_formation_badge=label("FORMATION\n%d / 4"%formation,14)
		practice_formation_badge.name="LiveFormationBadge"
		practice_formation_badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		practice_formation_badge.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		practice_formation_badge.add_theme_color_override("font_color",Color("#ffdf9c"))
		badge.add_child(practice_formation_badge)
func rank_crest(tier:String)->Texture2D:
	var index:=TIER_CRESTS.find(tier)
	if index<0:return null
	if not rank_badge_cache.has(tier):
		var art:=AtlasTexture.new();art.atlas=TIER_ART;art.region=Rect2(index*256,0,256,256);art.filter_clip=true
		rank_badge_cache[tier]=art
	return rank_badge_cache[tier]
func update_rank_crest(tier:String)->void:
	if tier==rank_badge_tier and rank_badge.texture!=null:return
	rank_badge_tier=tier;rank_badge.texture=rank_crest(tier)
	rank_badge.visible=rank_badge.texture!=null
func outcome_banner()->Texture2D:
	# Load the original victory illustration only for a real recorded win.
	# Ranked and friend victories share the same fixed Akira identity.
	if last_result.get("outcome")=="VICTORY" and not last_result.get("scores",{}).is_empty():
		return load("res://assets/pvp-victory-painted.webp")
	return preload("res://assets/ranked-rivals-banner.webp")
func show_lobby()->void:
	online_watch_reported=-1;online_watch_projectile=false;team_practice=null;team_practice_frame={};team_practice_result_open=false;team_practice_suspended=false;practice_picker_open=false;practice_backup_open=false;practice_spectator_seat=-1;practice_map_buttons.clear();practice_record_labels.clear()
	in_match=false;team_screen=false;team_battle=false;party_open=false;result_presentation_active=false;friend_open=false;history_open=false;new_layout();heading("PVP ARENA")
	lobby_art=TextureRect.new();lobby_art.texture=load("res://assets/pvp-team-banner.webp") if last_result.is_empty() else outcome_banner()
	lobby_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;lobby_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	lobby_art.custom_minimum_size.y=165 if not last_result.is_empty() else 210;layout.add_child(lobby_art)
	layout.add_child(label("ARENA • 1v1 / 2v2 / 4v4",27))
	network_notice=label("LOCAL DEVELOPMENT SERVER — NOT PUBLIC ONLINE\nIdentical hero, resources and guardians. No paid advantages.",20);layout.add_child(network_notice)
	status_label=label(client.status,21);layout.add_child(status_label)
	profile_card=PanelContainer.new()
	var profile_frame:=StyleBoxFlat.new();profile_frame.bg_color=Color("#191426");profile_frame.border_color=Color("#684e69");profile_frame.set_border_width_all(2);profile_frame.set_corner_radius_all(9)
	profile_frame.content_margin_left=8;profile_frame.content_margin_right=8;profile_frame.content_margin_top=3;profile_frame.content_margin_bottom=3
	profile_card.add_theme_stylebox_override("panel",profile_frame);layout.add_child(profile_card)
	var profile_row:=HBoxContainer.new();profile_row.add_theme_constant_override("separation",9);profile_card.add_child(profile_row)
	rank_badge=TextureRect.new();rank_badge.custom_minimum_size=Vector2(78,78);rank_badge.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;rank_badge.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;profile_row.add_child(rank_badge)
	rank_badge_tier=""
	var profile_text:=VBoxContainer.new();profile_text.size_flags_horizontal=Control.SIZE_EXPAND_FILL;profile_text.add_theme_constant_override("separation",4);profile_row.add_child(profile_text)
	profile_label=label("",21);profile_text.add_child(profile_label)
	rank_summary=label("",18);profile_text.add_child(rank_summary)
	rank_progress=ProgressBar.new();rank_progress.show_percentage=false;rank_progress.custom_minimum_size.y=14
	rank_progress.min_value=0;rank_progress.max_value=1;rank_progress.step=0.0
	var rank_bg:=StyleBoxFlat.new();rank_bg.bg_color=Color("#191222");rank_bg.set_corner_radius_all(6)
	rank_progress.add_theme_stylebox_override("background",rank_bg)
	profile_text.add_child(rank_progress)
	create_result_card()
	secure_toggle=button(layout,"SERVER: LOCAL TEST",func():
		secure_mode=not secure_mode;refresh_lobby())
	secure_toggle.custom_minimum_size.y=54
	secure_endpoint=LineEdit.new();secure_endpoint.placeholder_text="wss://your-beta-domain/pvp";secure_endpoint.max_length=180
	secure_endpoint.custom_minimum_size.y=58;layout.add_child(secure_endpoint)
	if client.endpoint_secure:secure_endpoint.text=client.endpoint;secure_mode=true
	connect_button=button(layout,"CONNECT LOCAL TEST SERVER",func():
		if secure_mode:client.connect_secure(secure_endpoint.text.strip_edges())
		else:client.connect_local(server_port)
		refresh_lobby())
	name_field=LineEdit.new();name_field.placeholder_text="Test player name (3–20 letters/numbers)";name_field.max_length=20
	name_field.custom_minimum_size.y=58;layout.add_child(name_field)
	name_field.text_submitted.connect(func(_value):name_field.release_focus();DisplayServer.virtual_keyboard_hide();report_lobby_targets();report_login_form.call_deferred())
	invite_field=LineEdit.new();invite_field.placeholder_text="Private beta invitation";invite_field.secret=true;invite_field.max_length=128
	invite_field.custom_minimum_size.y=58;layout.add_child(invite_field)
	register_button=button(layout,"CREATE TEST PLAYER",func():
		client.register_player(name_field.text.strip_edges(),invite_field.text);refresh_lobby())
	queue_row=HBoxContainer.new();queue_row.add_theme_constant_override("separation",8);layout.add_child(queue_row)
	queue_button=button(queue_row,"FIND 1 vs 1 DUEL",func():client.request_queue())
	mixed_queue_button=button(queue_row,"RANKED MIXED",func():client.request_queue_mixed(client.ranked_forge_available))
	mixed_queue_button.tooltip_text="Moonbridge and Sakura alternate when both rivals choose Mixed. Otherwise Sakura. Same seasonal rating."
	style_ranked_primary(queue_button);style_ranked_action(mixed_queue_button)
	mixed_queue_button.add_theme_font_size_override("font_size",21)
	clockwork_queue_button=button(queue_row,"MIXED • 4 ARENAS",func():client.request_queue_mixed(true,true))
	clockwork_queue_button.tooltip_text="Clockwork, Thunderforge, Moonbridge and Sakura rotate when both rivals opt in; compatible fallback otherwise. Same seasonal rating."
	clockwork_queue_button.add_theme_font_size_override("font_size",18);style_ranked_action(clockwork_queue_button)
	practice_row=GridContainer.new();practice_row.columns=2;practice_row.add_theme_constant_override("h_separation",8);practice_row.add_theme_constant_override("v_separation",4);layout.add_child(practice_row)
	practice_button=button(practice_row,"SAKURA\nPRACTICE • NO RP",func():practice_requested.emit())
	moonbridge_practice_button=button(practice_row,"MOONBRIDGE\nPRACTICE • NO RP",func():moonbridge_practice_requested.emit())
	thunderforge_practice_button=button(practice_row,"THUNDERFORGE\nBOSS • NO RP",func():thunderforge_practice_requested.emit())
	clockwork_practice_button=button(practice_row,"CLOCKWORK\nBOSS • NO RP",func():clockwork_practice_requested.emit())
	practice_two_button=button(practice_row,"2v2 • AI TEAM\nPRACTICE • NO RP",func():show_practice_picker(2))
	practice_four_button=button(practice_row,"4v4 • AI TEAM\nPRACTICE • NO RP",func():show_practice_picker(4))
	for b in [practice_button,moonbridge_practice_button,thunderforge_practice_button,clockwork_practice_button,practice_two_button,practice_four_button]:
		b.custom_minimum_size.y=48;b.add_theme_font_size_override("font_size",16)
		style_ranked_action(b)
	# First thing a disconnected player sees after the arena artwork is
	# playable team practice, not connection or account configuration.
	practice_row.move_child(practice_two_button,0);practice_row.move_child(practice_four_button,1)
	for b in [practice_two_button,practice_four_button]:
		b.custom_minimum_size.y=60;style_ranked_primary(b);b.add_theme_font_size_override("font_size",18)
	layout.move_child(practice_row,3)
	cancel_queue_button=button(layout,"CANCEL SEARCH",func():client.leave_queue())
	var social_row:=HBoxContainer.new();layout.add_child(social_row)
	friend_button=button(social_row,"PLAY WITH A FRIEND",func():
		friend_open=not friend_open
		if friend_open and history_open:open_ladder()
		if not friend_open and not client.room_code.is_empty():client.leave_room()
		refresh_lobby();report_lobby_targets())
	team_button=button(social_row,"TEAM ARENA",func():
		show_team_lobby();client.enable_teams())
	team_button.custom_minimum_size.y=64;style_ranked_action(team_button)
	friend_panel=VBoxContainer.new();friend_panel.add_theme_constant_override("separation",8);layout.add_child(friend_panel)
	friend_panel.add_child(label("FRIEND DUEL • UNRANKED",23))
	friend_panel.add_child(label("Both players get the same arena and kit. No ranking points.",18))
	friend_invite_label=label("",20);friend_panel.add_child(friend_invite_label)
	friend_create_row=GridContainer.new();friend_create_row.columns=2;friend_create_row.add_theme_constant_override("h_separation",8);friend_create_row.add_theme_constant_override("v_separation",4);friend_panel.add_child(friend_create_row)
	friend_create=button(friend_create_row,"CREATE SAKURA",func():client.create_room())
	friend_moonbridge=button(friend_create_row,"CREATE MOONBRIDGE",func():client.create_room(SiegeRankedDuel.MOONBRIDGE_RULESET))
	friend_thunderforge=button(friend_create_row,"CREATE THUNDERFORGE",func():client.create_room(SiegeRankedDuel.THUNDERFORGE_RULESET))
	friend_clockwork=button(friend_create_row,"CREATE CLOCKWORK",func():client.create_room(SiegeRankedDuel.CLOCKWORK_RULESET))
	for b in [friend_create,friend_moonbridge,friend_thunderforge,friend_clockwork]:
		b.add_theme_font_size_override("font_size",16);b.custom_minimum_size.y=48;style_ranked_action(b)
	friend_code_field=LineEdit.new();friend_code_field.placeholder_text="12-character room code";friend_code_field.max_length=12;friend_code_field.custom_minimum_size.y=58;friend_panel.add_child(friend_code_field)
	friend_code_field.text_submitted.connect(func(_value):friend_code_field.release_focus();DisplayServer.virtual_keyboard_hide())
	var friend_actions:=HBoxContainer.new();friend_panel.add_child(friend_actions)
	friend_join=button(friend_actions,"JOIN ROOM",func():
		friend_code_field.release_focus();DisplayServer.virtual_keyboard_hide();client.join_room(friend_code_field.text))
	friend_copy=button(friend_actions,"COPY CODE",func():
		if not client.room_code.is_empty():DisplayServer.clipboard_set(client.room_code))
	friend_cancel=button(friend_actions,"CANCEL ROOM",func():client.leave_room())
	var ranks_tabs:=HBoxContainer.new();layout.add_child(ranks_tabs)
	ladder_button=button(ranks_tabs,"SEASON LADDER",open_ladder)
	history_button=button(ranks_tabs,"MY MATCHES",open_history)
	ladder_scroll=ScrollContainer.new();ladder_scroll.custom_minimum_size.y=170;ladder_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	layout.add_child(ladder_scroll)
	ladder_rows=VBoxContainer.new();ladder_rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL;ladder_scroll.add_child(ladder_rows)
	ladder_rows.add_child(label("Open season ladder standings." if client.authenticated else "Connect to see real ladder standings.",20))
	refresh_lobby();report_lobby_targets()
	if OS.is_debug_build() and OS.has_feature("android") and last_result.get("outcome")=="VICTORY":report_victory_banner.call_deferred()
func report_victory_banner()->void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(lobby_art) or not lobby_art.is_visible_in_tree() or lobby_art.texture==null:return
	if lobby_art.texture.resource_path.ends_with("pvp-victory-painted.webp"):
		print("SS_NATIVE_PVP_VICTORY_BANNER_VISIBLE ",lobby_art.texture.get_width()," ",lobby_art.texture.get_height())
func create_result_card()->void:
	result_panel=PanelContainer.new();layout.add_child(result_panel)
	var panel_style:=StyleBoxFlat.new()
	var outcome:=str(last_result.get("outcome",""))
	var color:=Color("#f8d38f") if outcome=="VICTORY" else Color("#e8a3bd") if outcome=="DEFEAT" else Color("#bcd6f3")
	panel_style.bg_color=Color("#24192e") if outcome=="VICTORY" else Color("#21192b")
	panel_style.border_color=color;panel_style.set_border_width_all(2);panel_style.set_corner_radius_all(10)
	panel_style.content_margin_top=7;panel_style.content_margin_bottom=7
	result_panel.add_theme_stylebox_override("panel",panel_style)
	var lines:=VBoxContainer.new();lines.add_theme_constant_override("separation",2);result_panel.add_child(lines)
	result_title=label(outcome+(" • PERFECT DEFENSE" if last_result.get("perfect_defense",false)==true else ""),27);result_title.add_theme_color_override("font_color",color);lines.add_child(result_title)
	result_detail=label(str(last_result.get("detail","")),19);lines.add_child(result_detail)
	result_score_values.clear();result_score_row=null
	var scores:Dictionary=last_result.get("scores",{})
	if not scores.is_empty():
		result_score_row=HBoxContainer.new();result_score_row.add_theme_constant_override("separation",5);lines.add_child(result_score_row)
		for spec in [["WAVES",preload("res://assets/hud-wave.svg"),Color("#bcd6f3")],["SHRINE",preload("res://assets/hud-shrine.svg"),Color("#9de9b5")],["KOs",preload("res://assets/hud-ko.svg"),Color("#f19fa7")]]:
			var index:=result_score_values.size()
			add_result_score(spec[0],spec[1],spec[2],int(scores.own[index]),int(scores.rival[index]))
		if OS.is_debug_build() and OS.has_feature("android"):report_result_scores.call_deferred(scores)
	result_time_label=null
	var times:Dictionary=last_result.get("combat_time",{})
	if not times.is_empty():
		result_time_label=label("ACTIVE COMBAT • YOU %.1fs / RIVAL %.1fs"%[float(times.own)/SiegeRankedDuel.TICK_RATE,float(times.rival)/SiegeRankedDuel.TICK_RATE],16)
		result_time_label.add_theme_color_override("font_color",Color("#d0c4e6"));lines.add_child(result_time_label)
		result_time_label.tooltip_text="Active combat only; placement time, queue and reconnection excluded."
		if OS.is_debug_build() and OS.has_feature("android"):report_result_time.call_deferred(times)
	result_promotion_label=null
	var rank_change:Dictionary=last_result.get("rank_change",{})
	if not rank_change.is_empty():
		var rank_row:=HBoxContainer.new();rank_row.alignment=BoxContainer.ALIGNMENT_CENTER;rank_row.add_theme_constant_override("separation",10);lines.add_child(rank_row)
		var crest:=TextureRect.new();crest.texture=rank_crest(str(rank_change.to));crest.custom_minimum_size=Vector2(54,54);crest.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;crest.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;rank_row.add_child(crest)
		result_promotion_label=label(("PROMOTION • " if rank_change.promoted else "NEW RANK • ")+str(rank_change.to),23)
		result_promotion_label.autowrap_mode=TextServer.AUTOWRAP_OFF
		result_promotion_label.add_theme_color_override("font_color",Color("#ffe3a2") if rank_change.promoted else Color("#d7c5e0"));rank_row.add_child(result_promotion_label)
	result_copy_button=null;result_replay_button=null
	var share_text:=str(last_result.get("share_text",""))
	var replay_pool:=int(last_result.get("pool",0))
	var replay_available:bool=bool(last_result.get("ranked",false)) and replay_pool in [1,2,3,4] and not scores.is_empty() and last_result.get("endpoint","")==client.endpoint
	var result_actions:=HBoxContainer.new();result_actions.add_theme_constant_override("separation",6)
	if replay_available or not share_text.is_empty():lines.add_child(result_actions)
	else:result_actions.free()
	if replay_available:
		var caption:="PLAY AGAIN • SAKURA" if replay_pool==1 else "PLAY AGAIN • %d ARENAS"%replay_pool
		result_replay_button=button(result_actions,caption,func():client.repeat_ranked(replay_pool))
		result_replay_button.custom_minimum_size.y=42;style_ranked_primary(result_replay_button)
		result_replay_button.add_theme_font_size_override("font_size",16)
		result_replay_button.tooltip_text="Start a new ranked search with the same chosen pool, not an automatic rematch."
		report_touch.call_deferred("PVP_PLAY_AGAIN",result_replay_button)
	if not share_text.is_empty():
		result_copy_button=button(result_actions,"COPY MATCH RESULT",func():
			DisplayServer.clipboard_set(share_text)
			result_copy_button.text="COPIED ✓"
			if OS.is_debug_build() and OS.has_feature("android") and DisplayServer.clipboard_get()==share_text:print("SS_NATIVE_PVP_COPIED_RESULT"))
		result_copy_button.custom_minimum_size.y=42
		result_copy_button.add_theme_font_size_override("font_size",16)
		style_ranked_action(result_copy_button)
		result_copy_button.tooltip_text="Copy only your actual match score and result. Share it yourself."
		report_touch.call_deferred("PVP_COPY_RESULT",result_copy_button)
	result_panel.visible=not last_result.is_empty()
func add_result_score(key:String,art:Texture2D,hue:Color,own:int,rival:int)->void:
	var card:=PanelContainer.new();card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var frame:=StyleBoxFlat.new();frame.bg_color=Color("#1a1527").lerp(hue,.07);frame.border_color=hue.darkened(.45);frame.set_border_width_all(1);frame.set_corner_radius_all(6);frame.content_margin_left=4;frame.content_margin_right=4;frame.content_margin_top=2;frame.content_margin_bottom=2
	card.add_theme_stylebox_override("panel",frame);result_score_row.add_child(card)
	var row:=HBoxContainer.new();row.alignment=BoxContainer.ALIGNMENT_CENTER;row.add_theme_constant_override("separation",3);card.add_child(row)
	var icon:=TextureRect.new();icon.texture=art;icon.custom_minimum_size=Vector2(23,23);icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;row.add_child(icon)
	var lines:=VBoxContainer.new();lines.add_theme_constant_override("separation",-2);row.add_child(lines)
	var title:=label(key,13);title.autowrap_mode=TextServer.AUTOWRAP_OFF;title.add_theme_color_override("font_color",hue);lines.add_child(title)
	var value:=label("%d – %d"%[own,rival],19);value.autowrap_mode=TextServer.AUTOWRAP_OFF;lines.add_child(value);result_score_values[key]=value
	card.tooltip_text="Your score: %d • Rival: %d"%[own,rival]
func report_result_scores(scores:Dictionary)->void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(result_score_row) or not result_score_row.is_visible_in_tree() or result_score_values.size()!=3:return
	if not Rect2(Vector2.ZERO,get_viewport_rect().size).encloses(result_score_row.get_global_rect()):return
	for i in range(3):
		var key:String=["WAVES","SHRINE","KOs"][i]
		if result_score_values[key].text!="%d – %d"%[int(scores.own[i]),int(scores.rival[i])]:return
	print("SS_NATIVE_PVP_RESULT_SCORE_VISIBLE ",int(scores.own[0])," ",int(scores.rival[0])," ",int(scores.own[1])," ",int(scores.rival[1])," ",int(scores.own[2])," ",int(scores.rival[2]))
func report_result_time(times:Dictionary)->void:
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(result_time_label) and result_time_label.is_visible_in_tree() and Rect2(Vector2.ZERO,get_viewport_rect().size).encloses(result_time_label.get_global_rect()):
		print("SS_NATIVE_PVP_RESULT_TIME_VISIBLE ",int(times.own)," ",int(times.rival))
func refresh_lobby()->void:
	if in_match or not is_instance_valid(status_label):return
	status_label.text=client.status+(" • MIXED ARENAS"+(" (UP TO 4)" if client.clockwork_requested else (" (UP TO 3)" if client.forge_requested else "")) if client.mixed_requested and client.status=="Searching for opponent" else "")
	status_label.tooltip_text=""
	if client.status=="Searching for opponent" and not client.queue_info.is_empty():
		var seconds:=int(client.queue_info.wait_seconds)
		status_label.text+="\n%ds • YOUR WINDOW ±%d RP"%[seconds,int(client.queue_info.own_radius)]
		status_label.tooltip_text="Server-confirmed waited time and your current rating window. A longer-waiting rival may have a wider compatible window; closest eligible rival is selected."
	connect_button.disabled=client.connected or client.status.begins_with("Connecting")
	connect_button.visible=not client.authenticated
	secure_toggle.visible=not client.authenticated
	secure_toggle.disabled=connect_button.disabled
	secure_toggle.text="SERVER: PRIVATE BETA" if secure_mode else "SERVER: LOCAL TEST"
	secure_endpoint.visible=secure_mode and not client.authenticated
	secure_endpoint.editable=not connect_button.disabled
	lobby_art.visible=not secure_mode
	network_notice.text=("PRIVATE BETA • Requires your server address and invite.\nNo public server activated." if secure_mode else "ONLINE TEST SERVER • Not yet public\nFair kits and resources. Offline practice needs no account.")
	connect_button.text="CONNECT SECURE BETA" if secure_mode else "CONNECT LOCAL TEST SERVER"
	invite_field.visible=secure_mode and not client.authenticated
	register_button.text="CREATE BETA PLAYER" if secure_mode else "CREATE TEST PLAYER"
	name_field.visible=not client.authenticated;register_button.visible=not client.authenticated
	register_button.disabled=not client.connected
	var waiting:=client.status=="Searching for opponent"
	var hosting:=not client.room_code.is_empty()
	friend_button.visible=client.authenticated
	friend_button.disabled=waiting
	team_button.visible=client.authenticated and client.team_advertised and not friend_open
	team_button.disabled=waiting or hosting
	friend_button.text="BACK TO RANKED" if friend_open else "PLAY WITH A FRIEND"
	friend_panel.visible=client.authenticated and friend_open
	# Only one matchmaking workflow is visible/active at a time.
	queue_row.visible=not friend_open
	queue_button.visible=not friend_open
	queue_button.disabled=not client.authenticated or waiting or hosting
	queue_button.text="RANKED SAKURA" if client.ranked_mixed_available else "FIND 1 vs 1 DUEL"
	mixed_queue_button.visible=not friend_open and client.authenticated and client.ranked_mixed_available
	mixed_queue_button.disabled=waiting or hosting
	clockwork_queue_button.visible=not friend_open and client.authenticated and client.ranked_mixed_available and client.ranked_forge_available and client.ranked_clockwork_available
	clockwork_queue_button.disabled=waiting or hosting
	mixed_queue_button.add_theme_font_size_override("font_size",18 if clockwork_queue_button.visible else 21)
	mixed_queue_button.text="MIXED • 3 ARENAS" if client.ranked_forge_available else "RANKED MIXED"
	mixed_queue_button.tooltip_text="Thunderforge, Moonbridge and Sakura rotate when both rivals opt in. Otherwise compatible two-map or Sakura fallback. Same seasonal rating." if client.ranked_forge_available else "Moonbridge and Sakura alternate when both rivals choose Mixed. Otherwise Sakura. Same seasonal rating."
	practice_row.visible=not friend_open
	var practice_target:=3
	if client.authenticated:
		# Keep the account form stationary while the connection opens.
		var queue_index:=queue_row.get_index()
		practice_target=queue_index if practice_row.get_index()<queue_index else queue_index+1
	if practice_row.get_index()!=practice_target:layout.move_child(practice_row,practice_target)
	if last_result.is_empty():
		var desired:="res://assets/ranked-rivals-banner.webp" if client.authenticated else "res://assets/pvp-team-banner.webp"
		if lobby_art.texture.resource_path!=desired:lobby_art.texture=load(desired)
	practice_button.visible=not friend_open;moonbridge_practice_button.visible=not friend_open;thunderforge_practice_button.visible=not friend_open;clockwork_practice_button.visible=not friend_open
	practice_button.disabled=waiting or hosting;moonbridge_practice_button.disabled=waiting or hosting;thunderforge_practice_button.disabled=waiting or hosting;clockwork_practice_button.disabled=waiting or hosting
	practice_two_button.disabled=not can_start_team_practice();practice_four_button.disabled=practice_two_button.disabled
	for b in [practice_two_button,practice_four_button]:b.tooltip_text="Offline bots only. Leave the online lobby before practicing." if b.disabled else "Practice with clearly identified bots. No RP or campaign progress."
	cancel_queue_button.visible=waiting
	ladder_button.visible=not friend_open
	ladder_button.disabled=not client.authenticated
	history_button.visible=not friend_open
	history_button.disabled=not client.authenticated
	lobby_art.visible=(not secure_mode or client.authenticated) and not friend_open
	ladder_scroll.visible=not friend_open
	result_panel.visible=not friend_open and not last_result.is_empty()
	if is_instance_valid(result_replay_button):result_replay_button.disabled=last_result.get("endpoint","")!=client.endpoint or not client.can_repeat_ranked(int(last_result.get("pool",0)))
	friend_invite_label.visible=hosting
	friend_invite_label.text=arena_title(client.room_ruleset).to_upper()+" • ROOM CODE "+client.room_code+"\nShare with your friend • expires in 5 minutes" if hosting else ""
	friend_create_row.visible=not hosting
	friend_create.visible=not hosting
	friend_create.text="CREATE SAKURA" if client.moonbridge_acknowledged else "CREATE PRIVATE ROOM"
	friend_moonbridge.visible=not hosting and client.moonbridge_acknowledged
	friend_thunderforge.visible=not hosting and client.thunderforge_acknowledged
	friend_clockwork.visible=not hosting and client.clockwork_acknowledged
	friend_code_field.visible=not hosting
	friend_join.visible=not hosting
	friend_copy.visible=hosting
	friend_cancel.visible=hosting
	var p:=client.profile
	profile_card.visible=client.authenticated and not p.is_empty()
	update_rank_crest(str(p.get("tier","")))
	profile_label.text="" if p.is_empty() else "%s • %s %d RP • %dW/%dL/%dD"%[p.name,p.tier,p.rating,p.wins,p.losses,p.draws]
	var rank:Dictionary=client.standing
	var has_rank:=not rank.is_empty() and client.authenticated and not friend_open
	rank_summary.visible=has_rank;rank_progress.visible=has_rank
	if has_rank:
		var hue:Color=Color.from_string(str({"BRONZE":"#d3a47c","SILVER":"#c0d9ee","GOLD":"#ffd579","PLATINUM":"#88efdb","DIAMOND":"#b7adff","MASTER":"#ff9fd5"}.get(rank.tier,"#ffe4b8")),Color.WHITE)
		rank_summary.add_theme_color_override("font_color",hue)
		rank_summary.text="GLOBAL #%d / %d • %s"%[int(rank.position),int(rank.population),("%d RP TO %s"%[int(rank.remaining),rank.next_tier] if rank.tier!="MASTER" else "MASTER TIER")]
		var fill:=StyleBoxFlat.new();fill.bg_color=hue;fill.set_corner_radius_all(6);rank_progress.add_theme_stylebox_override("fill",fill)
		rank_progress.value=1.0 if rank.tier=="MASTER" else clampf((float(rank.rating)-float(rank.lower))/maxf(1.0,float(rank.next_threshold)-float(rank.lower)),0.0,1.0)
func clear_ladder_rows()->void:
	if not is_instance_valid(ladder_rows):return
	for child in ladder_rows.get_children():ladder_rows.remove_child(child);child.queue_free()
func open_ladder()->void:
	history_open=false
	clear_ladder_rows()
	ladder_rows.add_child(label("Loading season standings…",20))
	ladder_scroll.scroll_vertical=0
	client.request_ladder()
func open_history()->void:
	if not client.authenticated or friend_open:return
	history_open=true
	clear_ladder_rows()
	ladder_rows.add_child(label("Loading your ranked matches…",20))
	ladder_scroll.scroll_vertical=0
	client.request_history()
func show_history(history:Dictionary)->void:
	if not is_instance_valid(ladder_rows) or not history_open or not client.authenticated:return
	clear_ladder_rows()
	var title_row:=HBoxContainer.new();ladder_rows.add_child(title_row)
	var title:=label("RECENT RANKED MATCHES",20);title.add_theme_color_override("font_color",Color("#f8d38f"));title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;title_row.add_child(title)
	var rows:Array=history.get("rows",[])
	# Optional private recorded-history-only stats. No legacy dates guessed.
	var streak=history.get("win_streak",{})
	if streak is Dictionary and streak.has("current") and streak.has("best") and int(streak.get("dated_matches",0))>0:
		var now:=int(streak.current);var best:=int(streak.best)
		if now>=0 and best>=now and best<=int(streak.dated_matches):
			title.text+="\nRECORDED WIN STREAK: %d • BEST %d"%[now,best]
			title.tooltip_text="Counts all dated ranked results, not only the visible recent matches."
			if int(streak.get("legacy_count",0))>0:title.tooltip_text+=" Earlier unordered results are excluded."
	if rows.is_empty():ladder_rows.add_child(label("No dated ranked results yet. Play a ranked duel to begin.",20))
	for row in rows:
		if not row is Dictionary:continue
		var outcome:=str(row.get("outcome","draw"))
		var tint:=Color("#f8d38f") if outcome=="win" else Color("#e8a3bd") if outcome=="loss" else Color("#bcd6f3")
		var card:=PanelContainer.new()
		var style:=StyleBoxFlat.new();style.bg_color=Color("#22182d");style.border_color=tint;style.set_corner_radius_all(7);style.border_width_left=3
		style.content_margin_left=8;style.content_margin_right=8;style.content_margin_top=5;style.content_margin_bottom=5
		card.add_theme_stylebox_override("panel",style);ladder_rows.add_child(card)
		var content:=VBoxContainer.new();content.add_theme_constant_override("separation",2);card.add_child(content)
		var top:=label("%s vs %s  •  %+d RP  •  %d total"%[outcome.to_upper(),row.opponent,int(row.delta),int(row.rating_after)],20)
		top.add_theme_color_override("font_color",tint);content.add_child(top)
		var own:Array=row.own_score;var other:Array=row.opponent_score
		var reason:=" • Faster clear" if row.reason=="combat_time" else " • Disconnect forfeit" if row.reason=="disconnect_forfeit" else ""
		content.add_child(label("Waves %d–%d • Shrine %d–%d • Kills %d–%d%s"%[int(own[0]),int(other[0]),int(own[1]),int(other[1]),int(own[2]),int(other[2]),reason],17))
		var arena_name:String=str(row.get("arena",""))
		var arena_label:=label(("ARENA • "+arena_name.to_upper()) if arena_name in ["Sakura Crossroads","Moonbridge","Thunderforge","Clockwork Gauntlet"] else "ARENA • Not recorded",14)
		arena_label.add_theme_color_override("font_color",Color("#b5d9e0"));content.add_child(arena_label)
	var legacy:=int(history.get("legacy_count",0))
	if legacy>0:ladder_rows.add_child(label("%d earlier ranked results retained in your stats; order unavailable."%legacy,17))
	var records=history.get("arena_records",{})
	var record_rows=records.get("rows",[]) if records is Dictionary else []
	if record_rows is Array and not record_rows.is_empty():
		var record_title:=label("YOUR ARENA RECORDS",22);record_title.add_theme_color_override("font_color",Color("#f8d38f"));ladder_rows.add_child(record_title)
		var jump:=button(title_row,"ARENA STATS ↓",func():
			if history_open and is_instance_valid(record_title) and is_instance_valid(ladder_scroll):
				ladder_scroll.ensure_control_visible(record_title)
				if OS.is_debug_build() and OS.has_feature("android"):
					await get_tree().process_frame;await get_tree().process_frame
					if history_open and is_instance_valid(record_title) and record_title.get_global_rect().intersects(ladder_scroll.get_global_rect()):print("SS_NATIVE_PVP_ARENA_RECORDS_VISIBLE"))
		jump.name="ArenaRecordsJump";jump.custom_minimum_size.y=40;jump.size_flags_horizontal=Control.SIZE_SHRINK_END;jump.add_theme_font_size_override("font_size",17)
		jump.tooltip_text="Jump to your actual lifetime ranked arena records"
		report_touch.call_deferred("PVP_ARENA_STATS",jump)
		for record in record_rows:
			if not record is Dictionary or str(record.get("arena","")) not in ["Sakura Crossroads","Moonbridge","Thunderforge","Clockwork Gauntlet"]:continue
			var card:=PanelContainer.new()
			var frame:=StyleBoxFlat.new();frame.bg_color=Color("#22182d");frame.border_color=Color("#b5d9e0");frame.set_corner_radius_all(7);frame.border_width_left=3
			frame.content_margin_left=8;frame.content_margin_right=8;frame.content_margin_top=5;frame.content_margin_bottom=5
			card.add_theme_stylebox_override("panel",frame);ladder_rows.add_child(card)
			var box:=VBoxContainer.new();box.add_theme_constant_override("separation",2);card.add_child(box)
			box.add_child(label(str(record.arena).to_upper(),18))
			box.add_child(label("%dW / %dL / %dD • %+d RP"%[int(record.wins),int(record.losses),int(record.draws),int(record.rp)],17))
			if int(record.perfect_wins)>0:
				var perfect:="%d perfect ranked wins"%int(record.perfect_wins)
				if int(record.best_perfect_ticks)>0:perfect+=" • best %.1fs active"%[float(record.best_perfect_ticks)/SiegeRankedDuel.TICK_RATE]
				box.add_child(label(perfect,15))
		if int(records.get("unknown",0))>0:ladder_rows.add_child(label("%d ranked results have no recorded arena."%int(records.unknown),16))
	if OS.is_debug_build() and OS.has_feature("android") and not client.endpoint_secure:
		report_history.call_deferred(history)
func visible_empty_history()->bool:
	if not history_open or not is_instance_valid(ladder_rows) or not is_instance_valid(ladder_scroll) or not ladder_scroll.is_visible_in_tree() or ladder_rows.get_child_count()<2:return false
	var empty_label:=ladder_rows.get_child(1) as Label
	return empty_label!=null and empty_label.text.contains("No dated ranked results") and empty_label.is_visible_in_tree() and empty_label.get_global_rect().intersects(ladder_scroll.get_global_rect())
func report_history(history:Dictionary)->void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not history_open or not is_instance_valid(ladder_rows) or not ladder_scroll.is_visible_in_tree():return
	var rows:Array=history.get("rows",[])
	if rows.is_empty():
		if visible_empty_history():
			print("SS_NATIVE_PVP_HISTORY_VISIBLE 0")
		return
	if ladder_rows.get_child_count()<2:return
	var card:=ladder_rows.get_child(1) as PanelContainer
	if card==null or not card.is_visible_in_tree() or not card.get_global_rect().intersects(ladder_scroll.get_global_rect()):return
	var top:=card.get_child(0).get_child(0) as Label
	var row:Dictionary=rows[0]
	if top==null or not top.text.contains(str(row.outcome).to_upper()) or not top.text.contains("%+d RP"%int(row.delta)):return
	print("SS_NATIVE_PVP_HISTORY_VISIBLE ",rows.size()," ",row.outcome," ",int(row.delta)," ",int(row.rating_after))
func ladder_entry(row:Dictionary)->PanelContainer:
	var card:=PanelContainer.new()
	var mine:bool=row.name==client.profile.get("name","")
	var color:=Color.from_string(str({"BRONZE":"#d3a47c","SILVER":"#c0d9ee","GOLD":"#ffd579","PLATINUM":"#88efdb","DIAMOND":"#b7adff","MASTER":"#ff9fd5"}.get(row.tier,"#b5d9e0")),Color.WHITE)
	var frame:=StyleBoxFlat.new();frame.bg_color=Color("#1a1626").lerp(color,.13 if mine else .055)
	frame.border_color=Color("#ffe3a2") if mine else color.darkened(.38);frame.set_border_width_all(1);frame.border_width_left=4 if mine else 2;frame.set_corner_radius_all(7)
	frame.content_margin_left=7;frame.content_margin_right=7;frame.content_margin_top=3;frame.content_margin_bottom=3
	card.add_theme_stylebox_override("panel",frame)
	var line:=HBoxContainer.new();line.name="Row";line.add_theme_constant_override("separation",6);card.add_child(line)
	var position:=label("#%d"%int(row.position),21);position.name="Position";position.custom_minimum_size.x=46;position.add_theme_color_override("font_color",Color("#ffe3a2") if int(row.position)<=3 else color);line.add_child(position)
	var crest:=TextureRect.new();crest.name="Crest";crest.texture=rank_crest(str(row.tier));crest.custom_minimum_size=Vector2(40,40);crest.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;crest.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;crest.visible=crest.texture!=null;line.add_child(crest)
	var info:=VBoxContainer.new();info.name="Info";info.add_theme_constant_override("separation",-2);info.size_flags_horizontal=Control.SIZE_EXPAND_FILL;line.add_child(info)
	var name_label:=label(str(row.name)+(" • YOU" if mine else ""),20);name_label.name="Player";name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT;name_label.autowrap_mode=TextServer.AUTOWRAP_OFF;name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.add_theme_color_override("font_color",Color("#ffe3a2") if mine else Color("#f9e5ca"));info.add_child(name_label)
	var record:=label("%dW / %dL / %dD"%[int(row.wins),int(row.losses),int(row.draws)],15);record.name="Record";record.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT;record.add_theme_color_override("font_color",Color("#b5d9e0"));info.add_child(record)
	var rating:=label("%s\n%d RP"%[str(row.tier),int(row.rating)],17);rating.name="Rating";rating.autowrap_mode=TextServer.AUTOWRAP_OFF;rating.custom_minimum_size.x=100;rating.add_theme_color_override("font_color",color);line.add_child(rating)
	card.tooltip_text="%s • %s • %d RP • %d wins / %d losses / %d draws"%[row.name,row.tier,int(row.rating),int(row.wins),int(row.losses),int(row.draws)]
	return card
func show_ladder(rows:Array)->void:
	if not is_instance_valid(ladder_rows) or history_open:return
	clear_ladder_rows()
	for row in rows:
		ladder_rows.add_child(ladder_entry(row))
	if OS.is_debug_build() and OS.has_feature("android") and not client.endpoint_secure and not rows.is_empty():
		report_ladder_card.call_deferred(rows[0])
func report_ladder_card(row:Dictionary)->void:
	await get_tree().process_frame
	await get_tree().process_frame
	if history_open or not is_instance_valid(ladder_rows) or not is_instance_valid(ladder_scroll) or ladder_rows.get_child_count()<1:return
	var card:=ladder_rows.get_child(0) as PanelContainer
	if not is_instance_valid(card) or not card.is_visible_in_tree() or not card.get_global_rect().intersects(ladder_scroll.get_global_rect()):return
	var crest:=card.get_node_or_null("Row/Crest") as TextureRect
	var rating:=card.get_node_or_null("Row/Rating") as Label
	var player:=card.get_node_or_null("Row/Info/Player") as Label
	if crest==null or not crest.visible or crest.texture!=rank_crest(str(row.tier)) or rating==null or not rating.text.contains("%d RP"%int(row.rating)) or player==null:return
	print("SS_NATIVE_PVP_LADDER_CARD_VISIBLE ",int(row.position)," ",str(row.tier)," ",int(row.rating)," ",int(row.wins)," ",int(row.losses)," ",int(row.draws)," ",int(player.text.ends_with(" • YOU")))
func resource_card(parent:Control,key:String,icon:Texture2D,hue:Color)->void:
	var card:=PanelContainer.new();card.size_flags_horizontal=Control.SIZE_EXPAND_FILL;card.custom_minimum_size.y=48
	var frame:=StyleBoxFlat.new()
	frame.bg_color=Color("#171322").lerp(hue,.10);frame.border_color=hue.darkened(.35);frame.set_border_width_all(1);frame.border_width_top=3;frame.set_corner_radius_all(7)
	frame.content_margin_left=5;frame.content_margin_right=5;frame.content_margin_top=2;frame.content_margin_bottom=2
	card.add_theme_stylebox_override("panel",frame);parent.add_child(card)
	var row:=HBoxContainer.new();row.add_theme_constant_override("separation",4);card.add_child(row)
	var emblem:=TextureRect.new();emblem.texture=icon;emblem.custom_minimum_size=Vector2(27,27);emblem.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;emblem.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;row.add_child(emblem)
	var text:=VBoxContainer.new();text.size_flags_horizontal=Control.SIZE_EXPAND_FILL;text.add_theme_constant_override("separation",-3);row.add_child(text)
	var title:=label(key,13);title.add_theme_color_override("font_color",hue);text.add_child(title)
	var value:=label("—",21);text.add_child(value)
	resource_cards[key]=card;resource_values[key]=value
func create_combat_resources()->void:
	resource_cards.clear();resource_values.clear()
	var row:=HBoxContainer.new();row.add_theme_constant_override("separation",5);layout.add_child(row)
	resource_card(row,"WAVE",preload("res://assets/hud-wave.svg"),Color("#bcd6f3"))
	resource_card(row,"GOLD",preload("res://assets/hud-gold.svg"),Color("#f4c780"))
	resource_card(row,"SHRINE",preload("res://assets/hud-shrine.svg"),Color("#9de9b5"))
	resource_card(row,"KO",preload("res://assets/hud-ko.svg"),Color("#f19fa7"))
# Avoid repeated theme invalidation on unchanged server snapshots.
# Only the final actual displayed value is applied to each control.
func update_hud_tint(control:Control,tint:Color)->void:
	if not control.has_theme_color_override("font_color") or control.get_theme_color("font_color")!=tint:
		control.add_theme_color_override("font_color",tint)
func refresh_combat_resources(s:Dictionary)->void:
	resource_values.WAVE.text="%d/3"%int(s.wave)
	resource_values.GOLD.text=str(int(s.gold))
	resource_values.SHRINE.text="%d/10"%int(s.lives)
	resource_values.KO.text=str(int(s.kills))
	update_hud_tint(resource_values.SHRINE,Color("#f19fa7") if int(s.lives)<=3 else Color("#f9e5ca"))
func arena_title(ruleset:String)->String:
	match ruleset:
		SiegeRankedDuel.MOONBRIDGE_RULESET:return "Moonbridge"
		SiegeRankedDuel.THUNDERFORGE_RULESET:return "Thunderforge"
		SiegeRankedDuel.CLOCKWORK_RULESET:return "Clockwork Gauntlet"
		_:return "Sakura"
func can_start_team_practice()->bool:
	return not in_match and not client.connected and not client.authenticated and not client.status.begins_with("Connecting") and client.status!="Searching for opponent" and client.team_queued==0 and client.team_party.is_empty() and client.match_id.is_empty() and client.team_match_id.is_empty() and client.room_code.is_empty()
func show_practice_picker(size:int,level:String="standard")->void:
	if size not in [2,4] or level not in TEAM_PRACTICE.BOT_LEVELS or not can_start_team_practice():return
	practice_backup_open=false;practice_picker_open=true;practice_picker_size=size;practice_bot_level=level;practice_map_buttons.clear();practice_record_labels.clear();new_layout()
	heading("%dv%d AI PRACTICE"%[size,size])
	layout.add_child(label("CHOOSE YOUR BATTLEFIELD",26))
	practice_level_button=button(layout,"",toggle_practice_level)
	practice_level_button.custom_minimum_size.y=52;practice_level_button.add_theme_font_size_override("font_size",18);style_ranked_action(practice_level_button)
	refresh_practice_level()
	report_touch.call_deferred("PVP_AI_LEVEL",practice_level_button)
	var grid:=GridContainer.new();grid.columns=2;grid.add_theme_constant_override("h_separation",10);grid.add_theme_constant_override("v_separation",12);layout.add_child(grid)
	for spec in [
		[SiegeRankedDuel.RULESET,"SAKURA","720 G • Two gates","crossroads","SAKURA"],
		[SiegeRankedDuel.MOONBRIDGE_RULESET,"MOONBRIDGE","720 G • Titan","moonbridge","MOONBRIDGE"],
		[SiegeRankedDuel.THUNDERFORGE_RULESET,"THUNDERFORGE","820 G • Tempest","thunderforge","THUNDERFORGE"],
		[SiegeRankedDuel.CLOCKWORK_RULESET,"CLOCKWORK","900 G • Chronarch","clockwork","CLOCKWORK"]
	]:
		var ruleset:String=spec[0]
		var card:=VBoxContainer.new();card.size_flags_horizontal=Control.SIZE_EXPAND_FILL;card.add_theme_constant_override("separation",4);grid.add_child(card)
		var picture:=PRACTICE_PREVIEW.new();picture.name="PracticeArenaArt";picture.custom_minimum_size.y=224;card.add_child(picture)
		picture.setup(load("res://assets/ranked-%s-thumb.webp"%spec[3]),TEAM_PRACTICE.preview_geometry(catalog,ruleset))
		var choose:=button(card,str(spec[1])+"\n"+str(spec[2]),func():start_team_practice(size,ruleset))
		choose.custom_minimum_size.y=76;choose.add_theme_font_size_override("font_size",20);style_ranked_action(choose)
		practice_map_buttons[ruleset]=choose
		var progress:=label("",16);progress.name="PracticeMastery";card.add_child(progress);practice_record_labels[ruleset]=progress
		report_touch.call_deferred("PVP_AI_MAP_"+str(spec[4]),choose)
	refresh_practice_records()
	layout.add_child(label("Gold and blue paths show the two real gates. Pink squares are blocked.",18))
	practice_backup_button=button(layout,"PRACTICE RECORD BACKUP",show_practice_backup);style_ranked_action(practice_backup_button)
	report_touch.call_deferred("PVP_AI_BACKUP",practice_backup_button)
	if OS.is_debug_build() and OS.has_feature("android"):report_practice_picker.call_deferred()
func refresh_practice_level()->void:
	if not is_instance_valid(practice_level_button):return
	practice_level_button.text=("VETERAN AI • spells + team aid" if practice_bot_level=="veteran" else "STANDARD AI • learn formations")+"   ⇄\nOffline • equal resources • NO RP"
	practice_level_button.tooltip_text="Tap to change difficulty for every ally and rival bot; no changes to gold, health or online rating."
func practice_record_text(row:Dictionary)->String:
	if int(row.plays)==0:return "UNPLAYED • NO RP"
	return "%dW / %d • BEST %d/%d/%d"%[int(row.wins),int(row.plays),int(row.best[0]),int(row.best[1]),int(row.best[2])]
func refresh_practice_records()->void:
	for ruleset in practice_record_labels:
		var node:Label=practice_record_labels[ruleset]
		if not is_instance_valid(node):continue
		var row:Dictionary=practice_record.get_record(practice_picker_size,ruleset,practice_bot_level)
		node.text=practice_record_text(row) if practice_record.warning.is_empty() else "RECORD PRESERVED"
		node.add_theme_color_override("font_color",Color("#f8d38f") if int(row.wins)>0 else Color("#b5d9e0"))
func toggle_practice_level()->void:
	if not practice_picker_open:return
	practice_bot_level="veteran" if practice_bot_level=="standard" else "standard"
	refresh_practice_level();refresh_practice_records()
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_AI_LEVEL ",practice_bot_level)
func show_practice_backup()->void:
	if not practice_picker_open or not can_start_team_practice():return
	practice_picker_open=false;practice_backup_open=true;practice_map_buttons.clear();practice_record_labels.clear();new_layout()
	heading("AI RECORD BACKUP")
	layout.add_child(label("Offline team practice only. Keep this separate from campaign, mastery, battle preparation and online RP.",22))
	practice_backup_text=TextEdit.new();practice_backup_text.custom_minimum_size=Vector2(0,240);practice_backup_text.size_flags_vertical=Control.SIZE_EXPAND_FILL
	practice_backup_text.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY;practice_backup_text.text=practice_record.export_backup();layout.add_child(practice_backup_text)
	practice_backup_notice=label("Copy your record before installing another test APK." if not practice_backup_text.text.is_empty() else ("No practice record earned yet." if practice_record.warning.is_empty() else practice_record.warning),20);layout.add_child(practice_backup_notice)
	practice_backup_copy=button(layout,"COPY PRACTICE RECORD",copy_practice_record);style_ranked_action(practice_backup_copy);practice_backup_copy.disabled=practice_backup_text.text.is_empty()
	var edit_row:=HBoxContainer.new();layout.add_child(edit_row)
	var paste:=button(edit_row,"PASTE RECORD",paste_practice_record);style_ranked_action(paste)
	var clear_field:=button(edit_row,"CLEAR FIELD",func():practice_backup_text.text="");style_ranked_action(clear_field)
	report_touch.call_deferred("PVP_AI_BACKUP_CLEAR",clear_field)
	practice_backup_restore=button(layout,"RESTORE PRACTICE RECORD",restore_practice_record);style_ranked_primary(practice_backup_restore)
	report_touch.call_deferred("PVP_AI_BACKUP_TEXT",practice_backup_text);report_touch.call_deferred("PVP_AI_BACKUP_COPY",practice_backup_copy);report_touch.call_deferred("PVP_AI_BACKUP_PASTE",paste);report_touch.call_deferred("PVP_AI_BACKUP_RESTORE",practice_backup_restore)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_AI_BACKUP_READY ",not practice_backup_text.text.is_empty())
func copy_practice_record()->void:
	var value:String=practice_record.export_backup()
	if value.is_empty():practice_backup_notice.text="No valid earned practice record.";return
	DisplayServer.clipboard_set(value);practice_backup_notice.text="Practice record copied."
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_AI_BACKUP_COPIED")
func paste_practice_record()->void:
	practice_backup_text.text=DisplayServer.clipboard_get()
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_AI_BACKUP_PASTED")
func show_practice_import_result(result:Dictionary)->void:
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_AI_BACKUP_RESULT ",result.get("reason","invalid"))
	if result.get("ok",false):
		practice_backup_notice.text="Practice record unchanged." if result.reason=="unchanged" else "Practice record restored and saved."
		practice_backup_text.text=practice_record.export_backup();practice_backup_copy.disabled=practice_backup_text.text.is_empty()
	else:
		practice_backup_notice.text=str({"invalid":"Invalid or empty practice backup; current record preserved.","local_preserved":"Existing unreadable record preserved. No replacement performed.","write_failed":"Could not save. Current record preserved."}.get(result.get("reason"),"Practice restore refused."))
func restore_practice_record()->void:
	if not practice_backup_open or is_instance_valid(practice_restore_dialog):return
	practice_backup_text.release_focus();DisplayServer.virtual_keyboard_hide()
	var value:=practice_backup_text.text
	var result:Dictionary=practice_record.import_backup(value)
	if result.get("reason")!="replace_confirmation":show_practice_import_result(result);return
	practice_restore_dialog=SiegeConfirmDialog.new();practice_restore_dialog.title="Replace local AI record?"
	practice_restore_dialog.dialog_text="This replaces all existing offline team practice records (%d incoming entries). Save your current record first. Online RP and campaign are unaffected."%int(result.entries)
	practice_restore_dialog.ok_button_text="REPLACE";practice_restore_dialog.cancel_button_text="CANCEL"
	practice_restore_dialog.confirmed.connect(func():
		practice_restore_dialog.queue_free();practice_restore_dialog=null
		show_practice_import_result(practice_record.import_backup(value,true)))
	practice_restore_dialog.canceled.connect(func():
		practice_restore_dialog.queue_free();practice_restore_dialog=null
		practice_backup_notice.text="Current practice record kept."
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_AI_BACKUP_CANCELLED"))
	add_child(practice_restore_dialog);practice_restore_dialog.popup_centered()
	report_touch.call_deferred("PVP_AI_BACKUP_CONFIRM",practice_restore_dialog.get_ok_button());report_touch.call_deferred("PVP_AI_BACKUP_CANCEL",practice_restore_dialog.get_cancel_button())
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_AI_BACKUP_CONFIRM_READY")
func report_practice_picker()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not practice_picker_open:return
	var count:=0
	for choice in practice_map_buttons.values():
		if not is_instance_valid(choice) or not get_viewport_rect().encloses(choice.get_global_rect()):continue
		var art=choice.get_parent().get_node("PracticeArenaArt")
		if art.routes.size()==2 and art.texture.get_size()==Vector2(480,384) and get_viewport_rect().encloses(art.get_global_rect()):count+=1
	print("SS_NATIVE_PRACTICE_PICKER ",count)
func start_team_practice(size:int,ruleset:String=SiegeRankedDuel.RULESET,variant:int=0)->void:
	if size not in [2,4] or ruleset not in TEAM_PRACTICE.ARENAS or not can_start_team_practice():return
	practice_picker_open=false;practice_map_buttons.clear();practice_record_labels.clear()
	practice_spectator_seat=-1;practice_spectator_projectile=false;practice_watch_reported=false
	team_practice=TEAM_PRACTICE.new(catalog,size,variant,ruleset,practice_bot_level)
	team_practice_frame=team_practice.state();team_practice_accumulator=0.0;team_practice_sound_id=0;team_practice_sound_seat=0;team_practice_result_open=false;team_practice_suspended=false;team_practice_last_draw_tick=0;team_practice_draws=0
	team_screen=true;team_battle=true;party_open=false;friend_open=false
	show_match()
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_LOCAL_TEAM_PRACTICE_START ",size," ",ruleset)
		print("SS_NATIVE_AI_FORMATION ",team_practice.seed+1)
		report_practice_formation.call_deferred(team_practice.seed+1)
func report_practice_formation(formation:int)->void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(.35).timeout
	if not in_match or team_practice==null or team_practice.seed+1!=formation:return
	if is_instance_valid(practice_formation_badge) and practice_formation_badge.is_visible_in_tree() and get_viewport_rect().encloses(practice_formation_badge.get_global_rect()):
		print("SS_NATIVE_AI_FORMATION_VISIBLE ",formation)
func play_practice_observed_sounds(observed:Dictionary)->void:
	var seat:=int(observed.get("seat",0))
	var switched:=seat!=team_practice_sound_seat
	if switched:
		team_practice_sound_seat=seat;team_practice_sound_id=0
	for snd in observed.get("sounds",[]):
		var id:=int(snd.get("id",0))
		if id<=team_practice_sound_id:continue
		team_practice_sound_id=id
		# On changing boards, discard existing recent audio rather than
		# replaying old impacts from the newly watched ally.
		if not switched and is_instance_valid(audio_bus) and int(observed.tick)-int(snd.get("tick",0))<=18:
			audio_bus.play_event(str(snd.kind))
			if seat>0 and OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_PRACTICE_WATCH_SOUND ",seat," ",str(snd.kind))
func refresh_local_team_practice()->void:
	team_practice_frame=team_practice.state()
	team_practice_last_draw_tick=int(team_practice_frame.tick);team_practice_draws+=1
	refresh_match()
func advance_team_practice(delta:float)->void:
	if team_practice==null or not in_match or team_practice_suspended or is_instance_valid(leave_dialog):return
	team_practice_accumulator+=minf(delta,.25)
	var advanced:=false
	while team_practice_accumulator>=1.0/SiegeRankedDuel.TICK_RATE:
		team_practice_accumulator-=1.0/SiegeRankedDuel.TICK_RATE
		team_practice.advance_tick();advanced=true
		if team_practice.game.finished:break
	# Same 15Hz presentation cadence as the network snapshots, with
	# immediate refresh on player commands; simulation stays fixed 30Hz.
	if advanced and (team_practice.game.finished or int(team_practice.game.tick)-team_practice_last_draw_tick>=SiegeRankedServer.SNAPSHOT_EVERY):refresh_local_team_practice()
	if team_practice.game.finished:show_team_practice_result()
func show_team_practice_result()->void:
	var e:Dictionary=team_practice.result()
	if e.is_empty():return
	var r:Dictionary=e.result;var size:=int(r.team_size);var winner:=int(r.winner)
	var old:Dictionary=practice_record.get_record(size,str(r.ruleset),str(e.bot_level))
	var saved:bool=team_practice.recorded or practice_record.record_completed(team_practice)
	var row:Dictionary=practice_record.get_record(size,str(r.ruleset),str(e.bot_level))
	var new_best:bool=saved and (int(old.plays)==0 or TEAM_PRACTICE_RECORD.better_score(r.team_scores[0],old.best))
	in_match=false;team_battle=false;team_practice_result_open=true;new_layout()
	heading("AI PRACTICE • "+("VICTORY" if winner==0 else "DRAW" if winner<0 else "DEFEAT"))
	var art:=TextureRect.new();art.name="PracticeResultArt";art.texture=load(team_result_art_path("victory" if winner==0 else "defeat" if winner==1 else "neutral"))
	art.custom_minimum_size.y=230;art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;layout.add_child(art)
	layout.add_child(label("%dv%d • OFFLINE • NO RP"%[size,size],24))
	layout.add_child(label(arena_title(str(r.ruleset)).to_upper()+" • "+str(e.bot_level).to_upper()+" AI • FORMATION %d/4"%int(e.practice_variant),20))
	var a:Array=r.team_scores[0];var b:Array=r.team_scores[1]
	layout.add_child(label("Waves %d–%d • Shrine %d–%d • KOs %d–%d"%[int(a[0]),int(b[0]),int(a[1]),int(b[1]),int(a[2]),int(b[2])],21))
	var decision:=team_decision_text(e)
	if not decision.is_empty():layout.add_child(label(decision,18))
	add_practice_result_members(size)
	var debrief:Dictionary=team_practice.personal_debrief()
	var advice:=label(practice_debrief_text(debrief),18);advice.name="PracticeFieldDebrief"
	advice.add_theme_color_override("font_color",Color("#a9d7c4"));layout.add_child(advice)
	var mastery:=label(("NEW PERSONAL BEST • " if new_best else "LOCAL RECORD • ")+practice_record_text(row) if saved else ("PRACTICE RECORD NOT SAVED • old record preserved"),18)
	mastery.name="PracticeResultRecord";mastery.add_theme_color_override("font_color",Color("#f8d38f") if saved else Color("#f19fa7"));layout.add_child(mastery)
	layout.add_child(label("Practice opponents are bots. No online rank or campaign progress changed.",18))
	var next_variant:=posmod(int(e.practice_variant),4)
	var replay:=button(layout,"PLAY AGAIN",func():start_team_practice(size,str(r.ruleset),next_variant));style_ranked_primary(replay)
	var back:=button(layout,"BACK TO PVP",show_lobby);style_ranked_action(back)
	report_touch.call_deferred("PVP_AI_BACK",back);report_touch.call_deferred("PVP_AI_REPLAY",replay)
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_LOCAL_TEAM_PRACTICE_RESULT ",size," ",winner)
		print("SS_NATIVE_AI_RECORD ",size," ",str(e.bot_level)," ",int(row.plays)," ",int(row.wins)," ",saved)
		report_practice_result_art.call_deferred(art,winner)
		report_practice_contributions.call_deferred(size,debrief)
## Actual personal contribution from completed boards, not an estimated
## share of the team aggregate. Both teams remain explicitly bot practice.
func practice_debrief_text(info:Dictionary)->String:
	if info.is_empty():return ""
	if int(info.loss)==0:return "FIELD DEBRIEF • PERFECT SHRINE\n"+str(info.tip)
	var lane:="Gate A/B balanced" if int(info.gate)<0 else "Gate %s • %d/%d HP lost"%["A" if int(info.gate)==0 else "B",int(info.gate_loss),int(info.loss)]
	return "FIELD DEBRIEF • "+lane+"\n"+str(info.enemy_name)+" • "+str(int(info.enemy_loss))+" HP lost. "+str(info.tip)
func add_practice_result_members(size:int)->void:
	practice_result_members.clear()
	var grid:=GridContainer.new();grid.name="PracticeTeamContributions";grid.columns=2
	grid.add_theme_constant_override("h_separation",8);grid.add_theme_constant_override("v_separation",5);layout.add_child(grid)
	for team in range(2):
		var column:=label("YOUR TEAM" if team==0 else "RIVAL TEAM",19)
		column.size_flags_horizontal=Control.SIZE_EXPAND_FILL;column.autowrap_mode=TextServer.AUTOWRAP_OFF
		column.add_theme_color_override("font_color",Color("#9de9b5") if team==0 else Color("#f19fa7"));grid.add_child(column)
	for i in range(size):
		for team in range(2):
			var seat:=i+team*size
			var score:Array=team_practice.game.seat_score(seat)
			var shell:=PanelContainer.new();shell.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			var frame:=StyleBoxFlat.new()
			frame.bg_color=Color("#26322f") if seat==0 else Color("#1c1c2d")
			frame.border_color=Color("#91d6ac") if seat==0 else (Color("#3a6c5b") if team==0 else Color("#714659"))
			frame.set_border_width_all(1);frame.set_corner_radius_all(7)
			frame.content_margin_left=8;frame.content_margin_right=8;frame.content_margin_top=5;frame.content_margin_bottom=5
			shell.add_theme_stylebox_override("panel",frame);grid.add_child(shell)
			var row:=HBoxContainer.new();row.add_theme_constant_override("separation",8);shell.add_child(row)
			var member:=label(str(team_practice.profiles[seat].name).to_upper(),16)
			member.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT;member.size_flags_horizontal=Control.SIZE_EXPAND_FILL;member.autowrap_mode=TextServer.AUTOWRAP_OFF;member.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
			row.add_child(member)
			var scores:=label("%dW • %dHP • %dKO"%[int(score[0]),int(score[1]),int(score[2])],17)
			scores.autowrap_mode=TextServer.AUTOWRAP_OFF;scores.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
			scores.add_theme_color_override("font_color",Color("#f8d38f") if int(score[1])==10 else Color("#ded1e8"))
			row.add_child(scores);practice_result_members[seat]={"shell":shell,"name":member,"score":scores}
func report_practice_contributions(size:int,debrief:Dictionary)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not team_practice_result_open or practice_result_members.size()!=size*2:return
	for member in practice_result_members.values():
		if not is_instance_valid(member.shell) or not member.shell.is_visible_in_tree() or not get_viewport_rect().encloses(member.shell.get_global_rect()):return
	var info:Label=layout.get_node_or_null("PracticeFieldDebrief")
	if not is_instance_valid(info) or not get_viewport_rect().encloses(info.get_global_rect()):return
	print("SS_NATIVE_AI_CONTRIBUTIONS ",size*2)
	print("SS_NATIVE_AI_DEBRIEF ",int(debrief.get("loss",0))," ",int(debrief.get("gate",-1))," ",str(debrief.get("enemy","none")))
func report_practice_result_art(art:TextureRect,winner:int)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(art) or not art.is_visible_in_tree() or not get_viewport_rect().encloses(art.get_global_rect()):return
	var kind:="victory" if winner==0 else "defeat" if winner==1 else "neutral"
	if art.texture!=null and art.texture.resource_path==team_result_art_path(kind):print("SS_NATIVE_AI_RESULT_ART ",kind," ",art.texture.get_width()," ",art.texture.get_height())
func team_profiles_for_battle()->Array:
	return team_practice.profiles if team_practice!=null else client.team_profiles
func battle_connected()->bool:return team_practice!=null or client.connected
func battle_state()->Dictionary:return team_practice_frame if team_practice!=null else (client.team_state if team_battle else client.state)
func battle_pending()->bool:return false if team_practice!=null else (client.team_pending if team_battle else client.pending)
func battle_action(op:String,fields:Dictionary={})->bool:
	if team_practice!=null:
		if practice_spectator_seat>=0:return false
		if team_practice_suspended or is_instance_valid(leave_dialog):return false
		var reply:Dictionary=team_practice.human_action(op,fields)
		refresh_local_team_practice()
		return bool(reply.get("ok",false))
	return client.team_action(op,fields) if team_battle else client.action(op,fields)
func team_result_art_kind(size:int,require_squad:bool=false)->String:
	var e:=client.team_result
	var r:Dictionary=e.get("result",{})
	if int(r.get("team_size",0))!=size or size not in [2,4] or not r.get("reason") in ["score","combat_time"] or not r.get("forfeited_seats",[]).is_empty():return "neutral"
	var seat:=int(e.get("seat",-1));var winner:=int(r.get("winner",-1))
	if seat<0 or seat>=2*size or winner not in [0,1] or team_decision_text(e).is_empty():return "neutral"
	if require_squad and (client.team_party.is_empty() or client.team_result_party_code!=str(client.team_party.get("code",""))):return "neutral"
	return "victory" if winner==(0 if seat<size else 1) else "defeat"
func team_victory_banner(size:int,require_squad:bool=false)->bool:
	return team_result_art_kind(size,require_squad)=="victory"
static func team_result_art_path(kind:String)->String:
	match kind:
		"victory":return "res://assets/pvp-team-victory-painted.webp"
		"defeat":return "res://assets/pvp-team-regroup-painted.webp"
		_:return "res://assets/pvp-team-banner.webp"
func update_team_art(art:TextureRect,size:int,require_squad:bool=false)->void:
	if not is_instance_valid(art):return
	var kind:=team_result_art_kind(size,require_squad)
	var path:=team_result_art_path(kind)
	if art.texture==null or art.texture.resource_path!=path:
		art.texture=load(path)
	art.custom_minimum_size.y=230 if kind!="neutral" else 180
func show_team_lobby()->void:
	team_screen=true;team_battle=false;team_history_open=false;party_open=false;in_match=false;history_open=false;friend_open=false;new_layout();heading("TEAM ARENA")
	team_art=TextureRect.new();team_art.name="TeamArenaArt"
	team_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;team_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;layout.add_child(team_art);update_team_art(team_art,team_size_choice)
	layout.add_child(label("PRESEASON 2 • TEAM RANKED",25))
	layout.add_child(label("LOCAL TEST SERVER • NOT PUBLIC ONLINE\nEach player defends their own shrine; team scores combine.",19))
	team_status=label("",20);layout.add_child(team_status)
	var row:=HBoxContainer.new();layout.add_child(row)
	team_two_button=button(row,"FIND 2 vs 2",func():team_size_choice=2;client.request_team_queue(2,team_mixed_choice));style_ranked_primary(team_two_button)
	team_four_button=button(row,"FIND 4 vs 4",func():team_size_choice=4;client.request_team_queue(4,team_mixed_choice));style_ranked_action(team_four_button)
	team_mixed_button=button(layout,"SAKURA ONLY",func():
		team_mixed_choice=not team_mixed_choice;refresh_team_lobby())
	team_mixed_button.custom_minimum_size.y=42;team_mixed_button.add_theme_font_size_override("font_size",17);style_ranked_action(team_mixed_button)
	team_mixed_button.tooltip_text="All squad members must opt into Mixed to rotate Sakura, Moonbridge, Thunderforge and Clockwork."
	team_cancel_button=button(layout,"CANCEL TEAM SEARCH",func():client.leave_team_queue())
	party_button=button(layout,"SQUAD WITH FRIENDS",show_party_lobby);party_button.custom_minimum_size.y=44;party_button.add_theme_font_size_override("font_size",18);style_ranked_action(party_button)

	var tabs:=HBoxContainer.new();layout.add_child(tabs)
	button(tabs,"2v2 LADDER",func():team_history_open=false;team_size_choice=2;client.request_team_ladder(2);refresh_team_lobby())
	button(tabs,"4v4 LADDER",func():team_history_open=false;team_size_choice=4;client.request_team_ladder(4);refresh_team_lobby())
	team_history_button=button(tabs,"MY MATCHES",func():team_history_open=true;team_scroll.scroll_vertical=0;client.request_team_history(team_size_choice);refresh_team_lobby())
	team_history_button.add_theme_font_size_override("font_size",17)
	team_scroll=ScrollContainer.new();team_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;team_scroll.custom_minimum_size.y=170;layout.add_child(team_scroll)
	team_rows=VBoxContainer.new();team_rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL;team_scroll.add_child(team_rows)
	if OS.is_debug_build() and OS.has_feature("android"):
		team_scroll.get_v_scroll_bar().value_changed.connect(func(_value):
			if team_history_open and int(client.team_history.get("team_size",0))==team_size_choice:
				report_team_history.call_deferred({"size":team_size_choice,"history":client.team_history}))
	refresh_team_lobby()
	report_touch.call_deferred("PVP_TEAM_2",team_two_button);report_touch.call_deferred("PVP_TEAM_4",team_four_button);report_touch.call_deferred("PVP_TEAM_MIX",team_mixed_button);report_touch.call_deferred("PVP_TEAM_HISTORY",team_history_button);report_touch.call_deferred("PVP_SQUAD",party_button)
	if OS.is_debug_build() and OS.has_feature("android"):report_team_art.call_deferred(team_art)
func show_party_lobby()->void:
	team_screen=true;team_battle=false;in_match=false;party_open=true;team_history_open=false;new_layout();heading("YOUR SQUAD")
	party_art=TextureRect.new();party_art.name="SquadArenaArt";party_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;party_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;layout.add_child(party_art);update_team_art(party_art,int(client.team_party.get("size",0)),true)
	layout.add_child(label("INVITE FRIENDS • RANKED SQUADS",24))
	layout.add_child(label("Full squads face other full squads. Share the room code yourself.",18))
	party_status=label("",21);layout.add_child(party_status)
	party_members=VBoxContainer.new();party_members.add_theme_constant_override("separation",4);layout.add_child(party_members)
	party_create_row=HBoxContainer.new();layout.add_child(party_create_row)
	button(party_create_row,"CREATE 2-PERSON",func():client.create_team_party(2))
	button(party_create_row,"CREATE 4-PERSON",func():client.create_team_party(4))
	party_code_field=LineEdit.new();party_code_field.placeholder_text="12-character squad code";party_code_field.max_length=12;party_code_field.custom_minimum_size.y=54;layout.add_child(party_code_field)
	party_code_field.text_submitted.connect(func(_value):party_code_field.release_focus();DisplayServer.virtual_keyboard_hide())
	party_join_button=button(layout,"JOIN SQUAD",func():
		party_code_field.release_focus();DisplayServer.virtual_keyboard_hide();client.join_team_party(party_code_field.text))
	party_copy_button=button(layout,"COPY INVITE CODE",func():
		if not client.team_party.is_empty():DisplayServer.clipboard_set(str(client.team_party.code));party_copy_button.text="COPIED ✓")
	party_mix_button=button(layout,"SAKURA ONLY",func():
		if client.team_party.has("mixed_ready"):client.set_team_party_mixed(not bool(client.team_party.get("my_mixed",false)))
		else:team_mixed_choice=not team_mixed_choice;refresh_party_lobby());party_mix_button.custom_minimum_size.y=42;style_ranked_action(party_mix_button)
	party_queue_button=button(layout,"FIND RIVAL SQUAD",func():client.queue_team_party(bool(client.team_party.get("my_mixed",team_mixed_choice))));style_ranked_primary(party_queue_button)
	party_cancel_button=button(layout,"CANCEL SQUAD SEARCH",func():client.cancel_team_party())
	party_leave_button=button(layout,"LEAVE SQUAD",func():client.leave_team_party())
	party_reconnect_button=button(layout,"RECONNECT SQUAD",func():
		reconnect_attempts=0;reconnect_after=0.0;party_reconnecting=true;refresh_party_lobby())
	for b in [party_copy_button,party_cancel_button,party_leave_button,party_reconnect_button]:style_ranked_action(b);b.custom_minimum_size.y=52
	refresh_party_lobby()
	if OS.is_debug_build() and OS.has_feature("android"):report_team_art.call_deferred(party_art)
func squad_card(caption:String,tint:Color,fill:Color)->Label:
	var row:=label(caption,18)
	row.custom_minimum_size.y=36
	row.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var frame:=StyleBoxFlat.new()
	frame.bg_color=fill;frame.border_color=tint.darkened(.48)
	frame.set_border_width_all(1);frame.set_corner_radius_all(8)
	frame.content_margin_left=8;frame.content_margin_right=8
	frame.content_margin_top=3;frame.content_margin_bottom=3
	row.add_theme_stylebox_override("normal",frame)
	row.add_theme_color_override("font_color",tint)
	return row
func refresh_party_queue_caption()->void:
	if not party_open or in_match or not is_instance_valid(party_status) or client.team_party.is_empty():return
	var p:=client.team_party;var size:=int(p.size)
	party_status.text="%dv%d • %d/%d • CODE %s"%[size,size,p.members.size(),size,str(p.code)]
	if party_reconnecting:party_status.text+="\nReconnecting squad… (%d/6)"%reconnect_attempts if reconnect_attempts<6 else "\nSquad disconnected. Tap Reconnect."
	elif p.queued:
		party_status.text+="\nSEARCHING • "+("MIXED" if p.mixed else "SAKURA")
		var info:=client.team_queue_info
		if not info.is_empty():party_status.text+=" • %ds • ±%d RP"%[int(info.wait_seconds),int(info.own_radius)]
	if p.active:party_status.text+="\nSquad battle in progress"
	if not str(p.get("notice","")).is_empty():party_status.text+="\n"+str(p.notice)
func refresh_party_lobby()->void:
	if not party_open or in_match or not is_instance_valid(party_status):return
	var p:=client.team_party;var joined:=not p.is_empty()
	update_team_art(party_art,int(p.get("size",0)),true)
	var available:=client.team_party_available and not party_reconnecting
	party_reconnect_button.visible=party_reconnecting and reconnect_attempts>=6
	party_reconnect_button.disabled=not party_reconnect_button.visible
	party_create_row.visible=not joined;party_code_field.visible=not joined;party_join_button.visible=not joined
	party_create_row.get_child(0).disabled=not available;party_create_row.get_child(1).disabled=not available;party_join_button.disabled=not available
	for child in party_members.get_children():party_members.remove_child(child);child.queue_free()
	for control in [party_copy_button,party_mix_button,party_queue_button,party_cancel_button,party_leave_button]:control.visible=joined
	if not joined:
		party_status.text="Create a squad or join with a code" if available else "Connecting to squad service…"
		if OS.is_debug_build() and OS.has_feature("android"):report_party_view.call_deferred()
		return
	var rows:Array=p.members;var waiting:bool=p.queued;var active:bool=p.active;var size:=int(p.size)
	var vote_supported:=p.has("mixed_ready");var my_vote:=bool(p.get("my_mixed",team_mixed_choice))
	refresh_party_queue_caption()
	for index in range(size):
		if index>=rows.size():
			party_members.add_child(squad_card("%02d   •   OPEN INVITE SLOT"%(index+1),Color("#a4a4bd"),Color("#151526")))
			continue
		var row:Dictionary=rows[index]
		var name_text:String="%02d   •   %s"%[index+1,str(row.name)]+(" • YOU" if row.you else "")+(" ★ CAPTAIN" if row.leader else "")
		var status_text:=" • RECONNECTING" if party_reconnecting else (" • ONLINE" if row.online else " • OFFLINE")
		if vote_supported and row.get("mixed",false):status_text+=" • MIXED"
		var tint:=Color("#e2c18c") if party_reconnecting else (Color("#9de9b5") if row.online else Color("#e8a3bd"))
		if row.leader and row.online and not party_reconnecting:tint=Color("#f3d393")
		party_members.add_child(squad_card(name_text+status_text,tint,Color("#272039") if row.leader else Color("#1e2537")))
	party_copy_button.text="COPY INVITE CODE";party_copy_button.disabled=not available
	party_mix_button.visible=client.team_mixed_available and (vote_supported or bool(p.leader));party_mix_button.disabled=not available or waiting or active
	party_mix_button.text=("ALLOW MIXED" if my_vote else "SAKURA ONLY")+" • %d/%d OPTED IN"%[int(p.get("mixed_count",0)),size] if vote_supported else ("MIXED • 4 ARENAS" if team_mixed_choice else "SAKURA ONLY")
	party_queue_button.disabled=not available or not bool(p.leader) or rows.size()!=size or not rows.all(func(row):return row.online) or waiting or active or (vote_supported and my_vote and not bool(p.mixed_ready))
	party_queue_button.text=("WAITING FOR MIXED CONSENT" if vote_supported and my_vote and not bool(p.mixed_ready) else "FIND RIVAL SQUAD") if bool(p.leader) else "LEADER STARTS SEARCH"
	party_cancel_button.visible=waiting;party_cancel_button.disabled=not available;party_leave_button.disabled=not available or active
	if not client.team_result.is_empty() and client.team_result_party_code==str(p.code) and int(client.team_result.result.team_size)==size:
		var result:Dictionary=client.team_result.result;var seat:=int(client.team_result.seat);var own:=0 if seat<size else 1
		var caption:="DRAW" if int(result.winner)<0 else ("VICTORY" if int(result.winner)==own else "DEFEAT")
		var result_tint:=Color("#f6daa1") if caption=="VICTORY" else (Color("#df9eb6") if caption=="DEFEAT" else Color("#bcd6f3"))
		party_members.add_child(squad_card("LAST SQUAD MATCH • %s • %+d RP"%[caption,int(client.team_result.delta)],result_tint,Color("#34283b")))
		var a:Array=result.team_scores[own];var b:Array=result.team_scores[1-own]
		party_members.add_child(label("%s • Waves %d–%d • Shrine %d–%d • KOs %d–%d"%[arena_title(str(result.ruleset)),int(a[0]),int(b[0]),int(a[1]),int(b[1]),int(a[2]),int(b[2])],17))
		var decision:=team_decision_text(client.team_result)
		if not decision.is_empty():party_members.add_child(label(decision,15))
		add_team_share(party_members,client.team_result)
	if OS.is_debug_build() and OS.has_feature("android"):report_party_view.call_deferred()
func report_party_view()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not party_open or in_match or not is_instance_valid(party_status):return
	var p:=client.team_party;var view:=get_viewport_rect()
	if not party_status.is_visible_in_tree() or not view.encloses(party_status.get_global_rect()):return
	var joined:=not p.is_empty()
	var count:int=p.get("members",[]).size()
	var result_visible:=false
	if joined:
		for child in party_members.get_children():
			if not child.is_visible_in_tree() or not view.encloses(child.get_global_rect()):return
			if child is Label and child.text.contains("LAST SQUAD MATCH"):result_visible=true
	print("SS_NATIVE_PARTY_VIEW ",int(p.get("size",0))," ",count," ",int(p.get("leader",false))," ",int(p.get("queued",false))," ",int(result_visible))
	for pair in [["PVP_PARTY_CREATE_2",party_create_row.get_child(0)],["PVP_PARTY_CREATE_4",party_create_row.get_child(1)],["PVP_PARTY_CODE",party_code_field],["PVP_PARTY_JOIN",party_join_button],["PVP_PARTY_COPY",party_copy_button],["PVP_PARTY_QUEUE",party_queue_button],["PVP_PARTY_CANCEL",party_cancel_button],["PVP_PARTY_LEAVE",party_leave_button]]:
		if pair[1].is_visible_in_tree() and view.encloses(pair[1].get_global_rect()):report_touch.call_deferred(pair[0],pair[1])
	if result_visible and client.team_result_party_code==str(p.get("code","")):
		var e:=client.team_result
		print("SS_NATIVE_PARTY_RESULT ",int(e.result.team_size)," ",int(e.result.winner)," ",int(e.seat)," ",int(e.delta)," SOLO ",int(client.profile.rating))

func report_team_art(art:TextureRect)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if is_instance_valid(art) and art.is_visible_in_tree() and art.texture.resource_path.ends_with("pvp-team-banner.webp"):
		print("SS_NATIVE_TEAM_ART_VISIBLE ",art.texture.get_width()," ",art.texture.get_height())
	elif is_instance_valid(art) and art.is_visible_in_tree() and art.texture.resource_path.ends_with("pvp-team-victory-painted.webp"):
		print("SS_NATIVE_TEAM_VICTORY_ART ",art.texture.get_width()," ",art.texture.get_height())
	elif is_instance_valid(art) and art.is_visible_in_tree() and art.texture.resource_path.ends_with("pvp-team-regroup-painted.webp"):
		print("SS_NATIVE_TEAM_DEFEAT_ART ",art.texture.get_width()," ",art.texture.get_height())
# Explain the actual server decision, in the same lexicographic order as the
# authoritative team comparison. Active combat time is a tie-break only.
func team_decision_text(e:Dictionary)->String:
	var r:Dictionary=e.get("result",{})
	var n:=int(r.get("team_size",0));var seat:=int(e.get("seat",-1));var winner:=int(r.get("winner",-2))
	if n not in [2,4] or seat<0 or seat>=2*n or winner not in [-1,0,1]:return ""
	var scores=r.get("team_scores",[])
	if not scores is Array or scores.size()!=2:return ""
	for row in scores:
		if not row is Array or row.size()!=3:return ""
		for value in row:
			if not (value is int or value is float) or not is_finite(float(value)) or float(value)!=floorf(float(value)) or value<0:return ""
	var own:=0 if seat<n else 1
	var a:Array=scores[own];var b:Array=scores[1-own]
	for i in range(3):
		if int(a[i])==int(b[i]):continue
		var expected:=own if int(a[i])>int(b[i]) else 1-own
		if r.get("reason")!="score" or expected!=winner:return ""
		return ("WON ON " if winner==own else "LOST ON ")+["WAVES CLEARED","SHRINE HEALTH","MONSTERS DEFEATED"][i]
	if r.get("reason")=="draw" and winner==-1:return "EQUAL TEAM SCORE"
	var times=r.get("team_combat_ticks",[])
	if r.get("reason")!="combat_time" or winner<0 or not times is Array or times.size()!=2:return ""
	for value in times:
		if not (value is int or value is float) or not is_finite(float(value)) or float(value)!=floorf(float(value)) or value<=0:return ""
	if int(times[0])==int(times[1]) or winner!=(0 if int(times[0])<int(times[1]) else 1):return ""
	return "ACTIVE COMBAT TIEBREAK • %.1fs–%.1fs"%[float(times[own])/SiegeRankedDuel.TICK_RATE,float(times[1-own])/SiegeRankedDuel.TICK_RATE]
func team_result_share_text(e:Dictionary)->String:
	var r:Dictionary=e.get("result",{})
	var n:=int(r.get("team_size",0));var seat:=int(e.get("seat",-1))
	var winner:=int(r.get("winner",-2));var scores=r.get("team_scores")
	if n not in [2,4] or seat<0 or seat>=2*n or winner not in [-1,0,1] or not scores is Array or scores.size()!=2:return ""
	if not str(r.get("ruleset","")) in [SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET]:return ""
	for score in scores:
		if not score is Array or score.size()!=3:return ""
		for value in score:
			if not (value is int or value is float) or not is_finite(float(value)) or float(value)!=floorf(float(value)) or value<0:return ""
	var own:=0 if seat<n else 1
	var a:Array=scores[own];var b:Array=scores[1-own]
	var outcome:="DRAW" if winner<0 else ("VICTORY" if winner==own else "DEFEAT")
	var message:="Shadow Siege • %dv%d Ranked • %s\n%s • %+d TEAM RP\nWaves %d–%d • Shrine %d–%d • KOs %d–%d"%[n,n,arena_title(str(r.ruleset)),outcome,int(e.get("delta",0)),int(a[0]),int(b[0]),int(a[1]),int(b[1]),int(a[2]),int(b[2])]
	var decision:=team_decision_text(e)
	if not decision.is_empty():message+="\n"+decision
	if winner==own and r.get("reason") in ["score","combat_time"] and r.get("forfeited_seats",[]).is_empty() and int(a[0])==3*n and int(a[1])==10*n and int(a[2])==30*n:message+="\nPERFECT TEAM DEFENSE • %d/%d shrine"%[10*n,10*n]
	return message
func add_team_share(parent:Control,e:Dictionary)->void:
	var message:=team_result_share_text(e)
	if message.is_empty():return
	var copy:=Button.new();copy.name="CopyTeamResult";copy.text="COPY TEAM RESULT";copy.custom_minimum_size.y=42
	copy.add_theme_font_size_override("font_size",18);style_ranked_action(copy);parent.add_child(copy)
	copy.pressed.connect(func():
		DisplayServer.clipboard_set(message);copy.text="COPIED ✓"
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_TEAM_RESULT_COPIED"))
	if OS.is_debug_build() and OS.has_feature("android"):report_touch.call_deferred("PVP_TEAM_COPY_RESULT",copy)
func team_rank_card(p:Dictionary,standing:Dictionary)->PanelContainer:
	var panel:=PanelContainer.new();panel.name="TeamRankCard"
	var frame:=StyleBoxFlat.new();frame.bg_color=Color("#252033");frame.border_color=Color("#bfa276");frame.set_corner_radius_all(10);frame.set_border_width_all(1)
	frame.content_margin_left=12;frame.content_margin_right=12;frame.content_margin_top=8;frame.content_margin_bottom=8
	panel.add_theme_stylebox_override("panel",frame)
	var row:=HBoxContainer.new();row.add_theme_constant_override("separation",14);panel.add_child(row)
	var crest:=TextureRect.new();crest.name="TeamRankCrest";crest.texture=rank_crest(str(p.tier));crest.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;crest.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;crest.custom_minimum_size=Vector2(76,76);row.add_child(crest)
	var stats:=VBoxContainer.new();stats.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(stats)
	stats.add_child(label("YOU • %s %d RP • %dW/%dL/%dD"%[p.tier,int(p.rating),int(p.wins),int(p.losses),int(p.draws)],20))
	if int(standing.get("team_size",0))==int(p.team_size) and int(standing.get("rating",-1))==int(p.rating):
		var hue:Color=Color.from_string(str({"BRONZE":"#d3a47c","SILVER":"#c0d9ee","GOLD":"#ffd579","PLATINUM":"#88efdb","DIAMOND":"#b7adff","MASTER":"#ff9fd5"}.get(p.tier,"#ffe4b8")),Color.WHITE)
		var place:="RANK #%d / %d"%[int(standing.position),int(standing.population)] if int(standing.position)>0 else "PLAY ONE MATCH TO RANK"
		var goal:="MASTER TIER" if p.tier=="MASTER" else "%d RP TO %s"%[int(standing.remaining),str(standing.next_tier)]
		var summary:=label(place+" • "+goal,17);summary.name="TeamRankSummary";summary.add_theme_color_override("font_color",hue);stats.add_child(summary)
		var bar:=ProgressBar.new();bar.name="TeamRankProgress";bar.show_percentage=false;bar.custom_minimum_size.y=13;bar.min_value=0.0;bar.max_value=1.0;bar.step=0.0
		var fill:=StyleBoxFlat.new();fill.bg_color=hue;fill.set_corner_radius_all(6);bar.add_theme_stylebox_override("fill",fill)
		var bg:=StyleBoxFlat.new();bg.bg_color=Color("#13101e");bg.set_corner_radius_all(6);bar.add_theme_stylebox_override("background",bg)
		bar.value=1.0 if p.tier=="MASTER" else clampf((float(standing.rating)-float(standing.lower))/maxf(1.0,float(standing.next_threshold)-float(standing.lower)),0.0,1.0);stats.add_child(bar)
	return panel
func refresh_team_queue_caption()->void:
	if not team_screen or in_match or party_open or not is_instance_valid(team_status):return
	var waiting:=client.team_queued>0
	if not waiting:
		team_status.text="Choose your team size" if client.team_available else "Connecting to team service…"
		return
	var text:="SEARCHING • %dv%d • %s"%[client.team_queued,client.team_queued,"MIXED" if client.team_queued_mixed else "SAKURA"]
	var info:=client.team_queue_info
	if not info.is_empty():text+=" • %ds • ±%d RP"%[int(info.wait_seconds),int(info.own_radius)]
	team_status.text=text
func refresh_team_lobby()->void:
	if not team_screen or in_match or not is_instance_valid(team_status):return
	var waiting:=client.team_queued>0
	update_team_art(team_art,team_size_choice)
	team_two_button.disabled=not client.team_available or waiting or not client.team_party.is_empty();team_four_button.disabled=not client.team_available or waiting or not client.team_party.is_empty()
	team_cancel_button.visible=waiting and client.team_party.is_empty()
	party_button.visible=client.team_party_available;party_button.disabled=waiting and client.team_party.is_empty();party_button.text="YOUR SQUAD" if not client.team_party.is_empty() else "SQUAD WITH FRIENDS"
	team_mixed_button.visible=client.team_mixed_available;team_mixed_button.disabled=waiting
	if not client.team_mixed_available:team_mixed_choice=false
	team_mixed_button.text="MIXED • 4 ARENAS" if team_mixed_choice else "SAKURA ONLY"
	refresh_team_queue_caption()
	for child in team_rows.get_children():team_rows.remove_child(child);child.queue_free()
	# The previous match receipt remains available on the ladder view,
	# but should not crowd the player's dedicated private history screen.
	if not client.team_result.is_empty() and not team_history_open:
		var result:Dictionary=client.team_result.result;var n:=int(result.team_size);var own:=0 if int(client.team_result.seat)<n else 1
		var caption:="TEAM DRAW" if int(result.winner)<0 else ("TEAM VICTORY" if int(result.winner)==own else "TEAM DEFEAT")
		var scores:Array=result.team_scores;var a:Array=scores[own];var b:Array=scores[1-own]
		team_rows.add_child(label("%dv%d • %s • %+d TEAM RP"%[n,n,caption,int(client.team_result.delta)],23))
		team_rows.add_child(label("%s • Waves %d–%d • Shrine %d–%d • KOs %d–%d"%[arena_title(str(result.ruleset)),int(a[0]),int(b[0]),int(a[1]),int(b[1]),int(a[2]),int(b[2])],18))
		var decision:=team_decision_text(client.team_result)
		if not decision.is_empty():team_rows.add_child(label(decision,16))
		add_team_share(team_rows,client.team_result)
	team_history_button.disabled=not client.team_available or waiting
	if team_history_open:
		team_rows.add_child(label("%dv%d • MY RANKED MATCHES"%[team_size_choice,team_size_choice],22))
		var history:=client.team_history
		if int(history.get("team_size",0))!=team_size_choice:
			team_rows.add_child(label("Loading team results…",18));return
		var rows:Array=history.get("rows",[])
		var streak=history.get("win_streak",{})
		if streak is Dictionary and streak.has("current") and streak.has("best") and int(streak.get("dated_matches",0))>0:
			var now:=int(streak.current);var best:=int(streak.best);var dated:=int(streak.dated_matches)
			if now>=0 and best>=now and best<=dated:
				var streak_line:=label("TEAM WIN STREAK %d • BEST %d"%[now,best],18)
				streak_line.name="TeamHistoryWinStreak"
				streak_line.add_theme_color_override("font_color",Color("#f8d38f"))
				streak_line.tooltip_text="Only dated results in this team mode count. Earlier unordered matches are excluded."
				team_rows.add_child(streak_line)
		if rows.is_empty():team_rows.add_child(label("No recorded team matches yet.",18))
		for record in rows:
			var top:=label("%s • %s • %+d TEAM RP"%[str(record.outcome).to_upper(),str(record.arena) if not str(record.arena).is_empty() else "Arena not recorded",int(record.delta)],19)
			top.add_theme_color_override("font_color",Color("#9de9b5") if record.outcome=="win" else Color("#e8a3bd") if record.outcome=="loss" else Color("#bcd6f3"));team_rows.add_child(top)
			var a:Array=record.own_score;var b:Array=record.rival_score
			team_rows.add_child(label("Waves %d–%d • Shrine %d–%d • KOs %d–%d • %d RP after"%[int(a[0]),int(b[0]),int(a[1]),int(b[1]),int(a[2]),int(b[2]),int(record.rating_after)],15))
		if int(history.get("legacy_count",0))>0:team_rows.add_child(label("%d older ranked matches retained without trustworthy order."%int(history.legacy_count),16))
		var records=history.get("arena_records",{})
		var record_rows=records.get("rows",[]) if records is Dictionary else []
		if record_rows is Array and not record_rows.is_empty():
			var record_title:=label("%dv%d • YOUR ARENA RECORDS"%[team_size_choice,team_size_choice],21)
			record_title.name="TeamHistoryArenaRecords";record_title.add_theme_color_override("font_color",Color("#f8d38f"));team_rows.add_child(record_title)
			var row_index:=0
			for row in record_rows:
				if not row is Dictionary or str(row.get("arena","")) not in ["Sakura Crossroads","Moonbridge","Thunderforge","Clockwork Gauntlet"]:continue
				var panel:=PanelContainer.new()
				var frame:=StyleBoxFlat.new();frame.bg_color=Color("#22182d");frame.border_color=Color("#b5d9e0");frame.set_corner_radius_all(7);frame.border_width_left=3
				frame.content_margin_left=8;frame.content_margin_right=8;frame.content_margin_top=5;frame.content_margin_bottom=5
				panel.add_theme_stylebox_override("panel",frame);team_rows.add_child(panel)
				var box:=VBoxContainer.new();box.add_theme_constant_override("separation",2);panel.add_child(box)
				box.add_child(label(str(row.arena).to_upper(),18))
				var stats_line:=label("%dW / %dL / %dD • %+d TEAM RP"%[int(row.get("wins",0)),int(row.get("losses",0)),int(row.get("draws",0)),int(row.get("rp",0))],17)
				stats_line.name="TeamArenaStat_%d"%row_index;box.add_child(stats_line);row_index+=1
		return
	team_rows.add_child(label("%dv%d SEASON LADDER"%[team_size_choice,team_size_choice],22))
	if int(client.team_profile.get("team_size",0))==team_size_choice:
		var card:=team_rank_card(client.team_profile,client.team_standing)
		team_rows.add_child(card)
		if OS.is_debug_build() and OS.has_feature("android"):report_team_rank_card.call_deferred(card)
		if client.team_ladder_rows.is_empty():team_rows.add_child(label("The season is waiting for its first ranked match.",18))
		for row in client.team_ladder_rows:team_rows.add_child(ladder_entry(row))
	else:team_rows.add_child(label("Select a ladder to see ranked teams.",18))
func report_team_rank_card(card:PanelContainer)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(card) or not card.is_visible_in_tree() or not is_instance_valid(team_scroll):return
	var summary:=card.find_child("TeamRankSummary",true,false) as Label
	if summary==null or not team_scroll.get_global_rect().encloses(summary.get_global_rect()):return
	if int(client.team_standing.get("team_size",0))!=team_size_choice:return
	print("SS_NATIVE_TEAM_RANK_CARD ",team_size_choice," ",int(client.team_standing.get("rating",0))," ",int(client.team_standing.get("remaining",0)))
func report_team_history(e:Dictionary)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not team_history_open or not team_screen or in_match or not is_instance_valid(team_rows) or not is_instance_valid(team_scroll):return
	var heading_text:="%dv%d • MY RANKED MATCHES"%[team_size_choice,team_size_choice]
	for row in team_rows.get_children():
		if row is Label and row.text==heading_text and row.is_visible_in_tree() and row.get_global_rect().intersects(team_scroll.get_global_rect()):
			print("SS_NATIVE_TEAM_HISTORY_VISIBLE ",int(e.get("size",0))," ",e.history.rows.size());break
	var view:=team_scroll.get_global_rect()
	var streak:=team_rows.find_child("TeamHistoryWinStreak",true,false) as Label
	var recorded=e.history.get("win_streak",{})
	if is_instance_valid(streak) and streak.is_visible_in_tree() and view.encloses(streak.get_global_rect()) and recorded is Dictionary:
		if streak.text=="TEAM WIN STREAK %d • BEST %d"%[int(recorded.get("current",0)),int(recorded.get("best",0))]:
			print("SS_NATIVE_TEAM_HISTORY_STREAK ",team_size_choice," ",int(recorded.current)," ",int(recorded.best))
	var arena_records=e.history.get("arena_records",{})
	var record_rows=arena_records.get("rows",[]) if arena_records is Dictionary else []
	var stat:=team_rows.find_child("TeamArenaStat_0",true,false) as Label
	if is_instance_valid(stat) and stat.is_visible_in_tree() and view.encloses(stat.get_global_rect()) and record_rows is Array and not record_rows.is_empty():
		var first:Dictionary=record_rows[0]
		if stat.text=="%dW / %dL / %dD • %+d TEAM RP"%[int(first.wins),int(first.losses),int(first.draws),int(first.rp)]:
			print("SS_NATIVE_TEAM_ARENA_RECORD_VISIBLE ",team_size_choice," ",first.arena," ",int(first.wins)," ",int(first.losses)," ",int(first.draws)," ",int(first.rp))
	report_touch.call_deferred("PVP_TEAM_HISTORY_LIST",team_scroll)
func report_team_result(e:Dictionary)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not team_screen or in_match or not is_instance_valid(team_rows) or team_rows.get_child_count()<2:return
	var result_label:=team_rows.get_child(0) as Label
	if result_label==null or not result_label.is_visible_in_tree() or not is_instance_valid(team_scroll) or not result_label.get_global_rect().intersects(team_scroll.get_global_rect()) or not result_label.text.contains("TEAM RP"):return
	var r:Dictionary=e.result
	print("SS_NATIVE_TEAM_RESULT_VISIBLE ",int(r.team_size)," ",int(r.winner)," ",int(e.seat)," ",int(e.delta))
func aid_partner_name(seat:int)->String:
	var profiles:=team_profiles_for_battle()
	if seat<0 or seat>=profiles.size():return "Teammate"
	var name_text:=str(profiles[seat].get("name","Teammate")).strip_edges().replace("\n"," ").replace("\r"," ")
	return name_text.left(17)+("…" if name_text.length()>17 else "") if not name_text.is_empty() else "Teammate"
func eligible_aid_seats()->Array[int]:
	var seats:Array[int]=[]
	if not team_battle:return seats
	var support=battle_state().get("support",{})
	if not support is Dictionary:return seats
	var targets=support.get("targets",[])
	if not targets is Array:return seats
	for target in targets:
		if target is int or target is float:seats.append(int(target))
	return seats
func send_team_aid(seat:int)->void:
	if team_battle and seat in eligible_aid_seats():battle_action("support",{"ally":seat})
func practice_active_allies()->Array[int]:
	var seats:Array[int]=[]
	if team_practice==null or team_practice.game.finished or not team_practice.game.board_for(0).phase in ["won","lost"]:return seats
	for seat in range(1,team_practice.game.team_size):
		if team_practice.game.board_for(seat).phase in ["build","wave"]:seats.append(seat)
	return seats
func cycle_practice_spectator()->void:
	var seats:=practice_active_allies()
	var i:=seats.find(practice_spectator_seat)+1
	practice_spectator_seat=seats[i] if i<seats.size() else -1
	practice_spectator_projectile=false
	selected_cell=Vector2i(-1,-1);mode="build"
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_PRACTICE_WATCH ",practice_spectator_seat)
	refresh_match()
func cycle_online_watch()->void:
	if team_practice!=null or not team_battle or client.team_watch_requested!=-2:return
	var seats:=client.team_watchable()
	var index:=seats.find(client.team_watch_target)+1
	var target:=seats[index] if index<seats.size() else -1
	if client.request_team_watch(target):
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ONLINE_WATCH_REQUEST ",target)
		selected_cell=Vector2i(-1,-1);mode="build";refresh_match()
func select_team_aid()->void:
	if team_practice!=null and team_practice.game.board_for(0).phase in ["won","lost"]:
		cycle_practice_spectator();return
	if team_practice==null and team_battle and battle_state().get("phase") in ["won","lost"]:
		cycle_online_watch();return
	var targets:=eligible_aid_seats()
	if targets.is_empty():return
	if targets.size()==1:send_team_aid(targets[0]);return
	team_aid_menu.clear()
	for seat in targets:
		var name_text:String=str(team_profiles_for_battle()[seat].name) if seat>=0 and seat<team_profiles_for_battle().size() else "Ally %d"%(seat+1)
		team_aid_menu.add_item("Aid "+name_text,seat)
	team_aid_menu.popup_on_parent(Rect2i(Vector2i(team_aid_button.get_global_rect().position)-Vector2i(0,120),Vector2i(280,120)))
func close_team_details()->void:
	if is_instance_valid(team_details):
		# Release touch capture immediately, before the deferred node deletion.
		team_details.hide();team_details.mouse_filter=Control.MOUSE_FILTER_IGNORE;team_details.queue_free()
	team_details=null;team_detail_clock=null;team_detail_close=null;team_detail_values.clear();team_ping_status=null;team_ping_buttons.clear()
	if OS.is_debug_build() and OS.has_feature("android") and in_match:
		print("SS_NATIVE_TEAM_DETAILS_CLOSED")
		report_pads.call_deferred()
func team_ping_enabled(s:Dictionary)->bool:
	return in_match and team_battle and team_practice==null and s.get("ping_supported",false)==true
func team_ping_can_send(s:Dictionary)->bool:
	return team_ping_enabled(s) and battle_connected() and not battle_pending() and s.get("phase") in ["build","wave"] and not s.get("forfeited",false) and int(s.get("ping_wait_ticks",0))<=0
func team_ping_availability(s:Dictionary)->String:
	if not team_ping_enabled(s):return ""
	if not battle_connected():return "RECONNECT"
	if s.get("phase") not in ["build","wave"] or s.get("forfeited",false):return "UNAVAILABLE"
	if battle_pending():return "ACTION PENDING"
	var remaining:=maxi(0,int(s.get("ping_wait_ticks",0)))
	if remaining>0:return "READY IN %ds"%ceili(float(remaining)/SiegeRankedDuel.TICK_RATE)
	return "READY"
func send_team_ping(kind:String)->void:
	if kind not in TEAM_PING_LABELS or not team_ping_can_send(battle_state()):return
	if battle_action("ping",{"kind":kind}):close_team_details()
func team_ping_text(s:Dictionary)->String:
	if not team_ping_enabled(s):return ""
	var chosen:=SiegeRankedArena.active_team_ping(s)
	if chosen.is_empty():return ""
	var size:=int(s.team_size);var seat:=int(chosen.seat)
	return "%s • %s"%["YOU" if seat==int(s.get("seat",-1)) else "ALLY %d"%(seat%size+1),TEAM_PING_LABELS[str(chosen.kind)]]
func create_team_ping_banner()->void:
	if not team_ping_enabled(battle_state()):return
	team_ping_panel=PanelContainer.new();team_ping_panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	team_ping_panel.position=Vector2(9,9);team_ping_panel.z_index=7;team_ping_panel.custom_minimum_size=Vector2(210,35)
	team_ping_panel.add_theme_stylebox_override("panel",premium_button_frame(Color(.87,.94,1.0)))
	arena_camera.add_child(team_ping_panel)
	team_ping_banner=label("",17);team_ping_banner.mouse_filter=Control.MOUSE_FILTER_IGNORE
	team_ping_banner.autowrap_mode=TextServer.AUTOWRAP_OFF
	team_ping_banner.add_theme_color_override("font_color",Color("#d0f5e8"))
	team_ping_panel.add_child(team_ping_banner);team_ping_panel.hide()
func refresh_team_ping_banner(s:Dictionary)->void:
	if not is_instance_valid(team_ping_panel):return
	var value:=team_ping_text(s)
	team_ping_banner.text=value;team_ping_panel.visible=not value.is_empty()
	if OS.is_debug_build() and OS.has_feature("android") and value!=reported_ping_text:
		reported_ping_text=value;print("SS_NATIVE_TEAM_PING_BANNER ",value)
func create_online_watch_badge()->void:
	if not team_battle or team_practice!=null or battle_state().get("watch_supported",false)!=true:return
	online_watch_badge=PanelContainer.new();online_watch_badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
	online_watch_badge.z_index=8;online_watch_badge.custom_minimum_size=Vector2(200,33)
	online_watch_badge.add_theme_stylebox_override("panel",premium_button_frame(Color(.70,.95,1.0)))
	arena_camera.add_child(online_watch_badge)
	online_watch_badge_text=label("",16);online_watch_badge_text.mouse_filter=Control.MOUSE_FILTER_IGNORE
	online_watch_badge_text.autowrap_mode=TextServer.AUTOWRAP_OFF
	online_watch_badge_text.add_theme_color_override("font_color",Color("#a9f9ff"))
	online_watch_badge.add_child(online_watch_badge_text);online_watch_badge.hide()
	arena_camera.resized.connect(position_online_watch_badge)
func position_online_watch_badge()->void:
	if is_instance_valid(online_watch_badge) and is_instance_valid(arena_camera):
		online_watch_badge.position=Vector2(9,maxf(0.0,arena_camera.size.y-43.0))
func refresh_online_watch_badge(seat:int)->void:
	if not is_instance_valid(online_watch_badge):return
	online_watch_badge.visible=seat>=0
	if seat>=0:
		var number:=seat%int(client.team_state.team_size)+1
		online_watch_badge_text.text="ALLY %d • READ ONLY"%number
		position_online_watch_badge()
	if seat!=online_watch_badge_seat:
		online_watch_badge_seat=seat
		if OS.is_debug_build() and OS.has_feature("android"):report_online_watch_badge.call_deferred(seat)
func report_online_watch_badge(seat:int)->void:
	await get_tree().process_frame;await get_tree().process_frame
	await get_tree().create_timer(.35).timeout
	if not in_match or not is_instance_valid(online_watch_badge) or online_watch_badge_seat!=seat:return
	if seat<0:
		if not online_watch_badge.visible and int(arena.state.get("seat",-2))==int(client.team_state.seat):print("SS_NATIVE_ONLINE_WATCH_OWN_VISIBLE ",int(arena.state.seat)," ",int(arena.state.gold)," ",arena.state.towers.size())
		return
	if online_watch_badge.is_visible_in_tree() and arena_camera.get_global_rect().encloses(online_watch_badge.get_global_rect()) and int(arena.state.get("seat",-1))==seat and action_summary.text.contains("READ ONLY"):
		print("SS_NATIVE_ONLINE_WATCH_BADGE ",seat," ",int(arena.state.gold)," ",arena.state.towers.size())
func show_team_details()->void:
	if not team_battle or not in_match or is_instance_valid(team_details):return
	var s:=battle_state()
	team_details=Control.new();add_child(team_details);team_details.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);team_details.mouse_filter=Control.MOUSE_FILTER_STOP
	var shade:=ColorRect.new();shade.color=Color(.035,.024,.07,.84);team_details.add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var middle:=CenterContainer.new();team_details.add_child(middle);middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card:=PanelContainer.new();card.custom_minimum_size.x=minf(610.0,maxf(280.0,get_viewport_rect().size.x-40.0))
	var frame:=StyleBoxFlat.new();frame.bg_color=Color("#191323");frame.border_color=Color("#cba979");frame.set_border_width_all(2);frame.set_corner_radius_all(14);frame.content_margin_left=16;frame.content_margin_right=16;frame.content_margin_top=12;frame.content_margin_bottom=12
	card.add_theme_stylebox_override("panel",frame);middle.add_child(card)
	var body:=VBoxContainer.new();body.add_theme_constant_override("separation",5);card.add_child(body)
	body.add_child(label("LIVE TEAM SCOREBOARD",25))
	team_detail_clock=label("",17);body.add_child(team_detail_clock)
	var own:=int(s.team)
	for side in [own,1-own]:
		var title:=label("YOUR TEAM" if side==own else "RIVALS",21);title.add_theme_color_override("font_color",Color("#9de9b5") if side==own else Color("#e8a3bd"));body.add_child(title)
		for member in s.members:
			if int(member.team)!=side:continue
			var seat:=int(member.seat);var row:=label("",17);row.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT;row.custom_minimum_size.y=30;body.add_child(row);team_detail_values[seat]=row
	if team_ping_enabled(s):
		team_ping_status=label("",17);team_ping_status.custom_minimum_size.y=24;body.add_child(team_ping_status)
		team_ping_status.tooltip_text="Only teammates see these signals. Four seconds between sends; no gold or rank cost."
		var commands:=GridContainer.new();commands.columns=2;body.add_child(commands)
		for kind in TEAM_PING_LABELS:
			var command:=button(commands,TEAM_PING_LABELS[kind],send_team_ping.bind(kind))
			command.custom_minimum_size.y=36;command.add_theme_font_size_override("font_size",16);style_ranked_action(command)
			team_ping_buttons[kind]=command
	team_detail_close=button(body,"BACK TO BATTLE",close_team_details);team_detail_close.custom_minimum_size.y=46;style_ranked_primary(team_detail_close)
	refresh_team_details(s)
	if OS.is_debug_build() and OS.has_feature("android"):
		report_team_details.call_deferred();report_touch.call_deferred("PVP_TEAM_DETAILS_CLOSE",team_detail_close)
		for kind in team_ping_buttons:report_touch.call_deferred("PVP_TEAM_PING_"+str(kind).to_upper(),team_ping_buttons[kind])
func report_team_details()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(team_details):return
	var count:=0
	for row in team_detail_values.values():
		if row.is_visible_in_tree() and Rect2(Vector2.ZERO,get_viewport_rect().size).encloses(row.get_global_rect()):count+=1
	print("SS_NATIVE_TEAM_DETAILS_VISIBLE ",count)
func refresh_team_details(s:Dictionary)->void:
	if not is_instance_valid(team_details):return
	for command in team_ping_buttons.values():command.disabled=not team_ping_can_send(s)
	if is_instance_valid(team_ping_status):
		var available:=team_ping_availability(s)
		team_ping_status.text="ALLIED CALLOUT • "+available
		update_hud_tint(team_ping_status,Color("#9de9b5") if available=="READY" else Color("#ffd579"))
	if is_instance_valid(team_detail_clock):
		if s.get("phase")=="build":
			var seconds:=ceili(float(s.get("build_ticks",0))/SiegeRankedDuel.TICK_RATE)
			team_detail_clock.text="PREPARE • %ds LEFT • BATTLE CONTINUES"%seconds
			update_hud_tint(team_detail_clock,Color("#f19fa7") if seconds<=5 else Color("#ffd579"))
		else:
			team_detail_clock.text="BATTLE CONTINUES • WAVE %d/3"%int(s.get("wave",0))
			update_hud_tint(team_detail_clock,Color("#b5d9e0"))
	for member in s.get("members",[]):
		var seat:=int(member.seat)
		if not team_detail_values.has(seat):continue
		var row:Label=team_detail_values[seat]
		var name_text:String=str(team_profiles_for_battle()[seat].name) if seat>=0 and seat<team_profiles_for_battle().size() else "Player"
		var phase_text:=str(member.phase).to_upper()
		if member.phase=="build" and int(member.team)==int(s.team) and member.has("build_ticks"):
			phase_text="BUILD %ds"%ceili(float(member.build_ticks)/SiegeRankedDuel.TICK_RATE)
		if int(member.get("offline_ticks",0))>0:phase_text="RECONNECT %ds"%ceili(float(member.offline_ticks)/30.0)
		var score:Array=member.score
		row.text="%s%s • W%d • %dHP • %dKO • %s"%[name_text," (YOU)" if seat==int(s.seat) else "",int(score[0]),int(score[1]),int(score[2]),phase_text]
func show_match()->void:
	online_watch_reported=-1;online_watch_projectile=false;online_watch_button_reported=false
	in_match=true;reported_aid_ready_wave=-1;reconnect_attempts=0;reconnect_after=0.0;reported_towers.clear();reported_projectile=false;reported_effect=false;reported_phase="";reported_priority.clear();reported_level.clear();reported_boss_hud.clear();reported_rival_rank=false;selected_cell=Vector2i(-1,-1);selected_kind="spirit";mode="build";new_layout();heading(("CLASSIC TD %dv%d • %sAI • NO RP"%[int(battle_state().get("team_size",0)),int(battle_state().get("team_size",0)),"VETERAN " if practice_bot_level=="veteran" else ""]) if team_practice!=null else "%dv%d • %s"%[int(battle_state().get("team_size",0)),int(battle_state().get("team_size",0)),arena_title(str(battle_state().get("ruleset",""))).to_upper()] if team_battle else (("LIVE DUEL" if battle_state().get("ruleset")==SiegeRankedDuel.RULESET else arena_title(str(battle_state().get("ruleset"))).to_upper()+" • RANKED") if client.match_ranked else ("FRIEND DUEL" if battle_state().get("ruleset")==SiegeRankedDuel.RULESET else arena_title(str(battle_state().get("ruleset"))).to_upper()+" • DUEL")),int(battle_state().get("practice_variant",0)) if team_practice!=null else 0)
	create_combat_resources()
	var rival_row:=HBoxContainer.new();rival_row.add_theme_constant_override("separation",5);layout.add_child(rival_row)
	opponent_summary=label("",20);opponent_summary.size_flags_horizontal=Control.SIZE_EXPAND_FILL;rival_row.add_child(opponent_summary)
	rival_rank_row=HBoxContainer.new();rival_rank_row.add_theme_constant_override("separation",2);rival_row.add_child(rival_rank_row)
	rival_rank_crest=TextureRect.new();rival_rank_crest.custom_minimum_size=Vector2(30,30);rival_rank_crest.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;rival_rank_crest.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;rival_rank_row.add_child(rival_rank_crest)
	rival_rank_text=label("",15);rival_rank_text.autowrap_mode=TextServer.AUTOWRAP_OFF;rival_rank_text.add_theme_color_override("font_color",Color("#ffe0a4"));rival_rank_row.add_child(rival_rank_text)
	rival_rank_row.hide()
	time_summary=label("",18);time_summary.custom_minimum_size.y=26
	team_details_button=null
	var team_bar:=HBoxContainer.new();team_bar.add_theme_constant_override("separation",5);layout.add_child(team_bar)
	time_summary.size_flags_horizontal=Control.SIZE_EXPAND_FILL;team_bar.add_child(time_summary)
	arena_zoom_button=button(team_bar,"ZOOM +",toggle_arena_zoom);arena_zoom_button.custom_minimum_size=Vector2(112,48);arena_zoom_button.size_flags_horizontal=Control.SIZE_SHRINK_END;arena_zoom_button.add_theme_font_size_override("font_size",19);style_ranked_action(arena_zoom_button)
	arena_zoom_button.tooltip_text="Zoom into the real arena. Drag to look around, tap and release to act."
	if team_battle:
		team_details_button=button(team_bar,"TEAMS",show_team_details);team_details_button.custom_minimum_size=Vector2(86,48);team_details_button.size_flags_horizontal=Control.SIZE_SHRINK_END;team_details_button.add_theme_font_size_override("font_size",15);style_ranked_action(team_details_button)
	wave_forecast=label("",18);wave_forecast.custom_minimum_size.y=26;wave_forecast.add_theme_color_override("font_color",Color("#b5d9e0"));layout.add_child(wave_forecast)
	arena=SiegeRankedArena.new();arena.visual_quality=visual_quality;arena.setup(catalog,str(battle_state().get("ruleset",SiegeRankedDuel.RULESET)))
	arena_camera=ARENA_CAMERA.new();arena_camera.size_flags_vertical=Control.SIZE_EXPAND_FILL
	layout.add_child(arena_camera);arena_camera.setup(arena,team_practice!=null);arena.tile_pressed.connect(tile_pressed)
	arena_camera.auto_zoomed.connect(func():
		if is_instance_valid(arena_zoom_button):arena_zoom_button.text="ZOOM −"
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_PVP_CAMERA_ZOOM ",roundi(arena_camera.zoom*100)," ",roundi(arena.size.x)," ",roundi(arena.size.y)))
	create_team_ping_banner();create_online_watch_badge()
	arena_camera.map_navigated.connect(func():
		if OS.is_debug_build() and OS.has_feature("android"):
			print("SS_NATIVE_PVP_MINIMAP_NAV ",roundi(arena.position.x)," ",roundi(arena.position.y));report_pads.call_deferred())
	arena.camera_gesture_finished.connect(func():
		if OS.is_debug_build() and OS.has_feature("android"):
			print("SS_NATIVE_PVP_CAMERA_PAN ",roundi(arena.position.x)," ",roundi(arena.position.y));report_pads.call_deferred())
	var roster_grid:=GridContainer.new();roster_grid.columns=4;layout.add_child(roster_grid)
	roster.clear()
	for kind in SiegeRankedDuel.KIT:
		var spec:Dictionary=catalog.towers[kind]
		var short_name:String={"blade":"Blade","frost":"Frost","spirit":"Archer","flame":"Ember","prism":"Prism","tide":"Tide","glacier":"Glacier","thunder":"Thunder"}.get(kind,spec.name)
		var b:=button(roster_grid,"%s\n%d G"%[short_name,spec.cost],func():selected_kind=kind;selected_cell=Vector2i(-1,-1);mode="build";refresh_match())
		b.custom_minimum_size=Vector2(0,82);b.add_theme_font_size_override("font_size",16);b.toggle_mode=true
		b.icon=arena.roster_portrait(kind);b.expand_icon=true;b.add_theme_constant_override("icon_max_width",54)
		b.tooltip_text="%s • %s • %d G"%[spec.name,str(catalog.get("roles",{}).get(kind,"damage")).capitalize(),int(spec.cost)]
		for state in ["normal","hover","pressed","disabled"]:b.add_theme_stylebox_override(state,roster_frame(kind,state))
		roster[kind]=b
	var actions:=HBoxContainer.new();layout.add_child(actions)
	ready_button=button(actions,"READY",func():battle_action("ready"))
	upgrade_button=button(actions,"UPGRADE",func():cell_action("upgrade"))
	SiegeGuardianTierFX.configure_upgrade_button(upgrade_button)
	sell_button=button(actions,"SELL",func():cell_action("sell"))
	priority_button=button(actions,"TARGET",cycle_target)
	var hero_row:=HBoxContainer.new();layout.add_child(hero_row)
	move_button=button(hero_row,"MOVE HERO",func():mode="move" if mode!="move" else "build";refresh_match())
	spell_button=button(hero_row,"DRAGON SLASH",func():mode="cast" if mode!="cast" else "build";refresh_match())
	team_aid_button=null;team_aid_menu=null
	if team_battle:
		team_aid_button=button(hero_row,"AID 75→60G",select_team_aid);team_aid_button.add_theme_font_size_override("font_size",17)
		team_aid_button.tooltip_text="Send 60 gold to a teammate for 75 gold after a cleared wave. Once sent and received per player per preparation."
		style_ranked_action(team_aid_button)
		team_aid_menu=PopupMenu.new();team_aid_button.add_child(team_aid_menu);team_aid_menu.id_pressed.connect(send_team_aid)

	for action in [ready_button,upgrade_button,sell_button,priority_button,move_button,spell_button]:style_ranked_action(action)
	action_summary=label("",20);layout.add_child(action_summary)
	refresh_match()
	if team_battle:report_touch.call_deferred("PVP_TEAMS",team_details_button)
	report_touch.call_deferred("PVP_ZOOM",arena_zoom_button)
	report_touch.call_deferred("PVP_READY",ready_button)
	report_touch.call_deferred("PVP_MOVE",move_button)
	report_touch.call_deferred("PVP_PRIORITY",priority_button)
	report_touch.call_deferred("PVP_UPGRADE",upgrade_button)
	for kind in roster:report_touch.call_deferred("PVP_ROSTER_"+kind.to_upper(),roster[kind])
	report_pads.call_deferred()
func toggle_arena_zoom()->void:
	if not in_match or not is_instance_valid(arena_camera):return
	var enabled:bool=arena_camera.zoom<=1.0
	var focus:=Vector2(.5,.5)
	if selected_cell.x>=0:focus=(Vector2(selected_cell)+Vector2(.5,.5))/Vector2(10,8)
	elif not arena.state.get("hero",{}).is_empty():focus=(Vector2(float(arena.state.hero.x),float(arena.state.hero.y))+Vector2(.5,.5))/Vector2(10,8)
	arena_camera.set_zoom(enabled,focus)
	arena_zoom_button.text="ZOOM −" if enabled else "ZOOM +"
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_PVP_CAMERA_ZOOM ",roundi(arena_camera.zoom*100)," ",roundi(arena.size.x)," ",roundi(arena.size.y))
		if enabled:
			report_touch.call_deferred("PVP_MINIMAP",arena_camera.minimap)
			report_touch.call_deferred("PVP_MINIMAP_CORNER",arena_camera.minimap,arena_camera.minimap.size-Vector2(12,12))
		report_pads.call_deferred()
# Shared with the native regression suite. Construct a typed list explicitly:
# a conditional array literal is untyped at runtime on Godot 4.8 Android.
func mobile_pad_targets()->Array[Vector2i]:
	var pads:Array[Vector2i]=[]
	if battle_state().get("ruleset")==SiegeRankedDuel.CLOCKWORK_RULESET:
		pads.assign([Vector2i(3,2),Vector2i(4,2),Vector2i(1,1),Vector2i(6,4),Vector2i(0,4),Vector2i(4,5),Vector2i(8,1)])
	elif battle_state().get("ruleset")==SiegeRankedDuel.THUNDERFORGE_RULESET:
		pads.assign([Vector2i(3,2),Vector2i(4,2),Vector2i(7,2),Vector2i(7,3),Vector2i(4,4),Vector2i(6,5),Vector2i(8,1)])
	elif battle_state().get("ruleset")==SiegeRankedDuel.MOONBRIDGE_RULESET:
		pads.assign([Vector2i(3,2),Vector2i(4,5),Vector2i(6,3),Vector2i(6,4),Vector2i(7,2)])
	else:
		pads.assign([Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)])
	var legal:Array[Vector2i]=[]
	if not is_instance_valid(arena):return legal
	for cell in pads:
		if not arena.blocked.has(cell) and not arena.terrain.road_coverage.has(cell):legal.append(cell)
	return legal
func mobile_tactical_targets()->Array[Vector2i]:
	if battle_state().get("ruleset")==SiegeRankedDuel.CLOCKWORK_RULESET:
		var clock:=mobile_pad_targets()
		for cell in [Vector2i(3,3),Vector2i(7,2)]:
			if not arena.blocked.has(cell) and not arena.terrain.road_coverage.has(cell):clock.append(cell)
		return clock
	if battle_state().get("ruleset")==SiegeRankedDuel.THUNDERFORGE_RULESET:
		var forge:=mobile_pad_targets()
		for cell in [Vector2i(3,4),Vector2i(9,3)]:
			if not arena.blocked.has(cell) and not arena.terrain.road_coverage.has(cell):forge.append(cell)
		return forge
	if battle_state().get("ruleset")!=SiegeRankedDuel.RULESET:return mobile_pad_targets()
	var candidates:Array[Vector2i]=[Vector2i(4,2),Vector2i(5,2),Vector2i(7,2),Vector2i(7,0),Vector2i(2,3),Vector2i(4,3),Vector2i(5,3),Vector2i(8,0),Vector2i(8,2)]
	var legal:Array[Vector2i]=[]
	if not is_instance_valid(arena):return legal
	for cell in candidates:
		if not arena.blocked.has(cell) and not arena.terrain.road_coverage.has(cell):legal.append(cell)
	return legal
func visible_resource_card_count()->int:
	var visible_cards:=0
	for card in resource_cards.values():
		if card.is_visible_in_tree() and Rect2(Vector2.ZERO,get_viewport_rect().size).encloses(card.get_global_rect()):visible_cards+=1
	return visible_cards
func report_pads()->void:
	if not OS.is_debug_build() or not OS.has_feature("android"):return
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(.3).timeout
	if not is_instance_valid(arena) or not arena.is_visible_in_tree():return
	for cell in mobile_pad_targets():
		if is_instance_valid(arena_camera) and not arena_camera.visible_cell(cell):continue
		var p:Vector2=arena.get_screen_transform()*arena.point(Vector2(cell))
		print("SS_NATIVE_TOUCH PVP_PAD_",cell.x,"_",cell.y," ",roundi(p.x)," ",roundi(p.y))
	for cell in mobile_tactical_targets():
		if is_instance_valid(arena_camera) and not arena_camera.visible_cell(cell):continue
		var p:Vector2=arena.get_screen_transform()*arena.point(Vector2(cell))
		print("SS_NATIVE_TOUCH PVP_TACTICAL_PAD_",cell.x,"_",cell.y," ",roundi(p.x)," ",roundi(p.y))
	var road:=arena.get_screen_transform()*arena.point(Vector2(4,0))
	if arena.terrain.road_coverage.has(Vector2i(4,0)) and (not is_instance_valid(arena_camera) or arena_camera.visible_cell(Vector2i(4,0))):print("SS_NATIVE_TOUCH PVP_ROAD_4_0 ",roundi(road.x)," ",roundi(road.y))
	if arena.terrain.road_coverage.has(Vector2i(8,3)) and (not is_instance_valid(arena_camera) or arena_camera.visible_cell(Vector2i(8,3))):
		var forge_road:=arena.get_screen_transform()*arena.point(Vector2(8,3))
		print("SS_NATIVE_TOUCH PVP_ROAD_8_3 ",roundi(forge_road.x)," ",roundi(forge_road.y))
	if arena.terrain.road_coverage.has(Vector2i(6,2)) and (not is_instance_valid(arena_camera) or arena_camera.visible_cell(Vector2i(6,2))):
		var clock_road:=arena.get_screen_transform()*arena.point(Vector2(6,2))
		print("SS_NATIVE_TOUCH PVP_ROAD_6_2 ",roundi(clock_road.x)," ",roundi(clock_road.y))
	var visible_cards:=visible_resource_card_count()
	if visible_cards==4:print("SS_NATIVE_PVP_RESOURCE_HUD ",visible_cards)
func own_tower(cell:Vector2i)->Dictionary:
	for t in battle_state().get("towers",[]):
		if int(t.x)==cell.x and int(t.y)==cell.y:return t
	return {}
func cell_action(op:String)->void:
	if not own_tower(selected_cell).is_empty():battle_action(op,{"x":selected_cell.x,"y":selected_cell.y})
func cycle_target()->void:
	var t:=own_tower(selected_cell)
	if t.is_empty():return
	var priority:String=SiegeBattle.PRIORITIES[(SiegeBattle.PRIORITIES.find(t.priority)+1)%SiegeBattle.PRIORITIES.size()]
	battle_action("priority",{"x":selected_cell.x,"y":selected_cell.y,"priority":priority})
func tile_pressed(cell:Vector2i)->void:
	if practice_spectator_seat>=0 or (team_battle and battle_state().get("phase") in ["won","lost"]):return
	if battle_pending():return
	if mode in ["move","cast"]:
		if battle_action(mode,{"x":cell.x,"y":cell.y}):mode="build"
	else:
		selected_cell=cell
		if own_tower(cell).is_empty():battle_action("place",{"x":cell.x,"y":cell.y,"kind":selected_kind})
	refresh_match()
# Same progress ordering as the authoritative duel; this describes the
# CURRENT score only, not a final result or a combat-time prediction.
func score_lead(own:Array,rival:Array)->int:
	for i in range(3):
		if int(own[i])>int(rival[i]):return 1
		if int(own[i])<int(rival[i]):return -1
	return 0
func render_forecast(s:Dictionary)->void:
	var pending:Array=s.get("pending_lanes",[])
	var active:Array=s.get("active_lanes",[])
	wave_forecast.visible=pending.size()==2
	if not wave_forecast.visible:return # Older test server: no invented data.
	var header:="NEXT W%d  •  A %d / B %d"%[int(s.wave)+1,int(pending[0]),int(pending[1])] if s.phase=="build" else "INCOMING  A %d / B %d"%[int(pending[0]),int(pending[1])]
	var details:Array[String]=[]
	var forecast_tint:=Color("#b5d9e0")
	if s.phase=="build":
		var warnings:Array[String]=[]
		# Prioritize real support, shield and heavy threats over basic scouts.
		for kind in ["chronarch","tempest","titan","hourglass","cog","warden","scarab","healer","hound","shield","armor","swift","scout"]:
			for row in s.get("forecast",[]):
				if row.type!=kind:continue
				var name:String=str(catalog.enemies[kind].name)
				details.append("%s ×%d • A %d / B %d"%[name,int(row.count),int(row.lanes[0]),int(row.lanes[1])])
				if warnings.size()<2:warnings.append("%s ×%d"%[name,int(row.count)])
		var tempest_forecast:=false
		for row in s.get("forecast",[]):
			if row.type=="tempest":
				tempest_forecast=true
				header+=" • TEMPEST ×%d • SLOW/FREEZE"%int(row.count)
				details.append("Ground Tempest’s charge or dash with slow or freeze.")
				forecast_tint=Color("#ffc18c")
				break
		var chronarch_forecast:=false
		for row in s.get("forecast",[]):
			if row.type=="chronarch":
				chronarch_forecast=true;header+=" • CHRONARCH ×%d • 3 GUARDIANS"%int(row.count)
				details.append("Interrupt the time lock with damage from three distinct guardians.")
				forecast_tint=Color("#ffd191");break
		var clock_threats:Array[String]=[]
		for row in s.get("forecast",[]):
			if row.type=="hourglass":
				clock_threats.append("SPRITE ×%d • SLOW"%int(row.count))
				details.append("Hourglass Sprite: slow or freeze the actual dash.")
			elif row.type=="cog":
				clock_threats.append("COG ×%d • MIX HITS"%int(row.count))
				details.append("Cog Revenant: alternate damaging guardians to avoid 35% repeat resistance.")
		if not tempest_forecast and not chronarch_forecast:
			if not clock_threats.is_empty():
				header+=" • "+" / ".join(clock_threats);forecast_tint=Color("#ffd191")
			elif not warnings.is_empty():header+="  •  "+" / ".join(warnings)
	elif active.size()==2:
		var boss_hint:=""
		for e in s.get("enemies",[]):
			if e.get("kind")!="tempest":continue
			var fx:Array=e.get("tempest_fx",[])
			if fx.size()!=3:continue
			if float(fx[2])>0.0:
				boss_hint="TEMPEST GROUNDED!";forecast_tint=Color("#9de4ff")
			elif float(fx[0])>0.0:
				boss_hint="TEMPEST CHARGE %.1fs • SLOW!"%float(fx[0]);forecast_tint=Color("#ffb678")
			elif float(fx[1])>0.0:
				boss_hint="TEMPEST DASH • SLOW!";forecast_tint=Color("#ffb678")
			if not boss_hint.is_empty():break
		if boss_hint.is_empty():
			for e in s.get("enemies",[]):
				if e.get("kind")!="chronarch":continue
				var fx:Array=e.get("chrono_fx",[])
				if fx.size()!=4:continue
				var phase:=SiegeChronarchFX.phase(float(fx[0]),float(fx[2]),float(fx[3]))
				match phase:
					"interrupted":boss_hint="TIME LOCK INTERRUPTED!";forecast_tint=Color("#8ffbf0")
					"locked":boss_hint="TIME LOCK CAST!";forecast_tint=Color("#ffd191")
					"charge":boss_hint="TIME LOCK %.1fs • %d/3 GUARDIANS"%[float(fx[0]),int(fx[1])];forecast_tint=Color("#ffd191")
				if not boss_hint.is_empty():break
		if boss_hint.is_empty():
			for e in s.get("enemies",[]):
				if e.get("kind")!="hourglass":continue
				var fx:Array=e.get("hourglass_fx",[])
				if fx.size()!=2:continue
				if fx[0]=="charge":boss_hint="SPRITE CHARGE %.1fs • SLOW!"%float(fx[1]);forecast_tint=Color("#ffd191")
				elif fx[0]=="surge":boss_hint="SPRITE DASH • SLOW!";forecast_tint=Color("#8ffbf0")
				if not boss_hint.is_empty():break
		if boss_hint.is_empty():
			for e in s.get("enemies",[]):
				if e.get("kind")=="cog" and e.get("cog_guarded",false)==true:
					boss_hint="COG GUARDED • MIX HITS";forecast_tint=Color("#ffd191");break
		var live_counts:="FIELD A %d / B %d"%[int(active[0]),int(active[1])]
		header+="  •  "+(live_counts if boss_hint.is_empty() else boss_hint)
		details.append(live_counts)
	wave_forecast.text=header
	wave_forecast.tooltip_text="\n".join(details)
	update_hud_tint(wave_forecast,forecast_tint)
	if OS.is_debug_build() and OS.has_feature("android") and wave_forecast.is_visible_in_tree():
		var key:="forecast" if header.contains("TEMPEST ×") else ("grounded" if header.contains("TEMPEST GROUNDED!") else ("charge" if header.contains("TEMPEST CHARGE") else ("dash" if header.contains("TEMPEST DASH") else "")))
		if not key.is_empty() and not reported_boss_hud.has(key):
			reported_boss_hud[key]=true;print("SS_NATIVE_PVP_TEMPEST_HUD ",key)
		var clock_key:="forecast" if header.contains("CHRONARCH ×") else ("interrupted" if header.contains("TIME LOCK INTERRUPTED!") else ("charge" if header.contains("/3 GUARDIANS") else ("locked" if header.contains("TIME LOCK CAST!") else "")))
		if not clock_key.is_empty() and not reported_boss_hud.has("clock_"+clock_key):
			reported_boss_hud["clock_"+clock_key]=true;print("SS_NATIVE_PVP_CHRONARCH_HUD ",clock_key)
func refresh_rival_score(rival:Dictionary,score:Array)->void:
	var rival_name:="OPPONENT" if rival.is_empty() else str(rival.name).to_upper()
	# Keep the live score and actual rank readable even with 20-character names.
	var short_name:=rival_name.left(15)+"…" if rival_name.length()>16 else rival_name
	var tier:=str(rival.get("tier",""))
	var badge:Texture2D=rank_crest(tier) if client.match_ranked and rival.has("rating") else null
	rival_rank_row.visible=badge!=null
	rival_rank_crest.texture=badge
	rival_rank_text.text="%s %d RP"%[tier,int(rival.get("rating",0))] if badge!=null else ""
	opponent_summary.text="%s • W%d • %d/10 • KO %d"%[short_name,score[0],score[1],score[2]]
	opponent_summary.tooltip_text="%s • Clears %d • Shrine %d/10 • KO %d"%[rival_name,score[0],score[1],score[2]]
	if badge!=null:
		opponent_summary.tooltip_text+=" • "+rival_rank_text.text
		if not reported_rival_rank and rival_rank_row.is_visible_in_tree() and OS.is_debug_build() and OS.has_feature("android"):
			reported_rival_rank=true;print("SS_NATIVE_PVP_RIVAL_RANK_VISIBLE ",tier," ",int(rival.rating))
# Optional coarse authoritative rival activity. Older servers omit
# these fields: never invent a wave or status from combat time.
func rival_activity(s:Dictionary)->String:
	var phase:Variant=s.get("opponent_phase")
	var wave:Variant=s.get("opponent_wave")
	if not phase is String or not (wave is int or wave is float):return ""
	if not is_finite(float(wave)) or float(wave)!=floorf(float(wave)) or int(wave)<0 or int(wave)>3:return ""
	match phase:
		"build":return "RIVAL BUILD %d"%(int(wave)+1) if int(wave)<3 else ""
		"wave":return "RIVAL WAVE %d"%int(wave) if int(wave)>0 else ""
		"won":return "RIVAL CLEAR"
		"lost":return "RIVAL ENDED"
		_:return ""
func refresh_match()->void:
	if not in_match or not is_instance_valid(arena) or battle_state().is_empty():return
	var s:=battle_state()
	var observed:=s
	if practice_spectator_seat>=0:
		if practice_spectator_seat in practice_active_allies():
			observed=team_practice.game.state_for(practice_spectator_seat)
		else:practice_spectator_seat=-1
	var online_watch:=team_practice==null and team_battle and not client.team_watch_state.is_empty() and client.team_watch_target>=0
	if online_watch:observed=client.team_watch_state
	var viewing_ally:=practice_spectator_seat>=0 or online_watch
	refresh_combat_resources(observed)
	var o:Array=s.opponent_score
	var rival:Dictionary=client.opponent_profile
	if not team_battle:refresh_rival_score(rival,o)
	var lead:=score_lead(s.score,o)
	var lead_text:="SCORE EVEN" if lead==0 else "SCORE LEAD" if lead>0 else "RIVAL LEADS"
	var tint:=Color("#bcd6f3") if lead==0 else Color("#f8d38f") if lead>0 else Color("#e8a3bd")
	var time_text:="%s  •  %.1fs / %.1fs COMBAT"%[lead_text,float(s.combat_ticks)/30.0,float(s.opponent_combat_ticks)/30.0]
	var activity:=rival_activity(s)
	if not activity.is_empty():time_text+="  •  "+activity
	if team_battle:
		var own:=int(s.team);var scores:Array=s.team_scores;var a:Array=scores[own];var b:Array=scores[1-own]
		rival_rank_row.hide()
		opponent_summary.text="ALLY %dW / %dHP / %dKO • RIVAL %dW / %dHP / %dKO"%[int(a[0]),int(a[1]),int(a[2]),int(b[0]),int(b[1]),int(b[2])]
		lead=score_lead(a,b);tint=Color("#bcd6f3") if lead==0 else Color("#f8d38f") if lead>0 else Color("#e8a3bd")
		var active:Array[int]=[0,0];var details:Array[String]=[]
		for member in s.members:
			if member.phase in ["build","wave"]:active[int(member.team)]+=1
			var member_name:String=str(team_profiles_for_battle()[int(member.seat)].name) if int(member.seat)<team_profiles_for_battle().size() else "Player"
			details.append("%s: %s • W%d • %dHP"%[member_name,str(member.phase).to_upper(),int(member.wave),int(member.score[1])])
		time_text=("%s • ALLY %d / RIVAL %d ACTIVE"%["TEAM EVEN" if lead==0 else "TEAM LEADS" if lead>0 else "RIVAL LEADS",active[own],active[1-own]])
		opponent_summary.tooltip_text="\n".join(details)
		refresh_team_details(s)
		refresh_team_ping_banner(s)
	render_forecast(observed)
	arena.selected=selected_cell if not viewing_ally and s.get("phase") not in ["won","lost"] else Vector2i(-1,-1)
	arena.build_hint_kind=selected_kind if not viewing_ally and s.get("phase") not in ["won","lost"] and mode=="build" and battle_connected() and not battle_pending() else ""
	arena.online_observer=online_watch
	arena.apply_snapshot(observed)
	refresh_online_watch_badge(client.team_watch_target if online_watch else -1)
	if team_practice!=null:play_practice_observed_sounds(observed)
	if team_battle and team_practice==null:
		var seat:=client.team_watch_target if online_watch else -1
		if online_watch_reported!=seat:
			online_watch_reported=seat;online_watch_projectile=false
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ONLINE_WATCH ",seat)
		if online_watch and not online_watch_projectile and not observed.projectiles.is_empty():
			online_watch_projectile=true
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ONLINE_WATCH_PROJECTILE ",seat," ",observed.projectiles[0].kind)

	if practice_spectator_seat>=0 and not practice_spectator_projectile and not observed.projectiles.is_empty():
		practice_spectator_projectile=true
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_PRACTICE_WATCH_PROJECTILE ",practice_spectator_seat," ",observed.projectiles[0].kind)
	if OS.is_debug_build() and OS.has_feature("android"):
		var phase_key:String="%s %d"%[s.phase,int(s.wave)]
		if phase_key!=reported_phase:
			reported_phase=phase_key;print("SS_NATIVE_PVP_PHASE ",phase_key)
		for t in s.towers:
			var key:="%d_%d"%[t.x,t.y]
			if not reported_towers.has(key):
				reported_towers[key]=true
				print("SS_NATIVE_PVP_PLACED ",int(t.x)," ",int(t.y)," ",t.kind)
				print("SS_NATIVE_PVP_PLACEMENT_GOLD ",int(s.gold))
			if reported_priority.get(key,"")!=t.priority:
				reported_priority[key]=t.priority;print("SS_NATIVE_PVP_PRIORITY ",int(t.x)," ",int(t.y)," ",t.priority)
			if int(reported_level.get(key,0))!=int(t.level):
				reported_level[key]=int(t.level);print("SS_NATIVE_PVP_LEVEL ",int(t.x)," ",int(t.y)," ",int(t.level))
		if not reported_projectile and not s.projectiles.is_empty():
			reported_projectile=true;print("SS_NATIVE_PVP_PROJECTILE ",s.projectiles[0].kind)
		if not reported_effect and not s.effects.is_empty():
			reported_effect=true;print("SS_NATIVE_PVP_REAL_EFFECT ",s.effects[0].kind)
	var t:=own_tower(selected_cell)
	for kind in roster:
		roster[kind].set_pressed_no_signal(kind==selected_kind)
		roster[kind].disabled=battle_pending() or int(s.gold)<int(catalog.towers[kind].cost)
	ready_button.disabled=s.phase!="build" or battle_pending()
	ready_button.text="READY %ds"%ceili(float(s.build_ticks)/30.0) if s.phase=="build" else str(s.phase).to_upper()
	var actions_disabled:=t.is_empty() or battle_pending()
	sell_button.disabled=actions_disabled;priority_button.disabled=actions_disabled
	var upgrade_disabled:=actions_disabled
	var upgrade_text:="UPGRADE";var upgrade_tip:="";var sell_text:="SELL"
	if not t.is_empty():
		if t.has("upgrade_cost"):
			var cost:=int(t.upgrade_cost)
			upgrade_text="MAX LV" if cost<0 else "UP %d G"%cost
			upgrade_disabled=upgrade_disabled or cost<0 or int(s.gold)<cost
		if t.has("sell_value"):sell_text="SELL +%d"%int(t.sell_value)
	priority_button.text="TARGET" if t.is_empty() else str(t.priority).to_upper()
	move_button.text="CANCEL MOVE" if mode=="move" else "MOVE HERO"
	spell_button.text="CANCEL SKILL" if mode=="cast" else ("SKILL %.0fs"%ceilf(float(s.hero.skill_cd)) if float(s.hero.skill_cd)>0 else "DRAGON SLASH")
	spell_button.disabled=(s.phase!="wave" or float(s.hero.skill_cd)>0 or battle_pending()) and mode!="cast"
	var action_text:="Tap a road to move" if mode=="move" else ("Tap a target for Dragon Slash" if mode=="cast" else ("Selected %s Lv.%d"%[catalog.towers[t.kind].name,t.level] if not t.is_empty() else "Select a guardian and tap an open pad"))
	if mode=="build" and t.is_empty() and not battle_pending() and not arena.build_pads.is_empty():
		action_text="%s • Tap a gold socket"%catalog.towers[selected_kind].name
	if mode=="build" and not t.is_empty() and t.has("range"):
		action_text="%s Lv.%d • Range %.1f"%[catalog.towers[t.kind].name,int(t.level),float(t.range)]
		var preview=t.get("upgrade_preview",[])
		if preview is Array and preview.size()==3 and float(preview[0])>float(t.range):
			action_text+=" → %.1f"%float(preview[0])
			upgrade_tip="Next level: range %.1f → %.1f • attack interval %.2fs → %.2fs"%[float(t.range),float(preview[0]),float(preview[1]),float(preview[2])]
	var rival_offline:=int(s.get("opponent_offline_ticks",0))
	if not team_battle and rival_offline>0:
		time_text="RIVAL RECONNECTING • %ds"%ceili(float(rival_offline)/SiegeRankedDuel.TICK_RATE)
		tint=Color("#ffc18c")
	if not battle_connected():action_text="Connection lost • reconnecting to "+("private beta" if client.endpoint_secure else "local test server")
	upgrade_button.disabled=upgrade_disabled;upgrade_button.text=upgrade_text;upgrade_button.tooltip_text=upgrade_tip;sell_button.text=sell_text
	SiegeGuardianTierFX.update_upgrade_icon(upgrade_button,t.get("level"),int(t.get("upgrade_cost",-1)),s.phase in ["build","wave"] and not t.is_empty())
	time_summary.text=time_text;update_hud_tint(time_summary,tint)
	# During an ended personal defense, this same control is the live
	# observer button. Do not briefly disable/relabel it on every server
	# snapshot as an ordinary aid action: that cancels a held touch.
	if team_battle and is_instance_valid(team_aid_button) and s.phase not in ["won","lost"]:
		var support=s.get("support",{})
		team_aid_button.visible=support is Dictionary and support.has("cost")
		team_aid_button.disabled=battle_pending() or not battle_connected() or eligible_aid_seats().is_empty()
		var aid_status:String=str(support.get("status","ready")) if support is Dictionary else "closed"
		team_aid_button.text=str({"ready":"AID 75→60G","first_clear":"AID • CLEAR W1","preparation":"AID • NEXT BUILD","used":"AID USED","gold":"AID • NEED 75G","ally_wait":"AID • WAIT ALLY","closed":"AID CLOSED"}.get(aid_status,"AID 75→60G"))
		if OS.is_debug_build() and OS.has_feature("android") and not team_aid_button.disabled and reported_aid_ready_wave!=int(s.wave):
			reported_aid_ready_wave=int(s.wave);report_touch.call_deferred("PVP_TEAM_AID",team_aid_button);print("SS_NATIVE_TEAM_AID_READY ",int(s.wave))


		var last=support.get("last",{}) if support is Dictionary else {}
		if mode=="build" and last is Dictionary and not last.is_empty() and int(s.tick)-int(last.get("tick",0))<=90:
			if int(last.get("from",-1))==int(s.seat):action_text="AID SENT • -%d G • %s"%[int(last.cost),aid_partner_name(int(last.get("to",-1)))]
			elif int(last.get("to",-1))==int(s.seat):action_text="ALLY AID • +%d G • %s"%[int(last.grant),aid_partner_name(int(last.get("from",-1)))]
			update_hud_tint(action_summary,Color("#9de9b5"))
		else:update_hud_tint(action_summary,Color("#f9e5ca"))
	if team_battle and s.phase in ["won","lost"]:
		for control in [ready_button,upgrade_button,sell_button,priority_button,move_button,spell_button]:
			if is_instance_valid(control):control.disabled=true
		for control in roster.values():control.disabled=true
		action_text="YOUR DEFENSE COMPLETE • TEAM STILL PLAYING"
		var watchable:=practice_active_allies()
		# Assign exactly one final disabled state per snapshot, including
		# the no-candidate case. A held valid WATCH ALLY stays pressed.
		if team_practice!=null:
			team_aid_button.disabled=watchable.is_empty()
			team_aid_button.visible=true
			if watchable.is_empty():team_aid_button.text="TEAM DONE"
		elif s.get("watch_supported",false)!=true:
			team_aid_button.disabled=true;team_aid_button.text="TEAM DONE"
		if not watchable.is_empty():
			team_aid_button.text="WATCH ALLY" if practice_spectator_seat<0 else ("NEXT ALLY" if watchable.find(practice_spectator_seat)<watchable.size()-1 else "OWN FIELD")
			team_aid_button.tooltip_text="Watch an active bot teammate's true board. Read-only; no battle or rank actions."
			if OS.is_debug_build() and OS.has_feature("android") and not practice_watch_reported:
				practice_watch_reported=true;report_touch.call_deferred("PVP_PRACTICE_WATCH",team_aid_button)
			if practice_spectator_seat>=0:
				action_text="WATCHING "+str(team_practice.profiles[practice_spectator_seat].name).to_upper()+" • READ ONLY"
				update_hud_tint(action_summary,Color("#9de9b5"))
		if team_practice==null and s.get("watch_supported",false)==true:
			var live_allies:=client.team_watchable()
			var current:=client.team_watch_target
			team_aid_button.visible=true
			team_aid_button.tooltip_text="Watch an active teammate's actual field. No actions or ranking change."
			team_aid_button.disabled=client.team_watch_requested!=-2 or (live_allies.is_empty() and current<0)
			var active_other:=false
			for member in s.members:
				if int(member.team)==int(s.team) and int(member.seat)!=int(s.seat) and member.phase in ["build","wave"]:active_other=true;break
			var inactive_caption:="RECONNECTING" if not battle_connected() else ("ALLY OFFLINE" if active_other else "TEAM DONE")
			team_aid_button.text="SWITCHING…" if client.team_watch_requested!=-2 else ((inactive_caption if live_allies.is_empty() else "WATCH ALLY") if current<0 else ("NEXT ALLY" if live_allies.find(current)<live_allies.size()-1 else "OWN FIELD"))
			if client.team_watch_requested!=-2:action_text="SWITCHING FIELD • READ ONLY"
			elif online_watch:
				action_text="WATCHING "+aid_partner_name(current).to_upper()+" • READ ONLY"
				update_hud_tint(action_summary,Color("#9de9b5"))
			elif current>=0:action_text="WAITING FOR ALLY FIELD • READ ONLY"
			if team_aid_button.disabled or live_allies.is_empty():online_watch_button_reported=false
			if not live_allies.is_empty() and not team_aid_button.disabled and OS.is_debug_build() and OS.has_feature("android"):
				# Report the real enabled control once for installed evidence;
				# switching produces a fresh coordinate after layout settles.
				if not online_watch_button_reported:
					online_watch_button_reported=true;report_touch.call_deferred("PVP_ONLINE_WATCH",team_aid_button)
					print("SS_NATIVE_ONLINE_WATCH_ELIGIBLE ",int(s.seat)," ",int(s.gold)," ",s.towers.size())
	action_summary.text=action_text
func authoritative_rank_change(e:Dictionary,delta:int)->Dictionary:
	if not bool(e.get("ranked",true)) or delta==0:return {}
	var seat:=int(e.get("seat",-1))
	if seat not in [0,1]:return {}
	var result:Dictionary=e.get("result",{})
	var before:=str(result.get("previous_tier_a" if seat==0 else "previous_tier_b",""))
	var after:=str(client.profile.get("tier",""))
	var a:=TIER_CRESTS.find(before);var b:=TIER_CRESTS.find(after)
	if a<0 or b<0 or a==b or ((b>a)!=(delta>0)):return {}
	return {"from":before,"to":after,"promoted":b>a}
func authoritative_score_details(e:Dictionary)->Dictionary:
	var score:Dictionary=e.get("score",{})
	var seat:=int(e.get("seat",-1))
	if seat not in [0,1]:return {}
	var own=score.get("score_a" if seat==0 else "score_b")
	var rival=score.get("score_b" if seat==0 else "score_a")
	if not own is Array or own.size()!=3 or not rival is Array or rival.size()!=3:return {}
	for n in own+rival:
		if not (n is int or n is float) or not is_finite(float(n)) or float(n)!=floorf(float(n)) or float(n)<0.0:return {}
	return {"own":[int(own[0]),int(own[1]),int(own[2])],"rival":[int(rival[0]),int(rival[1]),int(rival[2])]}
func authoritative_combat_time(e:Dictionary)->Dictionary:
	var score:Dictionary=e.get("score",{})
	var seat:=int(e.get("seat",-1))
	if seat not in [0,1]:return {}
	var own=score.get("combat_ticks_a" if seat==0 else "combat_ticks_b")
	var rival=score.get("combat_ticks_b" if seat==0 else "combat_ticks_a")
	for n in [own,rival]:
		if not (n is int or n is float) or not is_finite(float(n)) or float(n)!=floorf(float(n)) or float(n)<0.0 or float(n)>SiegeRankedDuel.MAX_TICKS:return {}
	return {"own":int(own),"rival":int(rival)}
# Cosmetic victory recognition only, never inferred from a disconnect,
# practice or a partial match. The four ranked rulesets all have exactly
# three waves, 10 shrine lives and 30 queued enemies.
func perfect_ranked_victory(e:Dictionary)->bool:
	if e.get("ranked",false)!=true:return false
	var score=e.get("score",{})
	if not score is Dictionary or score.get("reason") not in ["score","combat_time"]:return false
	if score.get("ruleset") not in [SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET]:return false
	var seat:=int(e.get("seat",-1))
	if seat not in [0,1] or e.get("result",{}).get("winner",-2)!=seat:return false
	return authoritative_score_details(e).get("own",[])==[3,10,30]
func result_share_text(e:Dictionary,outcome:String,delta:int)->String:
	var score:Dictionary=e.get("score",{})
	var details:=authoritative_score_details(e)
	if details.is_empty():return ""
	var own:Array=details.own
	var other:Array=details.rival
	var map_name:=""
	match score.get("ruleset"):
		SiegeRankedDuel.RULESET:map_name="Sakura Crossroads"
		SiegeRankedDuel.MOONBRIDGE_RULESET:map_name="Moonbridge"
		SiegeRankedDuel.THUNDERFORGE_RULESET:map_name="Thunderforge"
		SiegeRankedDuel.CLOCKWORK_RULESET:map_name="Clockwork Gauntlet"
		_:return ""
	var ranked:bool=bool(e.get("ranked",true))
	var rating:="RANKED • %+d RP (%d total)"%[delta,int(client.profile.rating)] if ranked else "UNRANKED • No RP change"
	# No opponent identity, match ID, room code, connection or credentials.
	var message:="Shadow Siege • "+map_name+"\n"+outcome+" • "+rating+"\nWaves %d–%d • Shrine %d–%d • Kills %d–%d"%[int(own[0]),int(other[0]),int(own[1]),int(other[1]),int(own[2]),int(other[2])]
	if perfect_ranked_victory(e):message+="\nPERFECT DEFENSE • 10/10 shrine"
	var times:=authoritative_combat_time(e)
	if not times.is_empty():message+="\nActive combat %.1fs–%.1fs"%[float(times.own)/SiegeRankedDuel.TICK_RATE,float(times.rival)/SiegeRankedDuel.TICK_RATE]
	return message
func on_event(e:Dictionary)->void:
	if team_practice!=null or practice_picker_open or practice_backup_open:return
	var event_kind:=str(e.get("event"))
	if event_kind=="team_match_start":
		team_screen=true;team_battle=true;party_open=false;show_match()
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_TEAM_MATCH ",int(client.team_state.team_size)," ",int(client.team_state.seat))
		return
	if team_screen:
		match event_kind:
			"team_state","team_action_ack","team_watch_ack":
				if team_battle and in_match:
					for sound in client.drain_sounds():
						if is_instance_valid(audio_bus):
							audio_bus.play_event(sound)
							if not client.team_watch_state.is_empty() and OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ONLINE_WATCH_SOUND ",client.team_watch_target," ",sound)
					refresh_match()
			"team_match_end":
				team_size_choice=int(e.result.team_size)
				if not client.team_party.is_empty():show_party_lobby()
				else:show_team_lobby();client.request_team_ladder(team_size_choice)
				if not party_open and OS.is_debug_build() and OS.has_feature("android"):report_team_result.call_deferred(e)
			"team_support":
				if not in_match and party_open:
					if not bool(e.get("party_member",false)):
						party_reconnecting=false;reconnect_attempts=0
					refresh_party_lobby();return
				if not in_match:
					refresh_team_lobby();client.request_team_ladder(team_size_choice)
					report_touch.call_deferred("PVP_TEAM_2",team_two_button);report_touch.call_deferred("PVP_TEAM_4",team_four_button);report_touch.call_deferred("PVP_TEAM_MIX",team_mixed_button);report_touch.call_deferred("PVP_SQUAD",party_button)
				if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_TEAM_READY")
			"team_party_state","team_party_left","team_party_expired":
				if party_open:
					party_reconnecting=false;reconnect_attempts=0;refresh_party_lobby()
				elif not in_match:refresh_team_lobby()
			"team_party_queue_status":
				refresh_party_queue_caption()
			"team_queue_status":
				refresh_team_queue_caption()
			"team_queued","team_queue_left","team_ladder","team_history":
				refresh_team_lobby()
				if OS.is_debug_build() and OS.has_feature("android") and event_kind=="team_ladder":print("SS_NATIVE_TEAM_LADDER ",int(e.get("size",0))," ",int(e.profile.rating)," ",e.rows.size()," SOLO ",int(client.profile.rating))
				if OS.is_debug_build() and OS.has_feature("android") and event_kind=="team_history":report_team_history.call_deferred(e)
			"disconnected":
				if in_match:refresh_match();reconnect_after=0.0
				elif party_open:
					if not client.team_party.is_empty() and not party_reconnecting:
						party_reconnecting=true;reconnect_attempts=0;reconnect_after=0.0
					refresh_party_lobby()
				else:refresh_team_lobby()
			"error":
				if in_match:refresh_match()
				elif party_open:refresh_party_lobby();party_status.text=client.status
				else:refresh_team_lobby();team_status.text=client.status
		return
	match event_kind:
		"match_start":
			show_match()
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_PVP_MATCH ",int(e.state.seat)," ",int(e.state.gold)," ",int(e.state.lives))
		"state","action_ack","opponent_disconnected","opponent_reconnected":
			if in_match and not result_presentation_active:
				for kind in client.drain_sounds():
					if is_instance_valid(audio_bus):audio_bus.play_event(kind)
				refresh_match()
		"match_end":
			var win:=int(e.result.winner);var seat:=int(e.seat)
			var delta:=int(e.result.delta_a) if seat==0 else int(e.result.delta_b)
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_PVP_RESULT ",win," ",seat," ",delta," ",int(client.profile.rating))
			var ranked:bool=e.get("ranked",true)
			if not ranked and OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_PVP_FRIEND_RESULT ",win," ",seat," ",delta," ",int(client.profile.rating))
			var outcome:="DRAW" if win<0 else ("VICTORY" if win==seat else "DEFEAT")
			var detail:=("%+d RP • %d total"%[delta,int(client.profile.rating)]) if ranked else "UNRANKED — no RP change"
			if e.score.get("reason")=="combat_time":detail+=" • Faster clear" if win==seat else " • Rival cleared faster"
			elif e.score.get("reason")=="disconnect_forfeit":detail+=" • Disconnect forfeit"
			last_result={"result_text":outcome+" • "+detail,"outcome":outcome,"detail":detail,"ranked":ranked,"pool":client.active_ranked_pool if ranked else 0,"endpoint":client.endpoint,"combat_time":authoritative_combat_time(e),"share_text":result_share_text(e,outcome,delta),"rank_change":authoritative_rank_change(e,delta),"scores":authoritative_score_details(e),"perfect_defense":perfect_ranked_victory(e)}
			for kind in client.drain_sounds():
				if is_instance_valid(audio_bus):audio_bus.play_event(kind)
			if client.final_snapshot_received and is_instance_valid(arena) and client.state.get("phase") in ["won","lost"]:
				refresh_match()
				if arena.begin_final_defeat_presentation():
					result_presentation_active=true
					for control in [ready_button,upgrade_button,sell_button,priority_button,move_button,spell_button]:control.disabled=true
					for control in roster.values():control.disabled=true
					arena.mouse_filter=Control.MOUSE_FILTER_IGNORE
					action_summary.text="DUEL COMPLETE • TAP BACK TO SKIP"
					finish_result_after_visual.call_deferred()
					return
			show_lobby()
			if ranked:client.request_ladder()
		"ladder":
			if not in_match:show_ladder(e.rows)
		"history":
			if not in_match:show_history(e.history)
		"disconnected":
			if result_presentation_active:finish_result_presentation();return
			if not in_match and history_open:
				history_open=false;clear_ladder_rows();ladder_rows.add_child(label("Reconnect to view your standings.",20))
			if in_match:
				refresh_match()
				reconnect_after=0.0
	if not in_match:
		if e.get("event")=="registered" and is_instance_valid(invite_field):invite_field.text=""
		if OS.is_debug_build() and OS.has_feature("android"):
			if e.get("event")=="arena_support" and client.moonbridge_acknowledged:
				print("SS_NATIVE_PVP_ARENA_CAPABILITY moonbridge")
				if client.ranked_mixed_available:print("SS_NATIVE_PVP_MIXED_CAPABILITY")
			if e.get("event")=="arena_support" and client.thunderforge_acknowledged:
				print("SS_NATIVE_PVP_THUNDERFORGE_CAPABILITY")
				if client.ranked_forge_available:print("SS_NATIVE_PVP_RANKED_FORGE_CAPABILITY")
			if e.get("event")=="arena_support" and client.ranked_clockwork_available:print("SS_NATIVE_PVP_RANKED_CLOCKWORK_CAPABILITY")
			if e.get("event")=="room_created":print("SS_NATIVE_PVP_ROOM_MAP ",client.room_ruleset)
			if e.get("event")=="room_left":print("SS_NATIVE_PVP_ROOM_CANCELLED")
			if e.get("event")=="queued":print("SS_NATIVE_PVP_QUEUE_CONFIRMED ",4 if client.clockwork_requested else (3 if client.forge_requested else (2 if client.mixed_requested else 1)))
			if e.get("event")=="queue_left":print("SS_NATIVE_PVP_QUEUE_CANCELLED")
		if e.get("event") in ["registered","authenticated"]:client.request_ladder()
		refresh_lobby()
		if e.get("event") in ["connected","registered","authenticated","arena_support","queued","queue_left","room_created","room_left","room_expired"]:
			report_lobby_targets()
			if e.get("event")=="connected":report_login_form.call_deferred()
			if client.authenticated and OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_PVP_PROFILE ",int(client.profile.rating)," ",client.profile.tier)
		if e.get("event") in ["room_created","room_left","room_expired","ladder","history"]:report_lobby_targets()
		if e.get("event")=="ladder" and OS.is_debug_build() and OS.has_feature("android"):
			print("SS_NATIVE_PVP_LADDER ",e.rows.size())
			var r:Dictionary=client.standing
			if not r.is_empty():print("SS_NATIVE_PVP_STANDING ",int(r.position)," ",int(r.population)," ",int(r.remaining)," ",int(r.rating))
func finish_result_after_visual()->void:
	await get_tree().create_timer(.72).timeout
	if result_presentation_active:finish_result_presentation()
func finish_result_presentation()->void:
	if not result_presentation_active:return
	result_presentation_active=false
	var ranked:bool=last_result.get("ranked",false)
	show_lobby()
	if ranked:client.request_ladder()
func request_leave()->void:
	if is_instance_valid(practice_restore_dialog):practice_restore_dialog.resolve(false);return
	if practice_backup_open:
		if is_instance_valid(practice_backup_text) and practice_backup_text.has_focus():
			practice_backup_text.release_focus();DisplayServer.virtual_keyboard_hide();return
		show_practice_picker(practice_picker_size,practice_bot_level);return
	if is_instance_valid(team_details):close_team_details();return
	if in_match and not is_instance_valid(leave_dialog) and is_instance_valid(arena_camera) and arena_camera.zoom>1.0:toggle_arena_zoom();return
	if in_match and team_battle and team_practice==null and not is_instance_valid(leave_dialog) and (client.team_watch_target>=0 or client.team_watch_requested!=-2):
		if client.team_watch_requested==-2 and client.request_team_watch(-1):refresh_match()
		return
	if team_practice_result_open or practice_picker_open:show_lobby();return
	if result_presentation_active:finish_result_presentation();return
	if not in_match:
		if team_screen:
			if party_open:
				if is_instance_valid(party_code_field) and party_code_field.has_focus():party_code_field.release_focus();DisplayServer.virtual_keyboard_hide();return
				if client.team_party.get("queued",false):client.cancel_team_party()
				party_reconnecting=false;show_team_lobby();client.request_team_ladder(team_size_choice);return
			if team_history_open:team_history_open=false;client.request_team_ladder(team_size_choice);refresh_team_lobby();return
			if client.team_queued>0:client.leave_team_queue()
			show_lobby();return
		if is_instance_valid(friend_code_field) and friend_code_field.has_focus():
			friend_code_field.release_focus();DisplayServer.virtual_keyboard_hide();return
		if history_open:
			open_ladder();return
		if friend_open:
			friend_open=false
			if not client.room_code.is_empty():client.leave_room()
			refresh_lobby();return
		exit_requested.emit();return
	if is_instance_valid(leave_dialog):return
	if team_practice!=null:team_practice_accumulator=0.0
	leave_dialog=SiegeConfirmDialog.new();leave_dialog.title="Leave team battle?" if team_battle else ("Leave ranked duel?" if client.match_ranked else "Leave friend duel?")
	leave_dialog.dialog_text="Leave this offline rehearsal? Your online rating and campaign are unchanged." if team_practice!=null else "The server continues the match. Reconnect within 15 seconds or the duel may be forfeited."
	leave_dialog.ok_button_text="LEAVE";leave_dialog.cancel_button_text="STAY"
	leave_dialog.confirmed.connect(func():
		if team_practice!=null:
			leave_dialog.queue_free();leave_dialog=null;show_lobby()
		else:exit_requested.emit())
	leave_dialog.canceled.connect(func():leave_dialog.queue_free();leave_dialog=null)
	add_child(leave_dialog);leave_dialog.popup_centered()

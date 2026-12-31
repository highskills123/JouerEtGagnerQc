class_name SiegeSharedLobby
extends Control
## Native private shared-siege lab interface. No public matchmaking or RP.
signal back_requested
signal private_wars_requested
const MARATHON_KEYART:String="res://assets/grand-marathon-keyart.webp"
const ECONOMY_KEYART:String="res://assets/ember-exchange-keyart.webp"
const SHARED_HUD_FRAME=preload("res://assets/battle-frame-ornate.webp")
const SHARED_HUD_ICONS={"gold":preload("res://assets/hud-gold.svg"),"shrine":preload("res://assets/hud-shrine.svg"),"wave":preload("res://assets/hud-wave.svg")}
const SHARED_HUD_COLORS={"gold":Color("#ffda88"),"shrine":Color("#8ee5c4"),"wave":Color("#c8b5ff")}
const SHARED_ACTION_ART={"ready":preload("res://assets/actions/march.svg"),"sell":preload("res://assets/actions/sell.svg"),"target":preload("res://assets/actions/target.svg"),"pause":preload("res://assets/actions/pause.svg"),"signal":preload("res://assets/actions/team-signal.svg"),"send":preload("res://assets/actions/send-raid.svg"),"map":preload("res://assets/actions/tactical-map.svg")}
var catalog:Dictionary={}
var audio_bus:Node
var server_port:int=9081
var identity_path:String="user://shared-lab-identity-v1.json"
var practice_mode:bool=false
var tower_wars_mode:bool=false
var private_wars_button:Button
var economy_toggle:Button
var grand_economy_button:Button
var lobby_art:TextureRect
var match_debrief:SiegeSharedMatchDebrief
var economy_selected:bool=false
var reported_wars_receipt:String=""
var reported_income_key:String=""
var reported_raid_key:String=""
var reported_income_offer:String=""
var reported_signal_key:String=""
var send_button:Button
var send_panel:PanelContainer
var send_info:Label
var send_gate_buttons:Array[Button]=[]
var send_kind_buttons:Dictionary={}
var send_gate:int=0
var pause_button:Button
var client:SiegeSharedLabClient
var layout:VBoxContainer
var status_label:Label
var connect_button:Button
var name_field:LineEdit
var register_button:Button
var two_button:Button
var four_button:Button
var grand_button:Button
var marathon_button:Button
var room_button:Button
var private_view:bool=false
var room_exit_to_main:bool=false
var room_code_entry:LineEdit
var room_start_button:Button
var room_create_buttons:Dictionary={}
var room_join_button:Button
var room_team_buttons:Array[Button]=[]
var room_leave_button:Button
var room_member_labels:Array[Label]=[]
var room_team_headers:Array[Label]=[]
var room_capacity_label:Label
var room_art:TextureRect
var cancel_button:Button
var back_button:Button
var arena:SiegeSharedArena
var gold_label:Label
var shrine_label:Label
var wave_label:Label
var shared_hud_icons:Dictionary={}
var shared_hud_meters:Dictionary={}
var reported_shared_hud:String=""
var rival_label:Label
var member_labels:Array[Button]=[]
var ready_button:Button
var zoom_button:Button
var minimap:SiegeSharedMinimap
var map_button:Button
var signal_button:Button
var signal_panel:HBoxContainer
var signal_gate_label:Label
var signal_label:Label
var signal_buttons:Dictionary={}
var signal_gate:int=0
var gate_buttons:Array[Button]=[]
var shrine_button:Button
var reconnect_button:Button
var scroll:ScrollContainer
var roster_buttons:Dictionary={}
var upgrade_button:Button
var sell_button:Button
var priority_button:Button
var reported_priority_key:String=""
var selection_label:Label
var selected_kind:String="spirit"
var selected_cell:=Vector2i(-1,-1)
var reported_grand_selection:String=""
var reported_grand_build:String=""
var reported_wave_forecast:String=""
var in_match:bool=false
var retry_after:float=0.0
var retry_count:int=0
var leave_dialog:ConfirmationDialog
var last_status:String=""
var reported_towers:int=-1
var reported_own_towers:int=-1
var reported_phase:String=""
var reported_zoom:int=-1
func setup(data:Dictionary,port:int=9081,path:String="user://shared-lab-identity-v1.json",offline:bool=false,wars:bool=false,network_wars:bool=false)->void:
	catalog=data;server_port=port;identity_path=path;tower_wars_mode=wars or network_wars;practice_mode=offline or (wars and not network_wars)
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	if practice_mode:
		client=SiegeTowerWarsPracticeClient.new("user://tower-wars-offline-unused-identity.json") if tower_wars_mode else SiegeSharedPracticeClient.new("user://shared-offline-unused-identity.json")
		(client as SiegeSharedPracticeClient).initialize_practice(catalog)
	else:client=SiegeTowerWarsLabClient.new(identity_path) if tower_wars_mode else SiegeSharedLabClient.new(identity_path)
	client.event_received.connect(on_event)
	show_lobby()
func _process(delta:float)->void:
	if client==null:return
	if client is SiegeSharedPracticeClient:
		client.advance_local(delta);return
	client.poll()
	if in_match and not client.connected:
		retry_after-=delta
		if retry_after<=0 and retry_count<6 and (client.ws==null or client.ws.get_ready_state()==WebSocketPeer.STATE_CLOSED):
			retry_count+=1;retry_after=2.0;client.reconnect()
			refresh_match()
func _exit_tree()->void:
	if client!=null:client.close()
func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(arena):arena.cancel_gesture()
		if is_instance_valid(audio_bus):audio_bus.stop_all()
	if client is SiegeSharedPracticeClient:
		if what==NOTIFICATION_APPLICATION_PAUSED:client.set_suspended(true)
		elif what==NOTIFICATION_APPLICATION_RESUMED:client.set_suspended(false)
func frame(fill:Color,border:Color)->StyleBoxFlat:
	var box:=StyleBoxFlat.new();box.bg_color=fill;box.border_color=border;box.set_border_width_all(1);box.set_corner_radius_all(9)
	box.content_margin_left=9;box.content_margin_right=9;box.content_margin_top=5;box.content_margin_bottom=5
	return box
func label(caption:String,pixels:int=22)->Label:
	var l:=Label.new();l.text=caption;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",pixels);l.add_theme_color_override("font_color",Color("#f5dec1"));return l
func button(parent:Control,caption:String,callback:Callable,pixels:int=20,primary:bool=false)->Button:
	var b:=Button.new();b.text=caption;b.custom_minimum_size.y=50;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.add_theme_font_size_override("font_size",pixels)
	b.add_theme_stylebox_override("normal",frame(Color("#35243a") if primary else Color("#201b30"),Color("#dfb879") if primary else Color("#76658c")))
	b.add_theme_stylebox_override("hover",frame(Color("#49314b"),Color("#f4d79e")))
	b.add_theme_stylebox_override("pressed",frame(Color("#592f50"),Color("#ffe3ac")))
	b.add_theme_stylebox_override("disabled",frame(Color("#1b1827"),Color("#464050")))
	b.add_theme_color_override("font_color",Color("#f7e0bd"));b.pressed.connect(callback);parent.add_child(b);return b
func clear_layout()->void:
	match_debrief=null
	if is_instance_valid(layout):remove_child(layout);layout.queue_free()
	layout=VBoxContainer.new();layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layout.add_theme_constant_override("separation",7);add_child(layout)
func header(caption:String)->void:
	var bar:=HBoxContainer.new();layout.add_child(bar)
	back_button=button(bar,"‹ BACK",request_back,17);back_button.custom_minimum_size.x=105;back_button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var title:=label(caption,25);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;bar.add_child(title)
func marathon_banner()->Texture2D:
	var original:Texture2D=load(MARATHON_KEYART)
	var crop:=AtlasTexture.new();crop.atlas=original
	# Keep the Sovereign and the multi-gate citadel legible in the wide lobby.
	crop.region=Rect2(0,45,1536,660)
	return crop
func show_lobby()->void:
	private_view=false;in_match=false;clear_layout();header("TOWER WARS" if tower_wars_mode else "CONVERGENCE CITADEL")
	lobby_art=TextureRect.new();lobby_art.texture=load(SiegeSharedTerrain.ECONOMY_ART if economy_selected else SiegeSharedTerrain.WARS_ART) if tower_wars_mode else marathon_banner();lobby_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;lobby_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;lobby_art.custom_minimum_size.y=230;layout.add_child(lobby_art)
	var r:=client.shared_result
	var has_result:bool=not r.is_empty() and SiegeSharedWire.result(r,client.shared_state)
	if has_result:
		lobby_art.custom_minimum_size.y=112
		if r.get("ruleset")==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET:
			lobby_art.texture=load(SiegeSharedTerrain.GRAND_ECONOMY_ART)
		elif r.get("ruleset")==SiegeWarEconomyMatch.ECONOMY_RULESET:
			lobby_art.texture=load(ECONOMY_KEYART)
			lobby_art.custom_minimum_size.y=172
		elif tower_wars_mode:lobby_art.texture=load(SiegeSharedTerrain.WARS_ART)
		elif r.get("arena")=="grand":lobby_art.texture=load(SiegeSharedTerrain.GRAND_ART)
		var personal:Dictionary={}
		if practice_mode and client is SiegeSharedPracticeClient and client.records!=null:
			personal=client.records.get_record("wars:economy:grand:4" if r.get("ruleset")==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET else (("wars:economy:"+str(int(r.team_size))) if r.get("ruleset")==SiegeWarEconomyMatch.ECONOMY_RULESET else ("shared:marathon:4" if r.get("arena")=="grand_marathon" else ("shared:grand:4" if r.get("arena")=="grand" else (("wars:" if tower_wars_mode else "shared:")+str(int(r.team_size)))))))
		match_debrief=SiegeSharedMatchDebrief.new();layout.add_child(match_debrief)
		if not match_debrief.present(r,client.shared_state,practice_mode,personal):
			match_debrief.queue_free();match_debrief=null
		else:
			match_debrief.replay_requested.connect(replay_last_match)
			var outcome:=match_debrief.headline.text
			lobby_art.modulate=Color(.70,.65,.73) if outcome=="DEFEAT" else (Color(.86,.90,1) if outcome=="DRAW" else Color.WHITE)
	else:
		layout.add_child(label(("TOWER WARS • OFFLINE" if practice_mode else "TOWER WARS • PRIVATE LOCAL TEST") if tower_wars_mode else ("SHARED SIEGE • OFFLINE REHEARSAL" if practice_mode else "SHARED SIEGE • PRIVATE TEST"),25))
		layout.add_child(label(("Defend your shrine, then spend earned gold to send enemies to the rival gate. Real AI opponents. No ranking." if practice_mode else "Defend your shared shrine and send paid enemies to real rival players. Private local host required. No ranking points.") if tower_wars_mode else ("You defend one shared shrine with AI teammates against AI rivals. No internet or ranking points." if practice_mode else "One allied battlefield, one shrine. Separate personal gold and shared defense. Unranked local test server only."),20))
	status_label=label("",20);layout.add_child(status_label)
	name_field=LineEdit.new();name_field.placeholder_text="Choose a local test name";name_field.max_length=20;name_field.custom_minimum_size.y=55;layout.add_child(name_field)
	name_field.text_submitted.connect(func(_value):name_field.release_focus();DisplayServer.virtual_keyboard_hide();register_name())
	connect_button=button(layout,"CONNECT TO LOCAL LAB",connect_lab,23,true)
	register_button=button(layout,"CREATE LOCAL PROFILE",register_name,22,true)
	economy_toggle=null
	if tower_wars_mode and practice_mode:
		economy_toggle=button(layout,"EMBER EXCHANGE • 6 WAVES" if economy_selected else "CLASSIC • 3 WAVES",toggle_economy_rules,20,true)
		economy_toggle.custom_minimum_size.y=59
		economy_toggle.tooltip_text="Switch between classic sends and earned in-game gold income."
	var row:=HBoxContainer.new();layout.add_child(row)
	two_button=button(row,"2v2 • 17×13",func():queue_size(2),22,true)
	four_button=button(row,"4v4 • 21×21",func():queue_size(4),22,true)
	grand_button=null;marathon_button=null;grand_economy_button=null
	if tower_wars_mode and practice_mode:
		grand_economy_button=button(layout,"GRAND EMBER • 4v4 • 27×27 • 8 WAVES",start_grand_economy,19,true)
		grand_economy_button.custom_minimum_size.y=57
		grand_economy_button.icon=load(SiegeSharedTerrain.GRAND_ECONOMY_ART);grand_economy_button.expand_icon=true;grand_economy_button.add_theme_constant_override("icon_max_width",70)
		grand_economy_button.tooltip_text="729 actual tiles, eight waves, earned gold and genuine local AI. Private local test room available separately."
	if not tower_wars_mode:
		grand_button=button(layout,"GRAND 4v4 • 27×27\n729 TILES • 65% LARGER ARENA",queue_grand,20,true)
		grand_button.custom_minimum_size.y=78;grand_button.icon=load(SiegeSharedTerrain.GRAND_ART);grand_button.expand_icon=true;grand_button.add_theme_constant_override("icon_max_width",94)
		if practice_mode:
			marathon_button=button(layout,"GRAND MARATHON • 8 WAVES",start_marathon,20,true)
			marathon_button.custom_minimum_size.y=61;marathon_button.icon=load(MARATHON_KEYART);marathon_button.expand_icon=true;marathon_button.add_theme_constant_override("icon_max_width",88)
	room_button=button(layout,"PRIVATE CUSTOM ROOM • INVITE FRIENDS",show_private_room,20,true)
	cancel_button=button(layout,"CANCEL SEARCH",func():client.leave_shared_queue())
	if tower_wars_mode and practice_mode:private_wars_button=button(layout,"PRIVATE LOCAL TOWER WARS TEST",func():private_wars_requested.emit(),20)
	else:private_wars_button=null
	refresh_lobby()
func replay_last_match()->void:
	if not practice_mode or in_match or client.shared_result.is_empty() or not SiegeSharedWire.result(client.shared_result,client.shared_state):return
	var r:=client.shared_result
	if tower_wars_mode:
		if r.get("ruleset")==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET:start_grand_economy();return
		var economy:bool=r.get("ruleset")==SiegeWarEconomyMatch.ECONOMY_RULESET
		if economy_selected!=economy:toggle_economy_rules()
		queue_size(int(r.team_size))
	elif r.get("arena")=="grand_marathon":start_marathon()
	elif r.get("arena")=="grand":queue_grand()
	else:queue_size(int(r.team_size))
func connect_lab()->void:
	if client.connected:return
	var err:=client.connect_local(server_port) if client.endpoint.is_empty() else client.reconnect()
	if err!=OK:last_status="Local lab connection unavailable"
	else:last_status="Connecting to local test server…"
	refresh_lobby()
func register_name()->void:
	if not client.connected or client.authenticated:return
	name_field.release_focus();DisplayServer.virtual_keyboard_hide()
	client.register_player(name_field.text.strip_edges());refresh_lobby()
func toggle_economy_rules()->void:
	if not tower_wars_mode or not practice_mode:return
	economy_selected=not economy_selected
	economy_toggle.text="EMBER EXCHANGE • 6 WAVES" if economy_selected else "CLASSIC • 3 WAVES"
	if is_instance_valid(lobby_art) and not is_instance_valid(match_debrief):lobby_art.texture=load(SiegeSharedTerrain.ECONOMY_ART if economy_selected else SiegeSharedTerrain.WARS_ART)
func queue_size(size:int)->void:
	var requested:bool=(client as SiegeTowerWarsPracticeClient).request_economy_practice(size) if economy_selected and practice_mode and client is SiegeTowerWarsPracticeClient else client.request_shared_queue(size)
	if requested:last_status="Joining %dv%d local search…"%[size,size]
	refresh_lobby()
func queue_grand()->void:
	if not tower_wars_mode and client.request_grand_queue():last_status="Joining Grand 4v4 • 27×27 local search…"
	refresh_lobby()
func start_grand_economy()->void:
	if tower_wars_mode and practice_mode and client is SiegeTowerWarsPracticeClient:
		(client as SiegeTowerWarsPracticeClient).request_grand_economy_practice()
func start_marathon()->void:
	if practice_mode and not tower_wars_mode and client is SiegeSharedPracticeClient:client.request_marathon_practice()
func enable_after_auth()->void:
	if client.authenticated and client.shared_advertised and not client.shared_opt_in:client.enable_shared()
func refresh_lobby()->void:
	if in_match or not is_instance_valid(status_label):return
	if private_view:
		status_label.text=last_status if not last_status.is_empty() else "Private local test • no ranked points"
		return
	status_label.text=last_status if not last_status.is_empty() else client.status
	if client.shared_enabled:status_label.text="Offline AI rehearsal • choose team size" if practice_mode else ("SEARCHING • GRAND 4v4 • UNRANKED" if client.grand_queued else ("SEARCHING • %dv%d • UNRANKED"%[client.shared_queued,client.shared_queued] if client.shared_queued>0 else ("Local Tower Wars server ready • unranked" if tower_wars_mode else "Local shared server ready • unranked")))
	var awaiting:=client.connected and not client.authenticated
	name_field.visible=awaiting;register_button.visible=awaiting
	connect_button.visible=not client.connected;connect_button.disabled=client.ws!=null and client.ws.get_ready_state()!=WebSocketPeer.STATE_CLOSED and not client.connected
	two_button.disabled=not client.shared_enabled or client.shared_queued>0
	four_button.disabled=not client.shared_enabled or client.shared_queued>0
	if is_instance_valid(grand_button):
		grand_button.visible=client.grand_advertised;grand_button.disabled=not client.shared_enabled or client.shared_queued>0
	if is_instance_valid(marathon_button):marathon_button.disabled=not client.shared_enabled or client.shared_queued>0
	if is_instance_valid(grand_economy_button):grand_economy_button.disabled=not client.shared_enabled or client.shared_queued>0
	room_button.visible=not practice_mode and client.private_room_advertised;room_button.disabled=not client.shared_enabled or client.shared_queued>0
	cancel_button.visible=client.shared_queued>0
	report_lobby.call_deferred()
func show_private_room()->void:
	if practice_mode or not client.private_room_advertised or not client.shared_enabled:return
	private_view=true;in_match=false;room_exit_to_main=false;clear_layout();header("PRIVATE CUSTOM ROOM")
	room_art=SiegeGrandRoomPreview.new() if client.private_room.get("grand_economy",false) else TextureRect.new();room_art.texture=load(SiegeSharedTerrain.GRAND_ECONOMY_ART if client.private_room.get("grand_economy",false) else (SiegeSharedTerrain.ECONOMY_ART if client.private_room.get("economy",false) else SiegeSharedTerrain.WARS_ART)) if tower_wars_mode else (marathon_banner() if client.private_room.get("marathon",false) else load(SiegeSharedTerrain.GRAND_ART));room_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;room_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;room_art.custom_minimum_size.y=210 if client.private_room.get("marathon",false) else 180;layout.add_child(room_art)
	room_create_buttons.clear();room_team_buttons.clear();room_member_labels.clear();room_team_headers.clear();room_capacity_label=null;room_start_button=null;room_join_button=null;room_code_entry=null;room_leave_button=null
	if client.private_room.is_empty():
		layout.add_child(label("HOST OR JOIN WITH FRIENDS",27))
		layout.add_child(label("Private local test • Invite-only rooms • Choose your own teams",19))
		var row:=HBoxContainer.new();layout.add_child(row)
		room_create_buttons["2"]=button(row,"HOST 2v2",func():client.create_private_room(2),20,true)
		room_create_buttons["4"]=button(row,"HOST 4v4",func():client.create_private_room(4),20,true)
		if client.grand_advertised:
			room_create_buttons["GRAND"]=button(layout,"HOST GRAND 4v4 • 729 TILES",func():client.create_private_room(4,true),20,true)
		if client.marathon_advertised:
			room_create_buttons["MARATHON"]=button(layout,"HOST GRAND MARATHON • 8 WAVES",func():client.create_private_room(4,true,true),20,true)
			room_create_buttons["MARATHON"].icon=load(MARATHON_KEYART);room_create_buttons["MARATHON"].expand_icon=true;room_create_buttons["MARATHON"].add_theme_constant_override("icon_max_width",88)
		if client.economy_advertised and tower_wars_mode:
			var economy_row:=HBoxContainer.new();layout.add_child(economy_row)
			room_create_buttons["ECONOMY_2"]=button(economy_row,"EMBER 2v2 • 6 WAVES",func():client.create_private_room(2,false,false,true),18,true)
			room_create_buttons["ECONOMY_4"]=button(economy_row,"EMBER 4v4 • 6 WAVES",func():client.create_private_room(4,false,false,true),18,true)
		if client.grand_economy_advertised and tower_wars_mode:
			room_create_buttons["GRAND_ECONOMY"]=button(layout,"HOST GRAND EMBER • 4v4 • 729 TILES",func():client.create_grand_economy_room(),18,true)
			room_create_buttons["GRAND_ECONOMY"].icon=load(SiegeSharedTerrain.GRAND_ECONOMY_ART);room_create_buttons["GRAND_ECONOMY"].expand_icon=true;room_create_buttons["GRAND_ECONOMY"].add_theme_constant_override("icon_max_width",78)

		room_code_entry=LineEdit.new();room_code_entry.placeholder_text="8-character invite code";room_code_entry.max_length=8;room_code_entry.custom_minimum_size.y=58;layout.add_child(room_code_entry)
		room_join_button=button(layout,"JOIN INVITE ROOM",join_private_code,22,true)
		room_code_entry.text_submitted.connect(func(_value):join_private_code())
	else:
		var r:=client.private_room
		var filled:int=r.members.filter(func(m):return not str(m.name).is_empty()).size()
		var total:int=int(r.team_size)*2
		var own_team:int=-1
		for member in r.members:
			if member.you:own_team=int(member.team)
		room_capacity_label=label(("%s%dv%d • %d/%d PLAYERS"%[("GRAND EMBER EXCHANGE " if r.get("grand_economy",false) else ("EMBER EXCHANGE " if r.get("economy",false) else ("MARATHON " if r.get("marathon",false) else ("GRAND " if r.grand else ("TOWER WARS " if tower_wars_mode else ""))))),int(r.team_size),int(r.team_size),filled,total]),23)
		room_capacity_label.add_theme_color_override("font_color",Color("#e7cd97") if not r.full else Color("#9be1b4"))
		layout.add_child(room_capacity_label)
		button(layout,"INVITE CODE • "+str(r.code)+" • COPY",func():DisplayServer.clipboard_set(str(r.code));last_status="Invite code copied";refresh_lobby(),23,true)
		var teams:=HBoxContainer.new();layout.add_child(teams)
		for side in range(2):
			var panel:=PanelContainer.new();panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL;panel.add_theme_stylebox_override("panel",frame(Color("#242434"),SiegeSharedTerrain.COLORS[side]));teams.add_child(panel)
			var column:=VBoxContainer.new();panel.add_child(column)
			var count:int=r.members.filter(func(m):return int(m.team)==side and not str(m.name).is_empty()).size()
			var team_header:=label("TEAM %s • %d/%d"%["A" if side==0 else "B",count,int(r.team_size)],22)
			team_header.add_theme_color_override("font_color",SiegeSharedTerrain.COLORS[side]);column.add_child(team_header);room_team_headers.append(team_header)
			for member in r.members:
				if int(member.team)!=side:continue
				var name:=str(member.name) if not str(member.name).is_empty() else "OPEN"
				if member.host:name+=" • HOST"
				if member.you:name+=" • YOU"
				var chip:=label(name,17);chip.custom_minimum_size.y=38;chip.tooltip_text=str(member.name)
				chip.add_theme_color_override("font_color",Color("#b1a8be") if str(member.name).is_empty() else (Color("#e6c483") if member.host else (Color("#b3e8d2") if member.you else Color("#f2e4cb"))))
				column.add_child(chip);room_member_labels.append(chip)
			var caption:="YOUR TEAM" if side==own_team else ("TEAM FULL" if count>=int(r.team_size) else ("JOIN TEAM "+("A" if side==0 else "B")))
			var pick:=button(column,caption,func():client.move_private_room(side),18);pick.disabled=side==own_team or count>=int(r.team_size);room_team_buttons.append(pick)
		room_start_button=button(layout,"START MATCH" if r.can_start else ("WAITING FOR %d PLAYERS"%(total-filled) if not r.full else "HOST STARTS MATCH"),func():client.start_private_room(),23,true)
		room_start_button.disabled=not r.can_start
		room_leave_button=button(layout,"LEAVE INVITE ROOM",func():client.leave_private_room(),19)
	status_label=label("",19);layout.add_child(status_label);refresh_lobby();report_room.call_deferred()
func join_private_code()->void:
	if not is_instance_valid(room_code_entry):return
	room_code_entry.release_focus();DisplayServer.virtual_keyboard_hide()
	if not client.join_private_room(room_code_entry.text):last_status="Enter a valid eight-character invite code";refresh_lobby()
func report_room()->void:
	if not private_view:return
	if OS.is_debug_build() and OS.has_feature("android") and is_instance_valid(room_capacity_label) and room_capacity_label.is_visible_in_tree() and client.private_room.get("marathon",false):
		print("SS_NATIVE_MARATHON_CAPACITY ",room_capacity_label.text)
		if is_instance_valid(room_art) and room_art.is_visible_in_tree() and room_art.texture is AtlasTexture:
			var original:Texture2D=room_art.texture.atlas
			print("SS_NATIVE_MARATHON_ROOM_ART ",original.resource_path," ",original.get_width()," ",original.get_height())
	if OS.is_debug_build() and OS.has_feature("android") and is_instance_valid(room_capacity_label) and room_capacity_label.is_visible_in_tree() and client.private_room.get("grand_economy",false):
		print("SS_NATIVE_GRAND_ECONOMY_CAPACITY ",room_capacity_label.text)
		if is_instance_valid(room_art) and room_art.is_visible_in_tree() and room_art.texture.resource_path==SiegeSharedTerrain.GRAND_ECONOMY_ART:print("SS_NATIVE_GRAND_ECONOMY_ROOM_ART ",room_art.texture.resource_path," ",room_art.texture.get_width()," ",room_art.texture.get_height())
	for key in room_create_buttons:report.call_deferred("SHARED_ROOM_CREATE_"+str(key),room_create_buttons[key])
	if is_instance_valid(room_code_entry):report.call_deferred("SHARED_ROOM_CODE",room_code_entry)
	if is_instance_valid(room_join_button):report.call_deferred("SHARED_ROOM_JOIN",room_join_button)
	if is_instance_valid(room_start_button):report.call_deferred("SHARED_ROOM_START",room_start_button)
	if is_instance_valid(room_leave_button):report.call_deferred("SHARED_ROOM_LEAVE",room_leave_button)
	for i in range(room_team_buttons.size()):report.call_deferred("SHARED_ROOM_TEAM_"+str(i),room_team_buttons[i])
func score_caption(own:Array,rival:Array)->String:return "Waves %d–%d • Shrine %d–%d • KOs %d–%d"%[int(own[0]),int(rival[0]),int(own[1]),int(rival[1]),int(own[2]),int(rival[2])]
func stat(parent:Control,key:String,caption:String)->Label:
	var panel:=PanelContainer.new();panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL;panel.custom_minimum_size.y=68
	var art:=StyleBoxTexture.new();art.texture=SHARED_HUD_FRAME;art.texture_margin_left=28;art.texture_margin_right=28;art.texture_margin_top=18;art.texture_margin_bottom=18
	art.content_margin_left=9;art.content_margin_right=9;art.content_margin_top=3;art.content_margin_bottom=3
	art.modulate_color=Color.WHITE.lerp(SHARED_HUD_COLORS[key],.17)
	panel.add_theme_stylebox_override("panel",art);parent.add_child(panel)
	var box:=VBoxContainer.new();box.add_theme_constant_override("separation",1);panel.add_child(box)
	var row:=HBoxContainer.new();row.size_flags_vertical=Control.SIZE_EXPAND_FILL;row.add_theme_constant_override("separation",4);box.add_child(row)
	var icon:=TextureRect.new();icon.texture=SHARED_HUD_ICONS[key];icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;icon.custom_minimum_size=Vector2(28,28)
	icon.size_flags_vertical=Control.SIZE_SHRINK_CENTER;row.add_child(icon);shared_hud_icons[key]=icon
	var l:=label(caption,19);l.size_flags_horizontal=Control.SIZE_EXPAND_FILL;l.add_theme_color_override("font_color",SHARED_HUD_COLORS[key]);row.add_child(l)
	if key!="gold":
		var meter:=ProgressBar.new();meter.show_percentage=false;meter.custom_minimum_size.y=5;meter.max_value=1.0;meter.step=.001
		meter.mouse_filter=Control.MOUSE_FILTER_IGNORE
		for part in ["background","fill"]:
			var style:=StyleBoxFlat.new();style.bg_color=Color("#11101d") if part=="background" else SHARED_HUD_COLORS[key];style.set_corner_radius_all(2)
			meter.add_theme_stylebox_override(part,style)
		box.add_child(meter);shared_hud_meters[key]=meter
	else:
		var spacer:=Control.new();spacer.custom_minimum_size.y=5;spacer.mouse_filter=Control.MOUSE_FILTER_IGNORE;box.add_child(spacer)
	return l
func refresh_shared_hud_meters(s:Dictionary)->void:
	if not shared_hud_meters.has_all(["shrine","wave"]):return
	var lives:=int(s.lives);var maximum:=maxi(1,int(s.max_lives));var cleared:=int(s.own_score[0]);var waves:=maxi(1,int(client.shared_geometry.get("waves",3)))
	shared_hud_meters.shrine.value=clampf(float(lives)/maximum,0,1)
	shared_hud_meters.wave.value=clampf(float(cleared)/waves,0,1)
	var tint:=Color("#ff777f") if lives*4<=maximum or arena.shrine_threat_count>0 else SHARED_HUD_COLORS.shrine
	var fill:StyleBoxFlat=shared_hud_meters.shrine.get_theme_stylebox("fill")
	fill.bg_color=tint
	shrine_label.add_theme_color_override("font_color",tint)
	shrine_label.tooltip_text="%d/%d actual sanctuary life"%[lives,maximum]
	wave_label.tooltip_text="%d/%d waves cleared"%[cleared,waves]
	var key:="%d %d %d %d"%[lives,maximum,cleared,waves]
	if OS.is_debug_build() and OS.has_feature("android") and gold_label.is_visible_in_tree() and reported_shared_hud!=key:
		reported_shared_hud=key
		print("SS_NATIVE_SHARED_HUD_METERS ",key)
func shared_action_icon(control:Button,key:String,width:int=22)->void:
	control.icon=SHARED_ACTION_ART[key];control.expand_icon=true;control.icon_alignment=HORIZONTAL_ALIGNMENT_LEFT
	control.add_theme_constant_override("icon_max_width",width)
	control.add_theme_constant_override("h_separation",4)
func shared_primary_frame(control:Button)->void:
	for mode in ["normal","hover","pressed"]:
		var art:=StyleBoxTexture.new();art.texture=SHARED_HUD_FRAME
		art.texture_margin_left=28;art.texture_margin_right=28;art.texture_margin_top=18;art.texture_margin_bottom=18
		art.content_margin_left=9;art.content_margin_right=9;art.content_margin_top=4;art.content_margin_bottom=4
		art.modulate_color=Color("#fff1ce") if mode=="normal" else (Color("#ffffff") if mode=="hover" else Color("#ffda9f"))
		control.add_theme_stylebox_override(mode,art)
func show_match()->void:
	private_view=false;in_match=true;retry_count=0;retry_after=0;last_status="";clear_layout()
	var s:=client.shared_state
	var rules= s.get("tower_wars",{}).get("ruleset")
	header(("GRAND EMBER EXCHANGE" if rules==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET else ("EMBER EXCHANGE" if rules==SiegeWarEconomyMatch.ECONOMY_RULESET else ("TOWER WARS" if tower_wars_mode else ("GRAND MARATHON" if s.get("marathon",false) else ("GRAND CONVERGENCE" if s.get("grand",false) else "SHARED")))))+" • %dv%d"%[int(s.team_size),int(s.team_size)])
	var hud:=HBoxContainer.new();layout.add_child(hud)
	shared_hud_icons.clear();shared_hud_meters.clear();reported_shared_hud=""
	gold_label=stat(hud,"gold","YOUR GOLD");shrine_label=stat(hud,"shrine","TEAM SHRINE");wave_label=stat(hud,"wave","WAVE")
	rival_label=label("",18);layout.add_child(rival_label)
	var members:=HBoxContainer.new();layout.add_child(members);member_labels.clear()
	for i in range(int(s.team_size)):
		var chip:=button(members,"P%d"%(i+1),func():focus_member(i),17)
		chip.custom_minimum_size.y=38;chip.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;chip.tooltip_text="Focus this player's actual sector";chip.add_theme_color_override("font_color",SiegeSharedTerrain.COLORS[i]);member_labels.append(chip)
	signal_label=label("",17);layout.add_child(signal_label);signal_label.hide()
	signal_gate=int(s.seat)
	var nav:=HBoxContainer.new();layout.add_child(nav)
	zoom_button=button(nav,"ZOOM +",func():arena.set_zoom((arena.zoom_index+1)%3);refresh_match(),16)
	gate_buttons.clear()
	for i in range(int(s.team_size)):
		var gate:=button(nav,str(i+1),func():
			signal_gate=i
			if arena.focus_gate(i) and OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SHARED_FOCUS ",i)
			refresh_match(),17);gate.add_theme_color_override("font_color",SiegeSharedTerrain.COLORS[i]);gate_buttons.append(gate)
	shrine_button=button(nav,"SHRINE",func():arena.focus_shrine();refresh_match(),15)
	map_button=button(nav,"MAP",toggle_minimap,15);shared_action_icon(map_button,"map",18)
	arena=SiegeSharedArena.new();arena.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(arena);arena.camera_changed.connect(func():
		if is_instance_valid(zoom_button) and is_instance_valid(arena):zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index])
	if not arena.setup(client.shared_geometry):return
	if is_instance_valid(audio_bus):arena.combat_sound_requested.connect(audio_bus.play_event)
	arena.cell_pressed.connect(on_cell);arena.apply_frame(s)
	minimap=SiegeSharedMinimap.new();arena.add_child(minimap);minimap.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	minimap.offset_left=-174;minimap.offset_right=-8;minimap.offset_top=8;minimap.offset_bottom=140;minimap.setup(arena);minimap.hide()
	var roster:=HBoxContainer.new();layout.add_child(roster)
	button(roster,"‹",func():SiegeGuardianRosterPaging.page(scroll,-1),24).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	scroll=ScrollContainer.new();scroll.custom_minimum_size.y=80;scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;roster.add_child(scroll)
	var cards:=HBoxContainer.new();scroll.add_child(cards);roster_buttons.clear()
	for kind in SiegeRankedDuel.KIT:
		var price:=int(catalog.towers[kind].cost);var card:=button(cards,"%s\n%d G"%[str(catalog.towers[kind].name),price],func():select_kind(kind),17)
		card.custom_minimum_size=Vector2(170,72);card.toggle_mode=true
		card.icon=arena.actors.guardian_texture({"kind":kind,"pose":-1});card.expand_icon=true;card.add_theme_constant_override("icon_max_width",50)
		roster_buttons[kind]=card
	button(roster,"›",func():SiegeGuardianRosterPaging.page(scroll,1),24).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	selection_label=label("",19);layout.add_child(selection_label)
	var actions:=HBoxContainer.new();layout.add_child(actions)
	upgrade_button=button(actions,"UPGRADE",func():tower_action("upgrade"),18)
	SiegeGuardianTierFX.configure_upgrade_button(upgrade_button)
	sell_button=button(actions,"SELL",func():tower_action("sell"),18);shared_action_icon(sell_button,"sell")
	ready_button=button(actions,"READY",func():client.shared_action("ready");refresh_match(),20,true);shared_action_icon(ready_button,"ready");shared_primary_frame(ready_button)
	# Keep the bottom actions in two actual rows; the old six-button row
	# could extend off a 720px phone when Upgrade/Sell and Wave text grew.
	var tactical:=HBoxContainer.new();layout.add_child(tactical)
	if practice_mode:pause_button=button(tactical,"PAUSE",toggle_practice_pause,19);shared_action_icon(pause_button,"pause")
	else:pause_button=null
	priority_button=button(tactical,"TARGET",cycle_shared_priority,16);shared_action_icon(priority_button,"target")
	signal_button=button(tactical,"SIGNAL",toggle_signals,17);shared_action_icon(signal_button,"signal")
	signal_panel=HBoxContainer.new();layout.add_child(signal_panel)
	signal_gate_label=label("GATE %d"%(signal_gate+1),17);signal_gate_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;signal_panel.add_child(signal_gate_label)
	signal_buttons.clear()
	for kind in SiegeSharedMatch.PING_KINDS:signal_buttons[kind]=button(signal_panel,kind.to_upper(),func():send_signal(kind),17)
	signal_panel.hide()
	if tower_wars_mode:
		send_button=button(tactical,"SEND",toggle_sends,18,true);shared_action_icon(send_button,"send");shared_primary_frame(send_button)
		# Native arena drawer, not an expanding layout row that can hide
		# the actual ready/send controls below the phone screen.
		send_panel=PanelContainer.new();send_panel.mouse_filter=Control.MOUSE_FILTER_STOP;send_panel.add_theme_stylebox_override("panel",frame(Color("#211a32"),Color("#cfad72")));arena.add_child(send_panel)
		send_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		var send_content:=VBoxContainer.new();send_content.add_theme_constant_override("separation",3);send_panel.add_child(send_content)
		send_info=label("",17);send_content.add_child(send_info)
		var target_row:=HBoxContainer.new();send_content.add_child(target_row);send_gate_buttons.clear();send_gate=0
		for gate in range(int(s.team_size)):
			var pick:=button(target_row,"GATE %d"%(gate+1),func():choose_send_gate(gate),17);pick.toggle_mode=true;send_gate_buttons.append(pick)
		var kinds:=HBoxContainer.new();send_content.add_child(kinds);send_kind_buttons.clear();var kind_index:=0
		for kind in SiegeTowerWarsMatch.PRICES:
			if kind_index>0 and kind_index%3==0:kinds=HBoxContainer.new();send_content.add_child(kinds)
			var price:=int(SiegeTowerWarsMatch.PRICES[kind])
			var card:=button(kinds,str(catalog.enemies[kind].name)+"\n%d G"%price,func():send_monster(kind),17);card.custom_minimum_size.y=50;card.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;card.tooltip_text=str(catalog.enemies[kind].name);send_kind_buttons[kind]=card;kind_index+=1
		send_panel.hide()
	else:send_button=null;send_panel=null
	reconnect_button=button(layout,"RECONNECT",func():retry_count=0;retry_after=0;client.reconnect(),20,true)
	status_label=label("",18);layout.add_child(status_label)
	selected_cell=Vector2i(-1,-1);selected_kind="spirit";reported_towers=-1;reported_own_towers=-1;reported_phase="";reported_zoom=-1;reported_wars_receipt="";reported_income_key="";reported_raid_key="";reported_income_offer="";reported_signal_key="";reported_priority_key="";reported_wave_forecast=""
	refresh_match();report_match.call_deferred()
func select_kind(kind:String)->void:
	if kind not in SiegeRankedDuel.KIT:return
	selected_kind=kind;selected_cell=Vector2i(-1,-1);arena.selected=selected_cell;arena.queue_redraw();refresh_match()
func selected_tower()->Dictionary:
	for t in client.shared_state.get("towers",[]):
		if Vector2i(int(t.cell[0]),int(t.cell[1]))==selected_cell:return t
	return {}
func on_cell(cell:Vector2i)->void:
	selected_cell=cell
	var t:=selected_tower()
	if t.is_empty() and arena.build_hint(cell) and not client.shared_pending and client.connected and int(client.shared_state.gold)>=int(catalog.towers[selected_kind].cost):
		client.shared_action("place",{"kind":selected_kind,"x":cell.x,"y":cell.y})
	refresh_match()
func tower_action(op:String)->void:
	var t:=selected_tower()
	if t.is_empty() or int(t.owner)!=int(client.shared_state.seat) or client.shared_pending or not client.connected:return
	client.shared_action(op,{"x":selected_cell.x,"y":selected_cell.y});refresh_match()
func cycle_shared_priority()->void:
	var t:=selected_tower()
	if t.is_empty() or int(t.owner)!=int(client.shared_state.seat) or client.shared_pending or not client.connected:return
	if client.shared_state.board_phase not in ["build","wave"]:return
	var index:=SiegeBattle.PRIORITIES.find(str(t.priority))
	var priority:String=SiegeBattle.PRIORITIES[(index+1)%SiegeBattle.PRIORITIES.size()]
	client.shared_action("priority",{"x":selected_cell.x,"y":selected_cell.y,"priority":priority})
	refresh_match()
func focus_member(seat:int)->void:
	if not is_instance_valid(arena) or not arena.focus_sector(seat):return
	signal_gate=seat
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SHARED_SECTOR ",seat)
	refresh_match()
func refresh_match()->void:
	if not in_match or not is_instance_valid(arena) or client.shared_state.is_empty():return
	var s:=client.shared_state
	gold_label.text="YOUR GOLD\n%d"%int(s.gold);shrine_label.text="TEAM SHRINE\n%d/%d"%[int(s.lives),int(s.max_lives)];wave_label.text="WAVE\n%d/%d"%[int(s.wave),int(client.shared_geometry.get("waves",3))]
	var income_view:Dictionary=s.get("tower_wars",{})
	if income_view.get("ruleset") in [SiegeWarEconomyMatch.ECONOMY_RULESET,SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET]:
		gold_label.text+=" • +%d/W"%int(income_view.income)
		gold_label.tooltip_text="Earned income %d G • Income paid once per cleared non-final wave"%int(income_view.income_paid)
		if OS.is_debug_build() and OS.has_feature("android") and gold_label.is_visible_in_tree():
			var income_key:="%d %d"%[int(income_view.income),int(income_view.income_paid)]
			if income_key!=reported_income_key:reported_income_key=income_key;print("SS_NATIVE_ECONOMY_INCOME ",income_key)
	if arena.shrine_threat_count>0:shrine_label.text+=" • %d NEAR"%arena.shrine_threat_count
	refresh_shared_hud_meters(s)
	rival_label.text=score_caption(s.own_score,s.rival_score)+" • %.1fs / %.1fs"%[float(s.own_combat_ticks)/30.0,float(s.rival_combat_ticks)/30.0]
	var boss_caption:=arena.boss_gate_caption()
	var raid_caption:=arena.raid_gate_caption()
	if not boss_caption.is_empty() or not raid_caption.is_empty():
		rival_label.text+="\n"+boss_caption+("  •  " if not boss_caption.is_empty() and not raid_caption.is_empty() else "")+raid_caption
	rival_label.add_theme_color_override("font_color",Color("#f7cf82") if arena.active_boss_count>0 else (Color("#ffb290") if not raid_caption.is_empty() else Color("#f9e5ca")))
	if OS.is_debug_build() and OS.has_feature("android") and raid_caption!=reported_raid_key:
		reported_raid_key=raid_caption
		print("SS_NATIVE_SHARED_RAID_WARNING ",raid_caption if not raid_caption.is_empty() else "CLEAR")
	for member in s.members:
		var seat:=int(member.seat)
		var caption:="P%d"%[seat+1]+(" YOU" if seat==int(s.seat) else (" AI" if practice_mode else ""))
		var spoken_name:=str(member.get("name",""))
		if not practice_mode and not spoken_name.is_empty() and seat!=int(s.seat):
			caption+=" "+spoken_name.left(8)
		member_labels[seat].tooltip_text="Focus %s • actual sector"%(spoken_name if not spoken_name.is_empty() else caption)
		if member.forfeited:caption+=" • OUT"
		elif int(member.get("offline_ticks",0))>0:caption+=" • LOST"
		elif member.ready:caption+=" ✓"
		member_labels[seat].text=caption+"\n%d/%d"%[arena.formation_count(seat),SiegeSharedBoard.PLAYER_TOWER_CAP]
	zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index]
	for i in range(gate_buttons.size()):
		var threats:int=arena.threat_lanes[i] if i<arena.threat_lanes.size() else 0
		var queued:int=arena.raid_queued_lanes[i] if i<arena.raid_queued_lanes.size() else 0
		var live:int=arena.raid_live_lanes[i] if i<arena.raid_live_lanes.size() else 0
		# The accepted server queue includes ordinary enemies and paid raids.
		# Never add the raid count twice or reveal the rival's private queue.
		var waiting:=int(s.pending_lanes[i]);var active_enemies:=int(s.active_lanes[i])
		var forecast:="%d →%d"%[i+1,waiting] if s.phase=="build" and s.board_phase=="build" and waiting>0 else str(i+1)
		gate_buttons[i].text="%d !%d"%[i+1,threats] if threats>0 else ("%d +%d"%[i+1,queued] if queued>0 else ("%d ×%d"%[i+1,live] if live>0 else forecast))
		var bosses:int=arena.boss_lanes[i] if i<arena.boss_lanes.size() else 0
		gate_buttons[i].add_theme_color_override("font_color",Color("#f7cf82") if bosses>0 else (Color("#ffad90") if threats>0 or live>0 or queued>0 else SiegeSharedTerrain.COLORS[i]))
		gate_buttons[i].tooltip_text="Gate %d • %d enemies queued (includes raids) • %d active • %d enemies near shrine%s%s%s"%[i+1,waiting,active_enemies,threats,(" • %d active Sovereign"%bosses) if bosses>0 else "",(" • %d incoming next wave"%queued) if queued>0 else "",(" • %d active raiders"%live) if live>0 else ""]
	for kind in roster_buttons:roster_buttons[kind].set_pressed_no_signal(kind==selected_kind)
	var active:=client.connected and client.authenticated and client.shared_enabled and not client.shared_pending and not client.shared_match_id.is_empty() and (not practice_mode or not (client as SiegeSharedPracticeClient).paused)
	var t:=selected_tower();var yours:=not t.is_empty() and int(t.owner)==int(s.seat)
	arena.set_selected_range(t)
	# Do not promise a purchase during connection/pending/paused states,
	# with insufficient gold, or while inspecting an existing guardian.
	arena.set_placement_guide(active and t.is_empty() and int(s.gold)>=int(catalog.towers[selected_kind].cost))
	upgrade_button.visible=yours;sell_button.visible=yours;priority_button.visible=yours
	priority_button.disabled=not active or not yours or s.board_phase not in ["build","wave"]
	priority_button.text="TGT "+str(t.get("priority","first")).to_upper() if yours else "TARGET"
	upgrade_button.disabled=not active or not yours or int(t.get("upgrade_cost",-1))<0 or int(s.gold)<int(t.get("upgrade_cost",999999))
	sell_button.disabled=not active or not yours
	if OS.is_debug_build() and OS.has_feature("android") and income_view.get("ruleset")==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET and s.phase=="build":
		var build_key:="%d %d"%[int(s.wave),int(s.gold)]
		if build_key!=reported_grand_build:reported_grand_build=build_key;print("SS_NATIVE_GRAND_ECONOMY_BUILD_GOLD ",build_key)
		if yours and upgrade_button.is_visible_in_tree():
			var selection_key:="%d %d %d %d %d %d %s"%[int(s.wave),selected_cell.x,selected_cell.y,int(t.level),int(t.get("upgrade_cost",-1)),int(s.gold),str(not upgrade_button.disabled)]
			if selection_key!=reported_grand_selection:
				reported_grand_selection=selection_key;print("SS_NATIVE_GRAND_ECONOMY_SELECTED ",selection_key)
				if not upgrade_button.disabled:report.call_deferred("SHARED_GRAND_UPGRADE",upgrade_button)
		else:reported_grand_selection=""
	SiegeGuardianTierFX.update_upgrade_icon(upgrade_button,t.get("level"),int(t.get("upgrade_cost",-1)),yours)
	if yours:
		upgrade_button.text="UPGRADE %d G"%int(t.get("upgrade_cost",0)) if int(t.get("upgrade_cost",-1))>=0 else "MAX TIER"
		sell_button.text="SELL +%d G"%int(t.get("sell_value",0))
	var view:=arena.current_selected_range()
	selection_label.text=("%s • P%d • Tier %d • R %.1f • %s"%[str(catalog.towers[t.kind].name),int(t.owner)+1,int(t.level),float(t.range),str(t.priority).to_upper()]) if not view.is_empty() else (("FORMATION FULL • 12/12 • upgrade or sell a guardian" if arena.formation_count(int(s.seat))>=SiegeSharedBoard.PLAYER_TOWER_CAP else "%s • %d G • Tap owned/shared free cell"%[str(catalog.towers[selected_kind].name),int(catalog.towers[selected_kind].cost)]) if t.is_empty() else "%s • P%d • Tier %d • %s"%[str(catalog.towers[t.kind].name),int(t.owner)+1,int(t.level),str(t.priority).to_upper()])
	if t.is_empty() and arena.placement_guide_enabled and arena.zoom_index>0 and s.phase=="build" and arena.formation_count(int(s.seat))<SiegeSharedBoard.PLAYER_TOWER_CAP:
		selection_label.text="%s • %d G • Route-side hints"%[str(catalog.towers[selected_kind].name),int(catalog.towers[selected_kind].cost)]
	var lane_labels:Array[String]=[]
	for i in range(view.get("lane_counts",[]).size()):
		if int(view.lane_counts[i])>0:lane_labels.append("G%d: %d"%[i+1,int(view.lane_counts[i])])
	selection_label.tooltip_text=("Actual server range %.2f • %d unique route cells in reach • "%[float(view.range),int(view.unique_cells)]+(", ".join(lane_labels) if not lane_labels.is_empty() else "No route centers in reach")+". Estimate of cell centers, not damage.") if not view.is_empty() else "Zoom into your sector: colored corner marks suggest legal route-side cells; gold marks shared space. Other legal cells remain buildable."
	ready_button.disabled=not active or s.phase!="build" or bool(s.members[int(s.seat)].ready)
	ready_button.text=("READY ✓" if s.members[int(s.seat)].ready else "READY • %ds"%ceili(float(s.build_ticks)/30.0)) if s.phase=="build" else "IN BATTLE"
	reconnect_button.visible=not client.connected
	status_label.text=("Offline rehearsal • AI teammates and rivals • unranked" if practice_mode else ("Private Tower Wars • Unranked" if tower_wars_mode else "Private shared siege • Unranked")) if client.connected else ("Reconnecting (%d/6)"%retry_count if retry_count<6 else "Connection lost. Reconnect to resume if grace remains.")
	if client.connected and s.phase=="build" and s.board_phase=="build" and not s.finished:
		var total:=0
		for count in s.pending_lanes:total+=int(count)
		status_label.text="NEXT WAVE: %d enemies • %s • Unranked"%[total,"Offline AI" if practice_mode else "Private"]
		var counts:Array[String]=[]
		for count in s.pending_lanes:counts.append(str(int(count)))
		var forecast_key:="%d %d %s"%[int(s.wave)+1,total," ".join(counts)]
		if OS.is_debug_build() and OS.has_feature("android") and status_label.is_visible_in_tree() and forecast_key!=reported_wave_forecast:
			reported_wave_forecast=forecast_key
			print("SS_NATIVE_SHARED_WAVE_FORECAST ",forecast_key)
	else:reported_wave_forecast=""
	if practice_mode and is_instance_valid(pause_button):
		var stopped:bool=(client as SiegeSharedPracticeClient).paused
		pause_button.text="RESUME" if stopped else "PAUSE"
		var icon:Texture2D=SHARED_ACTION_ART.ready if stopped else SHARED_ACTION_ART.pause
		if pause_button.icon!=icon:pause_button.icon=icon
	if tower_wars_mode:refresh_send_panel(active)
	signal_button.visible=s.has("pings");signal_button.disabled=not active or not s.has("pings")
	signal_gate_label.text="GATE %d"%(signal_gate+1)
	var team_signals:Array[String]=[]
	for ping in s.get("pings",[]):team_signals.append("P%d %s G%d"%[int(ping.seat)+1,str(ping.kind).to_upper(),int(ping.gate)+1])
	signal_label.text=" • ".join(team_signals);signal_label.visible=not team_signals.is_empty()
	for kind in signal_buttons:signal_buttons[kind].disabled=not active
	if OS.is_debug_build() and OS.has_feature("android") and yours:
		var priority_key:="%d:%s"%[int(t.id),str(t.priority)]
		if priority_key!=reported_priority_key:
			reported_priority_key=priority_key;print("SS_NATIVE_SHARED_PRIORITY ",int(t.id)," ",str(t.priority)," ",int(s.gold))
	if OS.is_debug_build() and OS.has_feature("android"):
		var signal_key:="|".join(team_signals)
		if signal_key!=reported_signal_key:
			reported_signal_key=signal_key
			for ping in s.get("pings",[]):print("SS_NATIVE_SHARED_SIGNAL_STATE ",int(ping.seat)," ",ping.kind," ",int(ping.gate)," ",int(s.gold))
			report_match.call_deferred()
		if reported_towers!=s.towers.size():
			reported_towers=s.towers.size();print("SS_NATIVE_SHARED_TOWERS ",int(s.team_size)," ",reported_towers," ",int(s.gold))
		var own_count:=0
		for tower in s.towers:
			if int(tower.owner)==int(s.seat):own_count+=1
		if reported_own_towers!=own_count:
			reported_own_towers=own_count
			print("SS_NATIVE_SHARED_OWN_TOWERS ",own_count," ",int(s.gold))
			report_match.call_deferred()
		var phase_key:="%s %d"%[s.phase,int(s.wave)]
		if reported_phase!=phase_key:
			reported_phase=phase_key;print("SS_NATIVE_SHARED_PHASE ",phase_key)
			report_match.call_deferred()
		if reported_zoom!=arena.zoom_index:
			reported_zoom=arena.zoom_index;print("SS_NATIVE_SHARED_ZOOM ",reported_zoom," ",arena.tile)
			report_match.call_deferred()
func toggle_minimap()->void:
	if not is_instance_valid(minimap):return
	minimap.visible=not minimap.visible
	map_button.text="HIDE MAP" if minimap.visible else "MAP"
	if minimap.visible:minimap.refresh()
	if OS.is_debug_build() and OS.has_feature("android"):report_match.call_deferred()
func toggle_signals()->void:
	if not is_instance_valid(signal_panel) or not client.shared_state.has("pings"):return
	signal_panel.visible=not signal_panel.visible
	if signal_panel.visible and is_instance_valid(send_panel):send_panel.hide()
	refresh_match()
	if OS.is_debug_build() and OS.has_feature("android"):report_match.call_deferred()
func send_signal(kind:String)->void:
	if not client.shared_state.has("pings") or kind not in SiegeSharedMatch.PING_KINDS:return
	if client.shared_action("ping",{"kind":kind,"gate":signal_gate}):signal_panel.hide()
	refresh_match()
func toggle_sends()->void:
	if not tower_wars_mode or not is_instance_valid(send_panel):return
	send_panel.visible=not send_panel.visible
	if send_panel.visible and is_instance_valid(signal_panel):signal_panel.hide()
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SHARED_SEND_DRAWER ",send_panel.visible)
	refresh_match()
func choose_send_gate(index:int)->void:
	if index<0 or index>=send_gate_buttons.size():return
	send_gate=index;refresh_match()
func send_monster(kind:String)->void:
	if not tower_wars_mode or not SiegeTowerWarsMatch.PRICES.has(kind):return
	client.shared_action("send",{"kind":kind,"gate":send_gate})
	# Network action is only a request; render/report a receipt after the
	# authoritative server frame confirms the actual payment.
	refresh_match()
# Preview only, derived from the actual bounded income rule. The model
# still owns every payment; this never credits gold or predicts a clear.
static func economy_send_preview(wars:Dictionary,kind:String,waves:int)->Dictionary:
	if wars.get("ruleset") not in [SiegeWarEconomyMatch.ECONOMY_RULESET,SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET] or not wars.get("income_steps",{}).has(kind):return {}
	var marginal:=clampi(int(wars.income_steps[kind]),0,maxi(0,int(wars.income_cap)-int(wars.income)))
	var clears:=maxi(0,waves-int(wars.next_wave))
	return {"rate":marginal,"eligible_clears":clears,"max_additional_gold":marginal*clears}
func refresh_send_panel(active:bool)->void:
	if not is_instance_valid(send_button) or not is_instance_valid(send_panel):return
	var s:=client.shared_state;var wars:Dictionary=s.get("tower_wars",{})
	if wars.is_empty():send_button.disabled=true;send_panel.hide();return
	if OS.is_debug_build() and OS.has_feature("android") and not wars.last.is_empty() and int(wars.last.wave)==int(wars.next_wave) and int(wars.used)>0:
		var receipt_key:="%s:%d"%[str(wars.last),int(wars.used)]
		if receipt_key!=reported_wars_receipt:
			reported_wars_receipt=receipt_key
			print("SS_NATIVE_TOWER_WARS_SEND ",wars.last.kind," ",int(wars.last.gate)," ",int(wars.last.cost)," ",int(s.gold))
	send_button.disabled=not active or not bool(wars.available)
	send_button.text="SEND %d/2"%int(wars.used) if s.phase=="build" and int(wars.next_wave) in range(2,int(client.shared_geometry.get("waves",3))+1) else "SEND • W2+"
	if s.phase!="build":send_panel.hide()
	if not send_panel.visible:return
	fit_send_panel.call_deferred()
	send_info.text="Next wave %d • rival gate %d • %d/2 paid sends"%[int(wars.next_wave),send_gate+1,int(wars.used)]
	var alerts:PackedStringArray=[]
	for gate in range(wars.incoming.size()):
		if int(wars.incoming[gate])>0:alerts.append("G%d +%d"%[gate+1,int(wars.incoming[gate])])
	if not alerts.is_empty():send_info.text+=" • Incoming "+", ".join(alerts)
	if wars.get("ruleset") in [SiegeWarEconomyMatch.ECONOMY_RULESET,SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET]:
		var remaining:=maxi(0,int(client.shared_geometry.get("waves",6))-int(wars.next_wave))
		send_info.text+="\nIncome +%d/%d G/W • Earned %d G • %s"%[int(wars.income),int(wars.income_cap),int(wars.income_paid),("%d payouts left"%remaining) if remaining>0 else "Final wave: no payout"]
	for gate in range(send_gate_buttons.size()):
		send_gate_buttons[gate].text="GATE %d%s"%[gate+1," +%d"%int(wars.outgoing[gate]) if int(wars.outgoing[gate])>0 else ""]
	if not wars.last.is_empty():send_info.text+="\nLast: %s → gate %d (%d G)"%[str(wars.last.kind),int(wars.last.gate)+1,int(wars.last.cost)]
	for index in range(send_gate_buttons.size()):send_gate_buttons[index].set_pressed_no_signal(index==send_gate)
	for kind in send_kind_buttons:
		var unlocked:=int(wars.next_wave)>=int(wars.unlocks[kind])
		send_kind_buttons[kind].text="%s\n%s"%[str(catalog.enemies[kind].name),"%d G"%int(wars.prices[kind]) if unlocked else "WAVE %d"%int(wars.unlocks[kind])]
		send_kind_buttons[kind].tooltip_text=""
		if unlocked and wars.has("income_steps"):
			var preview:=economy_send_preview(wars,kind,int(client.shared_geometry.get("waves",6)))
			if int(preview.eligible_clears)==0:
				send_kind_buttons[kind].text+=" • FINAL"
				send_kind_buttons[kind].tooltip_text="Final wave: this send pressures the rival, but there is no later income payout."
			elif int(preview.rate)==0:
				send_kind_buttons[kind].text+=" • CAP"
				send_kind_buttons[kind].tooltip_text="Income cap reached. You may still dispatch this enemy for pressure, but it adds no income."
			else:
				send_kind_buttons[kind].text+=" • +%d/W"%int(preview.rate)
				send_kind_buttons[kind].tooltip_text="Adds +%dG per successful non-final clear; at most +%dG across %d eligible clears. Not guaranteed."%[int(preview.rate),int(preview.max_additional_gold),int(preview.eligible_clears)]
		send_kind_buttons[kind].disabled=not active or not bool(wars.available) or not unlocked or int(s.gold)<int(wars.prices[kind])
	if OS.is_debug_build() and OS.has_feature("android"):
		if wars.get("ruleset") in [SiegeWarEconomyMatch.ECONOMY_RULESET,SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET] and send_info.is_visible_in_tree() and send_kind_buttons.has("hound") and send_kind_buttons.hound.is_visible_in_tree():
			var actual_offer:=str(send_kind_buttons.hound.text).replace("\n"," ")
			var actual_info:=send_info.text.replace("\n"," | ")
			var offer_key:="%s:%s"%[actual_offer,actual_info]
			if offer_key!=reported_income_offer:
				reported_income_offer=offer_key;print("SS_NATIVE_ECONOMY_OFFER ",actual_offer," | ",actual_info)
		for i in range(send_gate_buttons.size()):report.call_deferred("SHARED_SEND_GATE_%d"%i,send_gate_buttons[i])
		for kind in send_kind_buttons:report.call_deferred("SHARED_SEND_"+str(kind).to_upper(),send_kind_buttons[kind])
		report.call_deferred("SHARED_READY",ready_button)
func fit_send_panel()->void:
	if not is_instance_valid(send_panel) or not is_instance_valid(arena) or not send_panel.visible:return
	var height:=send_panel.get_combined_minimum_size().y
	send_panel.offset_left=6;send_panel.offset_right=-6;send_panel.offset_bottom=-6;send_panel.offset_top=-height-6
func toggle_practice_pause()->void:
	if not practice_mode or not client is SiegeSharedPracticeClient:return
	client.set_paused(not client.paused)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SHARED_PAUSE ",client.paused," ",client.game.tick)
	refresh_match()
func request_back()->void:
	if private_view:
		if not client.private_room.is_empty():
			room_exit_to_main=true
			if not client.leave_private_room():room_exit_to_main=false
		else:show_lobby()
		return
	if not in_match:
		client.close();back_requested.emit();return
	if is_instance_valid(leave_dialog):return
	leave_dialog=ConfirmationDialog.new();leave_dialog.title="Leave shared siege?"
	leave_dialog.dialog_text="Leave this offline rehearsal? The current match will be discarded." if practice_mode else "Your team continues. You can reconnect within the short grace period. This local test has no ranked points."
	var was_paused:=practice_mode and (client as SiegeSharedPracticeClient).paused
	if practice_mode:client.set_paused(true)
	add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():client.close();back_requested.emit())
	leave_dialog.canceled.connect(func():
		if practice_mode:client.set_paused(was_paused)
		leave_dialog.queue_free();leave_dialog=null;refresh_match())
	leave_dialog.popup_centered()
func on_event(e:Dictionary)->void:
	match str(e.get("event","")):
		"connected":last_status="Local server connected";refresh_lobby()
		"registered","authenticated":last_status="Local profile authenticated";enable_after_auth.call_deferred();refresh_lobby()
		"shared_support":
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SHARED_ENABLED")
			last_status=""
			if in_match and client.shared_match_id.is_empty() and not e.get("resumable",false):show_lobby()
			elif not in_match:refresh_lobby()
		"shared_queued","shared_left":
			if OS.is_debug_build() and OS.has_feature("android") and e.event=="shared_queued":
				print("SS_NATIVE_SHARED_QUEUED ",int(client.shared_queued))
				if client.grand_queued:print("SS_NATIVE_SHARED_GRAND_QUEUED")
			refresh_lobby()
		"shared_room":
			last_status=""
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SHARED_ROOM ",client.private_room.code," ",int(client.private_room.team_size)," ",client.private_room.grand," ",client.private_room.full," ",client.private_room.can_start)
			show_private_room()
		"shared_room_left":
			last_status=""
			if room_exit_to_main:show_lobby()
			else:show_private_room()
		"shared_room_starting":last_status="Starting private match…";refresh_lobby()
		"shared_start":show_match()
		"shared_state":
			if in_match and is_instance_valid(arena):arena.apply_frame(client.shared_state);refresh_match()
		"shared_ack":refresh_match()
		"shared_end":
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SHARED_RESULT ",(("wars" if practice_mode else "wars_lab") if tower_wars_mode else ("offline" if practice_mode else "lab"))," ",JSON.stringify(client.shared_result))
			show_lobby()
		"disconnected":
			last_status="Local test server disconnected";retry_after=0.0
			if in_match:refresh_match()
			elif private_view:show_lobby()
			else:refresh_lobby()
		"error":last_status=client.status;refresh_lobby();refresh_match()
func report(target:String,control:Control,local:Vector2=Vector2(-1,-1))->void:
	if not OS.is_debug_build() or not OS.has_feature("android") or not is_instance_valid(control):return
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(control) or not control.is_visible_in_tree():return
	if local.x<0 and not get_viewport_rect().encloses(control.get_global_rect()):
		print("SS_NATIVE_SHARED_CONTROL_OUTSIDE ",target," ",control.get_global_rect());return
	var p:=control.get_screen_transform()*(control.size*.5 if local.x<0 else local)
	print("SS_NATIVE_TOUCH ",target," ",roundi(p.x)," ",roundi(p.y))
func report_lobby()->void:
	if in_match:return
	if is_instance_valid(match_debrief) and match_debrief.is_visible_in_tree():
		if OS.is_debug_build() and OS.has_feature("android"):
			print("SS_NATIVE_TEAM_DEBRIEF ",match_debrief.result_mode," ",match_debrief.headline.text," ",match_debrief.own_label.text," / ",match_debrief.rival_label.text)
			if is_instance_valid(lobby_art) and lobby_art.texture!=null and lobby_art.texture.resource_path==ECONOMY_KEYART:print("SS_NATIVE_ECONOMY_KEYART_RESULT ",int(lobby_art.texture.get_width())," ",int(lobby_art.texture.get_height()))
			if is_instance_valid(lobby_art) and lobby_art.texture!=null and lobby_art.texture.resource_path==SiegeSharedTerrain.GRAND_ECONOMY_ART:print("SS_NATIVE_GRAND_ECONOMY_RESULT_ART ",int(lobby_art.texture.get_width())," ",int(lobby_art.texture.get_height()))
		report.call_deferred("SHARED_COPY_RESULT",match_debrief.copy_button)
		if is_instance_valid(match_debrief.replay_button):report.call_deferred("SHARED_REPLAY_RESULT",match_debrief.replay_button)
	for pair in [["SHARED_CONNECT",connect_button],["SHARED_NAME",name_field],["SHARED_REGISTER",register_button],["SHARED_QUEUE_2",two_button],["SHARED_QUEUE_4",four_button],["SHARED_CANCEL",cancel_button]]:
		if is_instance_valid(pair[1]):report.call_deferred(pair[0],pair[1])
	if is_instance_valid(private_wars_button):report.call_deferred("WARS_PRIVATE",private_wars_button)
	if is_instance_valid(economy_toggle):report.call_deferred("WARS_ECONOMY_TOGGLE",economy_toggle)
	if is_instance_valid(grand_economy_button):report.call_deferred("WARS_GRAND_ECONOMY",grand_economy_button)
	if is_instance_valid(grand_button) and grand_button.visible:report.call_deferred("SHARED_QUEUE_GRAND",grand_button)
	if is_instance_valid(marathon_button) and marathon_button.visible:report.call_deferred("SHARED_MARATHON",marathon_button)
	if is_instance_valid(room_button) and room_button.visible:report.call_deferred("SHARED_ROOMS",room_button)
func report_match()->void:
	if not OS.is_debug_build() or not OS.has_feature("android") or not in_match:return
	await get_tree().process_frame;await get_tree().process_frame
	if not in_match or not is_instance_valid(arena):return
	if ready_button.is_visible_in_tree() and map_button.is_visible_in_tree() and signal_button.is_visible_in_tree() and ready_button.icon==SHARED_ACTION_ART.ready and map_button.icon==SHARED_ACTION_ART.map and signal_button.icon==SHARED_ACTION_ART.signal:
		print("SS_NATIVE_SHARED_ACTION_ART ",ready_button.icon.resource_path," ",map_button.icon.resource_path," ",signal_button.icon.resource_path)
	if shared_hud_icons.size()==3 and shared_hud_icons.values().all(func(icon):return icon.is_visible_in_tree() and icon.get_rect().size.x>=24 and icon.texture!=null):
		print("SS_NATIVE_SHARED_HUD_ART ",shared_hud_icons.gold.texture.resource_path," ",shared_hud_icons.shrine.texture.resource_path," ",shared_hud_icons.wave.texture.resource_path)
	print("SS_NATIVE_SHARED_MATCH ",int(client.shared_state.team_size)," ",int(client.shared_state.seat)," ",arena.extent.x," ",arena.extent.y," ",int(client.shared_state.team))
	if client.shared_state.get("marathon",false) and is_instance_valid(wave_label) and wave_label.text.ends_with("/8"):print("SS_NATIVE_SHARED_MARATHON_HUD 8")
	if client.shared_state.get("tower_wars",{}).get("ruleset")==SiegeWarEconomyMatch.ECONOMY_RULESET and wave_label.text.ends_with("/6") and is_instance_valid(arena.terrain.art):
		print("SS_NATIVE_ECONOMY_ART ",arena.terrain.art.resource_path," ",arena.terrain.art.get_width()," ",arena.terrain.art.get_height()," 6")
	if client.shared_state.get("tower_wars",{}).get("ruleset")==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET and wave_label.text.ends_with("/8") and is_instance_valid(arena.terrain.art) and arena.terrain.art.resource_path==SiegeSharedTerrain.GRAND_ECONOMY_ART:
		print("SS_NATIVE_GRAND_ECONOMY_ART ",arena.terrain.art.resource_path," ",arena.terrain.art.get_width()," ",arena.terrain.art.get_height()," 8")
	report.call_deferred("SHARED_ZOOM",zoom_button);report.call_deferred("SHARED_READY",ready_button)
	report_shared_pad.call_deferred(-1)
	for i in range(gate_buttons.size()):
		report.call_deferred("SHARED_GATE_%d"%i,gate_buttons[i]);report.call_deferred("SHARED_PLAYER_%d"%i,member_labels[i])
	report.call_deferred("SHARED_SHRINE",shrine_button)
	report.call_deferred("SHARED_MAP",map_button)
	if is_instance_valid(priority_button) and priority_button.visible:report.call_deferred("SHARED_TARGET",priority_button)
	report.call_deferred("SHARED_SIGNAL",signal_button)
	if is_instance_valid(signal_panel) and signal_panel.visible:
		for kind in signal_buttons:report.call_deferred("SHARED_SIGNAL_"+str(kind).to_upper(),signal_buttons[kind])
	if is_instance_valid(minimap) and minimap.visible:
		for i in range(arena.geometry.routes.size()):
			var gate:Array=arena.geometry.routes[i][0]
			report.call_deferred("SHARED_MAP_GATE_%d"%i,minimap,minimap.map_point(Vector2(gate[0],gate[1])))

	if is_instance_valid(pause_button):report.call_deferred("SHARED_PAUSE",pause_button)
	if is_instance_valid(send_button):report.call_deferred("SHARED_SEND",send_button)
	var pads:=touch_report_pads(arena.extent.x)
	for i in range(pads.size()):report_shared_pad.call_deferred(i)

## Resolve live camera geometry at report time, not before waiting for
## Android layout frames. A stale zoom-local pixel can target another
## legal cell (the player would then buy a real wrong tower).
func shared_pad_target(index:int)->Dictionary:
	if not in_match or not is_instance_valid(arena) or client.shared_state.is_empty():return {}
	var pads:=touch_report_pads(arena.extent.x)
	if index>=pads.size() or index< -1:return {}
	var cell:=arena.shrine+Vector2i(-1,-1) if index==-1 else pads[index]
	if not arena.visible_cell(cell):return {}
	var local:=arena.point(Vector2(cell))
	if arena.cell_at(local)!=cell:return {}
	var s:=client.shared_state
	return {"index":index,"zoom":arena.zoom_index,"width":arena.extent.x,"phase":s.phase,"wave":int(s.wave),"own":arena.formation_count(int(s.seat)),"cell":cell,"local":local,"screen":arena.get_screen_transform()*local}
func report_shared_pad(index:int)->void:
	if not OS.is_debug_build() or not OS.has_feature("android"):return
	await get_tree().process_frame;await get_tree().process_frame
	var target:=shared_pad_target(index)
	if target.is_empty() or not arena.is_visible_in_tree():return
	var p:Vector2=target.screen
	print("SS_NATIVE_SHARED_PAD_TARGET ",index," ",target.zoom," ",target.width," ",target.phase," ",target.wave," ",target.own," ",target.cell.x," ",target.cell.y," ",roundi(p.x)," ",roundi(p.y))
	print("SS_NATIVE_TOUCH ","SHARED_PAD" if index==-1 else "SHARED_PAD_%d"%index," ",roundi(p.x)," ",roundi(p.y))

# Return a typed array using assign: an untyped ternary literal raises a
# runtime error in installed Godot even when desktop tests never enter
# Android-only reporting. The same selector is exercised by native tests.
static func touch_report_pads(width:int)->Array[Vector2i]:
	var pads:Array[Vector2i]=[]
	if width==27:
		pads.assign([Vector2i(3,11),Vector2i(5,11),Vector2i(6,10),Vector2i(7,10),Vector2i(8,11)])
	elif width==21:
		pads.assign([Vector2i(2,9),Vector2i(2,8),Vector2i(4,9),Vector2i(5,9),Vector2i(6,9)])
	elif width==17:
		pads.assign([Vector2i(1,5),Vector2i(2,5),Vector2i(2,4),Vector2i(3,7),Vector2i(4,6)])
	return pads

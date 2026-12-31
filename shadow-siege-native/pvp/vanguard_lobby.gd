class_name SiegeVanguardLobby
extends Control
## Native local practice UI. The same authoritative match drives every
## affordable fighter, worker, enemy send, and result. AI are labeled.
signal back_requested
signal private_requested(size:int,variant:String)
var catalog:Dictionary={}
var audio_bus:Node
var practice:SiegeVanguardPractice
var arena:SiegeVanguardArena
var layout:VBoxContainer
var party_size:int=1
var arena_variant:String="classic"
var variant_buttons:Dictionary={}
var difficulty_buttons:Dictionary={}
var difficulty:String="standard"
var difficulty_caption:Label
var variant_row:HBoxContainer
var map_preview:SiegeVanguardMapPreview
var map_caption:Label
var size_buttons:Dictionary={}
var play_button:Button
var private_button:Button
var stats:Dictionary={}
var score_label:Label
var threat_label:Label
var diagnostic_threat:String=""
var economy_label:Label
var role_detail_label:Label
var warrior_info_button:Button
var warrior_info_dialog:SiegeVanguardInfoDialog
var warrior_info_slot:int=-1
var warrior_info_role:String=""
var round_recap_label:Label
var diagnostic_recap_wave:int=-1
var team_label:Label
var squad_button:Button
var squad_dialog:SiegeVanguardInfoDialog
var squad_gate_buttons:Array[Button]=[]
var message_label:Label
var worker_button:Button
var raids_button:Button
var raid_guide_button:Button
var raid_guide_dialog:SiegeVanguardInfoDialog
var raid_guide_tab:Button
var defense_guide_open:bool=false
var raid_row:HBoxContainer
var gate_button:Button
var send_buttons:Dictionary={}
var raid_page:int=0
var raid_page_button:Button
const RAID_PAGES=[["scout","armor","hound","healer"],["shield","warden","scarab"]]
var roster_buttons:Dictionary={}
var roster_page:int=0
var roster_page_button:Button
var diagnostic_payload_sequence:int=0
var recruit_button:Button
var forge_button:Button
var release_button:Button
var ready_button:Button
var debrief_button:Button
var debrief_dialog:SiegeVanguardInfoDialog
var debrief_copy_button:Button
var debrief_copy_epoch:int=0
var pause_button:Button
var speed_button:Button
var zoom_button:Button
var full_map_button:Button
var control_panel:VBoxContainer
var full_map_open:bool=false
var map_button:Button
var minimap:SiegeVanguardMinimap
var team_ping_button:Button
var team_ping_panel:HBoxContainer
var team_ping_gate_button:Button
var team_ping_buttons:Dictionary={}
var team_ping_open:bool=false
var team_ping_gate:int=0
var selected_role:String="vanguard"
var selected_slot:int=-1
var raid_gate:int=0
var raids_open:bool=false
var speed:float=1.0
var message:String=""
var leave_dialog:ConfirmationDialog
var diagnostic_generation:int=0
var diagnostic_key:String=""
var diagnostic_meter:String=""
var diagnostic_result:bool=false
func setup(data:Dictionary)->void:catalog=data
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL;resized.connect(fit_offline_selection);show_selection()
func _process(delta:float)->void:advance(delta)
func _notification(what:int)->void:
	if practice==null:return
	if what==NOTIFICATION_APPLICATION_PAUSED:
		practice.set_suspended(true)
		if is_instance_valid(arena):arena.cancel_gesture()
		if is_instance_valid(audio_bus):audio_bus.stop_all()
	elif what==NOTIFICATION_APPLICATION_RESUMED:practice.set_suspended(false)
func style(bg:Color,edge:Color)->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=bg;s.border_color=edge;s.set_border_width_all(1);s.set_corner_radius_all(9)
	s.content_margin_left=7;s.content_margin_right=7;s.content_margin_top=4;s.content_margin_bottom=4;return s
func label(caption:String,points:int=20)->Label:
	var l:=Label.new();l.text=caption;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",points);l.add_theme_color_override("font_color",Color("#f7e8cf"));return l
func button(parent:Control,caption:String,callback:Callable,points:int=18,primary:bool=false)->Button:
	var b:=Button.new();b.text=caption;b.custom_minimum_size.y=48;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.add_theme_font_size_override("font_size",points)
	b.add_theme_stylebox_override("normal",style(Color("#49342a") if primary else Color("#282837"),Color("#d8b67e") if primary else Color("#846d68")))
	b.add_theme_stylebox_override("pressed",style(Color("#684837"),Color("#ffe0a0")));b.add_theme_stylebox_override("hover",style(Color("#443844"),Color("#c0a48d")))
	b.add_theme_stylebox_override("disabled",style(Color("#201e2a"),Color("#524a50")));b.add_theme_color_override("font_color",Color("#fff0d5"));b.pressed.connect(callback);parent.add_child(b);return b
func clear_layout()->void:
	if is_instance_valid(warrior_info_dialog):warrior_info_dialog.queue_free();warrior_info_dialog=null
	if is_instance_valid(squad_dialog):squad_dialog.queue_free();squad_dialog=null;squad_gate_buttons.clear()
	debrief_copy_epoch+=1
	if is_instance_valid(debrief_dialog):debrief_dialog.queue_free();debrief_dialog=null;debrief_copy_button=null
	if is_instance_valid(raid_guide_dialog):raid_guide_dialog.queue_free();raid_guide_dialog=null
	if is_instance_valid(audio_bus):audio_bus.stop_all()
	if is_instance_valid(layout):remove_child(layout);layout.queue_free()
	layout=VBoxContainer.new();layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layout.add_theme_constant_override("separation",7);add_child(layout)
func header(caption:String)->void:
	var row:=HBoxContainer.new();layout.add_child(row)
	button(row,"‹ BACK",request_back,17).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var title:=label(caption,24);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(title)
func show_selection()->void:
	practice=null;clear_layout();header("VANGUARD CLASH")
	map_preview=SiegeVanguardMapPreview.new();map_preview.custom_minimum_size.y=245;map_preview.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(map_preview)
	map_caption=label("",18);layout.add_child(map_caption)
	layout.add_child(label("RECRUIT • FIGHT • SEND",31))
	layout.add_child(label("Recruit moving warriors with Gold. Earn Ember from clears and workers to send rival hordes.",20))
	var row:=HBoxContainer.new();layout.add_child(row);size_buttons.clear()
	for n in [1,2,4]:
		var b:=button(row,"%dv%d"%[n,n],func():choose_size(n),23,true);b.custom_minimum_size.y=68;b.toggle_mode=true;size_buttons[n]=b
	variant_row=HBoxContainer.new();layout.add_child(variant_row);variant_buttons.clear()
	for choice in ["classic",SiegeVanguardBoard.PORTRAIT_DUEL,SiegeVanguardBoard.FOUNDRY_DUEL]:
		var b:=button(variant_row,"CLASSIC" if choice=="classic" else SiegeVanguardBoard.map_name(1,choice),func():arena_variant=choice;refresh_selection(),19,true)
		b.toggle_mode=true;variant_buttons[choice]=b
	var levels:=HBoxContainer.new();layout.add_child(levels);difficulty_buttons.clear()
	for level in ["standard","veteran"]:
		var choice:=button(levels,str(level).to_upper(),func():difficulty=level;refresh_selection(),19,true)
		choice.toggle_mode=true;difficulty_buttons[level]=choice
	difficulty_caption=label("",17);layout.add_child(difficulty_caption)
	layout.add_child(label("OFFLINE REHEARSAL • AI allies and rivals • No ranked points",19))
	play_button=button(layout,"PLAY OFFLINE",start_match,24,true);play_button.custom_minimum_size.y=70
	# Enabled when the actual independent local client lobby is integrated.
	private_button=button(layout,"PRIVATE LOCAL • REAL PLAYERS",func():private_requested.emit(party_size,arena_variant),20)
	fit_offline_selection();refresh_selection()
func fit_offline_selection()->void:
	if practice!=null or not is_instance_valid(map_preview) or map_preview.get_parent()!=layout:return
	map_preview.custom_minimum_size.y=245 if size.y>=1000 or size.y<1 else 118
func choose_size(n:int)->void:
	party_size=n
	if n!=1:arena_variant="classic"
	refresh_selection()
func refresh_selection()->void:
	for n in size_buttons:size_buttons[n].set_pressed_no_signal(int(n)==party_size)
	variant_row.visible=party_size==1
	for key in variant_buttons:variant_buttons[key].set_pressed_no_signal(key==arena_variant)
	map_preview.set_map(party_size,arena_variant)
	var portrait:=party_size==1 and arena_variant==SiegeVanguardBoard.PORTRAIT_DUEL
	var foundry:=party_size==1 and arena_variant==SiegeVanguardBoard.FOUNDRY_DUEL
	map_caption.text=("%s • "%SiegeVanguardBoard.map_name(party_size,arena_variant))+("%d×%d • %d ROUTE CELLS"%[map_preview.extent.x,map_preview.extent.y,map_preview.route_cells()])
	if foundry:map_caption.text+="  •  6 HEAT VENTS: FOES +30% SPEED"
	for level in difficulty_buttons:difficulty_buttons[level].set_pressed_no_signal(level==difficulty)
	difficulty_caption.text="Veteran AI: denser firing lines, early Ember investment and sustained raiding." if difficulty=="veteran" else "Standard AI: learn formations, workers and raids."
	play_button.text="PLAY OFFLINE %dv%d"%[party_size,party_size]+(" • VETERAN" if difficulty=="veteran" else "")
	private_button.disabled=false;private_button.text="PRIVATE LOCAL • OBSIDIAN FOUNDRY" if foundry else ("PRIVATE LOCAL • EMERALD STAIR" if portrait else "PRIVATE LOCAL • REAL PLAYERS")
	if diagnostic():report_selection.call_deferred()
func local_mode()->bool:return true
func network_match_caption()->String:return "PRIVATE LOCAL • UNRANKED"
func current_frame()->Dictionary:return practice.frame() if practice!=null else {}
func command_available()->bool:return practice!=null and not practice.paused and not practice.suspended
func submit_command(op:String,args:Dictionary={})->bool:return practice.human(op,args) if practice!=null else false
func start_match()->void:
	practice=SiegeVanguardPractice.new(catalog,party_size,arena_variant,difficulty)
	var title:="%s • 1v1 • OFFLINE"%SiegeVanguardBoard.map_name(1,arena_variant) if SiegeVanguardBoard.portrait_variant(arena_variant) else "VANGUARD • %dv%d • OFFLINE AI"%[party_size,party_size]
	if difficulty=="veteran":title+=" • VETERAN"
	open_battle_ui(SiegeVanguardProjection.geometry(practice.game.boards[0]),title)
func open_battle_ui(g:Dictionary,caption:String)->void:
	team_ping_open=false;full_map_open=false;team_ping_gate=int(current_frame().get("seat",0));speed=1;roster_page=0;selected_role="vanguard";selected_slot=-1;raid_gate=0;raid_page=0;raids_open=false;diagnostic_key="";diagnostic_meter="";diagnostic_result=false;diagnostic_threat="";diagnostic_recap_wave=-1;diagnostic_generation+=1
	message="Move your BUILDER: tap a road slot, select a warrior and BUILD. Swipe to zoom."
	clear_layout();header(caption)
	stats.clear();var hud:=HBoxContainer.new();layout.add_child(hud)
	for key in ["gold","ember","shrine","wave"]:stats[key]=SiegeSoloHud.card(hud,key,key.to_upper(),true)
	score_label=label("",18);layout.add_child(score_label);team_label=label("",17);layout.add_child(team_label)
	threat_label=label("GATES CLEAR",15);threat_label.custom_minimum_size.y=29;layout.add_child(threat_label)
	var nav:=HBoxContainer.new();layout.add_child(nav)
	zoom_button=button(nav,"ZOOM +",func():arena.set_zoom((arena.zoom_index+1)%3),16)
	map_button=button(nav,"MAP",toggle_minimap,16)
	full_map_button=button(nav,"FULL MAP",toggle_full_map,15)
	full_map_button.tooltip_text="Expand the battlefield; drag to zoom and pan. Tap CONTROLS to return."
	speed_button=button(nav,"1× SPEED",func():speed=2.0 if speed==1.0 else 1.0;refresh(),17);SiegeSoloHud.action(speed_button,"speed",18)
	pause_button=button(nav,"PAUSE",func():if practice!=null:practice.set_paused(not practice.paused);refresh(),17);SiegeSoloHud.action(pause_button,"pause",18)
	speed_button.visible=local_mode();pause_button.visible=local_mode()
	team_ping_button=button(nav,"TEAM PING",func():team_ping_open=not team_ping_open;refresh(),16,true)
	team_ping_button.visible=not local_mode() and party_size>1
	squad_button=button(nav,"SQUAD",show_squad,16);squad_button.visible=party_size>1
	team_ping_panel=HBoxContainer.new();layout.add_child(team_ping_panel);team_ping_panel.hide()
	team_ping_gate_button=button(team_ping_panel,"GATE 1 ›",func():team_ping_gate=(team_ping_gate+1)%party_size;refresh(),15)
	team_ping_buttons.clear()
	for kind in SiegeSharedMatch.PING_KINDS:
		var signal_button:=button(team_ping_panel,str(kind).to_upper(),func():send_team_ping(kind),15,true)
		signal_button.tooltip_text="Team-only tactical marker; no damage, gold, or RP bonus."
		team_ping_buttons[kind]=signal_button
	arena=SiegeVanguardArena.new();arena.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(arena)
	arena.setup_vanguard(g);arena.cell_pressed.connect(select_slot)
	if is_instance_valid(audio_bus):arena.combat_sound_requested.connect(audio_bus.play_event)
	minimap=SiegeVanguardMinimap.new();arena.add_child(minimap)
	minimap.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	minimap.offset_left=-166;minimap.offset_right=-8;minimap.offset_top=8;minimap.offset_bottom=142
	minimap.setup(arena);minimap.hide()
	arena.camera_changed.connect(func():
		if is_instance_valid(zoom_button) and is_instance_valid(arena):zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index]
		if diagnostic():diagnostic_generation+=1;report_battle.call_deferred(diagnostic_generation))
	control_panel=VBoxContainer.new();control_panel.add_theme_constant_override("separation",7);layout.add_child(control_panel)
	var roster:=HBoxContainer.new();control_panel.add_child(roster);roster_buttons.clear()
	for role in SiegeVanguardBoard.roster(bool(g.get("support_roster",false))):
		var spec:Dictionary=SiegeVanguardBoard.role_spec(role)
		var card:=button(roster,"%s\n%d G"%[role.to_upper(),int(spec.cost)],func():selected_role=role;roster_page=1 if role==SiegeVanguardBoard.SUPPORT_ROLE else 0;refresh(),15)
		card.toggle_mode=true;card.custom_minimum_size.y=86;card.expand_icon=true;card.icon=(arena.actors as SiegeVanguardActors).fighter_texture({"kind":role,"mode":"idle","pose":-1})
		card.add_theme_constant_override("icon_max_width",58);card.tooltip_text="HP %d • Attack %d • Range %.2f • Blocks %d"%[int(spec.hp),int(spec.damage),float(spec.range),int(spec.block)];roster_buttons[role]=card
		if role==SiegeVanguardBoard.SUPPORT_ROLE:card.tooltip_text="HP %d • Heal up to %d / %.1fs, max 12%% ally HP • Own lane, no revive"%[int(spec.hp),int(spec.heal),float(spec.heal_interval)]
	var role_info:=HBoxContainer.new();control_panel.add_child(role_info)
	role_detail_label=label("",15);role_detail_label.custom_minimum_size.y=24;role_detail_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;role_info.add_child(role_detail_label)
	warrior_info_button=button(role_info,"STATS",show_warrior_info,14)
	warrior_info_button.size_flags_horizontal=Control.SIZE_SHRINK_END;warrior_info_button.custom_minimum_size=Vector2(74,32)
	warrior_info_button.tooltip_text="Inspect actual warrior stats and compare the next forge tier without spending gold."
	roster_page_button=button(role_info,"SUPPORT ›",func():roster_page=1-roster_page;selected_role=SiegeVanguardBoard.SUPPORT_ROLE if roster_page==1 else "vanguard";refresh(),14)
	roster_page_button.size_flags_horizontal=Control.SIZE_SHRINK_END;roster_page_button.custom_minimum_size=Vector2(110,32)
	roster_page_button.visible=bool(g.get("support_roster",false))
	economy_label=label("",17);control_panel.add_child(economy_label)
	round_recap_label=label("",15);round_recap_label.autowrap_mode=TextServer.AUTOWRAP_OFF;round_recap_label.clip_text=true;round_recap_label.custom_minimum_size.y=27;round_recap_label.add_theme_color_override("font_color",Color("#a4ead1"));round_recap_label.hide();control_panel.add_child(round_recap_label)
	var economy:=HBoxContainer.new();control_panel.add_child(economy)
	worker_button=button(economy,"WORKER",buy_worker,18,true)
	raids_button=button(economy,"SEND ENEMIES",func():raids_open=not raids_open;refresh(),18,true);SiegeSoloHud.action(raids_button,"wave",18)
	raid_guide_button=button(economy,"RAID GUIDE",show_raid_guide,15)
	raid_row=HBoxContainer.new();control_panel.add_child(raid_row)
	gate_button=button(raid_row,"GATE 1",func():raid_gate=(raid_gate+1)%party_size;refresh(),15)
	send_buttons.clear()
	for kind in RAID_PAGES[0]+RAID_PAGES[1]:
		var c:=button(raid_row,kind.to_upper(),func():send(kind),14);c.custom_minimum_size.y=66;send_buttons[kind]=c
	raid_page_button=button(raid_row,"MORE ›",func():raid_page=1-raid_page;refresh(),14)
	raid_page_button.custom_minimum_size.x=75
	var actions:=HBoxContainer.new();control_panel.add_child(actions)
	recruit_button=button(actions,"RECRUIT",recruit,19,true);SiegeSoloHud.action(recruit_button,"build",20,true)
	forge_button=button(actions,"FORGE",forge,18);SiegeGuardianTierFX.configure_upgrade_button(forge_button)
	release_button=button(actions,"SELL",release,18);SiegeSoloHud.action(release_button,"sell",18)
	debrief_button=button(actions,"MATCH SUMMARY",show_debrief,18);debrief_button.hide()
	ready_button=button(actions,"READY",ready,20,true);SiegeSoloHud.action(ready_button,"wave",20,true)
	message_label=label(message,18);message_label.custom_minimum_size.y=52;control_panel.add_child(message_label)
	refresh()
	if diagnostic():
		print("SS_NATIVE_VANGUARD_START ",mode_name()," ",party_size," ",arena.extent.x," ",arena.extent.y)
		print("SS_NATIVE_VANGUARD_ART ",arena.terrain.art.resource_path," ",arena.terrain.art.get_width()," ",arena.terrain.art.get_height())
func own_ping_cooldown(f:Dictionary)->int:
	for row in f.get("pings",[]):
		if int(row.seat)==int(f.get("seat",-1)):
			return maxi(0,int(row.left)-(SiegeSharedMatch.PING_DURATION-SiegeSharedMatch.PING_COOLDOWN))
	return 0
func send_team_ping(kind:String)->void:
	if local_mode() or party_size<=1 or not team_ping_open or kind not in SiegeSharedMatch.PING_KINDS:return
	var f:=current_frame()
	if f.is_empty() or f.get("finished",true) or not command_available() or own_ping_cooldown(f)>0:return
	if submit_command("ping",{"kind":kind,"gate":team_ping_gate}):
		team_ping_open=false;message="Team signal requested.";refresh()
func ping_back()->bool:
	if not team_ping_open:return false
	team_ping_open=false;refresh();return true
func squad_text()->String:return SiegeVanguardSquadGuide.text(current_frame(),local_mode())
func show_squad()->void:
	if party_size<=1:return
	var summary:=squad_text()
	if summary.is_empty():return
	if not is_instance_valid(squad_dialog):
		squad_dialog=SiegeVanguardInfoDialog.new();squad_dialog.title="VANGUARD • SQUAD";squad_dialog.evidence_tag="SQUAD";squad_dialog.evidence_enabled=diagnostic();add_child(squad_dialog)
		squad_gate_buttons.clear()
		for lane in range(party_size):
			var gate:=squad_dialog.add_button("G%d"%[lane+1],true,str(lane))
			gate.tooltip_text="Focus the actual allied gate %d without changing formation."%(lane+1);squad_gate_buttons.append(gate)
		squad_dialog.custom_action.connect(func(action_name):
			if action_name.is_valid_int():focus_squad_gate(int(action_name)))
	squad_dialog.set_squad_view(current_frame(),local_mode());squad_dialog.popup_centered(Vector2i(640,870))
	if diagnostic():
		report_json_payload("SQUAD",{"text":summary})
		report_squad_controls.call_deferred()
func focus_squad_gate(lane:int)->bool:
	if not is_instance_valid(squad_dialog) or not squad_dialog.visible or not is_instance_valid(arena) or lane not in range(party_size):return false
	if not arena.focus_gate(lane):return false
	squad_dialog.hide()
	if diagnostic():
		print("SS_NATIVE_VANGUARD_SQUAD_FOCUS ",lane," ",arena.zoom_index)
		report_squad_focus_settled.call_deferred(lane)
	return true
func report_squad_focus_settled(lane:int)->void:
	# A slow Android emulator may have processed the camera command before
	# its display has rendered the hidden modal. Wait for actual frames.
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	if not is_instance_valid(squad_dialog) or squad_dialog.visible or not is_instance_valid(arena) or arena.zoom_index!=1 or lane not in range(arena.geometry.routes.size()):return
	var gate:Array=arena.geometry.routes[lane][0]
	if arena.visible_cell(Vector2i(int(gate[0]),int(gate[1]))):
		print("SS_NATIVE_VANGUARD_SQUAD_FOCUS_SETTLED ",lane," ",arena.zoom_index)
func report_squad_controls()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if is_instance_valid(squad_dialog) and squad_dialog.visible:
		report_point("VANGUARD_SQUAD_CLOSE",squad_dialog.get_ok_button())
		var fitting:=0
		for panel in squad_dialog.squad_cards:
			if squad_dialog.scroll.get_global_rect().encloses(panel.get_global_rect()):fitting+=1
		print("SS_NATIVE_VANGUARD_SQUAD_CARDS ",squad_dialog.squad_cards.size()," ",fitting)
		for lane in range(squad_gate_buttons.size()):report_point("VANGUARD_SQUAD_GATE_%d"%lane,squad_gate_buttons[lane])
func squad_back()->bool:
	if not is_instance_valid(squad_dialog) or not squad_dialog.visible:return false
	squad_dialog.hide();return true
func toggle_full_map()->void:
	if not is_instance_valid(control_panel) or not is_instance_valid(arena):return
	full_map_open=not full_map_open
	control_panel.visible=not full_map_open
	full_map_button.text="CONTROLS" if full_map_open else "FULL MAP"
	if diagnostic():
		diagnostic_generation+=1;report_battle.call_deferred(diagnostic_generation)
func full_map_back()->bool:
	if not full_map_open:return false
	toggle_full_map();return true
func toggle_minimap()->void:
	if not is_instance_valid(minimap):return
	minimap.visible=not minimap.visible;map_button.text="HIDE MAP" if minimap.visible else "MAP"
	if minimap.visible:minimap.refresh()
	if diagnostic():diagnostic_generation+=1;report_battle.call_deferred(diagnostic_generation)
func camera_back()->bool:
	if not is_instance_valid(arena):return false
	if arena.zoom_index==0 and (not is_instance_valid(minimap) or not minimap.visible):return false
	if is_instance_valid(minimap) and minimap.visible:toggle_minimap()
	arena.set_zoom(0);return true
func select_slot(cell:Vector2i)->void:
	selected_slot=arena.own_slot(cell)
	if selected_slot>=0:arena.move_builder_to_slot(selected_slot)
	if selected_slot<0:message="Recruit only on your own highlighted formation road."
	elif not arena.fighter_at_slot(selected_slot).is_empty():message="Selected your warrior: forge or release in preparation."
	elif arena_variant==SiegeVanguardBoard.FOUNDRY_DUEL and cell in SiegeVanguardBoard.FOUNDRY_RUSH_CELLS:message="HEAT VENT • Foes +30% speed here. Melee warriors can still block."
	else:message="Free formation slot. Recruit with earned gold."
	refresh()
func recruit()->void:
	if submit_command("recruit",{"slot":selected_slot,"kind":selected_role}):message="Warrior recruited. It will move and fight automatically." if local_mode() else "Recruitment requested."
	else:message="Recruit unavailable: check slot, gold, capacity and preparation."
	refresh()
func forge()->void:
	if submit_command("forge",{"slot":selected_slot}):message="Your warrior forged to the next tier." if local_mode() else "Forge requested."
	else:message="Forge unavailable."
	refresh()
func release()->void:
	if submit_command("release",{"slot":selected_slot}):message="Warrior released; actual partial refund." if local_mode() else "Release requested."
	else:message="Release unavailable."
	refresh()
func buy_worker()->void:
	if submit_command("worker"):message="Worker recruited. More Ember after every cleared wave." if local_mode() else "Worker requested."
	else:message="Worker unavailable."
	refresh()
## Bounded log transport for exact rendered text/data, including Unicode.
## This is diagnostic only, never the gameplay/network protocol.
static func diagnostic_json_parts(tag:String,data:Dictionary,sequence:int)->PackedStringArray:
	if tag not in ["LADDER","RAID_GUIDE","DEBRIEF","SQUAD","DEFENSE","WARRIOR_STATS"]:return PackedStringArray()
	var encoded:=Marshalls.raw_to_base64(JSON.stringify(data).to_utf8_buffer())
	var total:=ceili(float(encoded.length())/420.0)
	var parts:=PackedStringArray()
	for index in range(total):
		parts.append("SS_NATIVE_VANGUARD_%s_PART %d %d %d %s"%[tag,sequence,index,total,encoded.substr(index*420,420)])
	parts.append("SS_NATIVE_VANGUARD_%s_END %d %d"%[tag,sequence,total])
	return parts
func report_json_payload(tag:String,data:Dictionary)->void:
	if not diagnostic():return
	diagnostic_payload_sequence+=1
	for line in diagnostic_json_parts(tag,data,diagnostic_payload_sequence):print(line)
func raid_guide_text()->String:return SiegeVanguardRaidGuide.text(current_frame(),catalog,raid_gate)
func show_raid_guide()->void:
	var summary:=raid_guide_text()
	if summary.is_empty():return
	if not is_instance_valid(raid_guide_dialog):
		raid_guide_dialog=SiegeVanguardInfoDialog.new();raid_guide_dialog.evidence_tag="RAID_GUIDE";raid_guide_dialog.evidence_enabled=diagnostic();raid_guide_dialog.title="VANGUARD • RAID GUIDE";raid_guide_dialog.ok_button_text="CLOSE";add_child(raid_guide_dialog)
		raid_guide_tab=raid_guide_dialog.add_button("NEXT WAVE",true,"defense")
		raid_guide_dialog.custom_action.connect(func(action_name):if action_name=="defense":switch_defense_guide())
	defense_guide_open=false
	raid_guide_tab.text="NEXT WAVE";raid_guide_dialog.title="VANGUARD • RAID GUIDE"
	raid_guide_dialog.dialog_text=summary;raid_guide_dialog.popup_centered(Vector2i(660,1040))
	if diagnostic():
		print("SS_NATIVE_VANGUARD_RAID_GUIDE_OPEN ",raid_gate)
		report_json_payload("RAID_GUIDE",{"text":summary})
		report_raid_guide_controls.call_deferred()
func switch_defense_guide()->void:
	if not is_instance_valid(raid_guide_dialog) or not raid_guide_dialog.visible:return
	defense_guide_open=not defense_guide_open
	raid_guide_tab.text="RAID GUIDE" if defense_guide_open else "NEXT WAVE"
	raid_guide_dialog.title="VANGUARD • DEFENSE FORECAST" if defense_guide_open else "VANGUARD • RAID GUIDE"
	raid_guide_dialog.heading.text=raid_guide_dialog.title
	raid_guide_dialog.dialog_text=SiegeVanguardRaidGuide.defense_text(current_frame(),catalog) if defense_guide_open else raid_guide_text()
	raid_guide_dialog.scroll.set_deferred("scroll_vertical",0)
	if diagnostic():
		report_json_payload("DEFENSE" if defense_guide_open else "RAID_GUIDE",{"text":raid_guide_dialog.dialog_text})
		report_raid_guide_controls.call_deferred()
func report_raid_guide_controls()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if is_instance_valid(raid_guide_dialog) and raid_guide_dialog.visible:
		report_point("VANGUARD_RAID_GUIDE_CLOSE",raid_guide_dialog.get_ok_button())
		report_point("VANGUARD_DEFENSE_TAB",raid_guide_tab)
func raid_guide_back()->bool:
	if not is_instance_valid(raid_guide_dialog) or not raid_guide_dialog.visible:return false
	raid_guide_dialog.hide();return true
func send(kind:String)->void:
	if submit_command("send",{"kind":kind,"gate":raid_gate}):message="Enemy sent to rival gate %d. Earn later gold income."%(raid_gate+1) if local_mode() else "Send requested."
	else:message="Send unavailable: check Ember, wave and send limit."
	refresh()
func ready()->void:
	if current_frame().get("finished",false):show_selection();return
	if submit_command("ready"):message="Ready. Warriors auto-fight when all seats are ready." if local_mode() else "Ready requested."
	refresh()
func advance(delta:float)->void:
	if practice==null or practice.game.finished or practice.paused or practice.suspended:return
	var phase:=practice.game.phase;var wave:int=practice.game.boards[0].wave
	practice.advance(delta*speed)
	if practice.game.finished:
		var result:=practice.game.result
		message=("VICTORY" if result.winner==0 else ("DRAW" if result.winner==-1 else "DEFEAT"))+" • "+str(result.reason).replace("_"," ")+(" • Personal record saved." if practice.record_saved else "")
	elif phase!=practice.game.phase or wave!=practice.game.boards[0].wave:
		message="Wave cleared! Use SEND ENEMIES to buy a raid for the next wave, then READY." if practice.game.phase=="build" else "Warriors fight automatically. Protect your team sanctuary."
	refresh()
func role_detail(row:Dictionary)->String:
	if not row.is_empty():
		if row.kind==SiegeVanguardBoard.SUPPORT_ROLE:
			return "DAWNKEEPER • T%d • %d/%d HP • HEAL ≤%d"%[int(row.level),ceili(float(row.hp)),int(row.max_hp),int(SiegeVanguardBoard.heal_ceiling(int(row.level)))]
		return "%s • TIER %d • %d/%d HP"%[str(row.kind).to_upper(),int(row.level),ceili(float(row.hp)),int(row.max_hp)]
	var spec:Dictionary=SiegeVanguardBoard.role_spec(selected_role)
	if selected_role==SiegeVanguardBoard.SUPPORT_ROLE:return "DAWNKEEPER • %d HP • HEAL %d / %.1fs"%[int(spec.hp),int(spec.heal),float(spec.heal_interval)]
	var role_trait:String="BLOCKS %d"%int(spec.block) if int(spec.block)>0 else ("SHIELD DMG ×%.1f"%float(spec.shield) if float(spec.shield)>1.0 else "RANGE %.2f"%float(spec.range))
	return "%s • %d HP • %d DMG • %s"%[selected_role.to_upper(),int(spec.hp),int(spec.damage),role_trait]
## Own accepted projection only; opening this never submits a command.
func show_warrior_info()->void:
	var f:=current_frame()
	if f.is_empty() or bool(f.get("finished",false)) or not is_instance_valid(arena):return
	warrior_info_slot=selected_slot;warrior_info_role=selected_role
	var row:=arena.fighter_at_slot(warrior_info_slot)
	if not row.is_empty():warrior_info_role=str(row.kind)
	if not is_instance_valid(warrior_info_dialog):
		warrior_info_dialog=SiegeVanguardInfoDialog.new();warrior_info_dialog.title="VANGUARD • WARRIOR STATS";warrior_info_dialog.ok_button_text="CLOSE";warrior_info_dialog.evidence_enabled=diagnostic();warrior_info_dialog.evidence_tag="WARRIOR_STATS";add_child(warrior_info_dialog)
		if diagnostic():warrior_info_dialog.closed.connect(report_warrior_info_closed)
	warrior_info_dialog.set_warrior_portrait((arena.actors as SiegeVanguardActors).fighter_texture({"kind":warrior_info_role,"mode":"idle","pose":-1}))
	warrior_info_dialog.dialog_text=warrior_info_text(f)
	warrior_info_dialog.popup_centered(Vector2i(640,820))
	if diagnostic():
		var portrait:=warrior_info_dialog.warrior_portrait as AtlasTexture
		report_json_payload("WARRIOR_STATS",{"text":warrior_info_dialog.dialog_text,"role":warrior_info_role,"portrait":portrait.atlas.resource_path if portrait!=null else ""})
		report_warrior_info_controls.call_deferred()
func warrior_info_text(f:Dictionary)->String:
	var row:=arena.fighter_at_slot(warrior_info_slot)
	var kind:=str(row.get("kind",warrior_info_role))
	return SiegeVanguardWarriorInfo.text(kind,row,int(f.get("gold",0)))
func refresh_warrior_info(f:Dictionary)->void:
	if not is_instance_valid(warrior_info_dialog) or not warrior_info_dialog.visible:return
	# Recompute from accepted local projection, not speculative recruit/forge state.
	var summary:=warrior_info_text(f)
	if warrior_info_dialog.dialog_text!=summary:warrior_info_dialog.dialog_text=summary
func report_warrior_info_controls()->void:
	await RenderingServer.frame_post_draw;await RenderingServer.frame_post_draw
	if is_instance_valid(warrior_info_dialog) and warrior_info_dialog.visible:report_point("VANGUARD_WARRIOR_STATS_CLOSE",warrior_info_dialog.get_ok_button())
func report_warrior_info_closed()->void:
	await RenderingServer.frame_post_draw;await RenderingServer.frame_post_draw
	if not is_instance_valid(warrior_info_dialog) or warrior_info_dialog.visible:return
	var f:=current_frame()
	if not f.is_empty():print("SS_NATIVE_VANGUARD_WARRIOR_STATS_CLOSED ",f.wave," ",f.gold," ",int(f.vanguard.embers)," ",int(f.vanguard.owned)," ",selected_slot)
func warrior_info_back()->bool:
	if not is_instance_valid(warrior_info_dialog) or not warrior_info_dialog.visible:return false
	warrior_info_dialog.close();return true
func refresh_round_recap(f:Dictionary)->void:
	var recap:Dictionary=f.get("round_recap",{})
	var show:bool=not recap.is_empty() and f.get("phase") in ["build","finished"] and int(recap.wave)==int(f.wave)
	round_recap_label.visible=show
	if not show:round_recap_label.text="";return
	round_recap_label.text="W%d  +%d G (%d income)  +%d E  •  %d KOs  •  %d/%d alive"%[int(recap.wave),int(recap.gold_earned),int(recap.income_earned),int(recap.embers_earned),int(recap.team_kills),int(recap.fighters_alive),int(recap.fighters_total)]
	round_recap_label.tooltip_text="Actual cleared wave. Gold includes investment income. Team shrine lost %d life."%int(recap.shrine_lost)
	if diagnostic() and diagnostic_recap_wave!=int(recap.wave):
		diagnostic_recap_wave=int(recap.wave);print("SS_NATIVE_VANGUARD_ROUND_RECAP ",recap.wave," ",recap.gold_earned," ",recap.income_earned," ",recap.embers_earned," ",recap.team_kills," ",recap.fighters_alive," ",recap.fighters_total," ",recap.shrine_lost)
func debrief_rank_receipt()->Dictionary:return {}
func debrief_text()->String:
	return SiegeVanguardDebrief.text(result_view(),current_frame(),mode_name(),debrief_rank_receipt(),practice.difficulty if practice!=null else "standard")
func show_debrief()->void:
	var summary:=debrief_text()
	if summary.is_empty():return
	if not is_instance_valid(debrief_dialog):
		debrief_dialog=SiegeVanguardInfoDialog.new();debrief_dialog.evidence_tag="DEBRIEF";debrief_dialog.evidence_enabled=diagnostic();debrief_dialog.title="VANGUARD • MATCH SUMMARY";debrief_dialog.ok_button_text="CLOSE";add_child(debrief_dialog)
		debrief_copy_button=debrief_dialog.add_button("COPY RESULT",true,"copy")
		debrief_dialog.custom_action.connect(func(action_name):
			if action_name=="copy":copy_debrief_result())
	debrief_copy_epoch+=1
	debrief_copy_button.disabled=false;debrief_copy_button.text="COPY RESULT"
	debrief_dialog.dialog_text=summary
	debrief_dialog.popup_centered(Vector2i(640,670))
	if diagnostic():
		report_json_payload("DEBRIEF",{"text":summary})
		report_debrief_controls.call_deferred()
## Android's system clipboard overlay may temporarily own focus after the
## explicit user tap. Write exactly once; verify the same text with bounded
## asynchronous readback instead of incorrectly claiming an immediate copy.
## Callables allow source tests to model delayed and mismatching OS returns.
func copy_debrief_result(writeback:Callable=Callable(),readback:Callable=Callable(),retry_delay:float=.25,max_reads:int=28)->void:
	if not is_instance_valid(debrief_dialog) or not debrief_dialog.visible or not is_instance_valid(debrief_copy_button) or debrief_copy_button.disabled:return
	var accepted:=debrief_text()
	if accepted.is_empty():return
	if not writeback.is_valid():writeback=DisplayServer.clipboard_set
	if not readback.is_valid():readback=DisplayServer.clipboard_get
	debrief_copy_epoch+=1
	var epoch:=debrief_copy_epoch
	debrief_copy_button.disabled=true;debrief_copy_button.text="COPYING..."
	writeback.call(accepted)
	var verified:=false
	for attempt in range(clampi(max_reads,1,32)):
		if epoch!=debrief_copy_epoch or not is_instance_valid(debrief_dialog) or not debrief_dialog.visible:return
		if str(readback.call())==accepted:
			verified=true;break
		if attempt+1<max_reads:await get_tree().create_timer(maxf(.01,retry_delay)).timeout
	if epoch!=debrief_copy_epoch or not is_instance_valid(debrief_dialog) or not debrief_dialog.visible:return
	debrief_copy_button.disabled=false;debrief_copy_button.text="COPIED" if verified else "RETRY COPY"
	if verified and diagnostic():print("SS_NATIVE_VANGUARD_DEBRIEF_COPIED")
func report_debrief_controls()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(debrief_dialog) or not debrief_dialog.visible:return
	report_point("VANGUARD_DEBRIEF_COPY",debrief_copy_button)
	report_point("VANGUARD_DEBRIEF_CLOSE",debrief_dialog.get_ok_button())
func debrief_back()->bool:
	if not is_instance_valid(debrief_dialog) or not debrief_dialog.visible:return false
	debrief_dialog.hide();return true
func result_explanation(f:Dictionary)->String:
	if not f.get("finished",false):return ""
	var result:=result_view()
	if result.is_empty() or not result.get("team_scores") is Array or not result.get("team_combat_ticks") is Array:return ""
	var side:=int(f.team);var own:Array=result.team_scores[side];var rival:Array=result.team_scores[1-side]
	if result.get("reason")=="combat_time":
		return "TIME TIEBREAK • YOU %.1fs • RIVAL %.1fs"%[float(result.team_combat_ticks[side])/30.0,float(result.team_combat_ticks[1-side])/30.0]
	if result.get("reason")=="team_forfeit":return "TEAM FORFEIT • match ended by disconnection"
	if int(own[0])!=int(rival[0]):return "DECIDED BY CLEARED WAVES • %d vs %d"%[int(own[0]),int(rival[0])]
	if int(own[1])!=int(rival[1]):return "DECIDED BY SHRINE LIFE • %d vs %d"%[int(own[1]),int(rival[1])]
	if int(result.get("winner",-2))==-1:return "DRAW • tied waves and shrine"
	return ""
func refresh()->void:
	if not is_instance_valid(arena):return
	var f:=current_frame()
	if f.is_empty():return
	arena.apply_vanguard(f);var v:Dictionary=f.vanguard;var wars:Dictionary=f.tower_wars
	stats.gold.label.text="GOLD %d"%int(f.gold);stats.ember.label.text="EMBER %d"%int(v.embers);stats.shrine.label.text="SHRINE %d/%d"%[int(f.lives),int(f.max_lives)];stats.wave.label.text="WAVE %d/6"%int(f.wave)
	SiegeSoloHud.meters_values(stats,int(f.lives),int(f.max_lives),int(f.wave),6,str(f.board_phase))
	score_label.text="YOU %d waves • %d shrine | RIVAL %d waves • %d shrine"%[int(f.own_score[0]),int(f.own_score[1]),int(f.rival_score[0]),int(f.rival_score[1])]
	var explanation:=result_explanation(f)
	if not explanation.is_empty():score_label.text+="\n"+explanation
	threat_label.text=arena.threat_caption()
	if arena_variant==SiegeVanguardBoard.FOUNDRY_DUEL and threat_label.text=="GATES CLEAR":threat_label.text="HEAT VENTS • FOES +30% SPEED"
	threat_label.add_theme_color_override("font_color",Color("#ff987e") if arena.shrine_threat_count>0 else (Color("#ffd186") if threat_label.text!="GATES CLEAR" else Color("#91e4b7")))
	if diagnostic() and diagnostic_threat!=threat_label.text:
		diagnostic_threat=threat_label.text;print("SS_NATIVE_VANGUARD_THREAT ",diagnostic_threat)
	var team:Array[String]=[]
	for member in f.members:team.append(("YOU" if int(member.seat)==int(f.seat) else (("AI %d" if local_mode() else "P%d")%(int(member.seat)+1)))+(" ✓" if member.ready else ""))
	team_label.text=" • ".join(team)+(" | %d rival AI"%party_size if local_mode() else " | "+network_match_caption())
	# Accepted snapshot only. No rival signals, no transmitted damage
	# buffs, and no invented success before a server acknowledgment.
	var visible_signals:Array=f.get("pings",[])
	var newest:Dictionary={}
	for row in visible_signals:
		if newest.is_empty() or int(row.left)>int(newest.left):newest=row
	if not newest.is_empty() and not local_mode() and party_size>1:
		team_label.text+=" | P%d %s G%d"%[int(newest.seat)+1,str(newest.kind).to_upper(),int(newest.gate)+1]
	var can_ping:bool=not local_mode() and party_size>1 and not f.get("finished",false) and command_available()
	var ping_wait:=own_ping_cooldown(f)
	team_ping_button.disabled=not can_ping
	team_ping_button.text="HIDE PINGS" if team_ping_open else ("PING • %ds"%ceili(float(ping_wait)/30.0) if ping_wait>0 else "TEAM PING")
	team_ping_panel.visible=team_ping_button.visible and team_ping_open and not f.get("finished",false)
	team_ping_gate_button.text="GATE %d ›"%(team_ping_gate+1)
	for key in team_ping_buttons:team_ping_buttons[key].disabled=not can_ping or ping_wait>0

	var preparing:bool=f.phase=="build" and f.board_phase=="build" and not f.members[int(f.seat)].ready and command_available();var done:=bool(f.finished)
	var row:=arena.fighter_at_slot(selected_slot);var has:=not row.is_empty()
	role_detail_label.text=role_detail(row);arena.set_formation_preview(selected_role,selected_slot)
	warrior_info_button.disabled=done;refresh_warrior_info(f)
	for role in roster_buttons:
		var card:Button=roster_buttons[role]
		card.set_pressed_no_signal(role==selected_role)
		card.visible=(role==SiegeVanguardBoard.SUPPORT_ROLE)==(roster_page==1)
	if is_instance_valid(roster_page_button):
		roster_page_button.text="‹ FRONTLINE" if roster_page==1 else "SUPPORT ›"
	recruit_button.visible=not has;recruit_button.disabled=not preparing or selected_slot<0 or int(v.owned)>=int(v.capacity) or int(f.gold)<int(SiegeVanguardBoard.role_spec(selected_role).cost)
	recruit_button.text="BUILD %d G"%int(SiegeVanguardBoard.role_spec(selected_role).cost)
	forge_button.visible=has;forge_button.disabled=not preparing or not has or int(row.get("forge_cost",-1))<0 or int(f.gold)<int(row.get("forge_cost",-1));forge_button.text="MAX" if int(row.get("forge_cost",-1))<0 else "FORGE %d G"%int(row.forge_cost)
	SiegeGuardianTierFX.update_upgrade_icon(forge_button,row.get("level"),int(row.get("forge_cost",-1)),has and preparing)
	release_button.visible=has;release_button.disabled=not preparing;release_button.text="SELL +%d G"%int(row.get("refund",0))
	worker_button.disabled=not preparing or int(v.worker_cost)<0 or int(f.gold)<int(v.worker_cost);worker_button.text="WORKER MAX" if int(v.worker_cost)<0 else "WORKER %d G"%int(v.worker_cost)
	economy_label.text="Workers %d • +%d Ember / clear • +%d gold income"%[int(v.workers),int(v.ember_rate),int(v.income)]
	refresh_round_recap(f)
	var can_send:=false
	if preparing and bool(wars.available):
		for kind in wars.prices:
			if int(wars.next_wave)>=int(wars.unlocks[kind]) and int(v.embers)>=int(wars.prices[kind]):can_send=true;break
	raids_button.disabled=not preparing;raids_button.text="HIDE RAIDS" if raids_open else ("SEND ENEMIES ✓" if can_send else "SEND ENEMIES")
	raids_button.add_theme_color_override("font_color",Color("#a4ffbd") if can_send else Color("#fff0d5"))
	raids_button.tooltip_text=("%d Ember • Select a monster and target gate. It arrives next wave."%int(v.embers)) if can_send else ("Raids unlock after clearing the first wave. Buy workers for more Ember." if int(f.wave)==0 else "Earn more Ember or wait for the next preparation.")
	worker_button.tooltip_text="Each worker adds %d Ember per cleared wave. Earned Ember buys rival raids."%SiegeVanguardMatch.WORKER_EMBER_RATE
	raid_guide_button.disabled=done
	if is_instance_valid(raid_guide_dialog) and raid_guide_dialog.visible:raid_guide_dialog.dialog_text=SiegeVanguardRaidGuide.defense_text(f,catalog) if defense_guide_open else raid_guide_text()
	if is_instance_valid(squad_dialog) and squad_dialog.visible:squad_dialog.set_squad_view(f,local_mode())
	raid_row.visible=raids_open and preparing;gate_button.text="GATE %d"%(raid_gate+1);gate_button.disabled=party_size==1
	raid_page_button.text="MORE ›" if raid_page==0 else "‹ 1/2"
	for kind in send_buttons:
		var price:int=int(wars.prices[kind]);var unlock:int=int(wars.unlocks[kind]);var c:Button=send_buttons[kind]
		c.visible=kind in RAID_PAGES[raid_page]
		c.text="%s\n%d E"%[kind.to_upper(),price] if int(wars.next_wave)>=unlock else "%s\nW%d • %dE"%[kind.to_upper(),unlock,price]
		c.disabled=not preparing or not bool(wars.available) or int(wars.next_wave)<unlock or int(v.embers)<price
		var spec:Dictionary=catalog.enemies[kind]
		c.tooltip_text="%s • %d base HP • %d base shield • Wave %d • %d Ember • +%d later income"%[spec.name,int(spec.hp),int(spec.get("shield",0)),unlock,price,int(SiegeWarEconomyMatch.INCOME_STEP[kind])]
	debrief_button.visible=done;debrief_button.disabled=not done or result_view().is_empty()
	if done:recruit_button.hide();forge_button.hide();release_button.hide()
	ready_button.disabled=not preparing and not done;ready_button.text="NEW MATCH" if done else ("READY • %ds"%ceili(float(f.build_ticks)/30.0) if preparing else ("WAITING" if f.phase=="build" else "AUTO FIGHT"))
	pause_button.disabled=done;pause_button.text="RESUME" if practice!=null and practice.paused else "PAUSE";speed_button.text="%d× SPEED"%int(speed);message_label.text=message
	if diagnostic():
		var key:="%s %d %d %d %s %s %d %d %d %d %d %s %d %s %d %s"%[mode_name(),party_size,int(f.team),int(f.seat),str(f.phase),str(f.board_phase),int(f.wave),int(f.gold),int(v.embers),int(v.workers),int(v.owned),str(f.members[int(f.seat)].ready),selected_slot,selected_role,raid_gate,str(raids_open)]+":"+str(command_available())
		var internal_key:=key+":"+str(raid_page)+":"+str(team_ping_open)+":"+str(team_ping_gate)+":"+str(ping_wait>0)
		if diagnostic_key!=internal_key:diagnostic_key=internal_key;print("SS_NATIVE_VANGUARD_STATE ",key);diagnostic_generation+=1;report_battle.call_deferred(diagnostic_generation)
		var meters:="%s %d %d %d %s"%[f.board_phase,int(f.wave),int(f.lives),int(f.max_lives),SiegeSoloHud.evidence(stats)]
		if diagnostic_meter!=meters:diagnostic_meter=meters;print("SS_NATIVE_VANGUARD_HUD_VALUES ",meters)
		if done and not diagnostic_result:
			diagnostic_result=true;print("SS_NATIVE_VANGUARD_RESULT ",JSON.stringify(result_view()))
func result_view()->Dictionary:
	return practice.game.result.duplicate(true) if practice!=null else {}
func diagnostic()->bool:return OS.is_debug_build() and OS.has_feature("android")
func mode_name()->String:return "offline" if local_mode() else "private"
func report_point(name:String,c:Control)->void:
	if not is_instance_valid(c) or not c.is_visible_in_tree() or not get_viewport_rect().grow(.1).encloses(c.get_global_rect()):return
	var p:=c.get_screen_transform()*(c.size*.5)
	print("SS_NATIVE_TOUCH ",name," ",roundi(p.x)," ",roundi(p.y))
func report_selection()->void:
	await get_tree().process_frame;await get_tree().process_frame
	for n in size_buttons:report_point("VANGUARD_SIZE_%d"%n,size_buttons[n])
	for key in variant_buttons:report_point("VANGUARD_MAP_"+str(key).to_upper().replace("-","_"),variant_buttons[key])
	for level in difficulty_buttons:report_point("VANGUARD_AI_"+str(level).to_upper(),difficulty_buttons[level])
	print("SS_NATIVE_VANGUARD_AI_POLICY ",difficulty)
	if is_instance_valid(map_preview):print("SS_NATIVE_VANGUARD_PREVIEW ",party_size," ",arena_variant," ",map_preview.extent.x," ",map_preview.extent.y," ",map_preview.route_cells())
	report_point("VANGUARD_PLAY",play_button);report_point("VANGUARD_PRIVATE",private_button)
## Actual native current ready action, never use a stale combat-row center.
func ready_touch_target()->Dictionary:
	var f:=current_frame()
	if f.is_empty() or f.phase!="build" or not is_instance_valid(ready_button) or ready_button.disabled or not ready_button.is_visible_in_tree() or not get_viewport_rect().grow(.1).encloses(ready_button.get_global_rect()):return {}
	return {"wave":int(f.wave),"gold":int(f.gold),"embers":int(f.vanguard.embers),"owned":int(f.vanguard.owned),"workers":int(f.vanguard.workers),"center":ready_button.get_global_rect().get_center()}
## Exact build state and settled page coordinates: the recap reflows the row.
func roster_touch_target()->Dictionary:
	var f:=current_frame()
	if f.is_empty() or f.phase!="build" or bool(f.members[int(f.seat)].ready) or not command_available() or not is_instance_valid(roster_page_button) or roster_page_button.disabled or not roster_page_button.is_visible_in_tree() or not get_viewport_rect().grow(.1).encloses(roster_page_button.get_global_rect()):return {}
	return {"wave":int(f.wave),"gold":int(f.gold),"owned":int(f.vanguard.owned),"page":roster_page,"center":roster_page_button.get_global_rect().get_center()}
func report_battle(generation:int)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if generation!=diagnostic_generation or not is_instance_valid(arena):return
	var f:=current_frame()
	if f.is_empty():return
	var v:Dictionary=f.vanguard;var w:=int(f.wave);var gold:=int(f.gold);var owned:=int(v.owned);var embers:=int(v.embers)
	report_point("VANGUARD_SPEED",speed_button);report_point("VANGUARD_ZOOM",zoom_button);report_point("VANGUARD_MINIMAP",map_button);report_point("VANGUARD_FULL_MAP",full_map_button)
	print("SS_NATIVE_VANGUARD_FULL_MAP ",str(full_map_open)," ",roundi(arena.size.x)," ",roundi(arena.size.y)," ",gold," ",owned," ",selected_slot)
	if full_map_open and arena.zoom_index==0 and not minimap.visible:
		var center:=arena.board_rect.get_center();var from:=arena.get_screen_transform()*center;var to:=arena.get_screen_transform()*(center+Vector2(-60,32))
		print("SS_NATIVE_VANGUARD_OVERVIEW_SWIPE ",roundi(from.x)," ",roundi(from.y)," ",roundi(to.x)," ",roundi(to.y))
	report_point("VANGUARD_DEBRIEF",debrief_button);report_point("VANGUARD_RAID_GUIDE",raid_guide_button);report_point("VANGUARD_WARRIOR_STATS",warrior_info_button)
	report_point("VANGUARD_TEAM_PING",team_ping_button)
	report_point("VANGUARD_SQUAD",squad_button)
	if team_ping_panel.visible:
		report_point("VANGUARD_PING_GATE",team_ping_gate_button)
		for kind in team_ping_buttons:
			if not team_ping_buttons[kind].disabled:report_point("VANGUARD_PING_"+str(kind).to_upper(),team_ping_buttons[kind])
		print("SS_NATIVE_VANGUARD_TEAM_SIGNAL_PICKER ",team_ping_gate)

	print("SS_NATIVE_VANGUARD_CAMERA ",arena.zoom_index," ",str(is_instance_valid(minimap) and minimap.visible))
	if arena_variant==SiegeVanguardBoard.FOUNDRY_DUEL:
		print("SS_NATIVE_VANGUARD_FOUNDRY_FOCUS ",arena.zoom_index," ",roundi(arena.focus.x*100)," ",roundi(arena.focus.y*100)," ",gold," ",owned," ",selected_slot)
		if arena.zoom_index==2 and not minimap.visible:
			var from:=arena.get_screen_transform()*(arena.size*Vector2(.66,.55))
			var to:=arena.get_screen_transform()*(arena.size*Vector2(.34,.55))
			print("SS_NATIVE_VANGUARD_FOUNDRY_PAN_TARGET ",roundi(from.x)," ",roundi(from.y)," ",roundi(to.x)," ",roundi(to.y))
	if is_instance_valid(minimap) and minimap.visible:
		for lane in range(arena.geometry.routes.size()):
			var gate:Array=arena.geometry.routes[lane][0];var p:=minimap.get_screen_transform()*minimap.map_point(Vector2(gate[0],gate[1]))
			print("SS_NATIVE_VANGUARD_MAP_GATE ",lane," ",roundi(p.x)," ",roundi(p.y))
	if f.phase!="build" or bool(f.members[int(f.seat)].ready):return
	report_point("VANGUARD_ROSTER_PAGE",roster_page_button)
	if is_instance_valid(roster_page_button) and roster_page_button.visible:print("SS_NATIVE_VANGUARD_ROSTER_PAGE ",roster_page)
	var page_target:=roster_touch_target()
	if not page_target.is_empty():
		var page_center:=roster_page_button.get_screen_transform()*(roster_page_button.size*.5)
		print("SS_NATIVE_VANGUARD_ROSTER_TARGET ",w," ",gold," ",owned," ",roster_page," ",roundi(page_center.x)," ",roundi(page_center.y))
	if not warrior_info_button.disabled and warrior_info_button.is_visible_in_tree() and get_viewport_rect().grow(.1).encloses(warrior_info_button.get_global_rect()):
		var p:=warrior_info_button.get_screen_transform()*(warrior_info_button.size*.5)
		print("SS_NATIVE_VANGUARD_WARRIOR_STATS_TARGET ",w," ",gold," ",owned," ",selected_slot," ",selected_role," ",roundi(p.x)," ",roundi(p.y))
	var target:=ready_touch_target()
	if not target.is_empty():
		var p:=ready_button.get_screen_transform()*(ready_button.size*.5)
		print("SS_NATIVE_VANGUARD_READY_TARGET ",w," ",gold," ",embers," ",owned," ",int(v.workers)," ",roundi(p.x)," ",roundi(p.y))
	for role in roster_buttons:
		var c:Button=roster_buttons[role]
		if c.is_visible_in_tree() and get_viewport_rect().grow(.1).encloses(c.get_global_rect()):
			var p:=c.get_screen_transform()*(c.size*.5);print("SS_NATIVE_VANGUARD_ROLE_TARGET ",w," ",gold," ",owned," ",role," ",roundi(p.x)," ",roundi(p.y))
	for slot in arena.geometry.formation_slots[int(f.seat)]:
		var raw:Array=arena.geometry.routes[int(f.seat)][int(slot)];var cell:=Vector2i(int(raw[0]),int(raw[1]))
		if arena.visible_cell(cell) and not (is_instance_valid(minimap) and minimap.visible and minimap.get_rect().has_point(arena.point(Vector2(cell)))):
			var p:=arena.get_screen_transform()*arena.point(Vector2(cell));print("SS_NATIVE_VANGUARD_SLOT ",w," ",gold," ",owned," ",int(slot)," ",roundi(p.x)," ",roundi(p.y))
	if not recruit_button.disabled and recruit_button.is_visible_in_tree():
		var p:=recruit_button.get_screen_transform()*(recruit_button.size*.5);print("SS_NATIVE_VANGUARD_RECRUIT_TARGET ",w," ",gold," ",owned," ",selected_role," ",selected_slot," ",roundi(p.x)," ",roundi(p.y))
	if not worker_button.disabled and worker_button.is_visible_in_tree():
		var p:=worker_button.get_screen_transform()*(worker_button.size*.5);print("SS_NATIVE_VANGUARD_WORKER_TARGET ",w," ",gold," ",int(v.workers)," ",embers," ",roundi(p.x)," ",roundi(p.y))
	if not raids_button.disabled and raids_button.is_visible_in_tree():
		var p:=raids_button.get_screen_transform()*(raids_button.size*.5);print("SS_NATIVE_VANGUARD_RAIDS_TARGET ",w," ",gold," ",owned," ",embers," ",str(raids_open)," ",roundi(p.x)," ",roundi(p.y))
	if raid_row.is_visible_in_tree():
		report_point("VANGUARD_RAID_PAGE",raid_page_button)
		print("SS_NATIVE_VANGUARD_RAID_PAGE ",raid_page," ",w," ",embers)
		if not gate_button.disabled:
			var p:=gate_button.get_screen_transform()*(gate_button.size*.5);print("SS_NATIVE_VANGUARD_GATE_TARGET ",w," ",embers," ",raid_gate," ",roundi(p.x)," ",roundi(p.y))
		for kind in send_buttons:
			var c:Button=send_buttons[kind]
			if not c.disabled and c.is_visible_in_tree():
				var p:=c.get_screen_transform()*(c.size*.5);print("SS_NATIVE_VANGUARD_SEND_TARGET ",w," ",embers," ",raid_gate," ",kind," ",roundi(p.x)," ",roundi(p.y))
func request_back()->void:
	if warrior_info_back() or debrief_back() or raid_guide_back() or squad_back() or full_map_back():return
	if practice==null:back_requested.emit();return
	if practice.game.finished:show_selection();return
	if camera_back():return
	if is_instance_valid(leave_dialog):return
	var prior:=practice.paused;practice.set_paused(true);leave_dialog=ConfirmationDialog.new();leave_dialog.title="Leave Vanguard Clash?";leave_dialog.dialog_text="The current offline match will be discarded.";add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():leave_dialog.queue_free();leave_dialog=null;show_selection())
	leave_dialog.canceled.connect(func():practice.set_paused(prior);leave_dialog.queue_free();leave_dialog=null);leave_dialog.popup_centered()

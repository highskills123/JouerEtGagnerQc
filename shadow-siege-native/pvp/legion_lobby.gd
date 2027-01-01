class_name SiegeLegionLobby
extends Control
## Dedicated native Legion 4v4 offline rehearsal. Two real camps,
## own square, distinct draft selection, actual legal pad construction.
signal back_requested
signal private_requested(policy:String,rounds:int,players:int)
var catalog:Dictionary={}
var practice:SiegeLegionPractice
var arena:SiegeLegionArena
var minimap:SiegeLegionMinimap
var layout:VBoxContainer
var panel:VBoxContainer
var cards:HBoxContainer
var role_buttons:Dictionary={}
var mode_buttons:Dictionary={}
var length_buttons:Dictionary={}
var size_buttons:Dictionary={}
var players:int=4
var selection_arts:Array[TextureRect]=[]
var selection_title:Label
var selection_participants:Label
var role_page:=0
var shown_choices:Array=[]
var selected_role:String=""
var selected_pad:=-1
var policy:String=SiegeLegionDraft.RANDOM
var rounds:int=30
var play_button:Button
var private_button:Button
var guide_button:Button
var guide_dialog:SiegeVanguardInfoDialog
var diagnostic_key:String=""
var caption:Label
var hud:Label
var intel_button:Button
var intel_dialog:SiegeVanguardInfoDialog
var intel_raid:bool=false
var intel_toggle:Button
var economy:Label
var king_status_buttons:Dictionary={}
var selection:Label
var info:Label
var gold_label:Label
var my_square:Button
var camps_view:Button
var zoom_button:Button
var full_button:Button
var seat_strip:HBoxContainer
var seat_buttons:Dictionary={}
var seat_focus:Vector2i=Vector2i(-1,-1)
var build_button:Button
var forge_button:Button
var sell_button:Button
var worker_button:Button
var send_button:Button
var king_button:Button
var ready_button:Button
var pause_button:Button
var speed_button:Button
var prev_role:Button
var next_role:Button
var gate_button:Button
var page_button:Button
var send_row:HBoxContainer
var king_row:HBoxContainer
var send_cards:Dictionary={}
var king_cards:Dictionary={}
var gate:=0
var send_page:=0
var picker:String=""
var full_open:=false
var speed:=1.0
var refresh_clock:=0.0
var message:="Tap a gold pad in YOUR square, choose a tower, then BUILD."
var leave_dialog:ConfirmationDialog
var frame:Dictionary={}
var last_recap_wave:int=0
var actors_art:=SiegeLegionActors.new()
func setup(data:Dictionary)->void:catalog=data
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	show_selection()
func _exit_tree()->void:
	if is_instance_valid(actors_art):actors_art.free()
func label(text_value:String,px:int=18)->Label:
	var l:=Label.new();l.text=text_value;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",px);l.add_theme_color_override("font_color",Color("#f2e6cb"));return l
func style(bg:Color,ink:Color)->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=bg;s.border_color=ink;s.set_border_width_all(1);s.set_corner_radius_all(10);s.content_margin_left=6;s.content_margin_right=6;s.content_margin_top=5;s.content_margin_bottom=5;return s
func button(parent:Control,text_value:String,action:Callable,px:int=17,primary:bool=false)->Button:
	var b:=Button.new();b.text=text_value;b.custom_minimum_size.y=50;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.add_theme_font_size_override("font_size",px)
	b.add_theme_stylebox_override("normal",style(Color("#563a2a") if primary else Color("#242838"),Color("#dfba78") if primary else Color("#75819b")))
	b.add_theme_stylebox_override("hover",style(Color("#514458"),Color("#f5ce8f")))
	b.add_theme_stylebox_override("pressed",style(Color("#69513d"),Color("#f6d798")))
	b.add_theme_stylebox_override("disabled",style(Color("#20212b"),Color("#514b5d")))
	b.add_theme_color_override("font_color",Color("#fff0d5"));b.pressed.connect(action);parent.add_child(b);return b
func clear()->void:
	if is_instance_valid(layout):remove_child(layout);layout.queue_free()
	layout=VBoxContainer.new();layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layout.add_theme_constant_override("separation",7);add_child(layout)
func header(title:String)->Label:
	var row:=HBoxContainer.new();layout.add_child(row);button(row,"‹ BACK",request_back,17).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var t:=label(title,25);t.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(t);return t
func show_selection()->void:
	practice=null;clear();header("LEGION • BATTLE MODES")
	var sizes:=HBoxContainer.new();layout.add_child(sizes);size_buttons.clear()
	for count in [1,4]:
		var choice:=button(sizes,"1v1 • DUEL" if count==1 else "4v4 • CAMPS",func():players=count;refresh_selection(),19,true);choice.toggle_mode=true;size_buttons[count]=choice
	var art_row:=HBoxContainer.new();art_row.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(art_row);selection_arts.clear()
	for side in range(2):
		var t:=TextureRect.new();t.texture=load(SiegeLegionTerrain.CAMP_ART);t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;t.size_flags_horizontal=Control.SIZE_EXPAND_FILL;t.custom_minimum_size.y=245;t.modulate=Color(.88,1,1) if side==0 else Color(1,.82,.77);art_row.add_child(t);selection_arts.append(t)
	selection_title=label("",25);layout.add_child(selection_title)
	var guide_row:=HBoxContainer.new();layout.add_child(guide_row)
	var intro:=label("Build your army. Send rivals monsters. Defend your King.",18);intro.size_flags_horizontal=Control.SIZE_EXPAND_FILL;guide_row.add_child(intro)
	guide_button=button(guide_row,"HOW TO PLAY",show_guide,15);guide_button.size_flags_horizontal=Control.SIZE_SHRINK_END
	var row:=HBoxContainer.new();layout.add_child(row);mode_buttons.clear()
	for key in ["random","free"]:
		var b:=button(row,"RANDOM 5\nNew choices each wave" if key=="random" else "FREE PICK\nAll 12 choices",func():policy=key;refresh_selection(),19,true);b.custom_minimum_size.y=84;b.toggle_mode=true;mode_buttons[key]=b
	var length:=HBoxContainer.new();layout.add_child(length);length_buttons.clear()
	for count in [30,6]:
		var b:=button(length,"FULL • 30 WAVES" if count==30 else "QUICK • 6 WAVES",func():rounds=count;refresh_selection(),18);b.toggle_mode=true;length_buttons[count]=b
	caption=label("",17);layout.add_child(caption)
	play_button=button(layout,"PLAY 4v4 • OFFLINE",start,23,true);play_button.custom_minimum_size.y=70
	selection_participants=label("",18);layout.add_child(selection_participants)
	private_button=button(layout,"PRIVATE ROOM • LOCAL TEST",func():private_requested.emit(policy,rounds,players),17)
	refresh_selection()
func show_guide()->void:
	if not is_instance_valid(guide_dialog):
		guide_dialog=SiegeVanguardInfoDialog.new();guide_dialog.title="LEGION • HOW TO PLAY";guide_dialog.evidence_tag="LEGION_GUIDE";guide_dialog.evidence_enabled=diagnostic();guide_dialog.owner_handles_android_back=true;add_child(guide_dialog)
	guide_dialog.dialog_text=SiegeLegionIntel.guide(players,policy)
	guide_dialog.popup_centered(Vector2i(640,900))
func close_guide()->bool:
	if is_instance_valid(guide_dialog) and guide_dialog.visible:
		guide_dialog.close()
		if diagnostic():
			print("SS_NATIVE_LEGION_MODAL_BACK GUIDE");report_selection.call_deferred()
		return true
	return false
func refresh_selection()->void:
	for k in size_buttons:size_buttons[k].set_pressed_no_signal(int(k)==players)
	for art in selection_arts:art.texture=load(SiegeLegionTerrain.DUEL_ART if players==1 else SiegeLegionTerrain.CAMP_ART)
	selection_title.text="TWO CAMPS • TWO BUILDING SQUARES • TWO KINGS" if players==1 else "TWO CAMPS • EIGHT BUILDING SQUARES • TWO KINGS"
	selection_participants.text="You against 1 AI rival • Unranked" if players==1 else "You + 3 AI allies against 4 AI rivals • Unranked"
	play_button.text="PLAY %dv%d • OFFLINE"%[players,players]
	for k in mode_buttons:mode_buttons[k].set_pressed_no_signal(k==policy)
	for k in length_buttons:length_buttons[k].set_pressed_no_signal(int(k)==rounds)
	caption.text="Five legal picks change every round, free placement on your own squares." if policy=="random" else "Choose any original role every round, on your own square."
	if diagnostic():report_selection.call_deferred()
# The installed emulator can select a reproducible offline RNG input
# before tapping Play. Nothing changes in combat, gold, draft selection,
# the public queue, or ordinary unseeded play. One shot, debug only.
const CI_DUEL_SEED_PATH:String="user://legion-ci-duel-seed.txt"
static func parse_ci_duel_seed(value:String)->int:
	var raw:=value.strip_edges()
	if raw.length()>10 or not raw.is_valid_int():return -1
	var seed_value:=int(raw)
	return seed_value if seed_value>=0 and seed_value<=2147483647 else -1
func start(seed_value:int=-1)->void:
	if seed_value<0 and OS.is_debug_build() and OS.has_feature("android") and players==1 and policy=="random" and rounds==6 and FileAccess.file_exists(CI_DUEL_SEED_PATH):
		seed_value=parse_ci_duel_seed(FileAccess.get_file_as_string(CI_DUEL_SEED_PATH))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CI_DUEL_SEED_PATH))
		if seed_value>=0:print("SS_NATIVE_LEGION_CI_DUEL_SEED ",seed_value)
	practice=SiegeLegionPractice.new(catalog,policy,rounds,seed_value,players);start_field(SiegeLegionProjection.geometry(practice.game))
func local_mode()->bool:return true
func current_frame()->Dictionary:return practice.frame() if practice!=null else {}
func command_available()->bool:return practice!=null and not practice.paused
func record_saved()->bool:return practice!=null and practice.record_saved
func match_mode_text()->String:return "Unranked"
func ranked_mode()->bool:return false
func start_field(geometry:Dictionary)->void:
	players=int(geometry.team_size);frame=current_frame();last_recap_wave=0;clear();header("LEGION %dv%d • "%[players,players]+("RANDOM 5" if policy=="random" else "FREE PICK")+(" • RANKED LOCAL" if ranked_mode() else ""))
	var hud_row:=HBoxContainer.new();layout.add_child(hud_row)
	hud=label("",19);hud.size_flags_horizontal=Control.SIZE_EXPAND_FILL;hud_row.add_child(hud)
	intel_button=button(hud_row,"INTEL",show_intel,15);intel_button.size_flags_horizontal=Control.SIZE_SHRINK_END;intel_button.custom_minimum_size=Vector2(90,35)
	var king_row_status:=HBoxContainer.new();layout.add_child(king_row_status);king_status_buttons.clear()
	for rel in range(2):
		var side:=int(frame.team) if rel==0 else 1-int(frame.team)
		var k:=button(king_row_status,"",func():focus_king_card(side),15)
		k.custom_minimum_size.y=34;king_status_buttons[side]=k
	economy=label("",17);layout.add_child(economy)
	# Keep the map outside the playable arena so it never covers a pad.
	# Reuse the existing camera controls in two compact rows beside it.
	var tactical:=HBoxContainer.new();tactical.add_theme_constant_override("separation",5);layout.add_child(tactical)
	minimap=SiegeLegionMinimap.new();tactical.add_child(minimap)
	var controls:=VBoxContainer.new();controls.size_flags_horizontal=Control.SIZE_EXPAND_FILL;controls.add_theme_constant_override("separation",3);tactical.add_child(controls)
	var nav:=HBoxContainer.new();nav.add_theme_constant_override("separation",3);controls.add_child(nav)
	my_square=button(nav,"MY SQUARE",func():focus_camp_card(int(frame.team),int(frame.seat)),14,true)
	camps_view=button(nav,"BOTH CAMPS",func():seat_focus=Vector2i(-1,-1);arena.set_zoom(0);refresh_seat_strip(),14)
	var nav2:=HBoxContainer.new();nav2.add_theme_constant_override("separation",3);controls.add_child(nav2)
	zoom_button=button(nav2,"ZOOM +",func():arena.set_zoom((arena.zoom_index+1)%3),14)
	full_button=button(nav2,"FULL MAP",toggle_full,14)
	for b in [my_square,camps_view,zoom_button,full_button]:b.custom_minimum_size.y=36
	# Keep quick sector shortcuts adjacent to the interactive minimap.
	seat_strip=HBoxContainer.new();seat_strip.add_theme_constant_override("separation",2);controls.add_child(seat_strip);seat_buttons.clear()
	seat_focus=Vector2i(int(frame.team),int(frame.seat))
	for rel in range(2):
		var side:=int(frame.team) if rel==0 else 1-int(frame.team)
		for lane in range(players):
			var c:=button(seat_strip,"",func():focus_camp_card(side,lane),13)
			c.custom_minimum_size=Vector2(0,34);c.toggle_mode=true
			c.add_theme_color_override("font_color",Color("#ffe3a0") if side==int(frame.team) and lane==int(frame.seat) else Color("#9fddff") if side==int(frame.team) else Color("#ffb9a6"))
			seat_buttons[Vector2i(side,lane)]=c
	arena=SiegeLegionArena.new();arena.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(arena)
	arena.setup_legion(geometry);arena.apply_legion(frame)
	minimap.setup(arena);minimap.focus_requested.connect(focus_minimap_at)
	arena.cell_pressed.connect(select_pad)
	arena.camera_changed.connect(func():
		if is_instance_valid(zoom_button):zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index]
		if diagnostic():report_field.call_deferred())
	panel=VBoxContainer.new();panel.add_theme_constant_override("separation",6);layout.add_child(panel)
	var roles:=HBoxContainer.new();panel.add_child(roles)
	prev_role=button(roles,"‹",func():change_role_page(-1),22);prev_role.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	cards=HBoxContainer.new();cards.size_flags_horizontal=Control.SIZE_EXPAND_FILL;roles.add_child(cards)
	next_role=button(roles,"›",func():change_role_page(1),22);next_role.size_flags_horizontal=Control.SIZE_SHRINK_END
	selection=label("",16);panel.add_child(selection)
	var economy_row:=HBoxContainer.new();panel.add_child(economy_row)
	worker_button=button(economy_row,"WORKER",func():act("worker"),16)
	send_button=button(economy_row,"SEND ENEMIES",func():picker="" if picker=="raid" else "raid";refresh(),16,true)
	king_button=button(economy_row,"KING",func():picker="" if picker=="king" else "king";refresh(),16)
	send_row=HBoxContainer.new();panel.add_child(send_row)
	gate_button=button(send_row,"RIVAL 1",func():gate=(gate+1)%players;refresh(),14)
	for kind in ["scout","armor","hound","shield","warden","healer","scarab"]:
		send_cards[kind]=button(send_row,kind.to_upper(),func():act("send",{"kind":kind,"gate":gate}),14)
	page_button=button(send_row,"MORE ›",func():send_page=1-send_page;refresh(),14)
	king_row=HBoxContainer.new();panel.add_child(king_row)
	for kind in ["attack","health","regen"]:
		king_cards[kind]=button(king_row,kind.to_upper(),func():act("king_upgrade",{"kind":kind}),14)
	var actions:=HBoxContainer.new();panel.add_child(actions)
	build_button=button(actions,"BUILD",func():act("recruit",{"slot":selected_pad,"kind":selected_role}),18,true)
	forge_button=button(actions,"FORGE",func():act("forge",{"slot":selected_pad}),18)
	sell_button=button(actions,"SELL",func():act("release",{"slot":selected_pad}),18)
	ready_button=button(actions,"READY",ready_or_restart,19,true)
	var speeds:=HBoxContainer.new();panel.add_child(speeds)
	pause_button=button(speeds,"PAUSE",toggle_pause,15)
	speed_button=button(speeds,"1× SPEED",func():speed=2.0 if speed==1.0 else 1.0;refresh(),15)
	speeds.visible=local_mode()
	info=label(message,16);panel.add_child(info)
	shown_choices.clear();role_buttons.clear();selected_pad=-1;selected_role="";role_page=0;picker="";full_open=false;gate=0;send_page=0;speed=1;refresh()
	arena.focus_my_square.call_deferred()
func toggle_pause()->void:
	if practice==null or practice.game.finished:return
	practice.paused=not practice.paused;refresh()
	if diagnostic():print("SS_NATIVE_LEGION_PAUSED ",str(practice.paused))
func change_role_page(direction:int)->void:
	if frame.is_empty():return
	role_page=clampi(role_page+direction,0,maxi(0,ceili(float(frame.choices.size())/5)-1))
	refresh_roles()
	refresh()
func refresh_roles()->void:
	for b in role_buttons.values():cards.remove_child(b);b.queue_free()
	role_buttons.clear()
	var choices:Array=frame.choices
	var page_choices:=choices.slice(role_page*5,role_page*5+5)
	if selected_role not in page_choices:selected_role=str(page_choices[0]) if not page_choices.is_empty() else ""
	for i in range(role_page*5,mini(choices.size(),role_page*5+5)):
		var kind:String=choices[i];var spec:=SiegeVanguardBoard.role_spec(kind)
		var b:=button(cards,"%s\n%d G"%[kind.capitalize(),int(spec.cost)],func():selected_role=kind;refresh(),13)
		b.toggle_mode=true;b.expand_icon=true;b.icon=actors_art.fighter_texture({"kind":kind,"pose":-1,"mode":"idle"});b.add_theme_constant_override("icon_max_width",55);b.custom_minimum_size.y=82
		role_buttons[kind]=b
	prev_role.visible=choices.size()>5;next_role.visible=choices.size()>5;prev_role.disabled=role_page==0;next_role.disabled=(role_page+1)*5>=choices.size()
func focus_camp_card(side:int,lane:int)->void:
	if not is_instance_valid(arena) or not arena.focus_camp_square(side,lane):return
	seat_focus=Vector2i(side,lane)
	if side!=int(frame.team) or lane!=int(frame.seat):
		selected_pad=-1;arena.set_pad(-1)
		message="Scouting %s %d • return to MY SQUARE to build."%["ally" if side==int(frame.team) else "rival",lane+1]
	elif message.begins_with("Scouting ") or message.begins_with("Viewing ") or message.begins_with("Mini-map"):
		message="Your construction square • choose a pad and BUILD." if frame.phase=="build" else "Your fighters are defending this lane."
	refresh()
func focus_minimap_at(world:Vector2)->void:
	if not is_instance_valid(arena) or frame.is_empty():return
	var reset:=selected_pad>=0 or seat_focus!=Vector2i(-1,-1) or not message.begins_with("Mini-map")
	selected_pad=-1;arena.set_pad(-1);seat_focus=Vector2i(-1,-1)
	if reset:
		message="Mini-map • camera only. MY SQUARE returns to your field."
		refresh()
	arena.focus_minimap(world)
func refresh_seat_strip()->void:
	if frame.is_empty():return
	for key in seat_buttons:
		var side:int=key.x;var lane:int=key.y;var camp:Dictionary=frame.camps[side];var member:Dictionary=camp.members[lane]
		var own:=side==int(frame.team) and lane==int(frame.seat)
		var ally:=side==int(frame.team);var tag:="YOU" if own else (("A" if ally else "R")+str(lane+1))
		var foes:=0
		for enemy in camp.enemies:
			if int(enemy.lane)==lane and float(enemy.hp)>0:foes+=1
		var suffix:=" ×" if member.forfeited else (" ✓" if member.ready else " …") if frame.phase=="build" else (" "+str(foes) if foes>0 else " ·")
		var c:Button=seat_buttons[key]
		if c.text!=tag+suffix:c.text=tag+suffix
		if c.button_pressed!=(seat_focus==key):c.set_pressed_no_signal(seat_focus==key)
		c.tooltip_text="%s %d • %s • %d visible enemies"%["Own" if own else ("Ally" if ally else "Rival"),lane+1,"forfeited" if member.forfeited else ("ready" if member.ready else "preparing") if frame.phase=="build" else "combat",foes]
func show_intel()->void:
	if frame.is_empty():return
	if not is_instance_valid(intel_dialog):
		intel_dialog=SiegeVanguardInfoDialog.new();intel_dialog.title="LEGION • WAVE INTEL";intel_dialog.evidence_tag="LEGION_INTEL";intel_dialog.evidence_enabled=diagnostic();intel_dialog.owner_handles_android_back=true;add_child(intel_dialog)
		intel_toggle=intel_dialog.add_button("RAID GUIDE",true,"raid")
		intel_dialog.custom_action.connect(toggle_intel_tab)
	intel_raid=false;refresh_intel()
	intel_dialog.popup_centered(Vector2i(640,850))
	if diagnostic():report_intel_controls.call_deferred()
func toggle_intel_tab(_action:String)->void:
	intel_raid=not intel_raid;refresh_intel()
	if diagnostic():report_intel_controls.call_deferred()
func report_intel_controls()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(intel_dialog) or not intel_dialog.visible:return
	report_point("INTEL_TOGGLE",intel_toggle)
	print("SS_NATIVE_LEGION_INTEL_TAB ",("raid" if intel_raid else "wave")," ",int(frame.wave)," ",int(frame.gold))
	if not intel_raid and not SiegeLegionIntel.recap_text(frame).is_empty() and intel_dialog.dialog_text.begins_with(SiegeLegionIntel.recap_text(frame)):report_recap("INTEL")
func refresh_intel()->void:
	if not is_instance_valid(intel_dialog) or frame.is_empty():return
	var unit:=own_selected()
	intel_dialog.title="LEGION • RAID GUIDE" if intel_raid else "LEGION • WAVE INTEL"
	if is_instance_valid(intel_dialog.heading):intel_dialog.heading.text=intel_dialog.title
	intel_toggle.text="WAVE INTEL" if intel_raid else "RAID GUIDE"
	intel_dialog.dialog_text=SiegeLegionIntel.raid_text(catalog,frame,gate) if intel_raid else SiegeLegionIntel.text(catalog,frame,str(unit.get("kind",selected_role)),int(unit.get("level",1)))
func close_intel()->bool:
	if is_instance_valid(intel_dialog) and intel_dialog.visible:
		intel_dialog.close()
		if diagnostic():
			print("SS_NATIVE_LEGION_MODAL_BACK INTEL");report_field.call_deferred()
		return true
	return false
func focus_king_card(side:int)->void:
	if not is_instance_valid(arena) or not arena.focus_king(side):return
	seat_focus=Vector2i(-1,-1);selected_pad=-1;arena.set_pad(-1)
	message="Viewing %s King • no purchase selected."%["your" if side==int(frame.team) else "rival"]
	refresh()
func refresh_king_status()->void:
	if not is_instance_valid(arena) or arena.king_threats.size()!=2:return
	for row in arena.king_threats:
		var side:=int(row.side);var c:Button=king_status_buttons[side]
		var alert:=" • ATTACK %d"%int(row.attackers) if int(row.attackers)>0 else (" • NEAR %d"%int(row.approaching) if int(row.approaching)>0 else "")
		var label_value:="%s KING %d/%d%s"%["YOUR" if side==int(frame.team) else "RIVAL",int(row.hp),int(row.max_hp),alert]
		if c.text!=label_value:
			c.text=label_value
			c.add_theme_color_override("font_color",Color("#ff9685") if int(row.attackers)>0 else Color("#ffe0a1") if int(row.approaching)>0 else Color("#e7e0cb"))
func own_selected()->Dictionary:
	for row in frame.get("own_fighters",[]):
		if int(row.pad)==selected_pad:return row
	return {}
func select_pad(cell:Vector2i)->void:
	if frame.is_empty():return
	selected_pad=arena.owned_pad_at(cell);arena.set_pad(selected_pad)
	message="Choose a tower and BUILD on this owned pad." if selected_pad>=0 else "Only your marked construction square has build pads."
	refresh()
func toggle_full()->void:
	full_open=not full_open;panel.visible=not full_open;full_button.text="CONTROLS" if full_open else "FULL MAP"
	if diagnostic():report_field.call_deferred()
func ready_or_restart()->void:
	if frame.finished:show_selection()
	else:act("ready")
func act(op:String,args:Dictionary={})->void:
	var accepted:=practice.human(op,args)
	if accepted:
		match op:
			"recruit":message="Tower purchased; it will become a fighter at wave start."
			"send":
				message="Raid purchased for rival %d, arrives next wave."%(int(args.gate)+1)
				report_raid_receipt(practice.human_response.get("receipt",{}))
			"worker":message="Worker trained; more lumber each second."
			"king_upgrade":message="Shared King upgrade accepted."
			_:message="Action accepted."
	else:message="Action unavailable. Check the current wave, draft and resources."
	refresh()
func refresh()->void:
	if not is_instance_valid(arena):return
	frame=current_frame()
	if frame.is_empty():return
	arena.apply_legion(frame)
	if is_instance_valid(minimap):minimap.refresh()
	refresh_seat_strip();refresh_king_status()
	if shown_choices!=frame.choices:shown_choices=frame.choices.duplicate();role_page=0;refresh_roles()
	for kind in role_buttons:role_buttons[kind].set_pressed_no_signal(kind==selected_role)
	var phase_tag:="PREP" if frame.phase=="build" else ("FIGHT" if frame.phase=="wave" else "END")
	var display_wave:=mini(int(frame.rounds),int(frame.wave)+(1 if frame.phase=="build" else 0))
	hud.text="%s %d/%d  •  GOLD %d  •  LUMBER %d"%[phase_tag,display_wave,int(frame.rounds),int(frame.gold),int(frame.lumber)]
	var army:=SiegeLegionIntel.army(frame)
	economy.text="Army %dG · %d/%d  •  Workers %d · +%dL/s  •  +%dG/clear"%[army.value,army.count,SiegeVanguardBoard.ROSTER_CAP,int(frame.workers),int(frame.lumber_rate),int(frame.income)]
	var prep:bool=frame.phase=="build" and not frame.ready and command_available() and not frame.finished
	var unit:=own_selected();var has:=not unit.is_empty();var spec:=SiegeVanguardBoard.role_spec(selected_role)
	selection.text=("%s • Tier %d • %d HP"%[str(unit.kind).capitalize(),int(unit.level),int(unit.max_hp)]) if has else (("Select: %s • %d HP • %d ATK"%[selected_role.capitalize(),int(spec.get("hp",0)),int(spec.get("damage",0))]) if selected_pad>=0 else "Tap a pad in YOUR construction square.")
	arena.set_formation_preview(selected_pad,str(unit.get("kind",selected_role)),int(unit.get("level",1)))
	if not arena.formation_preview.is_empty():selection.text+="  •  Rally / %.1f reach"%float(arena.formation_preview.reach)
	if frame.choices.size()>5:selection.text="FIGHTERS %d/%d  •  "%[role_page+1,ceili(float(frame.choices.size())/5)]+selection.text
	build_button.visible=not has and not frame.finished;build_button.disabled=not prep or selected_pad<0 or selected_role not in frame.choices or int(frame.gold)<int(spec.get("cost",9999)) or frame.own_fighters.size()>=8;build_button.text="BUILD %dG"%int(spec.get("cost",0))
	forge_button.visible=has and not frame.finished;forge_button.disabled=not prep or int(unit.get("forge_cost",-1))<0 or int(frame.gold)<int(unit.get("forge_cost",-1));forge_button.text="FORGE %dG"%int(unit.get("forge_cost",0))
	sell_button.visible=has and not frame.finished;sell_button.disabled=not prep;sell_button.text="SELL +%dG"%int(unit.get("refund",0))
	worker_button.disabled=not prep or int(frame.worker_cost)<0 or int(frame.gold)<int(frame.worker_cost);worker_button.text="WORKER %dG"%int(frame.worker_cost)
	send_button.disabled=not prep;king_button.disabled=not prep
	send_row.visible=prep and picker=="raid";king_row.visible=prep and picker=="king"
	gate_button.visible=players>1;gate_button.text="RIVAL %d"%[gate+1];page_button.text="MORE ›" if send_page==0 else "‹ BACK"
	var affordable:=false
	var cheapest:=9999
	for kind in send_cards:
		var c:Button=send_cards[kind];var price:=int(frame.raid.prices[kind]);var unlocked:=int(frame.raid.next_wave)>=int(frame.raid.unlocks[kind])
		c.visible=(kind in ["scout","armor","hound","shield"])==(send_page==0);var gain:=mini(SiegeWarEconomyMatch.INCOME_CAP,int(frame.income)+int(SiegeWarEconomyMatch.INCOME_STEP[kind]))-int(frame.income);c.text="%s\n%dL · +%dG"%[kind.capitalize(),price,gain]
		c.disabled=not prep or not bool(frame.raid.available) or not unlocked or int(frame.lumber)<price
		if unlocked:cheapest=mini(cheapest,price)
		if not c.disabled:affordable=true
	# Distinguish an actual paid queued raid from a merely affordable option.
	send_button.text="SEND ENEMIES"
	var queued:=int(frame.raid.used)
	if not prep:send_button.text="SEND • PREP ONLY"
	elif queued>0:send_button.text="SEND • %d QUEUED"%queued
	elif int(frame.raid.next_wave)<2:send_button.text="SEND • WAVE 2"
	elif frame.raid.available and not affordable:send_button.text="SEND • %d L MIN"%cheapest
	send_button.tooltip_text="Paid raids arrive next wave; %d of %d queued."%[queued,SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT]
	for kind in king_cards:
		var c:Button=king_cards[kind];var price:=int(frame.king_upgrade_prices[kind]);c.text="%s %s"%[kind.capitalize(),("%d L"%price) if price>=0 else "MAX"];c.disabled=not prep or price<0 or int(frame.lumber)<price
	ready_button.disabled=not prep and not frame.finished;ready_button.text="NEW GAME" if frame.finished else ("READY %ds"%ceili(float(frame.build_ticks)/30.0) if prep else ("WAITING" if frame.phase=="build" else "FIGHTING"))
	if local_mode():
		pause_button.disabled=frame.finished;pause_button.text="RESUME" if practice.paused else "PAUSE";speed_button.text="%d× SPEED"%int(speed)
	var recap:Dictionary=frame.get("round_recap",{})
	if not recap.is_empty() and int(recap.wave)>last_recap_wave:
		last_recap_wave=int(recap.wave)
		if frame.phase=="build":message="WAVE %d CLEAR • +%d G • +%d L • %d leaks"%[last_recap_wave,int(recap.gold_earned),int(recap.lumber_earned),int(recap.lane_leaks)]
	if frame.finished:message=("VICTORY" if int(frame.winner)==int(frame.team) else ("DRAW" if int(frame.winner)==-1 else "DEFEAT"))+" • "+match_mode_text()+" • "+str(frame.wave)+"/"+str(frame.rounds)+" waves"+(" • Personal record saved" if record_saved() else "")
	info.text=message
	# The existing status row becomes a compact battle report; no extra
	# HUD height or modal interrupts preparation.
	var is_clear:=not recap.is_empty() and info.text.begins_with("WAVE %d CLEAR"%int(recap.wave))
	info.add_theme_color_override("font_color",Color("#a4f2cb") if is_clear and int(recap.lane_leaks)==0 else (Color("#ffb083") if is_clear else Color("#f2e6cb")))
	if is_instance_valid(intel_dialog) and intel_dialog.visible:
		refresh_intel()
	if diagnostic():
		var key:=str([frame.phase,frame.wave,frame.gold,frame.lumber,frame.workers,frame.ready,frame.choices,frame.own_fighters.size(),selected_pad,selected_role,role_page,gate,send_page,picker,full_open,arena.zoom_index])
		if key!=diagnostic_key:diagnostic_key=key;report_field.call_deferred()
func _process(delta:float)->void:
	if practice==null:return
	practice.advance(delta*speed);refresh_clock+=delta
	if refresh_clock>=.05:refresh_clock=0;refresh()
func request_back()->void:
	if close_guide():return
	if close_intel():return
	if full_open:toggle_full();return
	if practice==null:back_requested.emit();return
	if arena.zoom_index>0:arena.set_zoom(0);return
	if picker!="":picker="";refresh();return
	if practice.game.finished:show_selection();return
	if is_instance_valid(leave_dialog):return
	practice.paused=true;leave_dialog=ConfirmationDialog.new();leave_dialog.dialog_text="Leave this offline Legion match?";add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():leave_dialog.queue_free();leave_dialog=null;show_selection())
	leave_dialog.canceled.connect(func():leave_dialog.queue_free();leave_dialog=null;practice.paused=false;refresh())
	leave_dialog.popup_centered()

func diagnostic()->bool:return OS.is_debug_build() and OS.has_feature("android")
func report_point(tag:String,c:Control)->void:
	if not is_instance_valid(c) or not c.is_visible_in_tree() or not get_viewport_rect().grow(.1).encloses(c.get_global_rect()):return
	var point:=c.get_screen_transform()*(c.size*.5)
	print("SS_NATIVE_TOUCH LEGION_",tag," ",roundi(point.x)," ",roundi(point.y))
func report_selection()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(play_button) or not play_button.is_visible_in_tree():return
	for k in size_buttons:report_point("SIZE_"+str(k),size_buttons[k])
	for k in mode_buttons:report_point("DRAFT_"+str(k).to_upper(),mode_buttons[k])
	for k in length_buttons:report_point("LENGTH_"+str(k),length_buttons[k])
	report_point("PLAY",play_button);report_point("PRIVATE",private_button);report_point("GUIDE",guide_button)
func report_recap(surface:String)->void:
	var r:Dictionary=frame.get("round_recap",{})
	if r.is_empty():return
	# Keep the HUD marker to the values that the compact row displays;
	# detailed fields are reported only from the actual open Intel view.
	if surface=="HUD":
		var expected:="WAVE %d CLEAR • +%d G • +%d L • %d leaks"%[int(r.wave),int(r.gold_earned),int(r.lumber_earned),int(r.lane_leaks)]
		if info.text!=expected:return
		print("SS_NATIVE_LEGION_RECAP HUD ",int(r.wave)," ",int(r.gold_earned)," ",int(r.lumber_earned)," ",int(r.lane_leaks))
	else:
		print("SS_NATIVE_LEGION_RECAP INTEL ",int(r.wave)," ",int(r.gold_earned)," ",int(r.lumber_earned)," ",int(r.lane_leaks)," ",int(r.team_leaks)," ",int(r.king_damage)," ",int(r.fighters_alive)," ",int(r.fighters_total)," ",int(r.team_kills)," ",int(r.income_earned))
func report_field()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(arena) or not arena.is_visible_in_tree() or frame.is_empty():return
	for pair in [["MY_SQUARE",my_square],["BOTH_CAMPS",camps_view],["ZOOM",zoom_button],["FULL_MAP",full_button],["BUILD",build_button],["FORGE",forge_button],["SELL",sell_button],["WORKER",worker_button],["RAID",send_button],["KING",king_button],["READY",ready_button],["PREV",prev_role],["NEXT",next_role],["GATE",gate_button],["MORE_RAIDS",page_button],["SPEED",speed_button],["PAUSE",pause_button]]:report_point(pair[0],pair[1])
	report_point("INTEL",intel_button)
	if is_instance_valid(minimap) and minimap.is_visible_in_tree() and minimap.map_rect().size.x>0:
		for side in range(2):
			for lane in range(players):
				var center:=Vector2(SiegeLegionGeometry.sector(lane).get_center())
				var point:=minimap.get_screen_transform()*minimap.map_point(arena.overview_cell(side,center))
				print("SS_NATIVE_TOUCH LEGION_MINIMAP_",side,"_",lane," ",roundi(point.x)," ",roundi(point.y))
	if frame.phase=="build" and not frame.get("round_recap",{}).is_empty() and info.text.begins_with("WAVE %d CLEAR"%int(frame.round_recap.wave)):report_recap("HUD")
	for side in king_status_buttons:report_point("KING_VIEW_"+str(side),king_status_buttons[side])
	for key in seat_buttons:report_point("SEAT_%d_%d"%[key.x,key.y],seat_buttons[key])
	if not arena.formation_preview.is_empty():
		var f:=arena.formation_preview
		print("SS_NATIVE_LEGION_FORMATION_PREVIEW ",int(f.pad)," ",str(f.kind)," ",int(f.home)," ",float(f.reach))
	var army:=SiegeLegionIntel.army(frame)
	print("SS_NATIVE_LEGION_ARMY ",int(army.value)," ",int(army.count)," ",int(army.front)," ",int(army.ranged)," ",int(army.support))
	print("SS_NATIVE_LEGION_ROLE_PAGE ",role_page," ",ceili(float(frame.choices.size())/5)," ",selected_role)
	for k in role_buttons:report_point("ROLE_"+str(k).to_upper(),role_buttons[k])
	for k in send_cards:report_point("SEND_"+str(k).to_upper(),send_cards[k])
	for k in king_cards:report_point("KING_"+str(k).to_upper(),king_cards[k])
	var pos:=arena.get_screen_transform()*(arena.size*.5)
	print("SS_NATIVE_LEGION_CAMERA ",arena.zoom_index," ",snappedf(arena.focus.x,.01)," ",snappedf(arena.focus.y,.01)," ",roundi(pos.x)," ",roundi(pos.y)," ",roundi(arena.size.x)," ",roundi(arena.size.y)," ",str(full_open))
	print("SS_NATIVE_LEGION_STATE ",("offline" if local_mode() else "private")," ",frame.policy," ",int(frame.team)," ",int(frame.seat)," ",int(frame.rounds)," ",int(frame.wave)," ",frame.phase," ",int(frame.gold)," ",int(frame.lumber)," ",int(frame.workers)," ",frame.own_fighters.size()," ",str(frame.ready)," ",selected_pad," ",str(frame.raid.available)," ",",".join(frame.choices))
	print("SS_NATIVE_LEGION_CAMPS ",arena.extent.x," ",arena.extent.y," ",frame.camps[0].fighters.size()," ",frame.camps[1].fighters.size()," ",int(frame.camps[0].lives)," ",int(frame.camps[1].lives)," ",frame.camps[0].enemies.size()," ",frame.camps[1].enemies.size())
	for slot in [10,20,30,40,45,55,60,65]:
		var p:=arena.point(arena.world_pad(slot))
		if Rect2(Vector2.ZERO,arena.size).has_point(p):
			var screen:=arena.get_screen_transform()*p;print("SS_NATIVE_LEGION_PAD ",slot," ",roundi(screen.x)," ",roundi(screen.y))
	print("SS_NATIVE_LEGION_SEND_BUTTON ",int(frame.raid.used)," ",int(frame.raid.next_wave)," ",str(send_row.visible)," ",send_button.text)

func report_raid_receipt(receipt:Dictionary)->void:
	if not diagnostic() or frame.is_empty():return
	var n:=int(frame.camps[0].team_size);var seat:=int(frame.team)*n+int(frame.seat)
	if not SiegeLegionWire.raid_receipt(receipt,n,seat,int(frame.rounds)):return
	print("SS_NATIVE_LEGION_RAID_RECEIPT ",("offline" if local_mode() else "private")," ",int(receipt.wave)," ",receipt.kind," ",int(receipt.gate)," ",int(receipt.cost)," ",int(receipt.lumber_before)," ",int(receipt.lumber_after))

class_name SiegeCrossroadsLobby
extends Control
## Native offline Switchback Siege. Every route switch and paid tower
## action is an actual command on the distinct battle model.
signal back_requested
var catalog:Dictionary={}
var audio_bus:Node
var battle:SiegeCrossroadsBattle
var records:SiegeCustomRecords
var record_saved:bool=false
var arena:SiegeCrossroadsArena
var layout:VBoxContainer
var solo_stats:Dictionary={}
var route_label:Label
var message_label:Label
var switch_button:Button
var play_button:Button
var build_button:Button
var upgrade_button:Button
var sell_button:Button
var spell_button:Button
var zoom_button:Button
var pause_button:Button
var speed_button:Button
var difficulty_button:Button
var roster:ScrollContainer
var roster_buttons:Dictionary={}
var heroic:bool=false
var selected_kind:String="spirit"
var cell:=Vector2i(-1,-1)
var paused:bool=false
var suspended:bool=false
var aiming:bool=false
var speed:float=1
var accumulator:float=0
var message:String=""
var leave_dialog:ConfirmationDialog
var debug_key:String=""
var report_generation:int=0
var meter_key:String=""
func setup(data:Dictionary)->void:catalog=data
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL;records=SiegeCustomRecords.new();start()
func _process(delta:float)->void:advance(delta)
func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_PAUSED:
		suspended=true;accumulator=0;if is_instance_valid(arena):arena.cancel_gesture()
		if is_instance_valid(audio_bus):audio_bus.stop_all()
	elif what==NOTIFICATION_APPLICATION_RESUMED:suspended=false;accumulator=0
func style(bg:Color,edge:Color)->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=bg;s.border_color=edge;s.set_border_width_all(1);s.set_corner_radius_all(9)
	s.content_margin_left=8;s.content_margin_right=8;s.content_margin_top=4;s.content_margin_bottom=4;return s
func label(text:String,points:int=20)->Label:
	var l:=Label.new();l.text=text;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",points);l.add_theme_color_override("font_color",Color("#fae7c6"));return l
func button(parent:Control,text:String,callback:Callable,points:int=19,primary:bool=false)->Button:
	var c:=Button.new();c.text=text;c.custom_minimum_size.y=50;c.size_flags_horizontal=Control.SIZE_EXPAND_FILL;c.add_theme_font_size_override("font_size",points)
	c.add_theme_stylebox_override("normal",style(Color("#463529") if primary else Color("#29252f"),Color("#e4b879") if primary else Color("#846d59")))
	c.add_theme_stylebox_override("hover",style(Color("#514038"),Color("#d8b078")))
	c.add_theme_stylebox_override("pressed",style(Color("#594138"),Color("#f4d6a2")))
	c.add_theme_stylebox_override("disabled",style(Color("#201d25"),Color("#54493f")));c.add_theme_color_override("font_color",Color("#fff0ce"))
	c.pressed.connect(callback);parent.add_child(c);return c
func start()->void:
	if is_instance_valid(layout):remove_child(layout);layout.queue_free()
	battle=SiegeCrossroadsBattle.new(catalog,heroic)
	if is_instance_valid(audio_bus):battle.combat_sound.connect(audio_bus.play_event)
	record_saved=false;paused=false;suspended=false;aiming=false;speed=1;accumulator=0;selected_kind="spirit";cell=Vector2i(-1,-1);debug_key="";meter_key="";report_generation+=1
	message="Heroic: North rush stones; South warded enemies. One charge every 3 clears." if heroic else "The solid road is active. The dashed road stays reserved. Switch only in preparation."
	layout=VBoxContainer.new();layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layout.add_theme_constant_override("separation",7);add_child(layout)
	var head:=HBoxContainer.new();layout.add_child(head)
	button(head,"‹ BACK",request_back,17).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var title:=label("SWITCHBACK SIEGE • "+("HEROIC" if heroic else "STORY"),23);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;head.add_child(title)
	solo_stats.clear()
	var resources:=HBoxContainer.new();layout.add_child(resources)
	for key in ["gold","shrine","wave"]:solo_stats[key]=SiegeSoloHud.card(resources,key,key.to_upper(),true)
	route_label=label("",19);route_label.custom_minimum_size.y=49;layout.add_child(route_label)
	switch_button=button(layout,"SWITCH ROUTE",switch,20,true);switch_button.custom_minimum_size.y=54
	var nav:=HBoxContainer.new();layout.add_child(nav)
	zoom_button=button(nav,"ZOOM +",func():arena.set_zoom((arena.zoom_index+1)%3);refresh(),17)
	speed_button=button(nav,"1× SPEED",func():speed=2.0 if speed==1.0 else 1.0;refresh(),17);SiegeSoloHud.action(speed_button,"speed",18)
	pause_button=button(nav,"PAUSE",func():paused=not paused;accumulator=0;refresh(),17);SiegeSoloHud.action(pause_button,"pause",18)
	difficulty_button=button(nav,"STORY" if heroic else "HEROIC",toggle_difficulty,16,true)
	arena=SiegeCrossroadsArena.new();arena.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(arena);arena.setup_battle(battle);arena.cell_pressed.connect(tap_cell);arena.camera_changed.connect(func():
		if is_instance_valid(zoom_button) and is_instance_valid(arena):zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index])
	var row:=HBoxContainer.new();layout.add_child(row)
	var left:=button(row,"‹",func():SiegeGuardianRosterPaging.page(roster,-1);request_report(),23);left.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	roster=ScrollContainer.new();roster.size_flags_horizontal=Control.SIZE_EXPAND_FILL;roster.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;roster.custom_minimum_size.y=76;row.add_child(roster)
	var cards:=HBoxContainer.new();roster.add_child(cards);roster_buttons.clear()
	for kind in SiegeRankedDuel.KIT:
		var card:=button(cards,"%s\n%d G"%[catalog.towers[kind].name,int(catalog.towers[kind].cost)],func():choose_guardian(kind),17)
		card.toggle_mode=true;card.custom_minimum_size=Vector2(170,70);card.icon=arena.actors.guardian_texture({"kind":kind,"pose":-1});card.expand_icon=true;card.add_theme_constant_override("icon_max_width",52);roster_buttons[kind]=card
	var right:=button(row,"›",func():SiegeGuardianRosterPaging.page(roster,1);request_report(),23);right.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	if OS.is_debug_build() and OS.has_feature("android"):
		roster.get_h_scroll_bar().value_changed.connect(func(_value):request_report())
		report_point.call_deferred("CROSSROADS_ROSTER_LEFT",left);report_point.call_deferred("CROSSROADS_ROSTER_RIGHT",right)
	var actions:=HBoxContainer.new();layout.add_child(actions)
	build_button=button(actions,"BUILD",buy,19,true);SiegeSoloHud.action(build_button,"build",20,true)
	upgrade_button=button(actions,"UPGRADE",upgrade,17);SiegeGuardianTierFX.configure_upgrade_button(upgrade_button)
	sell_button=button(actions,"SELL",sell,17);SiegeSoloHud.action(sell_button,"sell",18)
	play_button=button(actions,"START WAVE",next_wave,20,true);SiegeSoloHud.action(play_button,"wave",20,true)
	spell_button=button(actions,"SPELL",func():aiming=not aiming;message="Tap real enemies to cast." if aiming else "Spell aim cancelled.";refresh(),17);SiegeSoloHud.action(spell_button,"spell",18)
	message_label=label(message,18);message_label.custom_minimum_size.y=52;layout.add_child(message_label);refresh()
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_CROSSROADS_START ",str(heroic)," ",arena.extent.x," ",arena.extent.y," ",battle.max_lives)
		print("SS_NATIVE_CROSSROADS_ART ",arena.terrain.art.resource_path," ",arena.terrain.art.get_width()," ",arena.terrain.art.get_height())
func can_change_difficulty()->bool:
	return battle!=null and (battle.phase in ["won","lost"] or (battle.phase=="build" and battle.wave==0 and battle.towers.is_empty() and battle.switches_used==0))
func toggle_difficulty()->void:
	if not can_change_difficulty():return
	heroic=not heroic;start()
func switch()->void:
	if battle.switch_route():
		message="%s road selected. One switch charge spent; gold and guardians unchanged."%side_name(battle.selected_route)
		arena.refresh_battle()
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_CROSSROADS_SWITCH ",battle.wave," ",battle.selected_route," ",battle.switch_charges," ",battle.switches_used," ",battle.gold," ",battle.towers.size())
	else:message="Switch available only once per preparation with a charge."
	refresh()
static func side_name(side:int)->String:return "NORTH" if side==0 else "SOUTH"
func choose_guardian(kind:String)->void:
	if not battle.guardian_available(kind):return
	selected_kind=kind
	if cell.x>=0 and battle.phase=="build" and arena.build_hint(cell):tap_cell(cell)
	else:refresh()
func tap_cell(at:Vector2i)->void:
	if paused or suspended:return
	cell=at
	if aiming:
		if battle.cast(at):aiming=false;message="Shrine spell cast.";arena.refresh_battle()
		else:message="No target or spell is recharging."
	elif battle.path_cells.has(at):message="Both switchback corridors are permanently reserved."
	elif not battle.tower_at(at).is_empty():message="Selected guardian. Upgrade or sell during preparation."
	elif battle.blocked_cells.has(at):message="Fixed obstacle."
	else:
		var preview:=arena.coverage_preview(at,selected_kind)
		message="Free tile. Confirm BUILD to spend earned gold."
		if not preview.is_empty():
			message="Nominal range: NORTH %d • SOUTH %d road cells."%[int(preview.north),int(preview.south)]
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_CROSSROADS_COVERAGE ",battle.wave," ",battle.selected_route," ",battle.towers.size()," ",battle.gold," ",selected_kind," ",at.x," ",at.y," ",preview.north," ",preview.south)
	refresh()
func buy()->void:
	if battle.place(cell,selected_kind):
		(arena.actors as SiegeRuneDraftActors).prewarm_cast_family(selected_kind);message="Guardian placed with earned gold.";arena.refresh_battle()
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_CROSSROADS_BUILT ",battle.wave," ",battle.selected_route," ",selected_kind," ",cell.x," ",cell.y," ",battle.towers.size()," ",battle.gold)
	else:message="Build rejected: reserved tile, capacity, gold or phase."
	refresh()
func upgrade()->void:
	if battle.phase=="build" and battle.upgrade(cell):message="Guardian upgraded.";arena.refresh_battle()
	else:message="Upgrade unavailable."
	refresh()
func sell()->void:
	if battle.phase=="build" and battle.sell(cell):message="Guardian sold for its actual refund.";arena.refresh_battle()
	else:message="Sale unavailable."
	refresh()
func next_wave()->void:
	if battle.phase in ["won","lost"]:start();return
	if battle.begin_wave():paused=false;aiming=false;accumulator=0;message="Wave %d follows %s road."%[battle.wave,side_name(battle.selected_route)];arena.refresh_battle()
	refresh()
func advance(delta:float)->void:
	if battle==null or battle.phase!="wave" or paused or suspended:return
	accumulator+=clampf(delta,0.0,.25)*speed;var steps:=0
	while accumulator>=1.0/30.0 and steps<16 and battle.phase=="wave":
		accumulator-=1.0/30.0;steps+=1;battle.step(1.0/30.0)
	if steps==0:return
	arena.refresh_battle()
	if battle.phase=="build":message="Wave cleared. The default road changed; plan before launching."
	elif battle.phase=="won":message="VICTORY • %d/%d shrine • %d route switches."%[battle.lives,battle.max_lives,battle.switches_used]
	elif battle.phase=="lost":message="DEFEAT • %d waves cleared. Cover both branches."%maxi(0,battle.wave-1)
	if battle.phase in ["won","lost"] and not battle.custom_recorded:
		record_saved=records.record_crossroads(battle)
		message+=" • Personal record saved." if record_saved else " • Record unavailable."
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_CROSSROADS_RESULT ",JSON.stringify({"phase":battle.phase,"heroic":heroic,"waves":battle.wave if battle.phase=="won" else maxi(0,battle.wave-1),"lives":battle.lives,"kills":battle.kills,"switches":battle.switches_used,"recorded":record_saved}))
	refresh()
func refresh()->void:
	if battle==null or not is_instance_valid(switch_button):return
	solo_stats.gold.label.text="GOLD %d"%battle.gold;solo_stats.shrine.label.text="SHRINE %d/%d"%[battle.lives,battle.max_lives];solo_stats.wave.label.text="WAVE %d/8"%battle.wave
	SiegeSoloHud.meters(solo_stats,battle)
	var build:=battle.phase=="build";var done:=battle.phase in ["won","lost"];var forecast:=battle.route_forecast()
	route_label.text="%s ACTIVE • %s RESERVED"%[side_name(battle.selected_route),side_name(1-battle.selected_route)]
	if heroic:
		route_label.text="%s • %s"%[side_name(battle.selected_route),"RUSH +22%" if battle.selected_route==0 else "WARD +15% HP"]
		route_label.tooltip_text=battle.branch_rule(battle.selected_route)+" • "+battle.branch_rule(1-battle.selected_route)+" on the reserved road."
	else:route_label.tooltip_text=""
	if not forecast.is_empty():route_label.text+="\nNEXT %d • %d FOES%s"%[forecast.wave,forecast.foes," • %d BOSS%s"%[forecast.bosses.size(),"ES" if forecast.bosses.size()!=1 else ""] if not forecast.bosses.is_empty() else ""]
	route_label.add_theme_color_override("font_color",SiegeCrossroadsTerrain.BRANCH_TINTS[battle.selected_route])
	switch_button.text=("SWITCH → "+side_name(1-battle.selected_route)+" • %d CHARGE%s"%[battle.switch_charges,"S" if battle.switch_charges!=1 else ""]) if not battle.switched_this_wave else "ROUTE LOCKED • %d CHARGES LEFT"%battle.switch_charges
	switch_button.disabled=not build or forecast.is_empty() or not forecast.switch_available
	var t:=battle.tower_at(cell);var owned:=not t.is_empty();var cost:=battle.upgrade_price(cell)
	for kind in roster_buttons:roster_buttons[kind].set_pressed_no_signal(kind==selected_kind)
	build_button.visible=build and not owned;build_button.disabled=not build or not arena.build_hint(cell) or battle.gold<int(catalog.towers[selected_kind].cost) or battle.towers.size()>=battle.guardian_capacity;build_button.text="BUILD %d G"%int(catalog.towers[selected_kind].cost)
	upgrade_button.visible=build and owned;upgrade_button.disabled=cost<0 or battle.gold<cost;upgrade_button.text="MAX" if cost<0 else "UP %d G"%cost
	SiegeGuardianTierFX.update_upgrade_icon(upgrade_button,t.get("level"),cost,owned and build)
	sell_button.visible=build and owned;sell_button.text="SELL +%d G"%battle.sell_value(cell)
	play_button.disabled=battle.phase=="wave";play_button.text="PLAY AGAIN" if done else ("FIGHTING" if battle.phase=="wave" else "START WAVE")
	spell_button.visible=battle.phase=="wave";spell_button.disabled=paused or battle.skill_cd>0;spell_button.text="CANCEL" if aiming else ("SPELL %ds"%ceili(battle.skill_cd) if battle.skill_cd>0 else "SPELL")
	pause_button.disabled=battle.phase!="wave";pause_button.text="RESUME" if paused else "PAUSE";speed_button.text="%d× SPEED"%int(speed)
	difficulty_button.visible=can_change_difficulty();difficulty_button.disabled=not can_change_difficulty()
	message_label.text=message
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:="%s %d %d %d %d %d %s %d %d %d"%[battle.phase,battle.wave,battle.selected_route,battle.switch_charges,battle.gold,battle.towers.size(),selected_kind,cell.x,cell.y,arena.zoom_index]
		if debug_key!=key:debug_key=key;print("SS_NATIVE_CROSSROADS_STATE ",key);request_report()
		var current_meter:="%s %d %d %d %s"%[battle.phase,battle.wave,battle.lives,battle.max_lives,SiegeSoloHud.evidence(solo_stats)]
		if current_meter!=meter_key:meter_key=current_meter;print("SS_NATIVE_CROSSROADS_HUD_VALUES ",meter_key)
		if not forecast.is_empty() and route_label.is_visible_in_tree():
			var text:="%d %d %d %d"%[forecast.wave,forecast.side,forecast.foes,forecast.bosses.size()]
			if route_label.get_meta("last_forecast","")!=text:route_label.set_meta("last_forecast",text);print("SS_NATIVE_CROSSROADS_FORECAST ",text)
## Current native start action after the preparation layout has changed.
## Coordinates from the preceding combat action row are never reusable.
func wave_touch_target()->Dictionary:
	if battle==null or battle.phase!="build" or not is_instance_valid(play_button) or not play_button.is_visible_in_tree() or play_button.disabled or not get_viewport_rect().grow(.1).encloses(play_button.get_global_rect()):return {}
	return {"wave":battle.wave,"side":battle.selected_route,"count":battle.towers.size(),"gold":battle.gold,"center":play_button.get_global_rect().get_center()}
func report_point(name:String,c:Control,local:Vector2=Vector2(-1,-1))->void:
	if not is_instance_valid(c) or not c.is_visible_in_tree():return
	var p:=c.get_screen_transform()*(c.size*.5 if local.x<0 else local)
	print("SS_NATIVE_TOUCH ",name," ",roundi(p.x)," ",roundi(p.y))
func request_report()->void:
	if not (OS.is_debug_build() and OS.has_feature("android")):return
	report_generation+=1;report_controls.call_deferred(report_generation)
func report_controls(generation:int)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if generation!=report_generation or battle==null or not is_instance_valid(arena):return
	report_point("CROSSROADS_SWITCH",switch_button);report_point("CROSSROADS_WAVE",play_button);report_point("CROSSROADS_BUILD",build_button);report_point("CROSSROADS_SPELL",spell_button);report_point("CROSSROADS_DIFFICULTY",difficulty_button);report_point("CROSSROADS_SPEED",speed_button)
	for kind in roster_buttons:
		if roster.get_global_rect().encloses(roster_buttons[kind].get_global_rect()):report_point("CROSSROADS_ROSTER_"+str(kind).to_upper(),roster_buttons[kind])
	var at:=battle.recommended_cell(selected_kind)
	var key:="%d %d %d %d %s"%[battle.wave,battle.selected_route,battle.towers.size(),battle.gold,selected_kind]
	var launch:=wave_touch_target()
	if not launch.is_empty():
		var p:=play_button.get_screen_transform()*(play_button.size*.5)
		print("SS_NATIVE_CROSSROADS_NEXT_TARGET ",launch.wave," ",launch.side," ",launch.count," ",launch.gold," ",roundi(p.x)," ",roundi(p.y))
	if battle.phase=="build" and not switch_button.disabled and switch_button.is_visible_in_tree() and get_viewport_rect().grow(.1).encloses(switch_button.get_global_rect()):
		var p:=switch_button.get_screen_transform()*(switch_button.size*.5)
		print("SS_NATIVE_CROSSROADS_SWITCH_TARGET ",battle.wave," ",battle.selected_route," ",battle.switch_charges," ",battle.towers.size()," ",battle.gold," ",roundi(p.x)," ",roundi(p.y))
	if at.x>=0 and arena.visible_cell(at):
		var p:=arena.get_screen_transform()*arena.point(Vector2(at))
		print("SS_NATIVE_CROSSROADS_SUGGEST ",key," ",at.x," ",at.y," ",roundi(p.x)," ",roundi(p.y))
	if not build_button.disabled and build_button.is_visible_in_tree() and get_viewport_rect().grow(.1).encloses(build_button.get_global_rect()):
		var p:=build_button.get_screen_transform()*(build_button.size*.5)
		print("SS_NATIVE_CROSSROADS_BUILD_TARGET ",key," ",cell.x," ",cell.y," ",roundi(p.x)," ",roundi(p.y))
func request_back()->void:
	if battle==null or battle.phase in ["won","lost"] or can_change_difficulty():back_requested.emit();return
	if is_instance_valid(leave_dialog):return
	var prior:=paused;paused=true;leave_dialog=ConfirmationDialog.new();leave_dialog.title="Leave Switchback Siege?";leave_dialog.dialog_text="The current run will be discarded.";add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():back_requested.emit())
	leave_dialog.canceled.connect(func():paused=prior;leave_dialog.queue_free();leave_dialog=null);leave_dialog.popup_centered()

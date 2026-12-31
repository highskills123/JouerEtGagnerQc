class_name SiegeMazeLobby
extends Control
## Distinct offline native Maze TD. Preview a real route before buying,
## then use the real battle simulation, not a local score animation.
signal back_requested
var catalog:Dictionary={}
var audio_bus:Node
var records:SiegeCustomRecords
var record_saved:bool=false
var battle:SiegeMazeBattle
var arena:SiegeMazeArena
var layout:VBoxContainer
var arena_title:Label
var gold_label:Label
var lives_label:Label
var wave_label:Label
var solo_stats:Dictionary={}
var reported_solo_meters:String=""
var reported_forecast:String=""
var route_label:Label
var message_label:Label
var roster:ScrollContainer
var roster_buttons:Dictionary={}
var build_button:Button
var upgrade_button:Button
var sell_button:Button
var wave_button:Button
var pause_button:Button
var speed_button:Button
var zoom_button:Button
var spell_button:Button
var difficulty_button:Button
var arena_button:Button
var heroic_mode:bool=false
var catacombs_mode:bool=false
var selected_kind:String="blade"
var cell:=Vector2i(-1,-1)
var paused:bool=false
var suspended:bool=false
var aim_spell:bool=false
var speed:float=1.0
var accumulator:float=0
var message:String="Tap a free tile to preview the real path. Confirm BUILD to spend gold."
var leave_dialog:ConfirmationDialog
var reported_plan:String=""
var reported_phase:String=""
var report_generation:int=0
func setup(data:Dictionary)->void:catalog=data
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	records=SiegeCustomRecords.new();start()
func _process(delta:float)->void:advance_simulation(delta)
func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(audio_bus):audio_bus.stop_all()
		suspended=true;accumulator=0.0
		if is_instance_valid(arena):arena.cancel_gesture()
	elif what==NOTIFICATION_APPLICATION_RESUMED:suspended=false;accumulator=0.0
func frame(bg:Color,edge:Color)->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=bg;s.border_color=edge;s.set_corner_radius_all(9);s.set_border_width_all(1)
	s.content_margin_left=8;s.content_margin_right=8;s.content_margin_top=4;s.content_margin_bottom=4
	return s
func label(caption:String,points:int=21)->Label:
	var l:=Label.new();l.text=caption;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color",Color("#f7e5c7"));l.add_theme_font_size_override("font_size",points);return l
func button(parent:Control,caption:String,callback:Callable,points:int=20,primary:bool=false)->Button:
	var b:=Button.new();b.text=caption;b.custom_minimum_size.y=50;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.add_theme_font_size_override("font_size",points)
	b.add_theme_stylebox_override("normal",frame(Color("#374b3d") if primary else Color("#222b29"),Color("#d3b67a") if primary else Color("#738e78")))
	b.add_theme_stylebox_override("pressed",frame(Color("#506a4b"),Color("#f2d999")))
	b.add_theme_stylebox_override("hover",frame(Color("#415547"),Color("#cbb979")))
	b.add_theme_stylebox_override("disabled",frame(Color("#1b2320"),Color("#424b42")))
	b.add_theme_color_override("font_color",Color("#fff0ce"));b.pressed.connect(callback);parent.add_child(b);return b
func hud(parent:Control,title:String)->Label:
	var key:=title.to_lower()
	var card:=SiegeSoloHud.card(parent,key,title);solo_stats[key]=card
	return card.label
func start()->void:
	if is_instance_valid(layout):remove_child(layout);layout.queue_free()
	battle=SiegeMazeBattle.new(catalog,heroic_mode,catacombs_mode)
	if is_instance_valid(audio_bus):battle.combat_sound.connect(audio_bus.play_event)
	record_saved=false;paused=false;suspended=false;speed=1.0;accumulator=0.0;aim_spell=false;cell=Vector2i(-1,-1);selected_kind="blade"
	message="Tap a free tile to preview the real path. Confirm BUILD to spend gold."
	reported_plan="";reported_phase="";report_generation+=1
	layout=VBoxContainer.new();layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layout.add_theme_constant_override("separation",8);add_child(layout)
	var title:=HBoxContainer.new();layout.add_child(title)
	button(title,"‹ BACK",request_back,18).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	arena_title=label(("MAZE TD • HEROIC CATACOMBS" if heroic_mode else "MAZE TD • VERDANT CATACOMBS") if catacombs_mode else ("MAZE TD • HEROIC LABYRINTH" if heroic_mode else "MAZE TD • LABYRINTH BASTION"),24);arena_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;title.add_child(arena_title)
	solo_stats.clear();reported_solo_meters="";reported_forecast=""
	var top:=HBoxContainer.new();layout.add_child(top);gold_label=hud(top,"GOLD");lives_label=hud(top,"SHRINE");wave_label=hud(top,"WAVE")
	route_label=label("",20);route_label.custom_minimum_size.y=48;layout.add_child(route_label)
	var nav:=HBoxContainer.new();layout.add_child(nav)
	zoom_button=button(nav,"ZOOM +",func():arena.set_zoom((arena.zoom_index+1)%3);refresh(),17)
	speed_button=button(nav,"1× SPEED",func():speed=2.0 if speed==1.0 else 1.0;refresh(),17);SiegeSoloHud.action(speed_button,"speed",18)
	pause_button=button(nav,"PAUSE",func():paused=not paused;accumulator=0.0;refresh(),17);SiegeSoloHud.action(pause_button,"pause",18)
	difficulty_button=button(nav,"STORY" if heroic_mode else "HEROIC",toggle_difficulty,17,true)
	arena_button=button(nav,"BASTION" if catacombs_mode else "CATACOMBS",toggle_arena,16,true)
	arena=SiegeMazeArena.new();arena.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(arena);arena.setup_battle(battle);arena.cell_pressed.connect(select_cell);arena.camera_changed.connect(func():
		if is_instance_valid(zoom_button) and is_instance_valid(arena):zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index])
	var row:=HBoxContainer.new();layout.add_child(row)
	button(row,"‹",func():SiegeGuardianRosterPaging.page(roster,-1),23).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	roster=ScrollContainer.new();roster.size_flags_horizontal=Control.SIZE_EXPAND_FILL;roster.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;roster.custom_minimum_size.y=78;row.add_child(roster)
	var cards:=HBoxContainer.new();roster.add_child(cards);roster_buttons.clear()
	for kind in SiegeRankedDuel.KIT:
		var card:=button(cards,"%s\n%d G"%[catalog.towers[kind].name,int(catalog.towers[kind].cost)],func():selected_kind=kind;refresh(),17)
		card.toggle_mode=true;card.custom_minimum_size=Vector2(170,70);card.icon=arena.actors.guardian_texture({"kind":kind,"pose":-1});card.expand_icon=true;card.add_theme_constant_override("icon_max_width",48)
		roster_buttons[kind]=card
	button(row,"›",func():SiegeGuardianRosterPaging.page(roster,1),23).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var action:=HBoxContainer.new();layout.add_child(action)
	build_button=button(action,"BUILD",buy,20,true);SiegeSoloHud.action(build_button,"build",22,true)
	upgrade_button=button(action,"UPGRADE",upgrade,18);sell_button=button(action,"SELL",sell,18);SiegeSoloHud.action(sell_button,"sell")
	SiegeGuardianTierFX.configure_upgrade_button(upgrade_button)
	wave_button=button(action,"START WAVE",next_wave,20,true);SiegeSoloHud.action(wave_button,"wave",22,true)
	spell_button=button(action,"SPELL",func():aim_spell=not aim_spell;message="Tap enemies to cast the shrine defender's real spell." if aim_spell else "Spell cancelled.";refresh(),17);SiegeSoloHud.action(spell_button,"spell")
	message_label=label(message,18);message_label.custom_minimum_size.y=55;layout.add_child(message_label)
	refresh()
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_MAZE_START ",arena.extent.x," ",arena.extent.y)
		print("SS_NATIVE_MAZE_DIFFICULTY ","heroic" if heroic_mode else "story"," ",int(battle.map.waves)," ",battle.maze_blocks.size()," ",battle.lives)
		if arena.terrain.art:print("SS_NATIVE_MAZE_ART ",arena.terrain.art.resource_path," ",arena.terrain.art.get_width()," ",arena.terrain.art.get_height())
		if catacombs_mode:print("SS_NATIVE_MAZE_CATACOMBS ",battle.maze_gate.x," ",battle.maze_gate.y," ",battle.maze_shrine.x," ",battle.maze_shrine.y," ",battle.path.size())
func can_change_difficulty()->bool:
	return battle!=null and (battle.phase in ["won","lost"] or (battle.phase=="build" and battle.wave==0 and battle.route_revision==0 and battle.towers.is_empty()))
func toggle_difficulty()->void:
	if not can_change_difficulty():return
	heroic_mode=not heroic_mode;start()
func toggle_arena()->void:
	if not can_change_difficulty():return
	catacombs_mode=not catacombs_mode;start()
func select_cell(at:Vector2i)->void:
	cell=at
	if aim_spell:
		if battle.cast(at):aim_spell=false;message="Spell cast."
		else:message="Spell is unavailable here."
		arena.refresh_battle();refresh();return
	if battle.phase=="build":
		arena.preview(at)
		if not battle.tower_at(at).is_empty():message="Selected guardian. Upgrade or sell."
		elif at in [battle.maze_gate,battle.maze_shrine] or battle.maze_blocks.has(at):message="A fixed gate, shrine or pillar cannot be built on."
		elif arena.proposed.is_empty():message="Blocked! This purchase would close every route."
		else:message="Preview: %d → %d cells. Confirm to build."%[battle.path.size(),arena.proposed.size()]
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_MAZE_PREVIEW ",battle.path.size()," ",arena.proposed.size()," ",cell.x," ",cell.y)
	else:
		arena.proposed.clear();arena.queue_redraw();message="Maze layout is locked while enemies move. Upgrades remain available."
	refresh()
func buy()->void:
	if arena.apply_purchase(selected_kind):
		message="Guardian built. New route: %d cells."%battle.path.size()
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_MAZE_BUILT ",selected_kind," ",cell.x," ",cell.y," ",battle.towers.size()," ",battle.gold," ",battle.path.size())
	else:message="Purchase refused: path, gold or capacity."
	refresh()
func upgrade()->void:
	if battle.upgrade(cell):message="Guardian upgraded.";arena.refresh_battle()
	refresh()
func sell()->void:
	if battle.sell(cell):message="Guardian sold; route reopened.";arena.preview(cell);arena.refresh_battle()
	refresh()
func next_wave()->void:
	if battle.phase in ["won","lost"]:start();return
	if battle.begin_wave():arena.proposed.clear();aim_spell=false;paused=false;accumulator=0.0;message="Wave %d. Defend the maze!"%battle.wave;arena.refresh_battle()
	refresh()
func advance_simulation(delta:float)->void:
	if battle==null or paused or suspended or battle.phase!="wave":return
	accumulator+=clampf(delta,0.0,.25)*speed
	var steps:=0
	while accumulator>=1.0/30.0 and steps<16 and battle.phase=="wave":
		accumulator-=1.0/30.0;steps+=1;battle.step(1.0/30.0)
	if steps==0:return
	arena.refresh_battle()
	if battle.phase=="won":message="VICTORY • %d/%d shrine • longest route %d cells."%[battle.lives,battle.max_lives,battle.longest_route]
	elif battle.phase=="lost":message="DEFEAT • Rebuild a longer maze and try again."
	elif battle.phase=="build":message="Wave cleared. Preview new turns and upgrades before the next wave."
	if battle.phase in ["won","lost"] and not battle.custom_recorded:
		record_saved=records.record_solo(battle)
		if record_saved:message+=" • Personal record saved."
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_MAZE_RESULT ",battle.phase," ",battle.lives," ",battle.kills," ",battle.longest_route," ",record_saved)
	refresh()
func refresh()->void:
	if battle==null or not is_instance_valid(gold_label):return
	gold_label.text="GOLD\n%d"%battle.gold;lives_label.text="SHRINE\n%d/%d"%[battle.lives,battle.max_lives];wave_label.text="WAVE\n%d/%d"%[battle.wave,int(battle.map.waves)]
	SiegeSoloHud.meters(solo_stats,battle)
	if OS.is_debug_build() and OS.has_feature("android") and gold_label.is_visible_in_tree():
		var cleared:=clampi(battle.wave-(1 if battle.phase in ["wave","lost"] else 0),0,int(battle.map.waves))
		var stats_key:="%d %d %d %d"%[battle.lives,battle.max_lives,cleared,int(battle.map.waves)]
		if reported_solo_meters!=stats_key:reported_solo_meters=stats_key;print("SS_NATIVE_MAZE_HUD_METERS ",stats_key)
	route_label.text="REAL PATH %d CELLS • BEST %d"%[battle.path.size(),battle.longest_route]
	arena.set_preview_kind(selected_kind)
	var delta:=arena.route_delta()
	if not delta.is_empty():
		var change:=("+" if int(delta.delta)>=0 else "")+str(int(delta.delta))
		route_label.text+=" • PREVIEW %d (%s)"%[int(delta.new_cells),change]
	var forecast:=battle.next_wave_forecast()
	if not forecast.is_empty() and delta.is_empty():
		var boss_text:="" if forecast.bosses.is_empty() else (" • "+str(forecast.bosses[0]).to_upper() if forecast.bosses.size()==1 else " • %d BOSSES"%forecast.bosses.size())
		route_label.text+="\nNEXT %d • %d FOES%s"%[forecast.wave,forecast.total,boss_text]
		route_label.tooltip_text="Actual next wave: %d enemies%s"%[forecast.total,(" • "+", ".join(forecast.bosses)) if not forecast.bosses.is_empty() else ""]
		if OS.is_debug_build() and OS.has_feature("android") and route_label.is_visible_in_tree():
			var forecast_key:="%d %d %d"%[forecast.wave,forecast.total,forecast.bosses.size()]
			if reported_forecast!=forecast_key:reported_forecast=forecast_key;print("SS_NATIVE_MAZE_FORECAST ",forecast_key)
	else:route_label.tooltip_text=""
	var forecast_color:=Color("#ffd18a") if not forecast.is_empty() and delta.is_empty() and not forecast.bosses.is_empty() else Color("#f7e5c7")
	if route_label.get_theme_color("font_color")!=forecast_color:route_label.add_theme_color_override("font_color",forecast_color)
	var t:=battle.tower_at(cell);var owned:=not t.is_empty();var build_phase:=battle.phase=="build"
	var purchase:=arena.purchase_state(selected_kind)
	build_button.visible=not owned and build_phase;build_button.disabled=purchase!="ready"
	build_button.text="BUILD %d G"%int(catalog.towers[selected_kind].cost)
	upgrade_button.visible=owned and battle.phase in ["build","wave"];var cost:=battle.upgrade_price(cell)
	upgrade_button.disabled=cost<0 or battle.gold<cost;upgrade_button.text="MAX TIER" if cost<0 else "UP %d G"%cost
	SiegeGuardianTierFX.update_upgrade_icon(upgrade_button,t.get("level"),cost,owned and battle.phase in ["build","wave"])
	sell_button.visible=owned and build_phase;sell_button.text="SELL +%d G"%battle.sell_value(cell)
	wave_button.disabled=battle.phase=="wave";wave_button.text="FIGHTING" if battle.phase=="wave" else ("PLAY AGAIN" if battle.phase in ["won","lost"] else "START WAVE")
	spell_button.visible=battle.phase=="wave";spell_button.disabled=battle.skill_cd>0;spell_button.text="CANCEL SPELL" if aim_spell else ("SPELL %ds"%ceili(battle.skill_cd) if battle.skill_cd>0 else "SPELL")
	pause_button.disabled=battle.phase!="wave";pause_button.text="RESUME" if paused else "PAUSE"
	var pause_icon:Texture2D=SiegeSoloHud.ACTIONS.wave if paused else SiegeSoloHud.ACTIONS.pause
	if pause_button.icon!=pause_icon:pause_button.icon=pause_icon
	difficulty_button.visible=can_change_difficulty();difficulty_button.disabled=not can_change_difficulty()
	arena_button.visible=can_change_difficulty();arena_button.disabled=not can_change_difficulty()
	speed_button.text="%d× SPEED"%int(speed);zoom_button.text="OVERVIEW" if arena.zoom_index==2 else "ZOOM +"
	for kind in roster_buttons:roster_buttons[kind].set_pressed_no_signal(kind==selected_kind)
	message_label.text=message
	# Preserve the actual path preview and coverage even when the purchase
	# is unavailable, rather than inviting a click the model would refuse.
	if purchase=="capacity":message_label.text="Guardian limit %d/%d • Sell one to build."%[battle.towers.size(),battle.guardian_capacity]
	elif purchase=="gold":message_label.text="Need %d more G to build this guardian."%[int(catalog.towers[selected_kind].cost)-battle.gold]
	var coverage:=arena.route_coverage()
	if not delta.is_empty() and not coverage.is_empty():
		message_label.text+="\nTEAL +%d / RED −%d edges • %d cells in range"%[delta.added.size(),delta.removed.size(),coverage.covered.size()]
	if OS.is_debug_build() and OS.has_feature("android"):
		var phase_key:="%s %d"%[battle.phase,battle.wave]
		if reported_phase!=phase_key:reported_phase=phase_key;print("SS_NATIVE_MAZE_PHASE ",phase_key," ",battle.gold)
		var key:="%s:%d:%d:%s:%d:%d:%d"%[battle.phase,battle.wave,battle.route_revision,selected_kind,cell.x,cell.y,arena.zoom_index]
		if key!=reported_plan:
			reported_plan=key;report_generation+=1;report_controls.call_deferred(report_generation)
func report_point(name:String,control:Control,local:Vector2=Vector2(-1,-1))->void:
	if not is_instance_valid(control) or not control.is_visible_in_tree():return
	var point:Vector2=control.get_screen_transform()*(control.size*.5 if local.x<0 else local)
	print("SS_NATIVE_TOUCH ",name," ",roundi(point.x)," ",roundi(point.y))
# Only an actual laid-out, enabled purchase button for this exact
# candidate can be reported. No stale generic touch coordinates.
func build_touch_target()->Dictionary:
	if battle==null or battle.phase!="build" or not is_instance_valid(build_button) or not is_instance_valid(arena) or not build_button.is_visible_in_tree() or build_button.disabled or not arena.build_hint(cell) or not get_viewport_rect().grow(.1).encloses(build_button.get_global_rect()):return {}
	return {"revision":battle.route_revision,"count":battle.towers.size(),"gold":battle.gold,"kind":selected_kind,"cell":cell,"center":build_button.get_global_rect().get_center()}
func report_controls(generation:int)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if generation!=report_generation or not is_instance_valid(arena):return
	if build_button.is_visible_in_tree() and wave_button.is_visible_in_tree() and build_button.icon==SiegeSoloHud.ACTIONS.build and wave_button.icon==SiegeSoloHud.ACTIONS.wave:
		print("SS_NATIVE_MAZE_ACTION_ART ",build_button.icon.resource_path," ",wave_button.icon.resource_path)
	if spell_button.is_visible_in_tree() and spell_button.icon==SiegeSoloHud.ACTIONS.spell:
		print("SS_NATIVE_MAZE_SPELL_ART ",spell_button.icon.resource_path)
	if solo_stats.size()==3 and solo_stats.values().all(func(card):return card.icon.is_visible_in_tree() and card.icon.size.x>=24):
		print("SS_NATIVE_MAZE_HUD_ART ",solo_stats.gold.icon.texture.resource_path," ",solo_stats.shrine.icon.texture.resource_path," ",solo_stats.wave.icon.texture.resource_path)
	report_point("MAZE_WAVE",wave_button);report_point("MAZE_BUILD",build_button);report_point("MAZE_SPEED",speed_button);report_point("MAZE_PAUSE",pause_button);report_point("MAZE_DIFFICULTY",difficulty_button);report_point("MAZE_ARENA",arena_button)
	if catacombs_mode and arena.size.y>0 and arena.board_rect.size.y>0:
		print("SS_NATIVE_MAZE_CATACOMBS_VIEW ",arena.extent.x," ",arena.extent.y," ",roundi(arena.board_rect.size.y/arena.size.y*100)," ",battle.path.size()," ",battle.maze_blocks.size())
	for kind in ["blade","spirit"]:
		if roster_buttons.has(kind) and roster.get_global_rect().has_point(roster_buttons[kind].get_global_rect().get_center()):report_point("MAZE_ROSTER_"+kind.to_upper(),roster_buttons[kind])
	if battle.phase!="build":return
	var target:=build_touch_target()
	if not target.is_empty():
		var p:=build_button.get_screen_transform()*(build_button.size*.5)
		print("SS_NATIVE_MAZE_BUILD_TARGET ",target.revision," ",target.count," ",target.gold," ",target.kind," ",target.cell.x," ",target.cell.y," ",roundi(p.x)," ",roundi(p.y))
	# Exact legal source-proven placement heuristic; this reports only
	# the actual visible natural touch coordinate, never places for CI.
	var best:=Vector2i(-1,-1);var best_score:float=-1
	for x in range(battle.board_extent().x):
		for y in range(battle.board_extent().y):
			var pad:=Vector2i(x,y);var route:=battle.candidate_route(pad)
			if route.is_empty():continue
			var score:=float(route.size()-battle.path.size())*2.0
			for at in route:
				if Vector2(pad).distance_to(at)<=float(catalog.towers[selected_kind].range):score+=1.0
			if score>best_score:best_score=score;best=pad
	if best.x>=0 and arena.visible_cell(best):
		print("SS_NATIVE_MAZE_SUGGEST ",selected_kind," ",battle.towers.size()," ",best.x," ",best.y)
		report_point("MAZE_BEST",arena,arena.point(Vector2(best)))
func request_back()->void:
	if battle.phase in ["won","lost"] or battle.wave==0:back_requested.emit();return
	if is_instance_valid(leave_dialog):return
	var previous:=paused;paused=true;accumulator=0.0
	leave_dialog=ConfirmationDialog.new();leave_dialog.title="Leave Verdant Catacombs?" if catacombs_mode else "Leave Labyrinth Bastion?";leave_dialog.dialog_text="This standalone maze run will end. Your campaign is unaffected.";add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():back_requested.emit())
	leave_dialog.canceled.connect(func():paused=previous;leave_dialog.queue_free();leave_dialog=null;refresh())
	leave_dialog.popup_centered()

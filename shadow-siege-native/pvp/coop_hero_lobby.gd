class_name SiegeCoopHeroLobby
extends Control
signal back_requested
signal private_requested(hero:String)
var catalog:Dictionary={}
var chosen:String="akira"
var party_size:int=2
var heroic:bool=false
var practice:SiegeCoopHeroPractice
var record_saved:bool=false
var records:SiegeCustomRecords
var arena:SiegeCoopHeroArena
var layout:VBoxContainer
var hero_buttons:Dictionary={}
var size_buttons:Dictionary={}
var hard_buttons:Dictionary={}
var gear_buttons:Dictionary={}
var portrait:TextureRect
var hero_title:Label
var start_button:Button
var play_button:Button
var private_button:Button
var last_debug_tick:int=-99
var last_debug_phase:String=""
var last_debug_own:String=""
var spell_button:Button
var pause_button:Button
var speed_button:Button
var zoom_button:Button
var solo_stats:Dictionary={}
var reported_meters:String=""
var teammates:HBoxContainer
var message_label:Label
var leave_dialog:ConfirmationDialog
var paused:bool=false
var suspended:bool=false
var aiming:bool=false
var speed:float=1.0
var accumulator:float=0.0
var message:String=""
func setup(data:Dictionary,hero:String="akira")->void:catalog=data;chosen=hero
func _ready()->void:size_flags_vertical=Control.SIZE_EXPAND_FILL;records=SiegeCustomRecords.new();show_selection()
func _process(delta:float)->void:advance(delta)
func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_PAUSED:suspended=true;accumulator=0.0
	elif what==NOTIFICATION_APPLICATION_RESUMED:suspended=false;accumulator=0.0
	if suspended and is_instance_valid(arena):arena.cancel_gesture()
func box(bg:Color,edge:Color)->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=bg;s.border_color=edge;s.set_border_width_all(1);s.set_corner_radius_all(10)
	s.content_margin_left=8;s.content_margin_right=8;s.content_margin_top=5;s.content_margin_bottom=5;return s
func label(caption:String,points:int=20)->Label:
	var l:=Label.new();l.text=caption;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color",Color("#efe6d5"));l.add_theme_font_size_override("font_size",points);return l
func button(parent:Control,caption:String,callback:Callable,points:int=19,primary:bool=false)->Button:
	var b:=Button.new();b.text=caption;b.custom_minimum_size.y=50;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.add_theme_font_size_override("font_size",points)
	b.add_theme_stylebox_override("normal",box(Color("#38304d") if primary else Color("#213149"),Color("#dec38a") if primary else Color("#788eaa")))
	b.add_theme_stylebox_override("pressed",box(Color("#4f466a"),Color("#e8d6aa")));b.add_theme_stylebox_override("hover",box(Color("#34465a"),Color("#c6dfeb")))
	b.add_theme_stylebox_override("disabled",box(Color("#182234"),Color("#465571")));b.add_theme_color_override("font_color",Color("#fff0d6"))
	b.pressed.connect(callback);parent.add_child(b);return b
func clear_layout()->void:
	if is_instance_valid(layout):remove_child(layout);layout.queue_free()
	layout=VBoxContainer.new();layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layout.add_theme_constant_override("separation",7);add_child(layout)
func header(caption:String)->void:
	var top:=HBoxContainer.new();layout.add_child(top)
	var back:=button(top,"‹ BACK",request_back,17);back.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var title:=label(caption,24);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;top.add_child(title)
func show_selection()->void:
	practice=null;clear_layout();header("CO-OP HERO DEFENSE")
	portrait=TextureRect.new();portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;portrait.custom_minimum_size.y=195;portrait.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(portrait)
	hero_title=label("",23);layout.add_child(hero_title)
	hero_buttons.clear();var row:=HBoxContainer.new();layout.add_child(row);var i:=0
	for id in ["akira","yuki","ren","sora","hana","aiko","mira"]:
		if i==4:row=HBoxContainer.new();layout.add_child(row)
		var c:=button(row,str(catalog.heroes[id].name),func():chosen=id;refresh_selection(),17);c.toggle_mode=true;c.custom_minimum_size.y=88
		c.icon=load("res://assets/"+str(SiegeSharedActors.HERO_IDLE[id])+".webp");c.expand_icon=true;c.add_theme_constant_override("icon_max_width",68);hero_buttons[id]=c;i+=1
	row=HBoxContainer.new();layout.add_child(row);size_buttons.clear()
	for n in [2,4]:
		var c:=button(row,"%d HEROES • %d AI"%[n,n-1],func():party_size=n;refresh_selection(),21);c.toggle_mode=true;size_buttons[n]=c
	row=HBoxContainer.new();layout.add_child(row);hard_buttons.clear()
	for hard in [false,true]:
		var c:=button(row,"HEROIC" if hard else "STORY",func():heroic=hard;refresh_selection(),20);c.toggle_mode=true;hard_buttons[hard]=c
	play_button=button(layout,"PLAY OFFLINE CO-OP",start_battle,24,true);play_button.custom_minimum_size.y=66
	private_button=button(layout,"PRIVATE LOCAL CO-OP TEST",func():private_requested.emit(chosen),19)
	layout.add_child(label("You control one hero. AI allies fight on the same road and protect the same shrine. Offline, no ranking points.",19))
	refresh_selection()
func refresh_selection()->void:
	portrait.texture=load("res://assets/"+str(SiegeSharedActors.HERO_IDLE[chosen])+".webp")
	hero_title.text="%s • %s"%[catalog.heroes[chosen].name,catalog.heroes[chosen].skill]
	for id in hero_buttons:hero_buttons[id].set_pressed_no_signal(id==chosen)
	for n in size_buttons:size_buttons[n].set_pressed_no_signal(n==party_size)
	for hard in hard_buttons:hard_buttons[hard].set_pressed_no_signal(hard==heroic)
	if debug_android():report_selection.call_deferred()
func create_battle_hud()->void:
	solo_stats.clear();reported_meters=""
	var resources:=HBoxContainer.new();layout.add_child(resources)
	for key in ["gold","shrine","wave","level"]:solo_stats[key]=SiegeSoloHud.card(resources,key,key.to_upper(),true)
func refresh_battle_hud(f:Dictionary)->void:
	var own:Dictionary=f.own
	solo_stats.gold.label.text="GOLD %d"%int(own.gold)
	solo_stats.shrine.label.text="SHRINE %d/%d"%[int(f.lives),int(f.max_lives)]
	solo_stats.wave.label.text="WAVE %d/5"%int(f.wave)
	SiegeSoloHud.meters_values(solo_stats,int(f.lives),int(f.max_lives),int(f.wave),5,str(f.phase))
	var has_team_xp:bool=f.has_all(["team_xp","xp_per_level"]) and int(f.xp_per_level)>0
	solo_stats.level.meter.visible=has_team_xp
	if has_team_xp:
		SiegeSoloHud.experience(solo_stats.level,int(f.team_xp),int(f.xp_per_level),int(own.level))
		solo_stats.level.label.text="TEAM LV %d"%int(own.level)
		solo_stats.level.label.tooltip_text="Shared team experience • "+solo_stats.level.label.tooltip_text
	else:
		solo_stats.level.label.text="TEAM LV %d"%int(own.level)
		solo_stats.level.label.tooltip_text="Team level. XP progress requires the current local server."
	if debug_android() and has_team_xp:
		var key:="%d %d %d %d %d"%[int(f.lives),int(f.max_lives),int(f.wave),int(own.level),int(f.team_xp)]
		var phase_key:=str(f.phase)+":"+key
		if phase_key!=reported_meters:reported_meters=phase_key;print("SS_NATIVE_COOP_HUD_METERS ",key);print("SS_NATIVE_COOP_HUD_VALUES ",f.phase," ",key," ",SiegeSoloHud.evidence(solo_stats))
func start_battle()->void:
	practice=SiegeCoopHeroPractice.new(catalog,chosen,party_size,heroic);record_saved=false;last_debug_tick=-99;last_debug_phase="";last_debug_own="";paused=false;suspended=false;aiming=false;speed=1.0;accumulator=0.0
	message="Equip your hero. AI allies buy their own gear when you start the wave."
	clear_layout();header("ECHO GATE • %d HEROES"%party_size)
	create_battle_hud()
	teammates=HBoxContainer.new();layout.add_child(teammates)
	for i in range(party_size):
		var c:=PanelContainer.new();c.size_flags_horizontal=Control.SIZE_EXPAND_FILL;c.add_theme_stylebox_override("panel",box(Color("#202c41"),SiegeSharedTerrain.COLORS[i]));teammates.add_child(c)
		var id:String=practice.match_game.game.seat_state(i).id;var row:=VBoxContainer.new();c.add_child(row)
		var art:=TextureRect.new();art.texture=load("res://assets/"+str(SiegeSharedActors.HERO_IDLE[id])+".webp");art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;art.custom_minimum_size.y=65;row.add_child(art)
		row.add_child(label(("YOU" if i==0 else "AI %d"%i)+" • "+str(catalog.heroes[id].name),15))
	var nav:=HBoxContainer.new();layout.add_child(nav)
	zoom_button=button(nav,"ZOOM +",func():arena.set_zoom((arena.zoom_index+1)%3);refresh(),17)
	button(nav,"FOCUS",func():var p:Vector2=practice.match_game.game.hero_cell;arena.set_zoom(maxi(1,arena.zoom_index),p),17)
	speed_button=button(nav,"1× SPEED",func():speed=2.0 if speed==1.0 else 1.0;refresh(),17);SiegeSoloHud.action(speed_button,"speed",18)
	pause_button=button(nav,"PAUSE",func():paused=not paused;accumulator=0;refresh(),17);SiegeSoloHud.action(pause_button,"pause",18)
	arena=SiegeCoopHeroArena.new();arena.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(arena);arena.setup_echo();arena.cell_pressed.connect(select_cell);arena.camera_changed.connect(func():
		if is_instance_valid(zoom_button) and is_instance_valid(arena):zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index])
	layout.add_child(label("YOUR RUN EQUIPMENT • PREPARATION ONLY",17))
	var gear:=HBoxContainer.new();layout.add_child(gear);gear_buttons.clear()
	for kind in ["edge","focus","stride"]:
		var c:=button(gear,kind.to_upper(),func():purchase(kind),19);c.custom_minimum_size.y=70;gear_buttons[kind]=c
	var actions:=HBoxContainer.new();layout.add_child(actions)
	start_button=button(actions,"START WAVE",next_wave,22,true);SiegeSoloHud.action(start_button,"wave",22,true)
	spell_button=button(actions,str(catalog.heroes[chosen].skill).to_upper(),func():aiming=not aiming;message="Tap the real enemy group." if aiming else "Aim cancelled.";refresh(),18,true);SiegeSoloHud.action(spell_button,"spell",22,true)
	message_label=label(message,18);layout.add_child(message_label);refresh()
func purchase(kind:String)->void:
	if practice.human("equip",{"kind":kind}):message=kind.capitalize()+" upgraded."
	else:message="Need preparation and enough gold."
	refresh()
func select_cell(cell:Vector2i)->void:
	if practice==null or paused or suspended:return
	if aiming:
		if practice.human("cast",{"x":cell.x,"y":cell.y}):aiming=false;message="Your spell hit."
		else:message="No target or spell not ready."
	elif practice.human("move",{"x":cell.x,"y":cell.y}):message="Moved on the shared road."
	else:message="Tap the actual road when movement is ready."
	refresh()
func next_wave()->void:
	if practice.match_game.finished:show_selection();return
	if practice.human("ready"):aiming=false;message="Fight together to protect Echo Gate."
	refresh()
func advance(delta:float)->void:
	if practice==null or paused or suspended or practice.match_game.finished or practice.match_game.game.phase!="wave":return
	accumulator+=clampf(delta,0,.25)*speed;var steps:=0
	while accumulator>=1.0/30.0 and steps<16 and practice.match_game.game.phase=="wave" and not practice.match_game.finished:
		accumulator-=1.0/30.0;steps+=1;practice.step()
	if steps==0:return
	var b:=practice.match_game.game
	if practice.match_game.finished:
		message=("VICTORY" if practice.match_game.result.won else "DEFEAT")+" • %d/%d shrine • %d genuine kills."%[b.lives,b.max_lives,b.kills]
		record_saved=records.record_coop(practice)
		if record_saved:message+=" • Personal best saved."
		if debug_android():print("SS_NATIVE_COOP_RESULT offline ",JSON.stringify(practice.match_game.result)," ",record_saved)
	elif b.phase=="build":message="Wave cleared. Spend your earned gold before the next wave."
	refresh()
func refresh()->void:
	if practice==null or not is_instance_valid(arena):return
	var f:=practice.frame();var own:Dictionary=f.own
	arena.apply_coop(f)
	refresh_battle_hud(f)
	for kind in gear_buttons:
		var tier:int=own.gear[kind];var price:int=int(SiegeHeroDefenseBattle.BASE_COSTS[kind])*(tier+1)
		gear_buttons[kind].text="%s %d\n%s"%[kind.to_upper(),tier,"MAX" if tier>=3 else "%d G"%price]
		gear_buttons[kind].disabled=f.phase!="build" or tier>=3 or own.gold<price
	start_button.disabled=f.phase=="wave";start_button.text="NEW RUN" if practice.match_game.finished else ("FIGHTING" if f.phase=="wave" else "START WAVE")
	spell_button.disabled=f.phase!="wave" or paused or float(own.skill_cd)>0
	spell_button.text="CANCEL AIM" if aiming else (str(catalog.heroes[chosen].skill).to_upper()+(" • %ds"%ceili(float(own.skill_cd)) if own.skill_cd>0 else ""))
	pause_button.disabled=f.phase!="wave";pause_button.text="RESUME" if paused else "PAUSE";speed_button.text="%d× SPEED"%int(speed);zoom_button.text="OVERVIEW" if arena.zoom_index==2 else "ZOOM +"
	message_label.text=message
	if debug_android():report_frame(f)
func request_back()->void:
	if practice==null or practice.match_game.finished:back_requested.emit();return
	if is_instance_valid(leave_dialog):return
	var prior:=paused;paused=true;leave_dialog=ConfirmationDialog.new();leave_dialog.title="Leave co-op rehearsal?";leave_dialog.dialog_text="This offline run will be discarded.";add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():back_requested.emit())
	leave_dialog.canceled.connect(func():paused=prior;leave_dialog.queue_free();leave_dialog=null)
	leave_dialog.popup_centered()

func debug_android()->bool:return OS.is_debug_build() and OS.has_feature("android")
func report_point(target:String,c:Control,local:Vector2=Vector2(-1,-1))->void:
	if not is_instance_valid(c) or not c.is_visible_in_tree():return
	var p:=c.get_screen_transform()*(c.size*.5 if local.x<0 else local)
	print("SS_NATIVE_TOUCH ",target," ",roundi(p.x)," ",roundi(p.y))
func report_selection()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if practice!=null:return
	for id in hero_buttons:report_point("COOP_PICK_"+str(id).to_upper(),hero_buttons[id])
	for n in size_buttons:report_point("COOP_SIZE_%d"%n,size_buttons[n])
	for hard in hard_buttons:report_point("COOP_HEROIC" if hard else "COOP_STORY",hard_buttons[hard])
	report_point("COOP_PLAY",play_button);report_point("COOP_PRIVATE",private_button)
func report_controls()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(arena):return
	report_point("COOP_WAVE",start_button);report_point("COOP_SPELL",spell_button);report_point("COOP_PAUSE",pause_button)
	for kind in gear_buttons:
		if is_instance_valid(gear_buttons[kind]) and not gear_buttons[kind].disabled:report_point("COOP_GEAR_"+str(kind).to_upper(),gear_buttons[kind])
func report_frame(f:Dictionary)->void:
	var own:Dictionary=f.own
	var key:="%s %d"%[f.phase,int(f.wave)]
	if key!=last_debug_phase:
		last_debug_phase=key;print("SS_NATIVE_COOP_PHASE ",key," ",f.heroes.size()," ",own.id)
		report_controls.call_deferred()
	var own_key:="%s:%s:%s:%d:%s"%[key,str(own.gear),str(own.cell),int(own.casts),str(own.gold)]
	if own_key!=last_debug_own:
		last_debug_own=own_key;print("SS_NATIVE_COOP_OWN ",int(own.gold)," ",int(own.gear.edge)," ",int(own.gear.focus)," ",int(own.casts)," ",int(own.cell[0])," ",int(own.cell[1]))
		report_controls.call_deferred()
	if f.phase!="wave" or paused or int(f.tick)-last_debug_tick<8 or f.enemies.is_empty():return
	last_debug_tick=int(f.tick)
	var target:Dictionary=f.enemies[0]
	for e in f.enemies:
		if float(e.progress)>float(target.progress):target=e
	var p:=Vector2i(Vector2(float(target.at[0]),float(target.at[1])).round())
	if own.move_cd<=0 and Vector2i(int(own.cell[0]),int(own.cell[1]))!=p and arena.road.has(p) and arena.visible_cell(p):report_point("COOP_MOVE_TARGET",arena,arena.point(Vector2(p)))
	if own.skill_cd<=0 and (f.enemies.size()>=2 or f.wave>=4) and arena.visible_cell(p):report_point("COOP_CAST_TARGET",arena,arena.point(Vector2(p)))

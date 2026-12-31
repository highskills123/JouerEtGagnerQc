class_name SiegeHeroDefenseLobby
extends Control
## Standalone native hero-focused custom mode. Temporary gear and XP
## apply only to this real run, never to campaign or cosmetic statistics.
signal back_requested
signal coop_requested(hero:String)
var catalog:Dictionary={}
var audio_bus:Node
var records:SiegeCustomRecords
var record_saved:bool=false
var battle:SiegeHeroDefenseBattle
var arena:SiegeHeroDefenseArena
var layout:VBoxContainer
var hero_buttons:Dictionary={}
var story_button:Button
var heroic_button:Button
var play_button:Button
var coop_button:Button
var hero_detail:Label
var hero_portrait:TextureRect
var selected_hero:String="akira"
var heroic:bool=false
var gear_buttons:Dictionary={}
var gold_label:Label
var shrine_label:Label
var wave_label:Label
var level_label:Label
var solo_stats:Dictionary={}
var reported_meters:String=""
var gear_preview_key:String=""
var stats_label:Label
var message_label:Label
var start_button:Button
var spell_button:Button
var speed_button:Button
var pause_button:Button
var zoom_button:Button
var focus_button:Button
var in_battle:bool=false
var paused:bool=false
var suspended:bool=false
var aim_spell:bool=false
var speed:float=1.0
var accumulator:float=0.0
var message:String=""
var leave_dialog:ConfirmationDialog
var reported_phase:String=""
var reported_gear:String=""
var last_target_report:float=-999.0
func setup(data:Dictionary)->void:catalog=data
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL;records=SiegeCustomRecords.new();show_selection()
func _process(delta:float)->void:advance_simulation(delta)
func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(audio_bus):audio_bus.stop_all()
		suspended=true;accumulator=0
		if is_instance_valid(arena):arena.cancel_gesture()
	elif what==NOTIFICATION_APPLICATION_RESUMED:suspended=false;accumulator=0
func box(bg:Color,edge:Color)->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=bg;s.border_color=edge;s.set_border_width_all(1);s.set_corner_radius_all(10)
	s.content_margin_left=8;s.content_margin_right=8;s.content_margin_top=5;s.content_margin_bottom=5
	return s
func label(caption:String,points:int=22)->Label:
	var l:=Label.new();l.text=caption;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color",Color("#ede7d9"));l.add_theme_font_size_override("font_size",points);return l
func button(parent:Control,caption:String,callback:Callable,points:int=20,primary:bool=false)->Button:
	var b:=Button.new();b.text=caption;b.custom_minimum_size.y=52;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.add_theme_font_size_override("font_size",points)
	b.add_theme_stylebox_override("normal",box(Color("#36304a") if primary else Color("#202b3d"),Color("#e0be83") if primary else Color("#768fa9")))
	b.add_theme_stylebox_override("pressed",box(Color("#514669"),Color("#fbe0a7")))
	b.add_theme_stylebox_override("hover",box(Color("#32465c"),Color("#b9d4df")))
	b.add_theme_stylebox_override("disabled",box(Color("#1b2432"),Color("#48525e")))
	b.add_theme_color_override("font_color",Color("#fff0d6"));b.pressed.connect(callback);parent.add_child(b);return b
func clear_layout()->void:
	if is_instance_valid(layout):remove_child(layout);layout.queue_free()
	layout=VBoxContainer.new();layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layout.add_theme_constant_override("separation",8);add_child(layout)
func header(caption:String)->void:
	var row:=HBoxContainer.new();layout.add_child(row)
	var back:=button(row,"‹ BACK",request_back,17);back.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var title:=label(caption,25);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(title)
func show_selection()->void:
	in_battle=false;battle=null;clear_layout();header("HERO DEFENSE")
	hero_portrait=TextureRect.new();hero_portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;hero_portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;hero_portrait.custom_minimum_size.y=230;hero_portrait.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(hero_portrait)
	hero_detail=label("",22);layout.add_child(hero_detail)
	hero_buttons.clear()
	var row:=HBoxContainer.new();layout.add_child(row);var count:=0
	for id in ["akira","yuki","ren","sora","aiko","mira","hana"]:
		if count==4:row=HBoxContainer.new();layout.add_child(row)
		var c:=button(row,str(catalog.heroes[id].name),func():selected_hero=id;refresh_selection(),18)
		c.toggle_mode=true;c.custom_minimum_size.y=96;c.icon=load("res://assets/"+str(SiegeSharedActors.HERO_IDLE[id])+".webp");c.expand_icon=true;c.add_theme_constant_override("icon_max_width",78)
		hero_buttons[id]=c;count+=1
	var choices:=HBoxContainer.new();layout.add_child(choices)
	story_button=button(choices,"STORY • 12 SHRINE",func():heroic=false;refresh_selection(),20);story_button.toggle_mode=true
	heroic_button=button(choices,"HEROIC • 8 SHRINE",func():heroic=true;refresh_selection(),20);heroic_button.toggle_mode=true
	play_button=button(layout,"PLAY HERO DEFENSE",start_battle,25,true);play_button.custom_minimum_size.y=68
	coop_button=button(layout,"CO-OP • 2 OR 4 HEROES",func():coop_requested.emit(selected_hero),21);coop_button.custom_minimum_size.y=54
	layout.add_child(label("No towers. Earn experience from real kills and buy temporary equipment during preparation. Offline solo.",19))
	refresh_selection()
func refresh_selection()->void:
	var h:Dictionary=catalog.heroes[selected_hero]
	hero_portrait.texture=load("res://assets/"+str(SiegeSharedActors.HERO_IDLE[selected_hero])+".webp")
	hero_detail.text="%s • %s\n%s • %s"%[str(h.name),str(h.title),str(h.skill),("Heroic: stronger waves + extra enemies" if heroic else "Story: original five-wave hero challenge")]
	for id in hero_buttons:hero_buttons[id].set_pressed_no_signal(id==selected_hero)
	story_button.set_pressed_no_signal(not heroic);heroic_button.set_pressed_no_signal(heroic)
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_HERO_DEFENSE_SELECT ",selected_hero," ",heroic)
		report_selection.call_deferred()
func start_battle()->void:
	battle=SiegeHeroDefenseBattle.new(catalog,selected_hero,heroic)
	if is_instance_valid(audio_bus):battle.combat_sound.connect(audio_bus.play_event)
	record_saved=false
	in_battle=true;paused=false;suspended=false;aim_spell=false;speed=1.0;accumulator=0.0
	message="Buy temporary equipment, then move along the true road and cast at enemies."
	reported_phase="";reported_gear="";last_target_report=-999.0
	clear_layout();header(str(battle.hero.name).to_upper()+" • ECHO GATE")
	var hud:=HBoxContainer.new();layout.add_child(hud)
	solo_stats.clear();reported_meters="";gear_preview_key=""
	for key in ["gold","shrine","wave","level"]:solo_stats[key]=SiegeSoloHud.card(hud,key,key.to_upper(),true)
	gold_label=solo_stats.gold.label;shrine_label=solo_stats.shrine.label;wave_label=solo_stats.wave.label;level_label=solo_stats.level.label
	stats_label=label("",18);layout.add_child(stats_label)
	var nav:=HBoxContainer.new();layout.add_child(nav)
	zoom_button=button(nav,"ZOOM +",func():arena.set_zoom((arena.zoom_index+1)%3);refresh(),17)
	focus_button=button(nav,"FOCUS HERO",func():arena.set_zoom(maxi(1,arena.zoom_index),battle.hero_cell);refresh(),17)
	speed_button=button(nav,"1× SPEED",func():speed=2.0 if speed==1.0 else 1.0;refresh(),17);SiegeSoloHud.action(speed_button,"speed",18)
	pause_button=button(nav,"PAUSE",func():paused=not paused;accumulator=0;refresh(),17);SiegeSoloHud.action(pause_button,"pause",18)
	arena=SiegeHeroDefenseArena.new();arena.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(arena);arena.setup_battle(battle);arena.cell_pressed.connect(select_cell);arena.camera_changed.connect(func():
		if is_instance_valid(zoom_button) and is_instance_valid(arena):zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index])
	layout.add_child(label("RUN EQUIPMENT • PREPARATION ONLY",18))
	var gear:=HBoxContainer.new();layout.add_child(gear);gear_buttons.clear()
	for kind in SiegeHeroDefenseBattle.EQUIPMENT:
		var b:=button(gear,kind.to_upper(),func():purchase(kind),18);b.custom_minimum_size.y=75
		gear_buttons[kind]=b
	var actions:=HBoxContainer.new();layout.add_child(actions)
	start_button=button(actions,"START WAVE",next_wave,23,true);SiegeSoloHud.action(start_button,"wave",22,true)
	spell_button=button(actions,str(battle.hero.skill).to_upper(),func():aim_spell=not aim_spell;message="Tap a real enemy group to cast." if aim_spell else "Spell aim cancelled.";refresh(),20,true);SiegeSoloHud.action(spell_button,"spell",22,true)
	message_label=label(message,19);layout.add_child(message_label)
	refresh()
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HERO_DEFENSE_START ",battle.hero_id," ",heroic," ",arena.extent.x," ",arena.extent.y)
func purchase(kind:String)->void:
	if battle.equip(kind):
		message="%s upgraded to tier %d — actual hero stats improved."%[kind.capitalize(),int(battle.equipment[kind])]
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HERO_DEFENSE_EQUIP ",kind," ",int(battle.equipment[kind])," ",battle.gold)
	else:message="Equipment requires preparation and enough in-game gold."
	refresh()
func select_cell(cell:Vector2i)->void:
	if paused or suspended:return
	if aim_spell:
		if battle.cast(cell):
			message=str(battle.hero.skill)+" cast.";aim_spell=false
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HERO_DEFENSE_SPELL ",battle.hero_id," ",battle.spell_casts)
		else:message="No eligible enemy or spell recharging."
	elif battle.move_hero(cell):
		message="Hero moved to the selected road tile."
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HERO_DEFENSE_MOVE ",cell.x," ",cell.y)
	else:message="Select an actual road tile. Movement recharges briefly."
	arena.refresh_battle();refresh()
func next_wave()->void:
	if battle.phase in ["won","lost"]:show_selection();return
	if battle.begin_wave():paused=false;accumulator=0.0;aim_spell=false;message="Wave %d • move and cast to stop the horde."%battle.wave;arena.refresh_battle()
	refresh()
func advance_simulation(delta:float)->void:
	if not in_battle or battle==null or paused or suspended or battle.phase!="wave":return
	accumulator+=clampf(delta,0.0,.25)*speed
	var steps:=0
	while accumulator>=1.0/30.0 and steps<16 and battle.phase=="wave":
		accumulator-=1.0/30.0;steps+=1;battle.step(1.0/30.0)
	if steps<=0:return
	arena.refresh_battle()
	if battle.phase=="won":message="VICTORY • Level %d • %d/%d shrine • %d spells."%[battle.hero_level,battle.lives,battle.max_lives,battle.spell_casts]
	elif battle.phase=="lost":message="DEFEAT • Level %d • Try different gear and positioning."%battle.hero_level
	elif battle.phase=="build":message="Wave cleared. Spend earned gold on temporary gear."
	if battle.phase in ["won","lost"] and not battle.custom_recorded:
		record_saved=records.record_solo(battle)
		if record_saved:message+=" • Personal record saved."
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_HERO_DEFENSE_RESULT ",JSON.stringify({"hero":battle.hero_id,"heroic":heroic,"phase":battle.phase,"lives":battle.lives,"level":battle.hero_level,"spells":battle.spell_casts,"recorded":record_saved}))
	refresh()
func refresh()->void:
	if not in_battle or battle==null or not is_instance_valid(gold_label):return
	gold_label.text="GOLD %d"%battle.gold;shrine_label.text="SHRINE %d/%d"%[battle.lives,battle.max_lives];wave_label.text="WAVE %d/5"%battle.wave
	SiegeSoloHud.meters(solo_stats,battle);SiegeSoloHud.experience(solo_stats.level,battle.earned_xp,SiegeHeroDefenseBattle.XP_PER_LEVEL,battle.hero_level)
	stats_label.text="Attack %.1f • Range %.1f • Skill %.1f • %.1fs cooldown"%[float(battle.hero.damage),float(battle.hero.range),float(battle.hero.skillDamage),float(battle.hero.cooldown)]
	var next_key:="%d:%d:%d:%d"%[battle.hero_level,int(battle.equipment.edge),int(battle.equipment.focus),int(battle.equipment.stride)]
	var changed_preview:=gear_preview_key!=next_key
	gear_preview_key=next_key
	for kind in gear_buttons:
		var price:=battle.equipment_price(kind)
		if changed_preview:
			var preview:=battle.equipment_preview(kind)
			var info:="DAMAGE" if kind=="edge" else ("SPELL" if kind=="focus" else "RANGE / SPEED")
			var detail:="Maximum tier reached."
			if not preview.is_empty():
				var old:Dictionary=preview.before;var next:Dictionary=preview.after
				match kind:
					"edge":info="+%.1f ATK"%(float(next.damage)-float(old.damage));detail="Attack %.1f → %.1f"%[float(old.damage),float(next.damage)]
					"focus":info="+%.1f SKILL"%(float(next.skillDamage)-float(old.skillDamage));detail="Skill %.1f → %.1f • Cooldown %.2fs → %.2fs"%[float(old.skillDamage),float(next.skillDamage),float(old.cooldown),float(next.cooldown)]
					"stride":info="+%.2f RANGE"%(float(next.range)-float(old.range));detail="Range %.2f → %.2f tiles • Attack interval %.2fs → %.2fs"%[float(old.range),float(next.range),float(old.interval),float(next.interval)]
				detail+=" • Actual next tier %d for %d earned gold"%[int(preview.tier),int(preview.price)]
			gear_buttons[kind].text="%s %d\n%s\n%s"%[kind.to_upper(),int(battle.equipment[kind]),info,"MAX" if price<0 else "%d G"%price]
			gear_buttons[kind].tooltip_text=detail
		gear_buttons[kind].disabled=battle.phase!="build" or price<0 or battle.gold<price
	start_button.disabled=battle.phase=="wave"
	start_button.text="FIGHTING" if battle.phase=="wave" else ("NEW RUN" if battle.phase in ["won","lost"] else "START WAVE")
	spell_button.disabled=battle.phase!="wave" or paused or battle.skill_cd>0
	spell_button.text="CANCEL AIM" if aim_spell else (str(battle.hero.skill).to_upper()+(" • %ds"%ceili(battle.skill_cd) if battle.skill_cd>0 else ""))
	pause_button.disabled=battle.phase!="wave";pause_button.text="RESUME" if paused else "PAUSE"
	speed_button.text="%d× SPEED"%int(speed);zoom_button.text="OVERVIEW" if arena.zoom_index==2 else "ZOOM +"
	message_label.text=message
	if OS.is_debug_build() and OS.has_feature("android"):
		var meter_key:="%d %d %d %d %d"%[battle.lives,battle.max_lives,battle.wave,battle.hero_level,battle.earned_xp]
		var meter_phase_key:=battle.phase+":"+meter_key
		if meter_phase_key!=reported_meters:reported_meters=meter_phase_key;print("SS_NATIVE_HERO_HUD_METERS ",meter_key);print("SS_NATIVE_HERO_HUD_VALUES ",battle.phase," ",meter_key," ",SiegeSoloHud.evidence(solo_stats))
		var phase_key:="%s %d"%[battle.phase,battle.wave]
		if phase_key!=reported_phase:
			reported_phase=phase_key;print("SS_NATIVE_HERO_DEFENSE_PHASE ",phase_key," ",battle.gold)
			report_controls.call_deferred()
		var key:="%s:%d:%s"%[battle.phase,battle.gold,str(battle.equipment)]
		if key!=reported_gear:
			reported_gear=key;report_controls.call_deferred()
		if battle.phase=="wave" and not paused and battle.elapsed-last_target_report>=.28:
			last_target_report=battle.elapsed;report_targets()
func report_point(name:String,control:Control,local:Vector2=Vector2(-1,-1))->void:
	if not is_instance_valid(control) or not control.is_visible_in_tree():return
	var point:Vector2=control.get_screen_transform()*(control.size*.5 if local.x<0 else local)
	print("SS_NATIVE_TOUCH ",name," ",roundi(point.x)," ",roundi(point.y))
func report_selection()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if in_battle:return
	for id in hero_buttons:report_point("HERO_SELECT_"+str(id).to_upper(),hero_buttons[id])
	report_point("HERO_STORY",story_button);report_point("HERO_HEROIC",heroic_button);report_point("HERO_PLAY",play_button);report_point("HERO_COOP",coop_button)
func report_controls()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not in_battle or not is_instance_valid(arena):return
	if solo_stats.size()==4 and solo_stats.values().all(func(card):return card.icon.is_visible_in_tree() and card.icon.size.x>=22):
		print("SS_NATIVE_HERO_HUD_ART ",solo_stats.gold.icon.texture.resource_path," ",solo_stats.shrine.icon.texture.resource_path," ",solo_stats.wave.icon.texture.resource_path," ",solo_stats.level.icon.texture.resource_path)
	report_point("HERO_WAVE",start_button);report_point("HERO_SPELL",spell_button);report_point("HERO_PAUSE",pause_button)
	for kind in gear_buttons:
		if not gear_buttons[kind].disabled:
			print("SS_NATIVE_HERO_GEAR_AVAILABLE ",kind," ",battle.equipment_price(kind)," ",battle.gold)
			report_point("HERO_GEAR_"+str(kind).to_upper(),gear_buttons[kind])
func report_targets()->void:
	if battle.enemies.is_empty() or not is_instance_valid(arena):return
	var target:Dictionary=battle.enemies[0]
	for e in battle.enemies:
		if e.progress>target.progress:target=e
	var move_cell:=Vector2i(battle.point(target).round())
	if battle.hero_cd<=0 and battle.path_cells.has(move_cell) and move_cell!=Vector2i(battle.hero_cell) and arena.visible_cell(move_cell):
		report_point("HERO_MOVE_TARGET",arena,arena.point(Vector2(move_cell)))
	if battle.skill_cd<=0 and (battle.enemies.size()>=2 or battle.wave>=4):
		var spell_cell:=Vector2i(battle.point(battle.enemies[0]).round())
		if arena.visible_cell(spell_cell):report_point("HERO_SPELL_TARGET",arena,arena.point(Vector2(spell_cell)))
func request_back()->void:
	if not in_battle:back_requested.emit();return
	if battle.phase in ["won","lost"] or battle.wave==0:show_selection();return
	if is_instance_valid(leave_dialog):return
	var previous:=paused;paused=true;accumulator=0
	leave_dialog=ConfirmationDialog.new();leave_dialog.title="Leave Hero Defense?";leave_dialog.dialog_text="This run and its temporary gear will end. Your campaign is unchanged.";add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():show_selection())
	leave_dialog.canceled.connect(func():paused=previous;leave_dialog.queue_free();leave_dialog=null;refresh())
	leave_dialog.popup_centered()

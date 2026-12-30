class_name SiegeCrownbreakerLobby
extends Control
## Actual six-boss gauntlet. Paid formations, hero movement and earned
## between-boss relics use the real native model.
signal back_requested
var catalog:Dictionary={}
var audio_bus:Node
var battle:SiegeCrownbreakerBattle
var records:SiegeCustomRecords
var record_saved:bool=false
var debrief:SiegeCustomDebrief
var arena:SiegeCrownbreakerArena
var layout:VBoxContainer
var chosen:String="akira"
var heroic:bool=false
var hero_buttons:Dictionary={}
var boss_buttons:Dictionary={}
var boss_preview:Label
var preview_boss:String="tempest"
const BOSS_ART:Dictionary={"tempest":"tempest-king-painted","sovereign":"jade-sovereign-painted","archivist":"archivist-hd-0","empress":"mirror-empress-painted","chronarch":"chronarch-painted","prismoracle":"crown-prism-oracle-hd-0"}
const BOSS_TACTICS:Dictionary={"tempest":"Slow or freeze the Tempest to interrupt its dash.","sovereign":"Deal 8% of max HP during the ritual to stop its heal.","archivist":"Land two normal hero attacks during its study seal.","empress":"Destroy both Crown Reflections to break her ward.","chronarch":"Use three distinct guardian contacts during its time-lock ritual.","prismoracle":"Seals require 2, 3, then 4 distinct guardians or hero spell."}
var story_button:Button
var heroic_button:Button
var play_button:Button
var roster:ScrollContainer
var roster_buttons:Dictionary={}
var hud:Label
var intel:Label
var boss_hp:ProgressBar
var boss_hp_label:Label
var notice:Label
var reward_row:HBoxContainer
var repair_button:Button
var reinforce_button:Button
var renew_button:Button
var move_button:Button
var moving:bool=false
var build_button:Button
var upgrade_button:Button
var sell_button:Button
var priority_button:Button
var wave_button:Button
var spell_button:Button
var pause_button:Button
var speed_button:Button
var zoom_button:Button
var selected_kind:String="spirit"
var cell:=Vector2i(-1,-1)
var paused:bool=false
var suspended:bool=false
var aiming:bool=false
var speed:float=1.0
var accumulator:float=0.0
var message:String=""
var leave_dialog:ConfirmationDialog
var roster_prev:Button
var roster_next:Button
var reported_phase:String=""
var reported_state:String=""
var generation:int=0
var spell_report:float=-100.0
var move_report:float=-100.0
func setup(data:Dictionary)->void:catalog=data
func _ready()->void:size_flags_vertical=Control.SIZE_EXPAND_FILL;records=SiegeCustomRecords.new();show_selection()
func _process(delta:float)->void:advance(delta)
func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(audio_bus):audio_bus.stop_all()
		suspended=true;accumulator=0
		if is_instance_valid(arena):arena.cancel_gesture()
	elif what==NOTIFICATION_APPLICATION_RESUMED:suspended=false;accumulator=0
func frame(bg:Color,edge:Color)->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=bg;s.border_color=edge;s.set_border_width_all(1);s.set_corner_radius_all(10)
	s.content_margin_left=7;s.content_margin_right=7;s.content_margin_top=5;s.content_margin_bottom=5
	return s
func label(text:String,points:int=21)->Label:
	var l:=Label.new();l.text=text;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",points);l.add_theme_color_override("font_color",Color("#e3e5f9"));return l
func button(parent:Control,text:String,action:Callable,points:int=20,primary:bool=false)->Button:
	var b:=Button.new();b.text=text;b.custom_minimum_size.y=51;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.add_theme_font_size_override("font_size",points)
	b.add_theme_stylebox_override("normal",frame(Color("#363e65") if primary else Color("#252b47"),Color("#cebcf3") if primary else Color("#788fb7")))
	b.add_theme_stylebox_override("pressed",frame(Color("#465b79"),Color("#c3e9f8")));b.add_theme_stylebox_override("hover",frame(Color("#3b4668"),Color("#a8bcec")))
	b.add_theme_stylebox_override("disabled",frame(Color("#1d2236"),Color("#424d67")))
	b.add_theme_color_override("font_color",Color("#f2edff"));b.pressed.connect(action);parent.add_child(b);return b
func clear_layout()->void:
	if is_instance_valid(layout):remove_child(layout);layout.queue_free()
	layout=VBoxContainer.new();layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layout.add_theme_constant_override("separation",7);add_child(layout)
func header(text:String)->void:
	var row:=HBoxContainer.new();layout.add_child(row)
	button(row,"‹ BACK",request_back,17).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var title:=label(text,24);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(title)
func show_selection()->void:
	battle=null;clear_layout();header("CROWNBREAKER SANCTUM")
	var art:=TextureRect.new();art.texture=load(SiegeCrownbreakerTerrain.CROWN_ART);art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;art.custom_minimum_size.y=280;art.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(art)
	layout.add_child(label("SIX BOSSES • ONE SHRINE",25))
	layout.add_child(label("Face six different bosses and their escorts. If a boss escapes, the shrine falls. After each victory choose one earned relic.",19))
	boss_buttons.clear();var bosses:=HBoxContainer.new();layout.add_child(bosses)
	for i in range(SiegeCrownbreakerBattle.BOSSES.size()):
		var id:String=SiegeCrownbreakerBattle.BOSSES[i]
		var boss_button:=button(bosses,str(i+1),func():preview_boss=id;refresh_selection(),16)
		boss_button.icon=load("res://assets/"+str(BOSS_ART[id])+".webp");boss_button.expand_icon=true;boss_button.add_theme_constant_override("icon_max_width",54);boss_button.custom_minimum_size.y=68;boss_button.toggle_mode=true;boss_buttons[id]=boss_button
	boss_preview=label("",18);boss_preview.custom_minimum_size.y=62;layout.add_child(boss_preview)
	hero_buttons.clear();var row:=HBoxContainer.new();layout.add_child(row);var count:=0
	for id in ["akira","yuki","ren","sora","aiko","mira","hana"]:
		if count==4:row=HBoxContainer.new();layout.add_child(row)
		var b:=button(row,str(catalog.heroes[id].name),func():chosen=id;refresh_selection(),18)
		b.toggle_mode=true;b.custom_minimum_size.y=82;b.icon=load("res://assets/"+str(SiegeSharedActors.HERO_IDLE[id])+".webp");b.expand_icon=true;b.add_theme_constant_override("icon_max_width",58)
		hero_buttons[id]=b;count+=1
	row=HBoxContainer.new();layout.add_child(row)
	story_button=button(row,"STORY • 8 SHRINE",func():heroic=false;refresh_selection(),19);story_button.toggle_mode=true
	heroic_button=button(row,"HEROIC • 5 SHRINE",func():heroic=true;refresh_selection(),19);heroic_button.toggle_mode=true
	play_button=button(layout,"CHALLENGE THE SIX",start_battle,25,true);play_button.custom_minimum_size.y=70
	refresh_selection()
func refresh_selection()->void:
	for id in boss_buttons:boss_buttons[id].set_pressed_no_signal(id==preview_boss)
	boss_preview.text=str(catalog.enemies[preview_boss].name)+" • "+str(BOSS_TACTICS[preview_boss])
	for id in hero_buttons:hero_buttons[id].set_pressed_no_signal(id==chosen)
	story_button.set_pressed_no_signal(not heroic);heroic_button.set_pressed_no_signal(heroic)
	if debug_android():report_selection.call_deferred()
func start_battle()->void:
	battle=SiegeCrownbreakerBattle.new(catalog,chosen,heroic)
	if is_instance_valid(audio_bus):battle.combat_sound.connect(audio_bus.play_event)
	record_saved=false;debrief=null;clear_layout();header("CROWNBREAKER • "+("HEROIC" if heroic else "STORY"))
	selected_kind="spirit";cell=Vector2i(-1,-1);paused=false;suspended=false;aiming=false;moving=false;speed=1;accumulator=0
	message="Choose a guardian and tap free ground. Every boss must fall."
	reported_phase="";reported_state="";generation+=1;spell_report=-100.0;move_report=-100.0
	hud=label("",21);layout.add_child(hud)
	intel=label("",18);intel.custom_minimum_size.y=50;layout.add_child(intel)
	boss_hp=ProgressBar.new();boss_hp.custom_minimum_size.y=30;boss_hp.show_percentage=false;boss_hp.step=0.0;boss_hp.max_value=1.0;boss_hp.mouse_filter=Control.MOUSE_FILTER_IGNORE
	boss_hp.add_theme_stylebox_override("background",frame(Color("#211b30"),Color("#9f8a77")))
	boss_hp.add_theme_stylebox_override("fill",frame(Color("#a44969"),Color("#ffc096")));layout.add_child(boss_hp)
	boss_hp_label=label("",16);boss_hp_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);boss_hp_label.mouse_filter=Control.MOUSE_FILTER_IGNORE;boss_hp.add_child(boss_hp_label)
	var nav:=HBoxContainer.new();layout.add_child(nav)
	button(nav,"GATE",func():arena.focus_gate(0);refresh(),16)
	zoom_button=button(nav,"ZOOM +",func():arena.set_zoom((arena.zoom_index+1)%3);refresh(),16)
	speed_button=button(nav,"1×",func():speed=2.0 if speed==1.0 else 1.0;refresh(),17)
	pause_button=button(nav,"PAUSE",func():paused=not paused;accumulator=0;refresh(),16)
	arena=SiegeCrownbreakerArena.new();arena.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(arena);arena.setup_battle(battle);arena.cell_pressed.connect(select_cell);arena.camera_changed.connect(func():
		if is_instance_valid(zoom_button) and is_instance_valid(arena):zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index])
	var row:=HBoxContainer.new();layout.add_child(row)
	roster_prev=button(row,"‹",func():SiegeGuardianRosterPaging.page(roster,-1),23);roster_prev.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	roster=ScrollContainer.new();roster.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;roster.custom_minimum_size.y=78;roster.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(roster)
	var cards:=HBoxContainer.new();roster.add_child(cards);roster_buttons.clear()
	for kind in SiegeCrownbreakerBattle.KIT:
		var c:=button(cards,"%s\n%d G"%[catalog.towers[kind].name,int(catalog.towers[kind].cost)],func():selected_kind=kind;refresh(),17)
		c.toggle_mode=true;c.custom_minimum_size=Vector2(172,73);c.icon=arena.actors.guardian_texture({"kind":kind,"pose":-1});c.expand_icon=true;c.add_theme_constant_override("icon_max_width",50);roster_buttons[kind]=c
	roster_next=button(row,"›",func():SiegeGuardianRosterPaging.page(roster,1),23);roster_next.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	if debug_android():roster.get_h_scroll_bar().value_changed.connect(func(_v):schedule_controls())
	reward_row=HBoxContainer.new();layout.add_child(reward_row)
	repair_button=button(reward_row,"MEND +2",func():claim("mend"),18,true)
	reinforce_button=button(reward_row,"CHEST +160 G",func():claim("war_chest"),18,true)
	renew_button=button(reward_row,"RENEW HERO",func():claim("renew"),18,true)
	row=HBoxContainer.new();layout.add_child(row)
	build_button=button(row,"BUILD",buy,20,true);upgrade_button=button(row,"UPGRADE",upgrade,17);sell_button=button(row,"SELL",sell,17)
	priority_button=button(row,"TARGET",cycle_priority,16)
	SiegeGuardianTierFX.configure_upgrade_button(upgrade_button)
	row=HBoxContainer.new();layout.add_child(row)
	wave_button=button(row,"START WAVE",next_wave,23,true)
	spell_button=button(row,"SPELL",func():aiming=not aiming;moving=false;message="Tap a real enemy group." if aiming else "Spell cancelled.";refresh(),19)
	move_button=button(row,"MOVE HERO",func():moving=not moving;aiming=false;message="Tap the road." if moving else "Move cancelled.";refresh(),17)
	notice=label(message,18);notice.custom_minimum_size.y=48;layout.add_child(notice);refresh()
func select_cell(at:Vector2i)->void:
	if paused or suspended:return
	cell=at
	if aiming:
		if battle.cast(at):
			aiming=false;message="Hero spell cast."
			if debug_android():print("SS_NATIVE_CROWN_SPELL ",battle.wave," ",at.x," ",at.y)
		else:message="Spell not ready or no eligible target."
	elif moving:
		if battle.move_hero(at):
			moving=false;message="Hero relocated."
			if debug_android():print("SS_NATIVE_CROWN_MOVED ",battle.wave," ",at.x," ",at.y)
		else:message="Choose connected road; move cooldown must be ready."
	else:message="Selected guardian." if not battle.tower_at(at).is_empty() else "Selected free ground. Confirm BUILD."
	refresh()
func buy()->void:
	if battle.place(cell,selected_kind):
		(arena.actors as SiegeRuneDraftActors).prewarm_cast_family(selected_kind)
		message="Built "+str(catalog.towers[selected_kind].name)+"."
		if debug_android():print("SS_NATIVE_CROWN_BUILT ",selected_kind," ",battle.towers.size()," ",battle.gold)
	else:message="Choose legal free ground and enough gold."
	refresh()
func cycle_priority()->void:
	if battle==null or paused or suspended:return
	var t:=battle.tower_at(cell)
	if t.is_empty():return
	var index:=SiegeBattle.PRIORITIES.find(str(t.priority))
	var next:String=SiegeBattle.PRIORITIES[(index+1)%SiegeBattle.PRIORITIES.size()]
	if battle.set_priority(cell,next):message="Target priority: "+next.to_upper()+"."
	refresh()
func upgrade()->void:
	if battle.phase=="build" and battle.upgrade(cell):
		message="Guardian upgraded."
		if debug_android():
			var t:=battle.tower_at(cell);print("SS_NATIVE_CROWN_UPGRADED ",t.id," ",t.level," ",battle.gold)
	refresh()
func sell()->void:
	if battle.sell(cell):message="Guardian sold."
	refresh()
func claim(kind:String)->void:
	if battle.claim_relic(kind):
		message="Boss relic claimed."
		if debug_android():print("SS_NATIVE_CROWN_RELIC ",battle.cleared," ",kind," ",battle.gold," ",battle.lives)
	refresh()
func next_wave()->void:
	if battle.phase in ["lost","won"]:show_selection();return
	if battle.phase=="build" and not battle.reward_pending:
		(arena.actors as SiegeCrownbreakerActors).prewarm_boss(battle.next_boss())
	if battle.begin_wave():paused=false;aiming=false;moving=false;accumulator=0;message="Defeat "+str(battle.data.enemies[battle.next_boss()].name)+"!"
	refresh()
func advance(delta:float)->void:
	if battle==null or paused or suspended or battle.phase!="wave":return
	accumulator+=clampf(delta,0,.25)*speed;var steps:=0
	while accumulator>=1.0/30.0 and steps<16 and battle.phase=="wave":
		accumulator-=1.0/30.0;steps+=1;battle.step(1.0/30.0)
	if steps==0:return
	if battle.phase=="build":message="Boss defeated! Choose ONE relic."
	if battle.phase=="lost":message="SHRINE FALLEN • %d of 6 bosses defeated"%battle.cleared
	if battle.phase=="won":message="CROWNBREAKER VICTORY • all six bosses defeated!"
	if battle.phase in ["won","lost"]:
		record_saved=records.record_crown(battle)
		if record_saved:message+=" • Personal best saved."
		if debug_android():print("SS_NATIVE_CROWN_RECORD ",battle.cleared," ",record_saved," ",battle.lives," ",battle.kills)
		show_debrief()
	refresh()
func show_debrief()->void:
	if is_instance_valid(debrief) or battle.phase not in ["won","lost"]:return
	debrief=SiegeCustomDebrief.new();arena.add_child(debrief)
	debrief.present("CROWNBREAKER • "+("HEROIC" if battle.heroic else "STORY"),"%d/6 BOSSES • %d/%d SHRINE"%[battle.cleared,battle.lives,battle.max_lives],"%d KOs • %d earned relics%s"%[battle.kills,battle.claimed.size()," • RECORD SAVED" if record_saved else ""],battle.phase=="won",arena.terrain.art)
func refresh()->void:
	if battle==null or not is_instance_valid(arena):return
	arena.refresh_battle()
	hud.text="GOLD %d • SHRINE %d/%d • BOSSES %d/6"%[battle.gold,battle.lives,battle.max_lives,battle.cleared]
	var is_build:=battle.phase=="build";var active:=battle.phase=="wave";var n:=battle.wave+1 if is_build else battle.wave
	intel.text="BOSS %d/6 • %s"%[n,str(battle.data.enemies[battle.next_boss()].name)]
	if active and battle.defeated_bosses.has(battle.next_boss()):intel.text+="\nBOSS DEFEATED • CLEAR ESCORTS"
	elif active and battle.enemies.any(func(e):return e.type in SiegeCrownbreakerBattle.BOSSES and e.hp>0) and not battle.boss_notice.is_empty():intel.text+="\n"+battle.boss_notice
	if battle.phase=="lost":intel.text="GAUNTLET LOST • %d/6"%battle.cleared
	if battle.phase=="won":intel.text="ALL SIX BOSSES DEFEATED"
	var live:Dictionary={}
	for e in battle.enemies:
		if e.type in SiegeCrownbreakerBattle.BOSSES and e.hp>0:live=e;break
	if not live.is_empty():
		boss_hp.max_value=live.max_hp;boss_hp.value=live.hp
		boss_hp_label.text="%d / %d HP%s"%[ceili(live.hp),ceili(live.max_hp)," • WARD %d"%ceili(live.shield) if live.shield>0 else ""]
	else:
		boss_hp.max_value=1.0;boss_hp.value=0 if active or battle.phase=="lost" else 1
		boss_hp_label.text=("BOSS DEFEATED • CLEAR ESCORTS" if battle.defeated_bosses.has(battle.next_boss()) else "BOSS APPROACHING") if active else ("SANCTUM LOST" if battle.phase=="lost" else ("GAUNTLET COMPLETE" if battle.phase=="won" else "%d GUARDIANS MAX • %d/%d BOSSES"%[battle.guardian_capacity,battle.cleared,6]))
	reward_row.visible=is_build and battle.reward_pending;repair_button.disabled=battle.lives>=battle.max_lives
	renew_button.disabled=battle.skill_cd<=0 and battle.hero_cd<=0
	var t:=battle.tower_at(cell);var owned:=not t.is_empty();var price:=battle.upgrade_price(cell)
	priority_button.disabled=not owned or not (is_build or active) or paused;priority_button.text=("TGT "+str(t.priority).to_upper()) if owned else "TARGET"
	build_button.disabled=not is_build or not arena.build_hint(cell) or battle.towers.size()>=battle.guardian_capacity or battle.gold<int(catalog.towers[selected_kind].cost)
	build_button.text="BUILD %d G"%int(catalog.towers[selected_kind].cost)
	upgrade_button.disabled=not is_build or not owned or price<0 or battle.gold<price;upgrade_button.text="UPGRADE" if price<0 else "UP %d G"%price
	SiegeGuardianTierFX.update_upgrade_icon(upgrade_button,t.get("level"),price,is_build and owned)
	sell_button.disabled=not is_build or not owned;sell_button.text="SELL +%d G"%battle.sell_value(cell) if owned else "SELL"
	wave_button.disabled=active or battle.reward_pending
	wave_button.text="PLAY AGAIN" if battle.phase in ["won","lost"] else ("FIGHTING" if active else "FIGHT BOSS %d"%(battle.wave+1))
	spell_button.disabled=not active or battle.skill_cd>0;spell_button.text="CANCEL" if aiming else ("SPELL %ds"%ceili(battle.skill_cd) if battle.skill_cd>0 else "SPELL")
	move_button.disabled=not (is_build or active) or battle.hero_cd>0;move_button.text="CANCEL" if moving else ("MOVE %ds"%ceili(battle.hero_cd) if battle.hero_cd>0 else "MOVE HERO")
	pause_button.disabled=not active;pause_button.text="RESUME" if paused else "PAUSE"
	speed_button.text="%d×"%int(speed);zoom_button.text="OVERVIEW" if arena.zoom_index==2 else "ZOOM +"
	for id in roster_buttons:roster_buttons[id].set_pressed_no_signal(id==selected_kind)
	notice.text=message
	if debug_android():report_state()
func request_back()->void:
	if battle==null or battle.phase in ["won","lost"]:back_requested.emit();return
	if is_instance_valid(leave_dialog):return
	var prior:=paused;paused=true;accumulator=0
	leave_dialog=ConfirmationDialog.new();leave_dialog.title="Leave the Sanctum?";leave_dialog.dialog_text="This run will end. Campaign and other modes are unaffected.";add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():
		back_requested.emit())
	leave_dialog.canceled.connect(func():paused=prior;leave_dialog.queue_free();leave_dialog=null;refresh())
	leave_dialog.popup_centered()

func debug_android()->bool:return OS.is_debug_build() and OS.has_feature("android")
func report_point(name:String,control:Control,local:Vector2=Vector2(-1,-1))->void:
	if not is_instance_valid(control) or not control.is_visible_in_tree():return
	var p:Vector2=control.get_screen_transform()*(control.size*.5 if local.x<0 else local)
	print("SS_NATIVE_TOUCH ",name," ",roundi(p.x)," ",roundi(p.y))
func report_selection()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if battle!=null:return
	for id in hero_buttons:report_point("CROWN_HERO_"+str(id).to_upper(),hero_buttons[id])
	report_point("CROWN_STORY",story_button);report_point("CROWN_HEROIC",heroic_button);report_point("CROWN_PLAY",play_button)
func recommended_cell()->Vector2i:
	if battle==null or battle.phase!="build" or battle.gold<int(catalog.towers[selected_kind].cost) or battle.towers.size()>=battle.guardian_capacity:return Vector2i(-1,-1)
	var best:=Vector2i(-1,-1);var score:=0.0;var reach:=float(catalog.towers[selected_kind].range)
	for x in range(battle.board_extent().x):
		for y in range(battle.board_extent().y):
			var p:=Vector2i(x,y)
			if not arena.build_hint(p) or not arena.visible_cell(p):continue
			var n:=0.0
			for route in [battle.path]:
				for i in range(route.size()):
					if Vector2(p).distance_to(route[i])<=reach:n+=1.0+float(route.size()-i)*.001
			if n>score:score=n;best=p
	return best
func schedule_controls()->void:
	if not is_instance_valid(arena):return
	generation+=1;report_controls.call_deferred(generation)
func report_controls(token:int)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if token!=generation or battle==null or not is_instance_valid(arena):return
	print("SS_NATIVE_CROWN_CONTROLS ",token," ",battle.wave," ",roster.scroll_horizontal)
	report_point("CROWN_WAVE",wave_button);report_point("CROWN_BUILD",build_button);report_point("CROWN_SPELL",spell_button)
	report_point("CROWN_SPEED",speed_button);report_point("CROWN_PAUSE",pause_button);report_point("CROWN_UPGRADE",upgrade_button)
	report_point("CROWN_PREV",roster_prev);report_point("CROWN_NEXT",roster_next)
	report_point("CROWN_REINFORCE",reinforce_button);report_point("CROWN_REPAIR",repair_button);report_point("CROWN_RENEW",renew_button);report_point("CROWN_MOVE",move_button)
	for id in roster_buttons:
		if roster.get_global_rect().encloses(roster_buttons[id].get_global_rect()):report_point("CROWN_ROSTER_"+str(id).to_upper(),roster_buttons[id])
	if battle.phase=="build":
		for t in battle.towers:
			var cost:=battle.upgrade_price_for_tower(t)
			if cost<=0 or battle.gold<cost or not arena.visible_cell(t.cell):continue
			var screen:Vector2=arena.get_screen_transform()*arena.point(Vector2(t.cell))
			print("SS_NATIVE_CROWN_UPGRADE_TARGET ",t.id," ",cost," ",roundi(screen.x)," ",roundi(screen.y))
	var best:=recommended_cell()
	if best.x>=0:
		print("SS_NATIVE_CROWN_HINT ",battle.wave," ",selected_kind," ",battle.towers.size()," ",battle.gold)
		report_point("CROWN_BEST",arena,arena.point(Vector2(best)))
func report_state()->void:
	var phase_key:="%s %d"%[battle.phase,battle.wave]
	if phase_key!=reported_phase:
		reported_phase=phase_key
		print("SS_NATIVE_CROWN_PHASE ",phase_key," ",battle.gold," ",battle.lives," ",battle.cleared)
		schedule_controls()
	if battle.phase=="build":
		var key:="%d:%s:%d:%d:%d:%d:%s"%[battle.wave,selected_kind,battle.gold,battle.towers.size(),cell.x,cell.y,str(battle.reward_pending)]
		if key!=reported_state:reported_state=key;schedule_controls()
	elif battle.phase=="wave" and not battle.enemies.is_empty():
		var target:Dictionary=battle.enemies[0]
		for e in battle.enemies:
			if e.type in SiegeCrownbreakerBattle.BOSSES and e.hp>0:target=e;break
			if battle.threat_progress(e)>battle.threat_progress(target):target=e
		var p:=Vector2i(battle.point(target).round())
		if not arena.visible_cell(p):return
		if battle.hero_cd<=0 and battle.elapsed-move_report>.5 and battle.path_cells.has(p) and battle.hero_cell.distance_to(Vector2(p))>1.0:
			move_report=battle.elapsed;report_point("CROWN_MOVE_TARGET",arena,arena.point(Vector2(p)))
		if battle.skill_cd<=0 and battle.elapsed-spell_report>.5:
			spell_report=battle.elapsed;report_point("CROWN_SPELL_TARGET",arena,arena.point(Vector2(p)))

class_name SiegeElementalCovenantLobby
extends Control
## Original two permanent elemental schools, ten real waves and mixed-school links.
signal back_requested
var catalog:Dictionary={}
var audio_bus:Node
var battle:SiegeElementalCovenantBattle
var records:SiegeCustomRecords
var record_saved:bool=false
var debrief:SiegeCustomDebrief
var arena:SiegeElementalCovenantArena
var layout:VBoxContainer
var chosen:String="akira"
var heroic:bool=false
var hero_buttons:Dictionary={}
var story_button:Button
var heroic_button:Button
var play_button:Button
var roster:ScrollContainer
var roster_buttons:Dictionary={}
var roster_row:HBoxContainer
var hud:Label
var intel:Label
var notice:Label
var school_row:HBoxContainer
var school_buttons:Dictionary={}
var school_pick:String="frost"
var school_detail:Label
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
	battle=null;clear_layout();header("ELEMENTAL COVENANT")
	var art:=TextureRect.new();art.texture=load(SiegeElementalCovenantTerrain.COVENANT_ART);art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;art.custom_minimum_size.y=205;art.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(art)
	layout.add_child(label("CHOOSE TWO ELEMENTS • TEN WAVES",25))
	layout.add_child(label("Choose one permanent school now and a second after wave four. Actual mixed-school hits resonate, break Concordance Golem wards and unlock hybrid guardians.",19))
	school_buttons.clear();var schools:=HBoxContainer.new();layout.add_child(schools)
	for id in SiegeElementalCovenantBattle.SCHOOLS:
		var pick:=button(schools,id.to_upper(),func():school_pick=id;refresh_selection(),18,true)
		pick.toggle_mode=true;pick.custom_minimum_size.y=70;pick.icon=load("res://assets/"+str(SiegeRankedArena.PAINTED[SiegeElementalCovenantBattle.SCHOOL_KIT[id][0]])+".webp");pick.expand_icon=true;pick.add_theme_constant_override("icon_max_width",45);school_buttons[id]=pick
	school_detail=label("",17);school_detail.custom_minimum_size.y=46;layout.add_child(school_detail)
	hero_buttons.clear();var row:=HBoxContainer.new();layout.add_child(row);var count:=0
	for id in ["akira","yuki","ren","sora","aiko","mira","hana"]:
		if count==4:row=HBoxContainer.new();layout.add_child(row)
		var b:=button(row,str(catalog.heroes[id].name),func():chosen=id;refresh_selection(),18)
		b.toggle_mode=true;b.custom_minimum_size.y=82;b.icon=load("res://assets/"+str(SiegeSharedActors.HERO_IDLE[id])+".webp");b.expand_icon=true;b.add_theme_constant_override("icon_max_width",58)
		hero_buttons[id]=b;count+=1
	row=HBoxContainer.new();layout.add_child(row)
	story_button=button(row,"STORY • 12 SHRINE",func():heroic=false;refresh_selection(),19);story_button.toggle_mode=true
	heroic_button=button(row,"HEROIC • 8 SHRINE",func():heroic=true;refresh_selection(),19);heroic_button.toggle_mode=true
	play_button=button(layout,"START COVENANT",start_battle,25,true);play_button.custom_minimum_size.y=70
	refresh_selection()
func refresh_selection()->void:
	for id in school_buttons:school_buttons[id].set_pressed_no_signal(id==school_pick)
	var names:Array[String]=[]
	for kind in SiegeElementalCovenantBattle.SCHOOL_KIT[school_pick]:names.append(str(catalog.towers[kind].name))
	school_detail.text=school_pick.to_upper()+" • "+", ".join(names)
	for id in hero_buttons:hero_buttons[id].set_pressed_no_signal(id==chosen)
	story_button.set_pressed_no_signal(not heroic);heroic_button.set_pressed_no_signal(heroic)
	if debug_android():report_selection.call_deferred()
func start_battle()->void:
	battle=SiegeElementalCovenantBattle.new(catalog,chosen,heroic);battle.choose_school(school_pick);record_saved=false;debrief=null
	if is_instance_valid(audio_bus):battle.combat_sound.connect(audio_bus.play_event)
	clear_layout();header("COVENANT • "+("HEROIC" if heroic else "STORY"))
	selected_kind="spirit";cell=Vector2i(-1,-1);paused=false;suspended=false;aiming=false;moving=false;speed=1;accumulator=0
	message="Defend both gates. Mix two schools after wave four."
	reported_phase="";reported_state="";generation+=1;spell_report=-100.0;move_report=-100.0
	hud=label("",21);layout.add_child(hud)
	intel=label("",18);intel.custom_minimum_size.y=52;layout.add_child(intel)
	var nav:=HBoxContainer.new();layout.add_child(nav)
	button(nav,"GATE 1",func():arena.focus_gate(0);refresh(),16)
	button(nav,"GATE 2",func():arena.focus_gate(1);refresh(),16)
	zoom_button=button(nav,"ZOOM +",func():arena.set_zoom((arena.zoom_index+1)%3);refresh(),16)
	speed_button=button(nav,"1×",func():speed=2.0 if speed==1.0 else 1.0;refresh(),17)
	pause_button=button(nav,"PAUSE",func():paused=not paused;accumulator=0;refresh(),16)
	arena=SiegeElementalCovenantArena.new();arena.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(arena);arena.setup_battle(battle);arena.cell_pressed.connect(select_cell);arena.camera_changed.connect(func():
		if is_instance_valid(zoom_button) and is_instance_valid(arena):zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index])
	var row:=HBoxContainer.new();layout.add_child(row)
	roster_prev=button(row,"‹",func():SiegeGuardianRosterPaging.page(roster,-1),23);roster_prev.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	roster=ScrollContainer.new();roster.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;roster.custom_minimum_size.y=78;roster.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(roster)
	var cards:=HBoxContainer.new();roster.add_child(cards);roster_row=cards;rebuild_roster()
	roster_next=button(row,"›",func():SiegeGuardianRosterPaging.page(roster,1),23);roster_next.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	if debug_android():roster.get_h_scroll_bar().value_changed.connect(func(_v):schedule_controls())
	school_row=HBoxContainer.new();layout.add_child(school_row)
	row=HBoxContainer.new();layout.add_child(row)
	build_button=button(row,"BUILD",buy,20,true);upgrade_button=button(row,"UPGRADE",upgrade,17);sell_button=button(row,"SELL",sell,17)
	priority_button=button(row,"TARGET",cycle_priority,16)
	SiegeGuardianTierFX.configure_upgrade_button(upgrade_button)
	row=HBoxContainer.new();layout.add_child(row)
	wave_button=button(row,"START WAVE",next_wave,23,true)
	spell_button=button(row,"SPELL",func():aiming=not aiming;moving=false;message="Tap a real enemy group." if aiming else "Spell cancelled.";refresh(),19)
	move_button=button(row,"MOVE HERO",func():moving=not moving;aiming=false;message="Tap road to relocate." if moving else "Move cancelled.";refresh(),17)
	notice=label(message,18);notice.custom_minimum_size.y=46;layout.add_child(notice);refresh()
func rebuild_roster()->void:
	for child in roster_row.get_children():roster_row.remove_child(child);child.queue_free()
	roster_buttons.clear()
	for kind in battle.guardian_access:
		var c:=button(roster_row,"%s\n%d G"%[battle.data.towers[kind].name,int(battle.data.towers[kind].cost)],func():select_guardian(kind),17)
		c.toggle_mode=true;c.custom_minimum_size=Vector2(172,73);c.icon=arena.actors.guardian_texture({"kind":kind,"pose":-1});c.expand_icon=true;c.add_theme_constant_override("icon_max_width",50);roster_buttons[kind]=c
	if not roster_buttons.has(selected_kind):selected_kind="spirit"
func select_guardian(kind:String)->void:
	if not battle.guardian_available(kind):return
	selected_kind=kind
	if kind=="cinderfrost":message="Cinderfrost • +65% vs burning AND chilled foes."
	else:
		var school:=battle.school_for(kind)
		message=school.to_upper()+" • Mix real attacks from both schools." if not school.is_empty() else str(battle.data.towers[kind].name)+" • Neutral guardian."
	refresh()
func rebuild_school_choices()->void:
	for child in school_row.get_children():school_row.remove_child(child);child.queue_free()
	school_buttons.clear()
	for school in SiegeElementalCovenantBattle.SCHOOLS:
		if school in battle.schools:continue
		var pair:=battle.schools.duplicate();pair.append(school);pair.sort_custom(func(a,b):return SiegeElementalCovenantBattle.SCHOOLS.find(a)<SiegeElementalCovenantBattle.SCHOOLS.find(b))
		var hybrid:String=SiegeElementalCovenantBattle.HYBRIDS[pair[0]+":"+pair[1]]
		var c:=button(school_row,school.to_upper()+"\n+"+str(catalog.towers[hybrid].name)+(" + Oracle" if hybrid=="bell" else ""),func():choose_second(school),16,true)
		c.custom_minimum_size.y=74;school_buttons[school]=c
func choose_second(school:String)->void:
	if battle.choose_school(school):
		rebuild_roster();message="Covenant formed: "+str(catalog.towers[battle.hybrid()].name)+(" + Cinderfrost Oracle" if battle.guardian_access.has("cinderfrost") else "")+" unlocked."
		if debug_android():print("SS_NATIVE_COVENANT_SCHOOL ",school," ",battle.hybrid())
	refresh()
func select_cell(at:Vector2i)->void:
	if paused or suspended:return
	cell=at
	if aiming:
		if battle.cast(at):
			aiming=false;message="Hero spell cast."
			if debug_android():print("SS_NATIVE_COVENANT_SPELL ",battle.wave," ",at.x," ",at.y)
		else:message="Spell not ready or no eligible target."
	elif moving:
		if battle.move_hero(at):
			moving=false;message="Hero relocated."
			if debug_android():print("SS_NATIVE_COVENANT_MOVED ",battle.wave," ",at.x," ",at.y)
		else:message="Choose connected road; cooldown must be ready."
	else:message="Selected guardian." if not battle.tower_at(at).is_empty() else "Selected free ground. Confirm BUILD."
	refresh()
func buy()->void:
	if battle.place(cell,selected_kind):
		(arena.actors as SiegeRuneDraftActors).prewarm_cast_family(selected_kind)
		message="Built "+str(battle.data.towers[selected_kind].name)+"."
		if debug_android():print("SS_NATIVE_COVENANT_BUILT ",selected_kind," ",battle.towers.size()," ",battle.gold)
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
			var t:=battle.tower_at(cell);print("SS_NATIVE_COVENANT_UPGRADED ",t.id," ",t.level," ",battle.gold)
	refresh()
func sell()->void:
	if battle.sell(cell):message="Guardian sold."
	refresh()
func next_wave()->void:
	if battle.phase in ["won","lost"]:show_selection();return
	if battle.phase=="build" and not battle.school_due():
		for kind in battle.wave_queue(battle.wave+1):
			if kind in SiegeCrownbreakerBattle.BOSSES:(arena.actors as SiegeElementalCovenantActors).prewarm_boss(kind)
	if battle.begin_wave():paused=false;aiming=false;moving=false;accumulator=0;message="Defend both gates!"
	refresh()
func advance(delta:float)->void:
	if battle==null or paused or suspended or battle.phase!="wave":return
	accumulator+=clampf(delta,0,.25)*speed;var steps:=0
	while accumulator>=1.0/30.0 and steps<16 and battle.phase=="wave":
		accumulator-=1.0/30.0;steps+=1;battle.step(1.0/30.0)
	if steps==0:return
	if battle.phase=="build":message="Choose your second school. Mixed hits shatter Golem wards." if battle.school_due() else "Wave survived. Prepare the next assault."
	if battle.phase=="build" and battle.school_due():rebuild_school_choices()
	if battle.phase=="lost":message="SHRINE FALLEN • %d/10 waves • %d links"%[maxi(0,battle.wave-1),battle.resonance_count]
	if battle.phase=="won":message="COVENANT VICTORY • 10/10 • %d real links"%battle.resonance_count
	if battle.phase in ["won","lost"]:
		record_saved=records.record_covenant(battle)
		if record_saved:message+=" • Personal best saved."
		if debug_android():print("SS_NATIVE_COVENANT_RECORD ",battle.wave," ",record_saved," ",battle.lives," ",battle.resonance_count)
		show_debrief()
	refresh()
func show_debrief()->void:
	if is_instance_valid(debrief) or battle.phase not in ["won","lost"]:return
	var cleared:=battle.wave if battle.phase=="won" else maxi(0,battle.wave-1)
	debrief=SiegeCustomDebrief.new();arena.add_child(debrief)
	debrief.present("ELEMENTAL COVENANT • "+("HEROIC" if battle.heroic else "STORY"),"%d/10 WAVES • %d/%d SHRINE"%[cleared,battle.lives,battle.max_lives],"%s • %d LINKS • %d WARD BREAKS%s"%[" + ".join(battle.schools).to_upper(),battle.resonance_count,battle.concordance_wards_broken," • RECORD SAVED" if record_saved else ""],battle.phase=="won",arena.terrain.art)
func refresh()->void:
	if battle==null or not is_instance_valid(arena):return
	arena.refresh_battle()
	var cleared:=battle.wave if battle.phase in ["build","won"] else maxi(0,battle.wave-1)
	hud.text="GOLD %d • SHRINE %d/%d • %d/10 WAVES"%[battle.gold,battle.lives,battle.max_lives,cleared]
	var is_build:=battle.phase=="build";var active:=battle.phase=="wave";var n:=battle.wave+1 if is_build else battle.wave
	var pressure:=battle.upcoming_lane_counts();var schools_text:=" + ".join(battle.schools).to_upper()
	intel.text="%s • LINKS %d • BROKEN %d\nWAVE %d • G1 %d / G2 %d"%[schools_text,battle.resonance_count,battle.concordance_wards_broken,n,pressure[0],pressure[1]]
	var active_wards:=0;var live_boss:=false
	for e in arena.state.get("enemies",[]):
		if e.kind=="concordance" and e.get("concordance_ward",false) and e.hp>0:active_wards+=1
		if e.kind in SiegeBattle.BOSS_TYPES and e.hp>0:live_boss=true
	if active and active_wards>0:intel.text="%s • LINKS %d • BROKEN %d\n%d GOLEM WARD%s • mix school hits"%[schools_text,battle.resonance_count,battle.concordance_wards_broken,active_wards,"S" if active_wards!=1 else ""]
	if active and live_boss and not battle.boss_notice.is_empty():intel.text="%s • LINKS %d • BROKEN %d\n%s"%[schools_text,battle.resonance_count,battle.concordance_wards_broken,battle.boss_notice]
	if battle.phase in ["won","lost"]:intel.text="%s • LINKS %d\n%s"%[schools_text,battle.resonance_count,"ALL TEN WAVES DEFEATED" if battle.phase=="won" else "COVENANT LOST"]
	school_row.visible=is_build and battle.school_due()
	var t:=battle.tower_at(cell);var owned:=not t.is_empty();var price:=battle.upgrade_price(cell)
	priority_button.disabled=not owned or not (is_build or active) or paused;priority_button.text=("TGT "+str(t.priority).to_upper()) if owned else "TARGET"
	build_button.disabled=not is_build or not arena.build_hint(cell) or not battle.guardian_access.has(selected_kind) or battle.towers.size()>=battle.guardian_capacity or battle.gold<int(battle.data.towers[selected_kind].cost)
	build_button.text="BUILD %d G"%int(battle.data.towers[selected_kind].cost)
	upgrade_button.disabled=not is_build or not owned or price<0 or battle.gold<price;upgrade_button.text="UPGRADE" if price<0 else "UP %d G"%price
	SiegeGuardianTierFX.update_upgrade_icon(upgrade_button,t.get("level"),price,is_build and owned)
	sell_button.disabled=not is_build or not owned;sell_button.text="SELL +%d G"%battle.sell_value(cell) if owned else "SELL"
	wave_button.disabled=active or battle.school_due()
	wave_button.text="PLAY AGAIN" if battle.phase in ["won","lost"] else ("FIGHTING" if active else "START WAVE %d"%(battle.wave+1))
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
	leave_dialog=ConfirmationDialog.new();leave_dialog.title="Leave the Covenant?";leave_dialog.dialog_text="This run will end. Campaign and other modes are unaffected.";add_child(leave_dialog)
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
	for id in hero_buttons:report_point("COVENANT_HERO_"+str(id).to_upper(),hero_buttons[id])
	for id in school_buttons:report_point("COVENANT_FIRST_"+id.to_upper(),school_buttons[id])
	report_point("COVENANT_STORY",story_button);report_point("COVENANT_HEROIC",heroic_button);report_point("COVENANT_PLAY",play_button)
func recommended_cell()->Vector2i:
	if battle==null or battle.phase!="build" or battle.gold<int(battle.data.towers[selected_kind].cost) or battle.towers.size()>=battle.guardian_capacity:return Vector2i(-1,-1)
	var best:=Vector2i(-1,-1);var score:=0.0;var reach:=float(battle.data.towers[selected_kind].range)
	for x in range(battle.board_extent().x):
		for y in range(battle.board_extent().y):
			var p:=Vector2i(x,y)
			if not arena.build_hint(p) or not arena.visible_cell(p):continue
			var n:=0.0
			for route in [battle.path,battle.alternate_path]:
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
	print("SS_NATIVE_COVENANT_CONTROLS ",token," ",battle.wave," ",roster.scroll_horizontal)
	report_point("COVENANT_WAVE",wave_button);report_point("COVENANT_BUILD",build_button);report_point("COVENANT_SPELL",spell_button)
	report_point("COVENANT_SPEED",speed_button);report_point("COVENANT_PAUSE",pause_button);report_point("COVENANT_UPGRADE",upgrade_button)
	report_point("COVENANT_PREV",roster_prev);report_point("COVENANT_NEXT",roster_next)
	report_point("COVENANT_MOVE",move_button)
	if battle.school_due():
		for id in school_buttons:report_point("COVENANT_SECOND_"+id.to_upper(),school_buttons[id])
	for id in roster_buttons:
		if roster.get_global_rect().encloses(roster_buttons[id].get_global_rect()):report_point("COVENANT_ROSTER_"+str(id).to_upper(),roster_buttons[id])
	if battle.phase=="build":
		for t in battle.towers:
			var cost:=battle.upgrade_price_for_tower(t)
			if cost<=0 or battle.gold<cost or not arena.visible_cell(t.cell):continue
			var screen:Vector2=arena.get_screen_transform()*arena.point(Vector2(t.cell))
			print("SS_NATIVE_COVENANT_UPGRADE_TARGET ",t.id," ",cost," ",roundi(screen.x)," ",roundi(screen.y))
	var best:=recommended_cell()
	if best.x>=0:
		print("SS_NATIVE_COVENANT_HINT ",battle.wave," ",selected_kind," ",battle.towers.size()," ",battle.gold)
		report_point("COVENANT_BEST",arena,arena.point(Vector2(best)))
func report_state()->void:
	var phase_key:="%s %d"%[battle.phase,battle.wave]
	if phase_key!=reported_phase:
		reported_phase=phase_key
		print("SS_NATIVE_COVENANT_PHASE ",phase_key," ",battle.gold," ",battle.lives," ",battle.wave if battle.phase in ["build","won"] else maxi(0,battle.wave-1))
		schedule_controls()
	if battle.phase=="build":
		var key:="%d:%s:%d:%d:%d:%d:%s"%[battle.wave,selected_kind,battle.gold,battle.towers.size(),cell.x,cell.y,str(battle.school_due())]
		if key!=reported_state:reported_state=key;schedule_controls()
	elif battle.phase=="wave" and not battle.enemies.is_empty():
		var target:Dictionary=battle.enemies[0]
		for e in battle.enemies:
			if e.type in SiegeBattle.BOSS_TYPES and e.hp>0:target=e;break
			if battle.threat_progress(e)>battle.threat_progress(target):target=e
		var p:=Vector2i(battle.point(target).round())
		if not arena.visible_cell(p):return
		if battle.hero_cd<=0 and battle.elapsed-move_report>.5 and battle.path_cells.has(p) and battle.hero_cell.distance_to(Vector2(p))>1.0:
			move_report=battle.elapsed;report_point("COVENANT_MOVE_TARGET",arena,arena.point(Vector2(p)))
		if battle.skill_cd<=0 and battle.elapsed-spell_report>.5:
			spell_report=battle.elapsed;report_point("COVENANT_SPELL_TARGET",arena,arena.point(Vector2(p)))

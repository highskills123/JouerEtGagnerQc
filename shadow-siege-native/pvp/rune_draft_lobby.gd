class_name SiegeRuneDraftLobby
extends Control
signal back_requested
signal private_requested(seed_id:int,hard:bool)
var catalog:Dictionary={}
var audio_bus:Node
var records:SiegeCustomRecords
var record_saved:bool=false
var battle:SiegeRuneDraftBattle
var arena:SiegeRuneDraftArena
var layout:VBoxContainer
var seed_entry:LineEdit
var today_button:Button
var daily_status:Label
var daily_seed_at_start:int=-1
var daily_saved:bool=false
var debrief:SiegeCustomDebrief
var story_button:Button
var heroic_button:Button
var play_button:Button
var private_button:Button
var classic_button:Button
var fusion_button:Button
var forge_map_row:HBoxContainer
var runeforge_button:Button
var spire_button:Button
var spire_selected:bool=false
var fusion_selected:bool=false
var fusion_aiming:bool=false
var fusion_anchor:=Vector2i(-1,-1)
var selection_intro:Label
var selection_summary:Label
var selection_art:SiegeRuneMapPreview
var heroic:bool=false
var seed_value:int=1
var challenge_loaded:bool=false
var paused:bool=false
var suspended:bool=false
var aiming:bool=false
var speed:float=1.0
var accumulator:float=0
var selected_kind:String="spirit"
var cell:=Vector2i(-1,-1)
var draft_row:HBoxContainer
var draft_label:Label
var draft_buttons:Dictionary={}
# Concise roles describe actual base guardian mechanics, not a ranking.
const DRAFT_ROLES={"frost":"SLOW","flame":"BURN","thunder":"CHAIN","nova":"AREA","bell":"DELAYED AREA","prism":"SHIELD BREAK","glacier":"SLOW COMBO","tide":"SLOW AREA","quill":"HERO MARK","exorcist":"SILENCE","etcher":"SKILL MARK","gale":"KNOCKBACK","sun":"ATTACK AURA","moon":"THIRD HIT","warder":"PROTECTION","weaver":"SKILL AURA","dial":"PUSH COMBO"}
var roster:ScrollContainer
var roster_row:HBoxContainer
var roster_buttons:Dictionary={}
var hud:Label
var solo_stats:Dictionary={}
var reported_solo_meters:String=""
var reported_forecast:String=""
var message_label:Label
var build_button:Button
var upgrade_button:Button
var sell_button:Button
var wave_button:Button
var spell_button:Button
var pause_button:Button
var speed_button:Button
var zoom_button:Button
var leave_dialog:ConfirmationDialog
var message:String=""
var debug_phase:String=""
var debug_state:String=""
var debug_fusion_generation:int=0
var debug_hint:String=""
var debug_tick:float=-100.0
func setup(data:Dictionary)->void:catalog=data
func _ready()->void:
	size_flags_vertical=Control.SIZE_EXPAND_FILL;records=SiegeCustomRecords.new()
	seed_value=SiegeCustomRecords.utc_daily_seed()
	show_selection()
func _process(delta:float)->void:advance(delta)
func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(audio_bus):audio_bus.stop_all()
		suspended=true;accumulator=0; if_valid_cancel()
	elif what==NOTIFICATION_APPLICATION_RESUMED:suspended=false;accumulator=0
func if_valid_cancel()->void:
	if is_instance_valid(arena):arena.cancel_gesture()
func box(bg:Color,edge:Color)->StyleBoxFlat:
	var s:=StyleBoxFlat.new();s.bg_color=bg;s.border_color=edge;s.set_border_width_all(1);s.set_corner_radius_all(10)
	s.content_margin_left=8;s.content_margin_right=8;s.content_margin_top=5;s.content_margin_bottom=5;return s
func label(caption:String,points:int=21)->Label:
	var l:=Label.new();l.text=caption;l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color",Color("#ede1f5"));l.add_theme_font_size_override("font_size",points);return l
func button(parent:Control,caption:String,callback:Callable,points:int=19,primary:bool=false)->Button:
	var b:=Button.new();b.text=caption;b.custom_minimum_size.y=50;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;b.add_theme_font_size_override("font_size",points)
	b.add_theme_stylebox_override("normal",box(Color("#433150") if primary else Color("#28263e"),Color("#dfbb82") if primary else Color("#8775a6")))
	b.add_theme_stylebox_override("pressed",box(Color("#57406d"),Color("#f2d4ad")));b.add_theme_stylebox_override("hover",box(Color("#3c3555"),Color("#c7aadf")))
	b.add_theme_stylebox_override("disabled",box(Color("#1f1d30"),Color("#4e475d")));b.add_theme_color_override("font_color",Color("#f6e8ff"))
	b.pressed.connect(callback);parent.add_child(b);return b
func clear_layout()->void:
	if is_instance_valid(layout):remove_child(layout);layout.queue_free()
	layout=VBoxContainer.new();layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layout.add_theme_constant_override("separation",7);add_child(layout)
func header(caption:String)->void:
	var row:=HBoxContainer.new();layout.add_child(row)
	var back:=button(row,"‹ BACK",request_back,17);back.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var title:=label(caption,24);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(title)
func show_selection()->void:
	battle=null;clear_layout();header("RUNE DRAFT / FUSION")
	selection_art=SiegeRuneMapPreview.new();selection_art.select_map(fusion_selected,spire_selected);selection_art.custom_minimum_size.y=280;selection_art.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(selection_art)
	selection_summary=label("",22);layout.add_child(selection_summary)
	selection_intro=label("Start with Blade and Spirit. Choose one of three cards each wave, then spend earned gold. Paste a challenge code to replay a run.",19);layout.add_child(selection_intro)
	var row:=HBoxContainer.new();layout.add_child(row)
	seed_entry=LineEdit.new();seed_entry.text=str(seed_value);seed_entry.max_length=24;seed_entry.placeholder_text="Seed / challenge code";seed_entry.size_flags_horizontal=Control.SIZE_EXPAND_FILL;seed_entry.custom_minimum_size.y=58;row.add_child(seed_entry)
	button(row,"NEW SEED",func():challenge_loaded=false;seed_value=randi_range(1,2147483646);seed_entry.text=str(seed_value);refresh_daily_status(),18)
	today_button=button(row,"TODAY UTC",func():challenge_loaded=false;seed_value=SiegeCustomRecords.utc_daily_seed();seed_entry.text=str(seed_value);refresh_daily_status(),18,true)
	daily_status=label("",18);daily_status.custom_minimum_size.y=44;layout.add_child(daily_status)
	seed_entry.text_changed.connect(seed_text_changed)
	row=HBoxContainer.new();layout.add_child(row)
	story_button=button(row,"STORY • 15 SHRINE",func():clear_challenge_selection();heroic=false;refresh_selection(),20);story_button.toggle_mode=true
	heroic_button=button(row,"HEROIC • 10 SHRINE",func():clear_challenge_selection();heroic=true;refresh_selection(),20);heroic_button.toggle_mode=true
	row=HBoxContainer.new();layout.add_child(row)
	classic_button=button(row,"CLASSIC DRAFT",func():clear_challenge_selection();fusion_selected=false;refresh_selection(),19,true)
	fusion_button=button(row,"RUNE FUSION",func():clear_challenge_selection();fusion_selected=true;refresh_selection(),19,true)
	classic_button.toggle_mode=true;fusion_button.toggle_mode=true
	classic_button.tooltip_text="Normal paid upgrades with earned in-game gold; solo and private duel."
	fusion_button.tooltip_text="Merge adjacent matching same-tier guardians; offline-only variant."
	forge_map_row=HBoxContainer.new();layout.add_child(forge_map_row)
	runeforge_button=button(forge_map_row,"RUNEFORGE • 16×10",func():clear_challenge_selection();spire_selected=false;refresh_selection(),17)
	spire_button=button(forge_map_row,"ASTRAL SPIRE • 10×16",func():clear_challenge_selection();spire_selected=true;refresh_selection(),17)
	runeforge_button.toggle_mode=true;spire_button.toggle_mode=true
	spire_button.tooltip_text="Portrait field, winding 41-cell route and tougher enemy waves."
	play_button=button(layout,"PLAY RUNE DRAFT",start,24,true);play_button.custom_minimum_size.y=70
	private_button=button(layout,"PRIVATE DUEL • LOCAL TEST",func():
		if apply_seed_entry() and not fusion_selected:private_requested.emit(seed_value,heroic),20)
	refresh_selection()
func selected_challenge_mode()->String:return ("spire" if spire_selected else "fusion") if fusion_selected else "draft"
func challenge_code()->String:return SiegeRuneChallengeCode.encode(selected_challenge_mode(),heroic,seed_value)
func seed_text_changed(value:String)->void:
	challenge_loaded=false
	var code:=SiegeRuneChallengeCode.decode(value)
	if not code.is_empty():
		load_challenge(code,false)
	else:
		var seed:=valid_numeric_seed(value)
		if seed>0:seed_value=seed
		refresh_daily_status()
func valid_numeric_seed(raw:String)->int:
	var value:=raw.strip_edges()
	if value.length()>10 or not value.is_valid_int():return 0
	var seed:=int(value)
	return seed if seed>=SiegeRuneChallengeCode.MIN_SEED and seed<=SiegeRuneChallengeCode.MAX_SEED else 0
func clear_challenge_selection()->void:
	if challenge_loaded and is_instance_valid(seed_entry):seed_entry.text=str(seed_value)
	challenge_loaded=false
func load_challenge(code:Dictionary,normalize:bool)->void:
	fusion_selected=code.mode!="draft";spire_selected=code.mode=="spire";heroic=bool(code.heroic);seed_value=int(code.seed)
	# Do not replace a partially typed valid code (e.g. seed 7) while
	# another digit is about to arrive. Normalize only on explicit play.
	if normalize:seed_entry.text=str(seed_value)
	challenge_loaded=true
	refresh_selection()
	if debug_android():print("SS_NATIVE_RUNE_CHALLENGE_LOADED ",challenge_code())
func apply_seed_entry()->bool:
	var value:=seed_entry.text.strip_edges()
	var code:=SiegeRuneChallengeCode.decode(value)
	if not code.is_empty():
		load_challenge(code,true);return true
	var numeric:=valid_numeric_seed(value)
	if numeric>0:
		seed_value=numeric;seed_entry.text=str(seed_value);return true
	daily_status.text="Invalid seed or challenge code • example SS1-A-H-738"
	return false
func selected_fusion_record()->String:
	return "fusion:"+("spire:" if spire_selected else "")+("heroic" if heroic else "story")
func refresh_daily_status()->void:
	if not is_instance_valid(daily_status) or not is_instance_valid(seed_entry):return
	var day:=SiegeCustomRecords.utc_daily_seed()
	if fusion_selected:
		var fusion_record:=records.get_record(selected_fusion_record())
		daily_status.text="%s • Best %d/8 • Most fusions %d"%["ASTRAL SPIRE" if spire_selected else "RUNEFORGE",int(fusion_record.best_waves),int(fusion_record.best_fusions)]
		if challenge_loaded:daily_status.text+=" • CODE READY"
		return
	var row:=records.get_record("draft:daily:heroic" if heroic else "draft:daily:story")
	var is_today:=(challenge_loaded or seed_entry.text.is_valid_int()) and seed_value==day
	var progress:="Best %d/8 • %d attempts"%[int(row.best_waves),int(row.plays)] if int(row.daily_seed)==day else "New daily challenge"
	daily_status.text=("UTC DAILY %d • "%day+progress) if is_today else ("CUSTOM SEED • today's UTC challenge %d"%day)
	if challenge_loaded:daily_status.text+=" • CODE READY"
func refresh_selection()->void:
	story_button.set_pressed_no_signal(not heroic);heroic_button.set_pressed_no_signal(heroic)
	classic_button.set_pressed_no_signal(not fusion_selected);fusion_button.set_pressed_no_signal(fusion_selected)
	forge_map_row.visible=fusion_selected
	runeforge_button.set_pressed_no_signal(not spire_selected);spire_button.set_pressed_no_signal(spire_selected)
	selection_art.select_map(fusion_selected,spire_selected)
	selection_summary.text="%d×%d • %d route cells • Eight waves"%[selection_art.extent.x,selection_art.extent.y,selection_art.cells.size()]
	play_button.text=("PLAY ASTRAL SPIRE" if spire_selected else "PLAY RUNE FUSION") if fusion_selected else "PLAY RUNE DRAFT"
	selection_intro.text="Forge two adjacent matching guardians of the same tier into a stronger guardian. Earn gold through combat, free the donor slot, and defend eight waves. Offline only. Paste a challenge code to replay." if fusion_selected else "Start with Blade and Spirit. Choose one of three cards each wave, then spend earned gold. Paste a challenge code to replay a run."
	if fusion_selected and spire_selected:selection_intro.text+=" Teal wells: +10% range. Violet runes: −10% attack interval. Sentinels renew their shield once."
	private_button.visible=not fusion_selected;private_button.disabled=fusion_selected
	today_button.text="TODAY'S SEED" if fusion_selected else "TODAY UTC"
	refresh_daily_status()
	if debug_android():report_selection.call_deferred()
func start()->void:
	if not apply_seed_entry():return
	seed_entry.release_focus();DisplayServer.virtual_keyboard_hide()
	battle=SiegeRuneFusionBattle.new(catalog,seed_value,heroic,spire_selected) if fusion_selected else SiegeRuneDraftBattle.new(catalog,seed_value,heroic)
	fusion_aiming=false;fusion_anchor=Vector2i(-1,-1)
	daily_seed_at_start=seed_value if not fusion_selected and seed_value==SiegeCustomRecords.utc_daily_seed() else -1;daily_saved=false;debrief=null
	if is_instance_valid(audio_bus):battle.combat_sound.connect(audio_bus.play_event)
	record_saved=false;debug_phase="";debug_state="";debug_fusion_generation+=1;debug_hint="";debug_tick=-100.0;paused=false;suspended=false;aiming=false;speed=1;accumulator=0;selected_kind="spirit";cell=Vector2i(-1,-1)
	message="Choose one guardian for the run. Then place towers on free tiles."
	clear_layout();header((("ASTRAL SPIRE" if spire_selected else "RUNE FUSION") if fusion_selected else "RUNEFORGE")+" • SEED %d"%seed_value)
	solo_stats.clear();reported_solo_meters="";reported_forecast=""
	var resources:=HBoxContainer.new();layout.add_child(resources)
	for key in ["gold","shrine","wave"]:solo_stats[key]=SiegeSoloHud.card(resources,key,key.to_upper(),true)
	hud=label("",20);layout.add_child(hud);hud.visible=battle is SiegeRuneFusionBattle
	draft_label=label("Choose one guardian",20);layout.add_child(draft_label)
	draft_row=HBoxContainer.new();layout.add_child(draft_row)
	var nav:=HBoxContainer.new();layout.add_child(nav)
	zoom_button=button(nav,"ZOOM +",func():arena.set_zoom((arena.zoom_index+1)%3);refresh(),17)
	speed_button=button(nav,"1× SPEED",func():speed=2.0 if speed==1.0 else 1.0;refresh(),17);SiegeSoloHud.action(speed_button,"speed",18)
	pause_button=button(nav,"PAUSE",func():paused=not paused;accumulator=0;refresh(),17);SiegeSoloHud.action(pause_button,"pause",18)
	arena=SiegeRuneDraftArena.new();arena.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(arena);arena.setup_battle(battle)
	if debug_android() and battle is SiegeRuneFusionBattle and arena.terrain.art!=null:
		print("SS_NATIVE_FUSION_ART ",arena.terrain.art.resource_path," ",arena.terrain.art.get_width()," ",arena.terrain.art.get_height()," ",battle.path.size())
	arena.cell_pressed.connect(select_cell);arena.camera_changed.connect(func():
		if is_instance_valid(zoom_button) and is_instance_valid(arena):zoom_button.text=["ZOOM +","ZOOM ++","OVERVIEW"][arena.zoom_index])
	var row:=HBoxContainer.new();layout.add_child(row)
	button(row,"‹",func():SiegeGuardianRosterPaging.page(roster,-1),22).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	roster=ScrollContainer.new();roster.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;roster.custom_minimum_size.y=78;roster.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(roster)
	roster_row=HBoxContainer.new();roster.add_child(roster_row)
	button(row,"›",func():SiegeGuardianRosterPaging.page(roster,1),22).size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var actions:=HBoxContainer.new();layout.add_child(actions)
	build_button=button(actions,"BUILD",buy,19,true);SiegeSoloHud.action(build_button,"build",20,true)
	upgrade_button=button(actions,"UPGRADE",upgrade,17);sell_button=button(actions,"SELL",sell,17);SiegeSoloHud.action(sell_button,"sell",18)
	SiegeGuardianTierFX.configure_upgrade_button(upgrade_button)
	wave_button=button(actions,"START WAVE",next_wave,19,true);SiegeSoloHud.action(wave_button,"wave",20,true)
	spell_button=button(actions,"SPELL",func():aiming=not aiming;message="Tap an actual enemy group." if aiming else "Aim cancelled.";refresh(),17);SiegeSoloHud.action(spell_button,"spell",18)
	message_label=label(message,18)
	# Reserve the two-line tactical caption, so an Astral rune selection
	# cannot shift the actual build action down/up under the player's thumb.
	message_label.custom_minimum_size.y=55;layout.add_child(message_label)
	rebuild_draft();rebuild_roster();refresh()
func rebuild_draft()->void:
	for n in draft_row.get_children():draft_row.remove_child(n);n.queue_free()
	draft_buttons.clear()
	for id in battle.offers:
		var spec:Dictionary=catalog.towers[id]
		var role:=str(DRAFT_ROLES.get(id,"GUARDIAN"))
		var c:=button(draft_row,"%s\n%s\n%d G"%[spec.name,role,int(spec.cost)],func():choose(id),17,true)
		c.custom_minimum_size.y=114;c.icon=arena.actors.guardian_texture({"kind":id,"pose":-1});c.expand_icon=true;c.add_theme_constant_override("icon_max_width",56)
		c.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		c.tooltip_text=guardian_detail(id)
		draft_buttons[id]=c
func guardian_detail(id:String)->String:
	var spec:Dictionary=catalog.towers[id]
	return "%s • %d gold to build\nBase damage %.1f • Range %.2f tiles • Interval %.2fs\n%s"%[spec.name,int(spec.cost),float(spec.damage),float(spec.range),float(spec.interval),str(spec.desc)]
func rebuild_roster()->void:
	for n in roster_row.get_children():roster_row.remove_child(n);n.queue_free()
	roster_buttons.clear()
	for id in battle.guardian_access:
		var c:=button(roster_row,"%s\n%d G"%[catalog.towers[id].name,int(catalog.towers[id].cost)],func():selected_kind=id;refresh(),17)
		c.tooltip_text=guardian_detail(id);c.toggle_mode=true;c.custom_minimum_size=Vector2(170,72);c.icon=arena.actors.guardian_texture({"kind":id,"pose":-1});c.expand_icon=true;c.add_theme_constant_override("icon_max_width",52);roster_buttons[id]=c
func choose(id:String)->void:
	if battle.choose_guardian(id):
		selected_kind=id;message="Drafted "+str(catalog.towers[id].name)+". Now build it with earned gold."
		if battle is SiegeRuneFusionBattle and battle.astral_spire and SiegeRuneFusionBattle.SPIRE_GUARD in battle.map.waveQueues[battle.wave]:
			(arena.actors as SiegeRuneDraftActors).prewarm_spire_guard()
			message+=" Starbound Sentinel: renews its shield once."
		if debug_android():print("SS_NATIVE_DRAFT_CHOICE ",battle.wave+1," ",id)
		rebuild_roster()
	refresh()
func select_cell(at:Vector2i)->void:
	if paused or suspended:return
	if fusion_aiming and battle is SiegeRuneFusionBattle:
		var b:=battle as SiegeRuneFusionBattle
		if b.fuse(fusion_anchor,at):
			cell=fusion_anchor;fusion_aiming=false;fusion_anchor=Vector2i(-1,-1)
			message="Fusion complete • Tier %d • Freed one guardian slot."%int(b.tower_at(cell).level)
			if debug_android():print("SS_NATIVE_FUSION_MERGED ",cell.x," ",cell.y," ",int(b.tower_at(cell).level)," ",b.fused_count," ",b.gold)
		else:
			cell=fusion_anchor;message="Choose a glowing adjacent matching guardian, or cancel."
		arena.selected=cell;refresh();return
	cell=at
	if aiming:
		if battle.cast(at):
			aiming=false;message="Shrine defender spell cast."
			if debug_android():print("SS_NATIVE_DRAFT_SPELL ",battle.wave," ",at.x," ",at.y)
		else:message="No eligible targets or cooldown."
	else:
		if battle is SiegeRuneFusionBattle:
			var neighbors:=(battle as SiegeRuneFusionBattle).fusion_neighbors(cell)
			message="Matching adjacent guardians: %d • Tap FUSE to combine."%neighbors.size() if not neighbors.is_empty() else "Place matching same-tier guardians next to each other."
			var rune:=(battle as SiegeRuneFusionBattle).spire_pad_caption(cell)
			if not rune.is_empty():message=rune+("\n"+message if not neighbors.is_empty() else "\nBuild here or fuse matching guardians.")
		else:message="Selected cell. Confirm BUILD, upgrade or sell."
	refresh()
	if debug_android():
		report_actual_build_target.call_deferred()
		report_actual_fuse_target.call_deferred()
# Actual eligible currently selected fusion action after native layout.
# The board can grow when a draft card is chosen; never use an older
# pre-draft anchor coordinate or a different selection's FUSE button.
func fusion_touch_target()->Dictionary:
	if not battle is SiegeRuneFusionBattle or battle.phase!="build" or fusion_aiming or not is_instance_valid(upgrade_button) or not upgrade_button.is_visible_in_tree() or upgrade_button.disabled or upgrade_button.text!="FUSE" or not get_viewport_rect().grow(.1).encloses(upgrade_button.get_global_rect()):return {}
	var b:=battle as SiegeRuneFusionBattle
	if b.fusion_neighbors(cell).is_empty():return {}
	return {"wave":b.wave,"count":b.towers.size(),"gold":b.gold,"fusions":b.fused_count,"cell":cell,"choice":b.chosen_this_wave,"center":upgrade_button.get_global_rect().get_center()}
func report_actual_fuse_target()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not debug_android():return
	var target:=fusion_touch_target()
	if target.is_empty() or str(target.choice).is_empty():return
	var p:=upgrade_button.get_screen_transform()*(upgrade_button.size*.5)
	print("SS_NATIVE_FUSION_ACTION_TARGET ",target.wave," ",target.count," ",target.gold," ",target.fusions," ",target.cell.x," ",target.cell.y," ",target.choice," ",debug_fusion_generation," ",roundi(p.x)," ",roundi(p.y))
func report_actual_build_target()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not debug_android() or not battle is SiegeRuneFusionBattle or battle.phase!="build" or not is_instance_valid(build_button) or not build_button.is_visible_in_tree() or build_button.disabled or not get_viewport_rect().encloses(build_button.get_global_rect()):return
	if not is_instance_valid(arena) or not arena.build_hint(cell):return
	var p:=build_button.get_screen_transform()*(build_button.size*.5)
	print("SS_NATIVE_FUSION_BUILD_TARGET ",battle.wave," ",battle.towers.size()," ",battle.gold," ",cell.x," ",cell.y," ",roundi(p.x)," ",roundi(p.y))
	report_controls.call_deferred()
func buy()->void:
	if fusion_aiming:return
	if battle.place(cell,selected_kind):
		(arena.actors as SiegeRuneDraftActors).prewarm_cast_family(selected_kind)
		message="Built "+str(catalog.towers[selected_kind].name)+"."
		if battle is SiegeRuneFusionBattle:
			var fusion:=battle as SiegeRuneFusionBattle
			var rune:=fusion.spire_pad_caption(cell)
			if not rune.is_empty():
				message+=" • "+rune
				if debug_android():
					var guardian:=fusion.tower_at(cell)
					print("SS_NATIVE_SPIRE_RUNE_BUILT ",fusion.spire_pad_kind(cell)," ",cell.x," ",cell.y," ",str(guardian.type)," ",fusion.gold," ",roundi(fusion.terrain_range_multiplier(cell)*1000)," ",roundi(fusion.terrain_interval_multiplier(cell)*1000))
		if debug_android():print("SS_NATIVE_DRAFT_BUILT ",selected_kind," ",battle.towers.size()," ",battle.gold)
	else:message="Choose a legal free cell and enough gold."
	refresh()
func upgrade()->void:
	if battle is SiegeRuneFusionBattle:
		if fusion_aiming:
			fusion_aiming=false;fusion_anchor=Vector2i(-1,-1);message="Fusion cancelled."
		elif not (battle as SiegeRuneFusionBattle).fusion_neighbors(cell).is_empty():
			fusion_aiming=true;fusion_anchor=cell;message="Tap a glowing matching guardian to fuse into this anchor."
			if debug_android():print("SS_NATIVE_FUSION_AIM ",cell.x," ",cell.y," ",int((battle as SiegeRuneFusionBattle).fused_count))
		refresh()
		if debug_android():report_controls.call_deferred()
		return
	if battle.phase=="build" and battle.upgrade(cell):message="Guardian upgraded."
	refresh()
func sell()->void:
	if fusion_aiming:return
	if battle.phase=="build" and battle.sell(cell):message="Guardian sold."
	refresh()
func next_wave()->void:
	if battle.phase in ["won","lost"]:show_selection();return
	if fusion_aiming:return
	if battle.begin_wave():paused=false;aiming=false;accumulator=0;message="Defend Runeforge!"
	refresh()
func advance(delta:float)->void:
	if battle==null or paused or suspended or battle.phase!="wave":return
	accumulator+=clampf(delta,0,.25)*speed;var steps:=0
	while accumulator>=1.0/30.0 and steps<16 and battle.phase=="wave":
		accumulator-=1.0/30.0;steps+=1;battle.step(1.0/30.0)
	if steps==0:return
	if battle.phase=="build":rebuild_draft();message="Wave cleared. Choose the next guardian."
	if battle.phase in ["won","lost"]:
		message=("VICTORY" if battle.phase=="won" else "DEFEAT")+" • %d/%d shrine • %d KOs"%[battle.lives,battle.max_lives,battle.kills]
		record_saved=records.record_fusion(battle as SiegeRuneFusionBattle) if battle is SiegeRuneFusionBattle else records.record_draft(battle)
		if daily_seed_at_start>=0:daily_saved=records.record_draft_daily(battle,daily_seed_at_start)
		if daily_saved:message+=" • Daily record saved."
		elif record_saved:message+=" • Personal record saved."
		show_debrief()
		if debug_android():
			var result:Dictionary={"phase":battle.phase,"seed":seed_value,"heroic":heroic,"waves":battle.wave,"lives":battle.lives,"kills":battle.kills,"drafted":battle.drafted,"recorded":record_saved}
			if battle is SiegeRuneFusionBattle:
				result.fused=int((battle as SiegeRuneFusionBattle).fused_count)
				result.map="spire" if (battle as SiegeRuneFusionBattle).astral_spire else "runeforge"
				if (battle as SiegeRuneFusionBattle).astral_spire:
					result.sentinels_spawned=int((battle as SiegeRuneFusionBattle).spire_guards_spawned)
					result.sentinel_renewals=int((battle as SiegeRuneFusionBattle).spire_guard_renewals)
				print("SS_NATIVE_FUSION_RESULT ",JSON.stringify(result))
			else:print("SS_NATIVE_DRAFT_RESULT ",JSON.stringify(result))
	refresh()
func show_debrief()->void:
	if is_instance_valid(debrief) or battle.phase not in ["won","lost"]:return
	var cleared:=battle.wave if battle.phase=="won" else maxi(0,battle.wave-1)
	debrief=SiegeCustomDebrief.new();arena.add_child(debrief)
	var fusion:=battle is SiegeRuneFusionBattle
	var mode:="UTC DAILY" if daily_seed_at_start>=0 else "CUSTOM SEED"
	if fusion:mode="FUSION • %d MERGES • SEED"%int((battle as SiegeRuneFusionBattle).fused_count)
	debrief.present((("ASTRAL SPIRE" if (battle as SiegeRuneFusionBattle).astral_spire else "RUNE FUSION") if fusion else "RUNE DRAFT")+" • "+("HEROIC" if heroic else "STORY"),"%d/8 WAVES • %d/%d SHRINE"%[cleared,battle.lives,battle.max_lives],"%s %d • %d KOs%s"%[mode,seed_value,battle.kills," • DAILY SAVED" if daily_saved else (" • RECORD SAVED" if record_saved else "")],battle.phase=="won",arena.terrain.art,challenge_code())
	if debug_android():report_challenge_touch.call_deferred()
func report_challenge_touch()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if not is_instance_valid(debrief) or not is_instance_valid(debrief.copy_challenge_button) or not debrief.copy_challenge_button.is_visible_in_tree() or not get_viewport_rect().grow(.1).encloses(debrief.copy_challenge_button.get_global_rect()):return
	report_point("DRAFT_COPY_CHALLENGE",debrief.copy_challenge_button)
func refresh()->void:
	if battle==null or not is_instance_valid(arena):return
	arena.fusion_anchor=fusion_anchor if fusion_aiming else Vector2i(-1,-1)
	arena.refresh_battle()
	solo_stats.gold.label.text="GOLD %d"%battle.gold
	solo_stats.shrine.label.text="SHRINE %d/%d"%[battle.lives,battle.max_lives]
	solo_stats.wave.label.text="WAVE %d/8"%battle.wave
	SiegeSoloHud.meters(solo_stats,battle)
	hud.visible=battle is SiegeRuneFusionBattle
	if battle is SiegeRuneFusionBattle:hud.text="FORGED %d • SLOTS %d/%d"%[int((battle as SiegeRuneFusionBattle).fused_count),battle.towers.size(),battle.guardian_capacity]
	if debug_android() and solo_stats.gold.label.is_visible_in_tree():
		var cleared:=clampi(battle.wave-(1 if battle.phase in ["wave","lost"] else 0),0,8)
		var stats_key:="%d %d %d 8"%[battle.lives,battle.max_lives,cleared]
		if stats_key!=reported_solo_meters:reported_solo_meters=stats_key;print("SS_NATIVE_DRAFT_HUD_METERS ",stats_key);print("SS_NATIVE_DRAFT_HUD_VALUES ",stats_key," ",SiegeSoloHud.evidence(solo_stats))
	var preparing:=battle.phase=="build";var selecting:=preparing and battle.chosen_this_wave.is_empty()
	draft_row.visible=selecting
	draft_label.text="DRAFT %d/8 • CHOOSE ONE"%[battle.wave+1] if selecting else ("DRAFTED • "+str(catalog.towers[battle.chosen_this_wave].name) if not battle.chosen_this_wave.is_empty() else "DRAFT COMPLETE")
	var next:=battle.next_wave_forecast()
	var forecast_text:=""
	if not next.is_empty():
		forecast_text=" • %d FOES"%next.total
		if not next.bosses.is_empty():forecast_text+=" • %d BOSS%s"%[next.bosses.size(),"ES" if next.bosses.size()!=1 else ""]
		elif not next.threats.is_empty():forecast_text+=" • SENTINEL"
		draft_label.text+=forecast_text
		draft_label.tooltip_text="Next wave %d • %d enemies"%[next.wave,next.total]
		if not next.bosses.is_empty():draft_label.tooltip_text+=" • "+", ".join(next.bosses)
		if not next.threats.is_empty():draft_label.tooltip_text+=" • "+", ".join(next.threats)+" (restores shield once)"
		if debug_android():
			var key:="%d %d %d %d"%[next.wave,next.total,next.bosses.size(),next.threats.size()]
			if reported_forecast!=key:reported_forecast=key;print("SS_NATIVE_DRAFT_FORECAST ",key)
	else:draft_label.tooltip_text=""
	var forecast_tint:=Color("#ffda88") if not next.is_empty() and (not next.bosses.is_empty() or not next.threats.is_empty()) else Color("#ede1f5")
	if draft_label.get_theme_color("font_color")!=forecast_tint:draft_label.add_theme_color_override("font_color",forecast_tint)
	for id in roster_buttons:roster_buttons[id].set_pressed_no_signal(id==selected_kind)
	var t:=battle.tower_at(cell)
	build_button.disabled=fusion_aiming or not preparing or not arena.build_hint(cell) or battle.gold<int(catalog.towers[selected_kind].cost) or battle.towers.size()>=battle.guardian_capacity
	build_button.text="BUILD %d G"%int(catalog.towers[selected_kind].cost)
	upgrade_button.disabled=not preparing or t.is_empty() or battle.upgrade_price(cell)<0 or battle.gold<battle.upgrade_price(cell)
	if battle is SiegeRuneFusionBattle:
		var eligible:bool=not (battle as SiegeRuneFusionBattle).fusion_neighbors(cell).is_empty()
		upgrade_button.text="CANCEL" if fusion_aiming else "FUSE"
		upgrade_button.disabled=not preparing or (not fusion_aiming and not eligible)
		SiegeGuardianTierFX.update_upgrade_icon(upgrade_button,t.get("level"),0,eligible and not fusion_aiming)
	else:
		SiegeGuardianTierFX.update_upgrade_icon(upgrade_button,t.get("level"),battle.upgrade_price(cell),preparing and not t.is_empty())
	sell_button.disabled=fusion_aiming or not preparing or t.is_empty()
	wave_button.disabled=fusion_aiming or battle.phase=="wave" or selecting
	wave_button.text="NEW RUN" if battle.phase in ["won","lost"] else ("FIGHTING" if battle.phase=="wave" else "START WAVE")
	spell_button.disabled=battle.phase!="wave" or paused or battle.skill_cd>0
	spell_button.text="CANCEL AIM" if aiming else "SPELL"+(" %ds"%ceili(battle.skill_cd) if battle.skill_cd>0 else "")
	pause_button.disabled=battle.phase!="wave";pause_button.text="RESUME" if paused else "PAUSE"
	speed_button.text="%d× SPEED"%int(speed);zoom_button.text="OVERVIEW" if arena.zoom_index==2 else "ZOOM +"
	message_label.text=message if battle.boss_status().is_empty() else battle.boss_status()
	if fusion_aiming:
		var preview:=arena.fusion_aim_preview()
		if not preview.is_empty():
			message_label.text="Tier %d • New range %.1f • Tap matching donor"%[int(preview.tier),float(preview.range_after)]
			if message.begins_with("Choose a glowing"):message_label.text="Invalid donor • "+message_label.text
			if int(preview.donor_count)==1:
				message_label.text+="\nRoute cells %d → %d • +%d gain / −%d loss"%[int(preview.before_cells),int(preview.after_cells),preview.gained.size(),preview.lost.size()]
			else:message_label.text+="\n%d eligible donors • 1 slot freed"%int(preview.donor_count)
			message_label.tooltip_text="Teal marks the surviving guardian's range. When a single donor is eligible, teal dots gain coverage and orange rings lose coverage. Coverage counts route cells in range, not guaranteed damage."
		else:message_label.tooltip_text=""
	else:message_label.tooltip_text=""
	if debug_android():report_state()
func request_back()->void:
	if battle==null or battle.phase in ["won","lost"]:back_requested.emit();return
	if is_instance_valid(leave_dialog):return
	var prior:=paused;paused=true;leave_dialog=ConfirmationDialog.new();leave_dialog.title=("Leave Astral Spire?" if fusion_selected and spire_selected else ("Leave Rune Fusion?" if fusion_selected else "Leave Rune Draft?"));leave_dialog.dialog_text="Your current run will be discarded.";add_child(leave_dialog)
	leave_dialog.confirmed.connect(func():back_requested.emit())
	leave_dialog.canceled.connect(func():paused=prior;leave_dialog.queue_free();leave_dialog=null)
	leave_dialog.popup_centered()

func debug_android()->bool:return OS.is_debug_build() and OS.has_feature("android")
func report_point(name:String,c:Control,local:Vector2=Vector2(-1,-1))->void:
	if not is_instance_valid(c) or not c.is_visible_in_tree():return
	var p:=c.get_screen_transform()*(c.size*.5 if local.x<0 else local)
	print("SS_NATIVE_TOUCH ",name," ",roundi(p.x)," ",roundi(p.y))
func report_selection()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if battle!=null:return
	report_point("DRAFT_CLASSIC",classic_button);report_point("DRAFT_FUSION",fusion_button);report_point("DRAFT_RUNEFORGE",runeforge_button);report_point("DRAFT_SPIRE",spire_button);report_point("DRAFT_SEED",seed_entry);report_point("DRAFT_TODAY",today_button);report_point("DRAFT_STORY",story_button);report_point("DRAFT_HEROIC",heroic_button);report_point("DRAFT_PLAY",play_button);report_point("DRAFT_PRIVATE",private_button)
	var target:=selection_play_target()
	if not target.is_empty():
		var p:=play_button.get_screen_transform()*(play_button.size*.5)
		print("SS_NATIVE_RUNE_PLAY_TARGET ",target.mode," ",target.difficulty," ",target.cells," ",roundi(p.x)," ",roundi(p.y))
# Real current visible native action; no stale coordinates from an earlier
# map or difficulty selection, especially after the portrait art reflows.
func selection_play_target()->Dictionary:
	if battle!=null or not is_instance_valid(play_button) or not is_instance_valid(selection_art) or not play_button.is_visible_in_tree() or play_button.disabled or not get_viewport_rect().grow(.1).encloses(play_button.get_global_rect()):return {}
	return {"mode":("spire" if spire_selected else "fusion") if fusion_selected else "draft","difficulty":"heroic" if heroic else "story","cells":selection_art.cells.size(),"center":play_button.get_global_rect().get_center()}
func report_controls()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if battle==null or not is_instance_valid(arena):return
	if solo_stats.size()==3 and solo_stats.values().all(func(card):return card.icon.is_visible_in_tree() and card.icon.size.x>=22):
		print("SS_NATIVE_DRAFT_HUD_ART ",solo_stats.gold.icon.texture.resource_path," ",solo_stats.shrine.icon.texture.resource_path," ",solo_stats.wave.icon.texture.resource_path)
	if build_button.icon!=null and wave_button.icon!=null and spell_button.icon!=null and [build_button,wave_button,spell_button,sell_button,pause_button,speed_button].all(func(control):return get_viewport_rect().grow(.1).encloses(control.get_global_rect())):
		print("SS_NATIVE_DRAFT_ACTION_ART ",build_button.icon.resource_path," ",wave_button.icon.resource_path," ",spell_button.icon.resource_path)
	for id in draft_buttons:report_point("DRAFT_OFFER_"+str(id).to_upper(),draft_buttons[id])
	for id in roster_buttons:
		if roster.get_global_rect().encloses(roster_buttons[id].get_global_rect()):report_point("DRAFT_ROSTER_"+str(id).to_upper(),roster_buttons[id])
	report_point("DRAFT_BUILD",build_button);report_point("DRAFT_WAVE",wave_button);report_point("DRAFT_SPELL",spell_button)
	if battle is SiegeRuneFusionBattle:
		var portrait:=arena.spire_view_evidence()
		if not portrait.is_empty():
			print("SS_NATIVE_SPIRE_VIEW ",int(portrait.board_w)," ",int(portrait.board_h)," ",int(portrait.view_w)," ",int(portrait.view_h)," ",int(portrait.route))
		report_point("DRAFT_FUSE",upgrade_button)
		if fusion_aiming:
			for donor in (battle as SiegeRuneFusionBattle).fusion_neighbors(fusion_anchor):
				if arena.visible_cell(donor):report_point("FUSION_DONOR_%d_%d"%[donor.x,donor.y],arena,arena.point(Vector2(donor)))
func recommended_cell()->Vector2i:
	if battle==null or battle.phase!="build" or battle.gold<int(catalog.towers[selected_kind].cost) or battle.towers.size()>=battle.guardian_capacity:return Vector2i(-1,-1)
	var best:=Vector2i(-1,-1);var score:float=-1;var reach:float=catalog.towers[selected_kind].range
	for x in range(battle.board_extent().x):
		for y in range(battle.board_extent().y):
			var p:=Vector2i(x,y)
			if not arena.build_hint(p) or not arena.visible_cell(p):continue
			var hits:float=0
			var candidate_reach:=reach
			var candidate_interval:=1.0
			if battle is SiegeRuneFusionBattle and battle.astral_spire:
				candidate_reach*=battle.terrain_range_multiplier(p)
				candidate_interval=battle.terrain_interval_multiplier(p)
			for point in battle.path:
				if Vector2(p).distance_to(point)<=candidate_reach:hits+=1
			hits/=candidate_interval
			if battle is SiegeRuneFusionBattle:
				for delta in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
					var neighbor:=battle.tower_at(p+delta)
					if not neighbor.is_empty() and neighbor.type==selected_kind and int(neighbor.level)==1:hits+=3
			if hits>score:score=hits;best=p
	return best
func report_fusion_ready(generation:int)->void:
	await get_tree().process_frame;await get_tree().process_frame
	if generation!=debug_fusion_generation or not battle is SiegeRuneFusionBattle or battle.phase!="build" or not is_instance_valid(arena):return
	var b:=battle as SiegeRuneFusionBattle
	# Choosing a guardian hides the draft row and reflows the board. A
	# pre-choice group must never authorize a post-choice anchor touch.
	var choice:=b.chosen_this_wave
	if choice.is_empty():return
	print("SS_NATIVE_FUSION_BUILD_STATE ",b.wave," ",b.towers.size()," ",b.gold," ",b.fused_count," ",choice," ",generation)
	if not fusion_aiming:
		for t in b.towers:
			var at:=Vector2i(t.cell)
			var neighbors:=b.fusion_neighbors(at)
			if not arena.visible_cell(at) or not neighbors.any(func(n):return arena.visible_cell(n)):continue
			print("SS_NATIVE_FUSION_PAIR ",b.wave," ",b.towers.size()," ",b.gold," ",b.fused_count," ",at.x," ",at.y," ",choice," ",generation)
			report_point("FUSION_PAIR_ANCHOR",arena,arena.point(Vector2(at)))
			break
	print("SS_NATIVE_FUSION_BUILD_END ",b.wave," ",b.towers.size()," ",b.gold," ",b.fused_count," ",choice," ",generation)
func report_state()->void:
	var phase_key:="%s %d"%[battle.phase,battle.wave]
	if phase_key!=debug_phase:
		debug_phase=phase_key;print("SS_NATIVE_DRAFT_PHASE ",phase_key," ",battle.gold," ",seed_value)
		report_controls.call_deferred()
	var key:="%s:%s:%d:%d:%s"%[phase_key,selected_kind,battle.gold,battle.towers.size(),battle.chosen_this_wave]
	if key!=debug_state:
		debug_state=key;report_controls.call_deferred()
		report_hint.call_deferred()
		if battle is SiegeRuneFusionBattle:debug_fusion_generation+=1;report_fusion_ready.call_deferred(debug_fusion_generation)
	if battle.phase=="wave" and battle.skill_cd<=0 and battle.elapsed-debug_tick>.4 and not battle.enemies.is_empty():
		debug_tick=battle.elapsed;var target:Dictionary=battle.enemies[0]
		for e in battle.enemies:
			if e.progress>target.progress:target=e
		var p:=Vector2i(battle.point(target).round())
		if arena.visible_cell(p):report_point("DRAFT_SPELL_TARGET",arena,arena.point(Vector2(p)))

func report_hint()->void:
	await get_tree().process_frame;await get_tree().process_frame
	if battle==null or not is_instance_valid(arena):return
	var pad:=recommended_cell()
	if pad.x>=0:
		print("SS_NATIVE_DRAFT_HINT ",selected_kind," ",battle.towers.size()," ",battle.gold)
		report_point("DRAFT_BEST",arena,arena.point(Vector2(pad)))

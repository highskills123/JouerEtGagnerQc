extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func tap(a:SiegeRuneDraftArena,cell:Vector2i)->void:
	var input:=InputEventScreenTouch.new();input.index=0;input.position=a.point(Vector2(cell));input.pressed=true;a._gui_input(input);input.pressed=false;a._gui_input(input)
func best(b:SiegeRuneDraftBattle,kind:String)->Vector2i:
	var r:float=b.data.towers[kind].range;var best_cell:=Vector2i(-1,-1);var score:float=-1
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var cell:=Vector2i(x,y)
			if b.path_cells.has(cell) or not b.tower_at(cell).is_empty():continue
			var seen:float=0
			for p in b.path:
				if Vector2(cell).distance_to(p)<=r:seen+=1
			if seen>score:score=seen;best_cell=cell
	return best_cell
func build(l:SiegeRuneDraftLobby,id:String)->void:
	var b:=l.battle
	if b.gold<int(b.data.towers[id].cost) or b.towers.size()>=b.guardian_capacity:return
	var p:=best(b,id)
	if p.x<0:return
	l.roster_buttons[id].pressed.emit();tap(l.arena,p)
	var before:=b.towers.size()
	assert(not l.build_button.disabled);l.build_button.pressed.emit();assert(b.towers.size()==before+1 and l.upgrade_button.icon==SiegeGuardianTierFX.badge_icon(2))
func play(scene:Node,hard:bool,seed_id:int)->void:
	var l:SiegeRuneDraftLobby=scene.rune_draft_lobby
	l.seed_entry.text=str(seed_id)
	var before_wins:int=l.records.get_record("draft:heroic" if hard else "draft:story").wins
	if hard:l.heroic_button.pressed.emit()
	else:l.story_button.pressed.emit()
	l.play_button.pressed.emit();await process_frame;await process_frame
	var b:=l.battle;assert(b.heroic==hard and b.seed_value==seed_id and l.wave_button.disabled and l.draft_buttons.size()==3)
	var view:Rect2=scene.get_viewport_rect()
	assert(view.encloses(l.arena.get_global_rect()) and view.encloses(l.wave_button.get_global_rect()) and view.encloses(l.draft_row.get_global_rect()))
	var actual_casts:=0;var saw_art:=false
	for w in range(8):
		assert(b.phase=="build" and l.draft_buttons.size()==3 and l.wave_button.disabled)
		await process_frame;await process_frame
		var pick:=b.offers[0]
		for kind in b.offers:
			if kind in ["prism","thunder","flame","frost","glacier","nova"]:pick=kind;break
		for id in b.offers:
			var card:Button=l.draft_buttons[id];var spec:Dictionary=b.data.towers[id]
			assert(card.icon!=null and SiegeRuneDraftLobby.DRAFT_ROLES.has(id) and card.text.contains(SiegeRuneDraftLobby.DRAFT_ROLES[id]) and card.text.contains("%d G"%spec.cost))
			assert(card.tooltip_text.contains("Base damage %.1f"%float(spec.damage)) and card.tooltip_text.contains(str(spec.desc)) and view.encloses(card.get_global_rect()))
			var font:=card.get_theme_font("font");var font_size:=card.get_theme_font_size("font_size")
			var inner_width:=card.size.x-card.get_theme_stylebox("normal").get_minimum_size().x-card.get_theme_constant("icon_max_width")-card.get_theme_constant("h_separation")
			for line in card.text.split("\n"):assert(font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x<=inner_width,"%s width %.0f > %.0f"%[line,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x,inner_width])
		var gold_before:=b.gold
		assert(l.draft_buttons[pick].icon!=null)
		l.draft_buttons[pick].pressed.emit();await process_frame
		assert(not l.wave_button.disabled and not l.draft_row.visible and l.roster_buttons.has(pick) and b.gold==gold_before and l.roster_buttons[pick].tooltip_text==l.guardian_detail(pick))
		for id in [pick,"spirit","blade"]:build(l,id)
		if b.towers.size()<5:
			while b.gold>=125 and b.towers.size()<5:build(l,"spirit")
		else:
			for t in b.towers:
				var price:=b.upgrade_price_for_tower(t)
				if price>0 and price<=b.gold:
					tap(l.arena,t.cell);l.upgrade_button.pressed.emit()
		l.wave_button.pressed.emit();assert(b.phase=="wave")
		if w==0:
			l.pause_button.pressed.emit();var prior:=b.elapsed
			for i in range(10):l.advance(.15)
			assert(is_equal_approx(b.elapsed,prior));l.pause_button.pressed.emit()
		for i in range(6000):
			if b.skill_cd<=0 and not b.enemies.is_empty():
				var e:Dictionary=b.enemies[0]
				for other in b.enemies:
					if other.progress>e.progress:e=other
				if (b.enemies.size()>=2 or e.type in SiegeBattle.BOSS_TYPES) and not l.spell_button.disabled:
					l.spell_button.pressed.emit();tap(l.arena,Vector2i(b.point(e).round()))
					if b.skill_cd>0:actual_casts+=1
			l.advance(1.0/30.0)
			for e in l.arena.state.enemies:
				if e.kind in ["tempest","archivist","sovereign"] and l.arena.actors.enemy_texture(e)!=null:saw_art=true
			if b.phase!="wave":break
		if b.phase=="lost":break
	assert(b.phase=="won" and b.lives>0 and b.drafted.size()==8 and actual_casts>0 and saw_art and l.record_saved)
	var key:="draft:heroic" if hard else "draft:story";var r:=l.records.get_record(key)
	assert(r.wins==before_wins+1 and r.best_waves==8 and r.best_lives>=b.lives and not l.records.record_draft(b))
	await process_frame;await process_frame
	assert(is_instance_valid(l.debrief) and view.encloses(l.debrief.get_global_rect()) and l.debrief.result_text.contains(str(seed_id)))
	if seed_id==SiegeCustomRecords.utc_daily_seed():
		assert(l.daily_saved and l.records.get_record("draft:daily:story").best_waves==8 and l.debrief.detail.text.contains("UTC DAILY"))
		assert(not l.records.record_draft_daily(b,seed_id))
	else:assert(not l.daily_saved)
	print("RUNE DRAFT UI REAL ",hard," seed ",seed_id," ",b.lives,"/",b.max_lives," shrine, ",actual_casts," actual spell taps, eight legal draft selections")
	l.wave_button.pressed.emit();await process_frame
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var old:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	var entry:=find_button(scene,"RUNE DRAFT")
	assert(entry!=null and scene.get_viewport_rect().encloses(entry.get_global_rect()))
	entry.pressed.emit();await process_frame;await process_frame
	await play(scene,false,738);await play(scene,true,972)
	var l:SiegeRuneDraftLobby=scene.rune_draft_lobby;var day:=SiegeCustomRecords.utc_daily_seed();l.today_button.pressed.emit();assert(l.seed_entry.text==str(day) and l.daily_status.text.contains("UTC DAILY"))
	await play(scene,false,day)
	assert(l.daily_status.text.contains("Best 8/8"))
	assert(scene.campaign.export_backup()==old)
	scene.handle_native_back();await process_frame;assert(scene.custom_games_open)
	find_button(scene,"PERSONAL BESTS").pressed.emit();await process_frame;await process_frame
	assert(scene.custom_journal.row_labels.size()==3 and scene.custom_journal.caption("draft:heroic").contains("HEROIC"))
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_RUNE_DRAFT_LOBBY PASS native seeded eight-wave mode, legal paid builds/upgrade/actual spells and isolated personal records")
	quit()

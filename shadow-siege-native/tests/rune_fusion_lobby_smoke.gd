extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var found:=find_button(child,caption)
		if found!=null:return found
	return null
func tap(a:SiegeRuneDraftArena,cell:Vector2i)->void:
	var event:=InputEventScreenTouch.new();event.index=0;event.position=a.point(Vector2(cell));event.pressed=true;a._gui_input(event);event.pressed=false;a._gui_input(event)
func best(b:SiegeRuneFusionBattle,kind:String)->Vector2i:
	var r:=float(b.data.towers[kind].range);var at:=Vector2i(-1,-1);var high:float=-1
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var p:=Vector2i(x,y)
			if b.path_cells.has(p) or not b.tower_at(p).is_empty():continue
			var score:float=0
			for target in b.path:
				if Vector2(p).distance_to(target)<=r:score+=1
			for offset in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var neighbor:=b.tower_at(p+offset)
				if not neighbor.is_empty() and neighbor.type==kind and int(neighbor.level)==1:score+=3
			if score>high:at=p;high=score
	return at
func place(l:SiegeRuneDraftLobby,kind:String,at:Vector2i)->void:
	var before:=l.battle.towers.size()
	l.roster_buttons[kind].pressed.emit();tap(l.arena,at)
	assert(not l.build_button.disabled)
	l.build_button.pressed.emit();assert(l.battle.towers.size()==before+1)
func try_fuse(l:SiegeRuneDraftLobby,check_cancel:bool=false)->bool:
	var b:=l.battle as SiegeRuneFusionBattle
	for t in b.towers.duplicate():
		var donors:=b.fusion_neighbors(t.cell)
		if donors.is_empty():continue
		var before:=b.towers.size();var money:=b.gold;var tier:=int(t.level);var target:=Vector2i(t.cell);var old_fusions:=b.fused_count
		tap(l.arena,target);await process_frame;await process_frame
		var action:=l.fusion_touch_target()
		assert(not action.is_empty() and action.wave==b.wave and action.count==before and action.gold==money and action.fusions==old_fusions and action.cell==target and action.choice==b.chosen_this_wave and l.upgrade_button.get_global_rect().has_point(action.center))
		var press:=InputEventMouseButton.new();press.button_index=MOUSE_BUTTON_LEFT;press.global_position=action.center;press.position=action.center;press.pressed=true
		root.push_input(press,true);press.pressed=false;root.push_input(press,true)
		await process_frame
		assert(l.fusion_aiming and l.arena.fusion_anchor==target and l.build_button.disabled and l.wave_button.disabled and l.sell_button.disabled)
		var preview:=l.arena.fusion_aim_preview()
		assert(preview.tier==tier+1 and preview.donor_count==donors.size() and l.message_label.text.contains("New range"))
		if donors.size()==1:assert(l.message_label.text.contains("Route cells %d → %d"%[preview.before_cells,preview.after_cells]))
		else:assert(not preview.has("lost") and not preview.has("before_cells") and l.message_label.text.contains("%d eligible donors"%donors.size()))
		assert(b.gold==money and b.towers.size()==before and b.fused_count==old_fusions)
		if check_cancel:
			tap(l.arena,target)
			assert(l.fusion_aiming and l.cell==target and b.fused_count==old_fusions)
			l.upgrade_button.pressed.emit();assert(not l.fusion_aiming and b.towers.size()==before)
			assert(l.arena.fusion_aim_preview().is_empty() and not l.message_label.text.contains("New range"))
			l.upgrade_button.pressed.emit()
		tap(l.arena,donors[0])
		assert(not l.fusion_aiming and b.fused_count==old_fusions+1 and b.towers.size()==before-1 and b.gold==money and b.tower_at(target).level==tier+1 and b.tower_at(donors[0]).is_empty())
		assert(is_equal_approx(b.guardian_range(b.tower_at(target)),preview.range_after) and l.arena.fusion_aim_preview().is_empty())
		var fx:=l.arena.current_fusion_fx()
		assert(fx.anchor==target and fx.donor==donors[0] and int(fx.tier)==tier+1 and fx.serial==old_fusions+1)
		var before_fx:=b.gold;l.arena.advance_fusion_fx(.5)
		assert(l.arena.current_fusion_fx().age==fx.age and b.gold==before_fx) # unseen flashes do not expire
		for i in range(6):l.arena.fusion_rendered=true;l.arena.advance_fusion_fx(.18)
		assert(l.arena.current_fusion_fx().is_empty() and b.gold==before_fx)
		return true
	return false
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var stable:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	find_button(scene,"RUNE DRAFT").pressed.emit();await process_frame;await process_frame
	var l:SiegeRuneDraftLobby=scene.rune_draft_lobby;var view:Rect2=scene.get_viewport_rect()
	assert(not l.fusion_selected and l.private_button.visible and view.encloses(l.fusion_button.get_global_rect()) and l.selection_art.texture.resource_path==SiegeRuneDraftTerrain.DRAFT_ART)
	assert(l.classic_button.button_pressed and not l.fusion_button.button_pressed and l.classic_button.text=="CLASSIC DRAFT" and l.fusion_button.text=="RUNE FUSION")
	l.fusion_button.pressed.emit();assert(l.fusion_selected and not l.private_button.visible and l.play_button.text=="PLAY RUNE FUSION" and l.selection_art.texture.resource_path==SiegeRuneDraftTerrain.FUSION_ART)
	assert(l.fusion_button.button_pressed and not l.classic_button.button_pressed)
	l.fusion_button.pressed.emit();assert(l.fusion_selected)
	l.classic_button.pressed.emit();assert(not l.fusion_selected and l.private_button.visible and l.classic_button.button_pressed)
	l.fusion_button.pressed.emit();assert(l.fusion_selected)
	await process_frame;assert(view.encloses(l.play_button.get_global_rect()) and view.encloses(l.fusion_button.get_global_rect()) and view.encloses(l.classic_button.get_global_rect()))
	l.seed_entry.text="738";l.story_button.pressed.emit();l.play_button.pressed.emit();await process_frame;await process_frame
	var b:=l.battle as SiegeRuneFusionBattle
	assert(b!=null and l.hud.text.contains("FORGED 0") and b.guardian_capacity==16)
	assert(l.solo_stats.gold.label.text.contains(str(b.gold)) and l.solo_stats.shrine.meter.value==1.0 and l.solo_stats.wave.meter.value==0.0 and SiegeSoloHud.evidence(l.solo_stats)=="1000 0")
	for entry in [[l.build_button,"build"],[l.wave_button,"wave"],[l.spell_button,"spell"],[l.sell_button,"sell"],[l.speed_button,"speed"],[l.pause_button,"pause"]]:
		assert(entry[0].icon==SiegeSoloHud.ACTIONS[entry[1]] and view.encloses(entry[0].get_global_rect()))
	assert(l.arena.terrain.art.resource_path==SiegeRuneDraftTerrain.FUSION_ART and l.arena.terrain.art.get_width()==1536 and b.path.size()==33 and b.path.size()>SiegeRuneDraftBattle.draft_route().size())
	for i in range(b.path.size()):assert(Vector2i(b.path[i])==SiegeRuneFusionBattle.fusion_route()[i])
	var checked_cancel:=false
	for wave in range(8):
		assert(b.phase=="build" and l.wave_button.disabled)
		var forecast:=b.next_wave_forecast()
		assert(forecast.wave==wave+1 and forecast.total==b.map.waveQueues[wave].size() and l.draft_label.text.contains("%d FOES"%forecast.total))
		var actual_bosses:Array=b.map.waveQueues[wave].filter(func(kind):return kind in SiegeBattle.BOSS_TYPES)
		assert(forecast.bosses.size()==actual_bosses.size())
		for kind in actual_bosses:assert(l.draft_label.tooltip_text.contains(str(b.data.enemies[kind].name)))
		var chosen:=b.offers[0]
		for kind in b.offers:
			if kind in ["prism","thunder","flame","frost","glacier","nova"]:chosen=kind;break
		l.draft_buttons[chosen].pressed.emit();await process_frame
		assert(b.next_wave_forecast()==forecast and l.draft_label.text.contains("%d FOES"%forecast.total))
		for kind in [chosen,"spirit","blade","spirit","spirit","spirit"]:
			if b.gold<int(b.data.towers[kind].cost):continue
			if b.towers.size()>=b.guardian_capacity:
				if not await try_fuse(l,not checked_cancel):continue
				checked_cancel=true
			var cell:=best(b,kind)
			if cell.x>=0:place(l,kind,cell)
		if b.towers.size()>6 and wave>=2 and b.fused_count<wave-1:
			if await try_fuse(l,not checked_cancel):checked_cancel=true
		await process_frame;await process_frame
		assert(view.encloses(l.wave_button.get_global_rect()) and view.encloses(l.upgrade_button.get_global_rect()) and view.encloses(l.arena.get_global_rect()))
		l.wave_button.pressed.emit()
		assert(b.phase=="wave" and l.upgrade_button.disabled and b.next_wave_forecast().is_empty() and l.draft_label.tooltip_text=="")
		for i in range(6000):
			if b.skill_cd<=0 and not b.enemies.is_empty():
				var enemy:Dictionary=b.enemies[0]
				for other in b.enemies:
					if other.progress>enemy.progress:enemy=other
				if (b.enemies.size()>=2 or enemy.type in SiegeBattle.BOSS_TYPES) and not l.spell_button.disabled:
					l.spell_button.pressed.emit();tap(l.arena,Vector2i(b.point(enemy).round()))
			l.advance(1.0/30.0)
			if b.phase!="wave":break
		if b.phase=="lost":break
	assert(b.phase=="won" and b.wave==8 and b.fused_count>0 and checked_cancel and l.record_saved and not l.daily_saved)
	assert(l.records.get_record("fusion:story").best_fusions==b.fused_count and l.records.get_record("draft:story").plays==0)
	await process_frame;await process_frame
	assert(is_instance_valid(l.debrief) and l.debrief.result_text.contains("RUNE FUSION") and view.encloses(l.debrief.get_global_rect()))
	assert(l.debrief.challenge_code=="SS1-F-S-738" and l.debrief.result_text.contains("Challenge SS1-F-S-738") and is_instance_valid(l.debrief.copy_challenge_button) and view.encloses(l.debrief.copy_challenge_button.get_global_rect()))
	var copy_center:=l.debrief.copy_challenge_button.get_global_rect().get_center()
	var copy_event:=InputEventMouseButton.new();copy_event.button_index=MOUSE_BUTTON_LEFT;copy_event.global_position=copy_center;copy_event.position=copy_center;copy_event.pressed=true
	root.push_input(copy_event,true);copy_event.pressed=false;root.push_input(copy_event,true)
	await process_frame
	assert(l.debrief.copy_challenge_button.text=="CODE COPIED")
	var earned_fusions:=b.fused_count;var earned_lives:=b.lives
	l.request_back();await process_frame;await process_frame
	assert(scene.custom_games_open and find_button(scene,"RUNE DRAFT").text.contains("Fusion 8/8"))
	find_button(scene,"PERSONAL BESTS").pressed.emit();await process_frame;await process_frame
	var journal:SiegeCustomJournal=scene.custom_journal
	assert(journal.row_labels.size()==1 and journal.row_labels[0].text.contains("Best: 8/8 waves • %d shrine"%earned_lives) and journal.row_labels[0].text.contains("Most fusions: %d"%earned_fusions))
	assert(view.encloses(journal.row_labels[0].get_global_rect()))
	assert(scene.campaign.export_backup()==stable)
	print("NATIVE_RUNE_FUSION_LOBBY PASS real touch selection, cancel, paid fusion, eight cleared waves, %d actual fusions, %d/15 shrine, separate record"%[earned_fusions,earned_lives])
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	quit()

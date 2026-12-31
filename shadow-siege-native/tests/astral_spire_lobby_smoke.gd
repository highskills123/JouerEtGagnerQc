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
			if b.path_cells.has(p) or b.blocked_cells.has(p) or not b.tower_at(p).is_empty():continue
			var score:float=0
			for target in b.path:
				if Vector2(p).distance_to(target)<=r:score+=1
			for offset in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var neighbor:=b.tower_at(p+offset)
				if not neighbor.is_empty() and neighbor.type==kind and int(neighbor.level)==1:score+=3
			if score>high:at=p;high=score
	return at
var real_rune_builds:Dictionary={}
func place(l:SiegeRuneDraftLobby,kind:String,at:Vector2i)->void:
	var before:=l.battle.towers.size()
	l.roster_buttons[kind].pressed.emit();await process_frame;await process_frame
	var old_center:=l.build_button.get_global_rect().get_center()
	tap(l.arena,at);await process_frame;await process_frame
	assert(not l.build_button.disabled and l.build_button.get_global_rect().has_point(old_center),"build button shifted after actual cell selection")
	var event:=InputEventMouseButton.new();event.button_index=MOUSE_BUTTON_LEFT;event.position=old_center;event.global_position=old_center;event.pressed=true
	root.push_input(event,true);event.pressed=false;root.push_input(event,true)
	await process_frame;assert(l.battle.towers.size()==before+1)
	var b:=l.battle as SiegeRuneFusionBattle
	var rune:=b.spire_pad_kind(at)
	if not rune.is_empty():
		real_rune_builds[rune]=int(real_rune_builds.get(rune,0))+1
		print("REAL_SPIRE_RUNE_BUILD ",rune," ",kind," ",at," ",b.gold)
		assert(is_equal_approx(b.terrain_range_multiplier(at),1.10 if rune=="range" else 1.0))
		assert(is_equal_approx(b.terrain_interval_multiplier(at),.90 if rune=="swift" else 1.0))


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
	l.fusion_button.pressed.emit();assert(l.fusion_selected and l.forge_map_row.visible and l.runeforge_button.button_pressed)
	l.spire_button.pressed.emit();assert(l.spire_selected and l.spire_button.button_pressed and not l.runeforge_button.button_pressed and l.play_button.text=="PLAY ASTRAL SPIRE" and l.selection_art.texture.resource_path==SiegeRuneDraftTerrain.SPIRE_ART)
	l.runeforge_button.pressed.emit();assert(not l.spire_selected and l.selection_art.texture.resource_path==SiegeRuneDraftTerrain.FUSION_ART)
	l.spire_button.pressed.emit();await process_frame;await process_frame
	for control in [l.play_button,l.classic_button,l.fusion_button,l.spire_button,l.runeforge_button,l.selection_art]:assert(view.encloses(control.get_global_rect()),str(control.get_global_rect()))
	l.seed_entry.text="738";l.story_button.pressed.emit();l.play_button.pressed.emit();await process_frame;await process_frame
	var b:=l.battle as SiegeRuneFusionBattle
	assert(b!=null and l.hud.text.contains("FORGED 0") and b.guardian_capacity==16)
	assert(l.solo_stats.size()==3 and l.solo_stats.shrine.meter.value==1.0 and l.solo_stats.wave.meter.value==0.0)
	for key in l.solo_stats:
		var stat:Dictionary=l.solo_stats[key]
		assert(stat.icon.texture==SiegeSoloHud.ICONS[key] and stat.icon.is_visible_in_tree() and view.encloses(stat.icon.get_global_rect()) and stat.panel.get_theme_stylebox("panel").texture==SiegeSoloHud.FRAME)
	assert(b.astral_spire and l.arena.terrain.art.resource_path==SiegeRuneDraftTerrain.SPIRE_ART and l.arena.terrain.art.get_size()==Vector2(961,1536) and b.path.size()==41 and b.path.size()>SiegeRuneFusionBattle.fusion_route().size())
	assert(l.arena.extent==Vector2i(10,16) and l.arena.board_rect.size.y>l.arena.board_rect.size.x)
	assert(l.arena.board_rect.size.y>=l.arena.size.y*.90,"portrait battlefield must occupy available height")
	var actual:=l.arena.spire_view_evidence()
	assert(actual.route==41 and actual.board_h>=actual.view_h*.90 and absf(float(actual.board_w)/float(actual.board_h)-.625)<.005)
	l.arena.set_zoom(1);assert(l.arena.spire_view_evidence().is_empty())
	l.arena.set_zoom(0);await process_frame;assert(not l.arena.spire_view_evidence().is_empty())
	for i in range(b.path.size()):
		var cell:=Vector2i(b.path[i])
		assert(cell==SiegeRuneFusionBattle.spire_route()[i] and l.arena.cell_at(l.arena.point(Vector2(cell)))==cell)
	tap(l.arena,Vector2i(0,5));assert(l.build_button.disabled and b.blocked_cells.has(Vector2i(0,5)))
	var terrain:=l.arena.terrain as SiegeRuneDraftTerrain
	assert(terrain.rune_pads.size()==4)
	for cell in SiegeRuneFusionBattle.SPIRE_RANGE_PADS:
		tap(l.arena,cell);assert(l.message_label.text.contains("+10% RANGE") and terrain.rune_pads[cell]=="range")
	for cell in SiegeRuneFusionBattle.SPIRE_SWIFT_PADS:
		tap(l.arena,cell);assert(l.message_label.text.contains("10% SHORTER ATTACK INTERVAL") and terrain.rune_pads[cell]=="swift")
	assert(b.towers.is_empty() and b.gold==650)


	var checked_cancel:=false;var checked_reflow:=false
	var actual_guard_poses:Dictionary={}
	var actual_recharge_fx:=false
	for wave in range(8):
		assert(b.phase=="build" and l.wave_button.disabled)
		var forecast:=b.next_wave_forecast()
		assert(forecast.wave==wave+1 and forecast.total==b.map.waveQueues[wave].size())
		var sentinel:bool=SiegeRuneFusionBattle.SPIRE_GUARD in b.map.waveQueues[wave]
		assert(forecast.threats.size()==(1 if sentinel else 0))
		if sentinel:assert(l.draft_label.tooltip_text.contains("Starbound Sentinel") and l.draft_label.tooltip_text.contains("restores shield once"))
		await process_frame;await process_frame
		var pending_anchor:=Vector2i(-1,-1);var prior_point:=Vector2.ZERO
		var prior_board:=l.arena.board_rect.size
		var prior_gold:=b.gold;var prior_count:=b.towers.size();var prior_fusions:=b.fused_count
		for existing in b.towers:
			if b.fusion_neighbors(existing.cell).is_empty():continue
			pending_anchor=Vector2i(existing.cell)
			prior_point=l.arena.get_global_transform()*l.arena.point(Vector2(pending_anchor))
			break
		var chosen:=b.offers[0]
		for kind in b.offers:
			if kind in ["prism","thunder","flame","frost","glacier","nova"]:chosen=kind;break
		l.draft_buttons[chosen].pressed.emit();await process_frame;await process_frame
		if pending_anchor.x>=0:
			var current_point:=l.arena.get_global_transform()*l.arena.point(Vector2(pending_anchor))
			assert(l.arena.board_rect.size.y>prior_board.y and b.gold==prior_gold and b.towers.size()==prior_count and b.fused_count==prior_fusions)
			var stale_local:=l.arena.get_global_transform().affine_inverse()*prior_point
			if l.arena.cell_at(stale_local)!=pending_anchor:
				assert(l.arena.cell_at(l.arena.get_global_transform().affine_inverse()*current_point)==pending_anchor)
				checked_reflow=true
				print("NATIVE_SPIRE_ACTUAL_DRAFT_REFLOW ",b.wave," ",pending_anchor," ",prior_point," -> ",current_point)
		for kind in [chosen,"spirit","blade","spirit","spirit","spirit"]:
			if b.gold<int(b.data.towers[kind].cost):continue
			if b.towers.size()>=b.guardian_capacity:
				if not await try_fuse(l,not checked_cancel):continue
				checked_cancel=true
			l.roster_buttons[kind].pressed.emit()
			var cell:=l.recommended_cell()
			if cell.x>=0:await place(l,kind,cell)
		if b.towers.size()>6 and wave>=2 and b.fused_count<wave-1:
			if await try_fuse(l,not checked_cancel):checked_cancel=true
		await process_frame;await process_frame
		assert(view.encloses(l.wave_button.get_global_rect()) and view.encloses(l.upgrade_button.get_global_rect()) and view.encloses(l.arena.get_global_rect()))
		l.wave_button.pressed.emit()
		assert(b.phase=="wave" and l.upgrade_button.disabled)
		for i in range(6000):
			if b.skill_cd<=0 and not b.enemies.is_empty():
				var enemy:Dictionary=b.enemies[0]
				for other in b.enemies:
					if other.progress>enemy.progress:enemy=other
				if (b.enemies.size()>=2 or enemy.type in SiegeBattle.BOSS_TYPES) and not l.spell_button.disabled:
					l.spell_button.pressed.emit();tap(l.arena,Vector2i(b.point(enemy).round()))
			l.advance(1.0/30.0)
			for enemy_row in l.arena.state.enemies:
				if enemy_row.kind!=SiegeRuneFusionBattle.SPIRE_GUARD:continue
				var pose:=SiegeRuneDraftActors.spire_guard_pose(enemy_row)
				if not actual_guard_poses.has(pose):
					var tex:Texture2D=l.arena.actors.enemy_texture(enemy_row)
					assert(tex!=null and tex.get_size()==Vector2(768,768) and tex.resource_path.ends_with("starbound-sentinel-walk-%d.webp"%pose))
					var img:=tex.get_image()
					assert(img.get_pixel(0,0).a<.05)
					actual_guard_poses[pose]=hash(img.get_data())
			if l.arena.state.effects.any(func(f):return f.kind=="spire_guard_recharge"):actual_recharge_fx=true
			if b.phase!="wave":break
		if b.phase=="lost":break
	assert(l.solo_stats.wave.meter.value==1.0 and absf(l.solo_stats.shrine.meter.value-float(b.lives)/b.max_lives)<=.001)
	assert(b.phase=="won" and b.wave==8 and b.fused_count>0 and checked_cancel and checked_reflow and l.record_saved and not l.daily_saved)
	assert(real_rune_builds=={"range":2,"swift":2})
	var hashes:Dictionary={}
	for pose in actual_guard_poses:hashes[actual_guard_poses[pose]]=true
	assert(actual_guard_poses.size()==4 and hashes.size()==4 and actual_recharge_fx and b.spire_guards_spawned==3 and b.spire_guard_renewals==3)

	assert(l.records.get_record("fusion:spire:story").best_fusions==b.fused_count and l.records.get_record("fusion:story").plays==0 and l.records.get_record("draft:story").plays==0)
	await process_frame;await process_frame
	assert(is_instance_valid(l.debrief) and l.debrief.result_text.contains("ASTRAL SPIRE") and view.encloses(l.debrief.get_global_rect()))
	assert(l.debrief.challenge_code=="SS1-A-S-738" and l.debrief.result_text.contains("Challenge SS1-A-S-738") and is_instance_valid(l.debrief.copy_challenge_button) and view.encloses(l.debrief.copy_challenge_button.get_global_rect()))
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
	print("NATIVE_ASTRAL_SPIRE_LOBBY PASS portrait camera fill, true touch select and invalid edge, eight cleared waves, %d actual fusions, %d/15 shrine, separate record"%[earned_fusions,earned_lives])
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	quit()

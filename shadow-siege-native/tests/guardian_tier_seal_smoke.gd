extends SceneTree
func _initialize()->void:call_deferred("run")
func verify(level:int,unit:float)->void:
	var section:=SiegeGuardianTierFX.atlas_region(level)
	assert(section.position==Vector2((level-1)*128,0) and section.size==Vector2(128,64))
	var cell:=Vector2(100,100)
	var rect:=SiegeGuardianTierFX.seal_rect(cell,unit,level)
	assert(rect.size.x>=20 and rect.size.x<=56 and rect.size.y==rect.size.x*.5)
	assert(is_equal_approx(rect.get_center().x,cell.x) and rect.position.y>cell.y)
func run()->void:
	assert(SiegeGuardianTierFX.ART.get_size()==Vector2(640,64))
	assert(SiegeGuardianTierFX.upgrade_icon(1,80)==SiegeGuardianTierFX.badge_icon(2) and SiegeGuardianTierFX.upgrade_icon(5,-1)==SiegeGuardianTierFX.badge_icon(5))
	assert(SiegeGuardianTierFX.upgrade_icon(0,-1)==null and SiegeGuardianTierFX.upgrade_icon(3,-1)==null)
	for invalid in [-1,0,6,1.5,"5",INF]:
		assert(not SiegeGuardianTierFX.valid_level(invalid) and not SiegeGuardianTierFX.atlas_region(invalid).has_area())
	for level in range(1,6):
		for unit in [36.0,64.0,98.0]:verify(level,unit)
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var backup:String=scene.campaign.export_backup()
	# Actual fixed 720G native practice board: one affordable Blade Guardian
	# upgrades through all five real tiers. No gold injected or fake levels.
	scene.start(28,true,false,null,false,true);await process_frame
	var b:SiegeBattle=scene.battle
	assert(b.gold==720)
	var cell:=Vector2i(4,2)
	assert(b.place(cell,"blade"))
	for level in range(1,6):
		var t:=b.tower_at(cell);assert(int(t.level)==level)
		verify(int(t.level),64.0)
		scene.selected=cell;scene.update_hud()
		assert(scene.upgrade_button.icon==SiegeGuardianTierFX.badge_icon(mini(level+1,5)) and scene.upgrade_button.expand_icon and scene.upgrade_button.get_theme_constant("icon_max_width")==30)
		assert(scene.upgrade_button.disabled==(level==5))
		await process_frame
		if level<5:
			var before:=b.gold;var price:=b.upgrade_price(cell);assert(price>0 and b.upgrade(cell) and b.gold==before-price)
		else:assert(b.upgrade_price(cell)==-1 and not b.upgrade(cell))
	assert(scene.campaign.export_backup()==backup)
	# Same actual ranked progression/sequence, independent of solo state.
	var duel:=SiegeRankedDuel.new(scene.catalog)
	var arena:=SiegeRankedArena.new();arena.setup(scene.catalog);root.add_child(arena);arena.size=Vector2(690,552)
	assert(duel.submit(0,{"op":"place","seq":0,"x":4,"y":2,"kind":"blade"}).ok)
	for level in range(1,6):
		var snap:=duel.state_for(0)
		assert(int(snap.towers[0].level)==level)
		arena.apply_snapshot(snap)
		assert(arena.state.towers[0].level==level and duel.state_for(1).towers.is_empty())
		verify(level,arena.tile_size().x)
		await process_frame
		if level<5:
			var before:=duel.boards[0].gold;var price:=duel.boards[0].upgrade_price(cell)
			assert(duel.submit(0,{"op":"upgrade","seq":duel.next_seq[0],"x":4,"y":2}).ok and duel.boards[0].gold==before-price)
		else:assert(duel.boards[0].upgrade_price(cell)==-1)
	assert(duel.boards[1].gold==720 and scene.campaign.export_backup()==backup)
	arena.queue_free();scene.queue_free();await process_frame
	print("NATIVE_GUARDIAN_TIER_SEALS PASS original five vector atlas seals, real paid levels I-V in native practice and authoritative ranked board, distinct crops, no behavior or campaign mutation")
	quit()

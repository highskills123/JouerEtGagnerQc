extends SceneTree
func _initialize()->void:call_deferred("run")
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
func fuse_one(b:SiegeRuneFusionBattle)->bool:
	for t in b.towers.duplicate():
		var neighbors:=b.fusion_neighbors(t.cell)
		if not neighbors.is_empty():return b.fuse(t.cell,neighbors[0])
	return false
func play(data:Dictionary,seed_id:int,hard:bool)->SiegeRuneFusionBattle:
	var b:=SiegeRuneFusionBattle.new(data,seed_id,hard,true)
	var max_level:=1
	for wave in range(8):
		assert(b.phase=="build" and b.offers.size()==3)
		var chosen:=b.offers[0]
		for kind in b.offers:
			if kind in ["prism","thunder","flame","frost","glacier","nova"]:chosen=kind;break
		assert(b.choose_guardian(chosen))
		for kind in [chosen,"spirit","blade","spirit","spirit","spirit"]:
			if b.gold<int(b.data.towers[kind].cost):continue
			if b.towers.size()>=b.guardian_capacity:
				if not fuse_one(b):continue
			var cell:=best(b,kind)
			if cell.x>=0:assert(b.place(cell,kind))
		# Forge only enough space for another actual unit, not every pair.
		if b.towers.size()>6 and wave>=2 and b.fused_count<wave-1:
			fuse_one(b)
		for t in b.towers:max_level=maxi(max_level,int(t.level))
		assert(b.begin_wave())
		for frame in range(6000):
			if b.skill_cd<=0 and not b.enemies.is_empty():
				var enemy:Dictionary=b.enemies[0]
				for other in b.enemies:
					if other.progress>enemy.progress:enemy=other
				if b.enemies.size()>=2 or enemy.type in SiegeBattle.BOSS_TYPES:b.cast(Vector2i(b.point(enemy).round()))
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if b.phase=="lost":break
	print("REAL_FUSION ",seed_id," ",hard," ",b.phase," W",b.wave," HP ",b.lives," KO ",b.kills," fusions ",b.fused_count," tier ",max_level)
	print("REAL_SPIRE_SENTINELS ",b.spire_guards_spawned," shield renewals ",b.spire_guard_renewals)
	assert(b.spire_guards_spawned==3 and b.spire_guard_renewals>0 and b.spire_guard_renewals<=3)

	assert(b.phase=="won" and b.wave==8 and b.fused_count>0 and b.lives>0 and max_level>=2)
	return b
func unprepared(data:Dictionary)->SiegeRuneFusionBattle:
	var b:=SiegeRuneFusionBattle.new(data,20261230,true,true)
	for i in range(4):assert(b.place(best(b,"spirit"),"spirit"))
	for wave in range(8):
		assert(b.choose_guardian(b.offers[0]) and b.begin_wave())
		for frame in range(6000):
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if b.phase=="lost":break
	assert(b.phase=="lost" and b.lives==0 and b.fused_count==0)
	print("REAL_FUSION_UNPREPARED Heroic defeat wave ",b.wave)
	return b
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var stable:=JSON.stringify(data)
	var baseline:=SiegeRuneFusionBattle.new(data,738,false)
	var portrait:=SiegeRuneFusionBattle.new(data,738,false,true)
	assert(baseline.board_extent()==Vector2i(16,10) and baseline.path.size()==33)
	assert(not data.enemies.has(SiegeRuneFusionBattle.SPIRE_GUARD) and not baseline.data.enemies.has(SiegeRuneFusionBattle.SPIRE_GUARD))
	assert(portrait.data.enemies.has(SiegeRuneFusionBattle.SPIRE_GUARD))
	assert(portrait.map.waveQueues[2].has(SiegeRuneFusionBattle.SPIRE_GUARD) and portrait.map.waveQueues[4].has(SiegeRuneFusionBattle.SPIRE_GUARD) and portrait.map.waveQueues[6].has(SiegeRuneFusionBattle.SPIRE_GUARD))
	assert(portrait.board_extent()==Vector2i(10,16) and portrait.path.size()==41 and portrait.path_cells.size()==41)
	assert(portrait.path[0]==Vector2(4,0) and portrait.path[-1]==Vector2(5,15))
	for i in range(1,portrait.path.size()):
		assert(Vector2i(portrait.path[i]-portrait.path[i-1]).abs().x+Vector2i(portrait.path[i]-portrait.path[i-1]).abs().y==1)
	for p in portrait.path:assert(not portrait.blocked_cells.has(Vector2i(p)) and not portrait.place(Vector2i(p),"spirit"))
	assert(not portrait.place(Vector2i(0,5),"blade") and not portrait.place(Vector2i(9,6),"blade"))
	for cell in SiegeRuneFusionBattle.SPIRE_RANGE_PADS:
		assert(not portrait.blocked_cells.has(cell) and not portrait.path_cells.has(cell) and portrait.place(cell,"spirit"))
		assert(portrait.spire_pad_kind(cell)=="range" and is_equal_approx(portrait.guardian_range(portrait.tower_at(cell)),float(data.towers.spirit.range)*1.10))
	for cell in SiegeRuneFusionBattle.SPIRE_SWIFT_PADS:
		assert(not portrait.blocked_cells.has(cell) and not portrait.path_cells.has(cell) and portrait.place(cell,"spirit"))
		assert(portrait.spire_pad_kind(cell)=="swift" and is_equal_approx(portrait.guardian_interval(portrait.tower_at(cell)),float(data.towers.spirit.interval)*.90))
	assert(baseline.spire_pad_kind(SiegeRuneFusionBattle.SPIRE_RANGE_PADS[0])=="" and baseline.terrain_range_multiplier(SiegeRuneFusionBattle.SPIRE_RANGE_PADS[0])==1.0)

	var store:=SiegeCustomRecords.new("user://fusion-personal.json")
	var story:=play(data,738,false);var heroic:=play(data,972,true);var loss:=unprepared(data)
	assert(not store.record_draft(story) and not store.record_draft_daily(loss,20261230))
	assert(store.record_fusion(story) and not store.record_fusion(story))
	assert(store.record_fusion(heroic) and store.record_fusion(loss))
	assert(store.get_record("fusion:story").plays==0 and store.get_record("fusion:heroic").plays==0)
	var row:=store.get_record("fusion:spire:heroic")
	assert(row.plays==2 and row.wins==1 and row.best_waves==8 and row.best_lives==10 and row.best_fusions==heroic.fused_count and row.last=="loss")
	assert(store.get_record("fusion:spire:story").best_fusions==story.fused_count and store.get_record("draft:story").plays==0 and store.get_record("draft:daily:story").plays==0)
	var restored:=SiegeCustomRecords.new("user://fusion-restored.json")
	assert(restored.import_backup(store.export_backup()).ok and restored.records==store.records)
	var invalid:=restored.records.duplicate(true);invalid["fusion:spire:story"].best_fusions=-1
	assert(not SiegeCustomRecords.valid({"schema":1,"records":invalid}) and not restored.write_records(invalid))
	assert(restored.records==store.records and JSON.stringify(data)==stable)
	var journal:=SiegeCustomJournal.new()
	journal.setup(data,"user://fusion-restored.json");root.add_child(journal);journal.size=Vector2(720,1280);await process_frame
	assert(journal.caption("fusion:spire:story")=="ASTRAL SPIRE • STORY")
	assert(journal.row_labels.any(func(label):return label.text.contains("Most fusions: "+str(story.fused_count))))
	journal.queue_free();await process_frame
	print("NATIVE_ASTRAL_SPIRE_CAMPAIGN PASS actual legal portrait route, eight-wave Story and Heroic, distinct records")
	quit()

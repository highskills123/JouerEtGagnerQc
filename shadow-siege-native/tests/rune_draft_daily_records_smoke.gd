extends SceneTree
func _initialize()->void:call_deferred("run")
func best(b:SiegeRuneDraftBattle,kind:String)->Vector2i:
	var p:=Vector2i(-1,-1);var score:=0.0;var reach:=float(b.data.towers[kind].range)
	for x in range(b.EXTENT.x):
		for y in range(b.EXTENT.y):
			var cell:=Vector2i(x,y)
			if b.path_cells.has(cell) or not b.tower_at(cell).is_empty():continue
			var n:=0.0
			for road in b.path:
				if Vector2(cell).distance_to(road)<=reach:n+=1
			if n>score:score=n;p=cell
	return p
func buy(b:SiegeRuneDraftBattle,kind:String)->bool:
	if not b.guardian_available(kind) or b.gold<int(b.data.towers[kind].cost) or b.towers.size()>=b.guardian_capacity:return false
	var p:=best(b,kind);return p.x>=0 and b.place(p,kind)
func play(data:Dictionary,day:int,prepared:bool)->SiegeRuneDraftBattle:
	var b:=SiegeRuneDraftBattle.new(data,day,false)
	for w in range(8):
		assert(b.choose_guardian(b.offers[0]))
		if prepared:
			for kind in [b.chosen_this_wave,"spirit","spirit","blade"]:buy(b,kind)
			for t in b.towers:
				var cost:=b.upgrade_price_for_tower(t)
				if cost>0 and b.gold>=cost:b.upgrade(t.cell)
		assert(b.begin_wave())
		for i in range(12000):
			if prepared and b.skill_cd<=0 and not b.enemies.is_empty():
				var target:Dictionary=b.enemies[0]
				for e in b.enemies:
					if b.threat_progress(e)>b.threat_progress(target):target=e
				b.cast(Vector2i(b.point(target).round()))
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if b.phase=="lost":break
	return b
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var original:=JSON.stringify(data)
	assert(SiegeCustomRecords.valid_daily_seed(20240229) and not SiegeCustomRecords.valid_daily_seed(20260229) and not SiegeCustomRecords.valid_daily_seed(20260431))
	var store:=SiegeCustomRecords.new("user://daily-draft-fixture.json")
	var a:=SiegeRuneDraftBattle.new(data,20261230);var b:=SiegeRuneDraftBattle.new(data,20261230)
	assert(a.offers==b.offers and not store.record_draft_daily(a,20261230))
	var won:=await play(data,20261230,true)
	assert(won.phase=="won" and store.record_draft(won) and store.record_draft_daily(won,20261230) and not store.record_draft_daily(won,20261230))
	var record:=store.get_record("draft:daily:story");assert(record.daily_seed==20261230 and record.best_waves==8 and record.plays==1 and record.wins==1)
	var lost:=await play(data,20261231,false)
	assert(lost.phase=="lost" and not store.record_draft_daily(lost,20261230) and store.record_draft_daily(lost,20261231))
	var fresh:=store.get_record("draft:daily:story");assert(fresh.daily_seed==20261231 and fresh.plays==1 and fresh.wins==0 and fresh.best_waves<8)
	var earlier:=await play(data,20261229,false);assert(earlier.phase=="lost" and not store.record_draft_daily(earlier,20261229))
	var restored:=SiegeCustomRecords.new("user://daily-draft-restored.json");assert(restored.import_backup(store.export_backup()).ok and restored.records==store.records and restored.get_record("draft:story").wins==1)
	assert(JSON.stringify(data)==original)
	print("NATIVE_RUNE_DAILY_RECORDS PASS actual same UTC seed offers, completed win, later true loss daily reset, reject stale/invalid/duplicate and exact backup")
	quit()

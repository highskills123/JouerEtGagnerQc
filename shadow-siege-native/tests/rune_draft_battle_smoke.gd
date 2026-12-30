extends SceneTree
func _initialize()->void:call_deferred("run")
func best_cell(b:SiegeRuneDraftBattle,kind:String)->Vector2i:
	var r:float=b.data.towers[kind].range;var best:=Vector2i(-1,-1);var score:float=-1
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var cell:=Vector2i(x,y)
			if b.path_cells.has(cell) or not b.tower_at(cell).is_empty():continue
			var seen:float=0
			for p in b.path:
				if Vector2(cell).distance_to(p)<=r:seen+=1
			if seen>score:score=seen;best=cell
	return best
func play(data:Dictionary,seed_id:int,hard:bool)->void:
	var b:=SiegeRuneDraftBattle.new(data,seed_id,hard);var same:=SiegeRuneDraftBattle.new(data,seed_id,hard)
	assert(b.offers==same.offers and b.guardian_access.size()==2 and not b.begin_wave())
	assert(not b.choose_guardian("fake") and not b.place(Vector2i(2,3),"prism"))
	var seen:Dictionary={}
	for w in range(8):
		assert(b.phase=="build" and b.offers.size()==3 and b.chosen_this_wave.is_empty())
		for kind in b.offers:assert(data.towers.has(kind) and not b.guardian_available(kind))
		var pick:=b.offers[0]
		for kind in b.offers:
			if kind in ["prism","thunder","flame","frost","glacier","nova"]:pick=kind;break
		assert(b.choose_guardian(pick) and not b.choose_guardian(b.offers[1]))
		assert(b.guardian_available(pick) and not seen.has(pick));seen[pick]=true
		for kind in [pick,"spirit","blade"]:
			if b.gold>=int(data.towers[kind].cost) and b.towers.size()<b.guardian_capacity:
				var cell:=best_cell(b,kind)
				if cell.x>=0:b.place(cell,kind)
		if b.towers.size()<5:
			while b.gold>=125 and b.towers.size()<5:
				assert(b.place(best_cell(b,"spirit"),"spirit"))
		else:
			for t in b.towers:
				var price:=b.upgrade_price_for_tower(t)
				if price>0 and price<=b.gold:b.upgrade(t.cell)
		assert(b.begin_wave())
		for f in range(6000):
			if b.skill_cd<=0 and not b.enemies.is_empty():
				var e:Dictionary=b.enemies[0]
				for other in b.enemies:
					if other.progress>e.progress:e=other
				if b.enemies.size()>=2 or e.type in SiegeBattle.BOSS_TYPES:b.cast(Vector2i(b.point(e).round()))
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if b.phase=="lost":break
	assert(b.phase=="won" and b.lives>0 and b.drafted.size()==8 and b.kills>0 and b.guardian_access.size()==10)
	print("DRAFT_REAL seed ",seed_id," hard ",hard," ",b.lives,"/",b.max_lives," shrine, ",b.kills," killed, eight actual choices ",b.drafted)
func unprepared(data:Dictionary)->void:
	var b:=SiegeRuneDraftBattle.new(data,972,true)
	# Four actual starter towers with no subsequent investment cannot
	# automatically clear the eight-wave Heroic draft.
	for i in range(4):assert(b.place(best_cell(b,"spirit"),"spirit"))
	for w in range(8):
		assert(b.choose_guardian(b.offers[0]) and b.begin_wave())
		for i in range(6000):
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if b.phase=="lost":break
	assert(b.phase=="lost" and b.lives==0)
	print("DRAFT_UNPREPARED Heroic defeat at wave ",b.wave)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var seed_a:=SiegeRuneDraftBattle.new(data,738);var seed_b:=SiegeRuneDraftBattle.new(data,972)
	assert(seed_a.offers!=seed_b.offers)
	play(data,738,false);play(data,972,true);unprepared(data)
	print("NATIVE_RUNE_DRAFT PASS deterministic seeded choices, legal run-only guardians, eight real waves and bosses")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func play(data:Dictionary,id:String,hard:bool)->void:
	var b:=SiegeHeroStairBattle.new(data,id,hard)
	assert(b.board_extent()==Vector2i(10,17) and b.map.waves==8 and b.path.size()==48 and b.hero_id==id)
	for i in range(1,b.path.size()):assert(b.path[i].distance_to(b.path[i-1])==1.0)
	for cell in b.FOCUS_WELLS:assert(b.path_cells.has(cell))
	for cell in b.RUSH_STONES:assert(b.path_cells.has(cell) and b.path_speed_cells[cell]==b.RUSH_FACTOR)
	assert(not b.on_focus_well() and is_equal_approx(b.hero_skill_recovery(),1.0))
	assert(b.move_hero(b.FOCUS_WELLS[0]) and b.on_focus_well() and is_equal_approx(b.hero_skill_recovery(),1.20))
	assert(not b.move_hero(Vector2i(0,0)) and not b.place(Vector2i(0,0),"spirit"))
	b.hero_seal_time=1.0;assert(b.hero_skill_recovery()==0.0);b.hero_seal_time=0
	assert(b.equip("edge") and b.equip("focus"))
	var seen:Dictionary={};var moves:=0;var spells:=0;var well_seen:=false
	for wave in range(1,9):
		assert(b.begin_wave())
		for tick in range(25000):
			for enemy in b.enemies:seen[enemy.type]=true
			if b.hero_cd<=0 and not b.enemies.is_empty():
				var target:Dictionary=b.enemies[0]
				for e in b.enemies:
					if e.progress>target.progress:target=e
				var p:=Vector2i(b.point(target).round())
				if b.path_cells.has(p) and p!=Vector2i(b.hero_cell) and b.move_hero(p):moves+=1
			if b.skill_cd<=0 and not b.enemies.is_empty() and (b.enemies.size()>=2 or wave>=4):
				if b.cast(Vector2i(b.point(b.enemies[0]).round())):spells+=1
			if b.on_focus_well() and b.hero_skill_recovery()>1.0:well_seen=true
			b.step(1.0/30.0)
			if b.phase!="wave":break
		print("HERO_STAIR_REAL ",id," hard ",hard," wave ",wave," ",b.phase," shrine ",b.lives," xp ",b.earned_xp)
		assert(b.phase in ["build","won"])
		if b.phase=="build":
			for kind in ["edge","focus","stride"]:
				if b.equipment_price(kind)>0 and b.gold>=b.equipment_price(kind):assert(b.equip(kind))
	assert(b.phase=="won" and b.wave==8 and b.lives>0 and moves>0 and spells>0 and well_seen and seen.has("tempest") and seen.has("archivist") and seen.has("sovereign") and b.towers.is_empty())
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var old:=JSON.stringify(data)
	await play(data,"yuki",false);await play(data,"akira",true)
	assert(JSON.stringify(data)==old and SiegeHeroDefenseBattle.new(data).board_extent()==Vector2i(14,9) and SiegeHeroDefenseBattle.new(data).map.waves==5)
	print("NATIVE_HERO_STAIR_BATTLE PASS true portrait winding road, actual hero well/rush rules, Story and Heroic combat with original Echo Gate untouched")
	quit()

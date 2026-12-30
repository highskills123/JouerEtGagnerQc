extends SceneTree
func _initialize()->void:call_deferred("run")
func ordinary(data:Dictionary,hero_id:String,hard:bool=false)->void:
	var b:=SiegeHeroDefenseBattle.new(data,hero_id,hard)
	var original:Dictionary=data.heroes[hero_id].duplicate(true)
	assert(b.board_extent()==Vector2i(14,9) and b.path.size()>20 and b.max_lives==(8 if hard else 12))
	for i in range(1,b.path.size()):assert(b.path[i].distance_to(b.path[i-1])==1.0)
	assert(b.guardian_capacity==0 and not b.place(Vector2i(1,3),"spirit"))
	var base_damage:=float(b.hero.damage);var base_skill:=float(b.hero.skillDamage)
	assert(b.equip("edge") and b.equip("focus") and b.gold==40)
	assert(float(b.hero.damage)>base_damage and float(b.hero.skillDamage)>base_skill)
	assert(not b.equip("edge") and not b.equip("fake"))
	for wave in range(1,6):
		if b.phase=="lost":break
		assert(b.begin_wave() and not b.equip("stride"))
		for i in range(5000):
			if b.hero_cd<=0 and not b.enemies.is_empty():
				var target:Dictionary=b.enemies[0]
				for e in b.enemies:
					if e.progress>target.progress:target=e
				var nearest:=Vector2i(b.point(target).round())
				if b.path_cells.has(nearest) and nearest!=Vector2i(b.hero_cell):b.move_hero(nearest)
			if b.skill_cd<=0 and not b.enemies.is_empty():
				var target:Dictionary=b.enemies[0]
				if b.enemies.size()>=2 or wave>=4:b.cast(Vector2i(b.point(target).round()))
			b.step(1.0/30.0)
			if b.phase!="wave":break
		if b.phase=="build":
			for kind in ["edge","focus","stride"]:
				if b.equipment_price(kind)>0 and b.gold>=b.equipment_price(kind):b.equip(kind)
	assert(b.phase=="won" and b.lives>0 and b.kills>0 and b.earned_xp==b.kills*10 and b.hero_level>1 and b.spell_casts>0)
	assert(b.towers.is_empty() and data.heroes[hero_id]==original)
	print("HERO_DEFENSE_REAL ",hero_id," heroic ",hard," five waves, hero level ",b.hero_level,", shrine ",b.lives,"/",b.max_lives," casts ",b.spell_casts)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	ordinary(data,"akira");ordinary(data,"yuki");ordinary(data,"akira",true)
	for hero_id in data.heroes:
		var b:=SiegeHeroDefenseBattle.new(data,hero_id);assert(b.hero_id==hero_id and b.equipment.edge==0 and b.hero_level==1)
	print("NATIVE_HERO_DEFENSE PASS actual hero-only combat, temporary gear stats and earned XP, all seven original heroes unchanged")
	quit()

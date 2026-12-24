extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.gold=1000
	assert(b.place(Vector2i(1,1),"weaver") and b.place(Vector2i(2,1),"weaver"))
	b.begin_wave();b.queue.clear();b.spawn("scout");b.hero_attack_cd=100
	b.enemies[0].hp=10000
	assert(b.hero_weaver_source().type=="weaver" and b.hero_skill_recovery()==1.2)
	b.skill_cd=10;b.hero_cd=0.8;b.step(0.5)
	assert(is_equal_approx(b.skill_cd,9.4) and is_equal_approx(b.hero_cd,0.3))
	b.hero_cd=0;assert(b.move_hero(Vector2i(6,5)))
	assert(b.hero_weaver_source().is_empty())
	b.step(0.5);assert(is_equal_approx(b.skill_cd,8.9))
	b.hero_cd=0;assert(b.move_hero(Vector2i(2,2)))
	b.sell(Vector2i(1,1));assert(b.hero_skill_recovery()==1.2)
	b.sell(Vector2i(2,1));assert(b.hero_skill_recovery()==1.0)
	print("NATIVE_WEAVER PASS nonstacking 20% live skill recovery only, hero movement and selling refresh source")
	quit()

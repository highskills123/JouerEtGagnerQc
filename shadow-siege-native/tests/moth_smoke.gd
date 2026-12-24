extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("moth");b.spawn("scout")
	var e:Dictionary=b.enemies[0];var ordinary:Dictionary=b.enemies[1]
	e.hp=1000;e.max_hp=1000;e.progress=0;ordinary.hp=1000
	b.hero_cell=b.path[5]
	assert(b.moth_veiled(e) and not b.moth_veiled(ordinary))
	b.guardian_hit(e,100)
	assert(is_equal_approx(e.hp,930.0))
	b.guardian_hit(ordinary,100)
	assert(is_equal_approx(ordinary.hp,900.0))
	assert(b.move_hero(Vector2i(b.path[2])))
	assert(not b.moth_veiled(e))
	b.guardian_hit(e,100)
	assert(is_equal_approx(e.hp,830.0))
	b.hero_cd=0
	assert(b.move_hero(Vector2i(b.path[5])))
	assert(b.moth_veiled(e))
	b.hit(e,100,1.0,true)
	assert(is_equal_approx(e.hp,730.0))
	e.burn=2.0;e.burn_dps=50.0
	b.step(0.2)
	assert(is_equal_approx(e.hp,720.0) and b.moth_veiled(e))
	print("NATIVE_MOTH PASS actual distance veil, hero relocation, damage and burn")
	quit()

extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("matriarch")
	var e:Dictionary=b.enemies[0];e.progress=0.8
	b.hero_cell=b.path[8]
	e.hp=e.max_hp*0.64;b.step(0.01)
	assert(e.astral_charge==2.6 and "CONSTELLATION" in b.boss_status())
	assert(b.move_hero(Vector2i(b.path[2])))
	b.step(0.01)
	assert(e.astral_charge==0 and b.constellations_broken==1 and b.enemies.size()==1)
	b.hero_cd=0
	assert(b.move_hero(Vector2i(b.path[8])))
	e.hp=e.max_hp*0.29;e.astral_recover=0
	b.step(0.01)
	assert(e.astral_charge==2.6 and e.boss_phase==2)
	var origin:float=e.progress
	b.step(2.6)
	assert(e.astral_charge==0 and b.enemies.size()==3)
	for i in [1,2]:
		assert(b.enemies[i].type=="moth" and b.enemies[i].progress<origin and b.moth_veiled(b.enemies[i]))
	e.astral_recover=0;e.hp=e.max_hp*0.10
	b.step(0.01)
	assert(e.astral_charge==0 and b.enemies.size()==3 and e.boss_phase==2)
	print("NATIVE_ASTRAL PASS actual constellation countdown, hero interrupt, two real moths, no third charge")
	quit()

extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0,"normal","ren");b.gold=700
	assert(b.place(Vector2i(2,1),"weaver") and b.place(Vector2i(1,1),"exorcist"))
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("leech");b.spawn("leech")
	var e:Dictionary=b.enemies[0];var other:Dictionary=b.enemies[1]
	e.progress=1.5;other.progress=1.6;e.hp=1000;other.hp=1000
	for t in b.towers:t.cooldown=100
	assert(not b.hero_leech_source().is_empty() and is_equal_approx(b.hero_skill_recovery(),0.72))
	b.skill_cd=10;b.step(1.0)
	assert(is_equal_approx(b.skill_cd,9.28))
	e.freeze=2;other.freeze=2
	assert(b.hero_leech_source().is_empty() and is_equal_approx(b.hero_skill_recovery(),1.2))
	e.freeze=0;other.freeze=0
	b.tower_hit(b.towers[1],e,1);b.tower_hit(b.towers[1],other,1)
	assert(e.silence==2.5 and other.silence==2.5 and b.hero_leech_source().is_empty())
	e.silence=0;other.silence=0
	assert(b.move_hero(Vector2i(b.path[8])))
	assert(b.hero_leech_source().is_empty())
	print("NATIVE_RUNE_LEECH PASS real recovery 72%, nonstack, freeze/silence/move counter")
	quit()

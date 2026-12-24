extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("empress")
	var e:Dictionary=b.enemies[0]
	e.progress=2.0;e.hp=e.max_hp*0.61
	b.step(0.01);assert(b.enemies.size()==1)
	e.hp=e.max_hp*0.59;b.step(0.01)
	assert(b.enemies.size()==3 and b.mirror_guards(e).size()==2)
	var guards:Array[Dictionary]=b.mirror_guards(e)
	assert(guards[0].mirror_owner==e.id and guards[1].mirror_owner==e.id)
	assert(guards[0].progress>2 and "REFLECTION WARD" in b.boss_status())
	var before:float=e.hp
	b.hit(e,100,1.0);assert(is_equal_approx(before-e.hp,55.0))
	before=e.hp;b.hit(e,20,1.0,true);assert(is_equal_approx(before-e.hp,20.0))
	guards[0].hp=0;b.step(0.01)
	assert(b.mirror_guards(e).size()==1)
	guards[1].hp=0
	var gold:int=b.gold
	b.step(0.01);assert(b.gold==gold and b.mirror_guards(e).is_empty() and "ward broken" in b.boss_status())
	before=e.hp;b.hit(e,20,1.0);assert(is_equal_approx(before-e.hp,20.0))
	b.step(0.01);assert(b.enemies.size()==1)
	print("NATIVE_MIRROR PASS actual spawn, owned reflections, nonstacking 45% ward, shield bypass, ward removed and no repeat or bounty")
	quit()

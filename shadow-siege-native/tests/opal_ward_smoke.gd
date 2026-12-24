extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0,"normal","ren");b.gold=600
	assert(b.place(Vector2i(1,1),"etcher"));b.begin_wave();b.queue.clear()
	b.spawn("opal")
	var e:Dictionary=b.enemies[0];e.progress=1.0;e.hp=1000;e.max_hp=1000
	assert(b.opal_warded(e))
	var before:float=e.hp;var base:float=b.hero.skillDamage
	assert(b.cast(Vector2i(1,2)))
	assert(is_equal_approx(before-e.hp,base*0.4) and b.opal_warded(e))
	before=e.hp;b.hit(e,10)
	assert(is_equal_approx(before-e.hp,10.0))
	b.tower_hit(b.towers[0],e,1.0)
	assert(not b.opal_warded(e) and e.etcher_time==3.5 and b.opal_wards_removed==1)
	b.tower_hit(b.towers[0],e,1.0);assert(b.opal_wards_removed==1)
	b.skill_cd=0;before=e.hp
	assert(b.cast(Vector2i(1,2)) and is_equal_approx(before-e.hp,base*1.25))
	assert(not b.opal_warded(e) and e.etcher_time==0)
	b.skill_cd=0;before=e.hp
	assert(b.cast(Vector2i(1,2)) and is_equal_approx(before-e.hp,base))
	print("NATIVE_OPAL_WARD PASS actual 60% skill resistance, normal hits, Etcher strip once and full subsequent skill")
	quit()

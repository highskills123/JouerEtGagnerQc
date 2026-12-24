extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.begin_wave();b.queue.clear();b.spawn("sovereign");b.hero_attack_cd=100
	var e:Dictionary=b.enemies[0]
	var max:float=e.max_hp
	e.hp=max*0.67;b.update_boss(e,0.01)
	assert(e.jade_charge==2.6 and "RITUAL" in b.boss_status())
	e.shield=0
	b.hit(e,max*0.04,1.0);b.update_boss(e,0.01)
	assert(e.jade_charge>0 and b.jade_rituals_broken==0)
	b.hit(e,max*0.05,1.0);b.step(0.01)
	assert(e.jade_charge==0 and b.jade_rituals_broken==1)
	e.hp=max*0.31;e.jade_recover=0;b.update_boss(e,0.01)
	assert(e.jade_charge==2.6 and e.boss_phase==2)
	var before:float=e.progress;b.step(0.1)
	assert(is_equal_approx(e.progress-before,float(catalog.enemies.sovereign.speed)*0.055))
	var health:float=e.hp;b.update_boss(e,2.6)
	assert(e.jade_charge==0 and is_equal_approx(e.hp,health+max*0.12))
	e.hp=max*0.2;e.jade_recover=0;b.update_boss(e,3)
	assert(e.jade_charge==0 and e.boss_phase==2)
	print("NATIVE_JADE PASS 68/32% ritual, damage interrupt, reduced speed and actual heal on failure")
	quit()

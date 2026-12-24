extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0,"normal","yuki")
	b.begin_wave();b.queue.clear();b.spawn("tempest");b.hero_attack_cd=100
	var e:Dictionary=b.enemies[0]
	e.hp=e.max_hp*0.64
	b.update_boss(e,0.01)
	assert(e.tempest_charge==1.2 and e.boss_phase==1 and "CHARGE" in b.boss_status())
	b.tower_hit({"type":"frost"},e,1)
	b.update_boss(e,0.01)
	assert(e.tempest_charge==0 and e.tempest_dash==0 and b.tempest_grounded==1)
	e.slow=0;e.tempest_recovery=0
	e.hp=e.max_hp*0.29;b.update_boss(e,0.01)
	assert(e.boss_phase==2 and e.tempest_charge==1.2)
	b.update_boss(e,1.3)
	assert(e.tempest_dash==1.8 and "DASH" in b.boss_status())
	var pos:float=e.progress
	b.step(0.1)
	assert(is_equal_approx(e.progress-pos,float(catalog.enemies.tempest.speed)*0.3))
	assert(b.cast(Vector2i(0,2)))
	b.step(0.01)
	assert(e.tempest_dash==0 and b.tempest_grounded==2 and e.freeze>0)
	e.slow=0;e.freeze=0;e.tempest_recovery=0
	b.update_boss(e,5)
	assert(e.tempest_charge==0 and e.boss_phase==2)
	print("NATIVE_TEMPEST PASS two charge thresholds, Frost interruption, real triple movement and Yuki interruption")
	quit()

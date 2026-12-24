extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.begin_wave();b.queue.clear();b.spawn("hound");b.hero_attack_cd=100
	var e:Dictionary=b.enemies[0]
	var speed:float=catalog.enemies.hound.speed
	e.hp=e.max_hp*0.5
	assert(b.hound_surging(e))
	b.step(0.1);assert(is_equal_approx(e.progress,speed*0.15))
	var progress:float=e.progress
	b.tower_hit({"type":"frost"},e,1)
	assert(not b.hound_surging(e))
	b.step(0.1);assert(is_equal_approx(e.progress-progress,speed*0.06))
	e.slow=0;e.hp=e.max_hp*0.49
	var hp:float=e.hp
	b.tower_hit({"type":"netter"},e,1)
	assert(e.hp<hp-1 and e.slow==2 and not b.hound_surging(e))
	e.slow=0;e.freeze=1;progress=e.progress
	b.step(0.1);assert(e.progress==progress)
	print("NATIVE_HOUND PASS real sprint at half HP, freeze, slow and Thorn Netter counter")
	quit()

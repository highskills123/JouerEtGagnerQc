extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	for type in ["courier","scout","courier","boss","scout"]:b.spawn(type)
	var c:Dictionary=b.enemies[0];var a:Dictionary=b.enemies[1];var c2:Dictionary=b.enemies[2];var boss:Dictionary=b.enemies[3];var far:Dictionary=b.enemies[4]
	c.progress=1;a.progress=1;c2.progress=1;boss.progress=1;far.progress=8
	c.hp=1;c2.hp=1
	b.hit(c,10);b.hit(c2,10)
	var before:float=a.progress
	b.step(0.1)
	assert(is_equal_approx(a.courier_haste,2.3) and is_equal_approx(a.progress-before,float(catalog.enemies.scout.speed)*0.125))
	assert(boss.courier_haste==0 and far.courier_haste==0)
	b.tower_hit({"type":"tide"},a,1);assert(a.courier_haste==0)
	b.spawn("courier");var chilled:Dictionary=b.enemies[-1];chilled.progress=a.progress;chilled.hp=1
	b.tower_hit({"type":"frost"},chilled,100);assert(chilled.hp<=0 and chilled.slow>0)
	b.step(0.01);assert(a.courier_haste==0)
	b.spawn("courier");var burning:Dictionary=b.enemies[-1];burning.progress=a.progress;burning.hp=1;burning.burn=2;burning.burn_dps=100
	b.step(0.1);assert(a.courier_haste>0)
	print("NATIVE_COURIER PASS nonstacking pre-move pulse, excludes bosses/far, lethal slow and Tide purge, burn death")
	quit()

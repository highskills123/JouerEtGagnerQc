extends SceneTree
func _initialize()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(data,0)
	b.begin_wave();b.spawn("anchor")
	var e:Dictionary=b.enemies[0]
	e.hp=500;e.shield=50;e.progress=3.0
	b.tower_hit({"type":"prism"},e,10)
	assert(e.shield<50 and e.hp==500)
	e.shield=5
	b.tower_hit({"type":"rift"},e,36)
	assert(e.shield==0 and is_equal_approx(e.progress,1.85) and e.push_guard==3)
	var before:float=e.progress
	b.tower_hit({"type":"gale"},e,18)
	assert(e.progress==before)
	b.tower_hit({"type":"dial"},e,19)
	assert(is_equal_approx(e.push_guard,1.8))
	e.push_guard=0
	b.tower_hit({"type":"gale"},e,18)
	assert(is_equal_approx(e.progress,before-0.75))
	b.spawn("boss")
	var boss:Dictionary=b.enemies[1]
	boss.progress=3
	b.tower_hit({"type":"gale"},boss,18)
	assert(boss.progress==3)
	b.spawn("scout")
	var scout:Dictionary=b.enemies[2];scout.hp=1000
	b.tower_hit({"type":"tide"},scout,14)
	assert(scout.slow==1.15)
	var hp:float=scout.hp
	b.tower_hit({"type":"glacier"},scout,28)
	assert(is_equal_approx(hp-scout.hp,42))
	b.tower_hit({"type":"phoenix"},scout,18)
	assert(scout.burn==3.0 and scout.burn_dps>0)
	hp=scout.hp
	b.tower_hit({"type":"cinderblade"},scout,30)
	assert(is_equal_approx(hp-scout.hp,43.5))
	hp=scout.hp
	b.tower_hit({"type":"twilight"},scout,30)
	assert(is_equal_approx(hp-scout.hp,54.0))
	print("NATIVE_TOWER_TACTICS PASS shields, break push, immunity/recovery, chilled/burn combo")
	quit()

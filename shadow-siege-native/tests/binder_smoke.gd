extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.gold=2000;assert(b.place(Vector2i(1,1),"blade"))
	b.begin_wave();b.queue.clear();b.spawn("binder");b.spawn("binder");b.hero_attack_cd=100
	var e:Dictionary=b.enemies[0];var e2:Dictionary=b.enemies[1];e.progress=1;e2.progress=1
	var t:Dictionary=b.towers[0]
	var base:float=catalog.towers.blade.interval
	assert(is_equal_approx(b.guardian_interval(t),base*1.25))
	b.step(0.01);assert(is_equal_approx(t.cooldown,base*1.25))
	e.freeze=2;e2.burn=2
	assert(is_equal_approx(b.guardian_interval(t),base))
	e.freeze=0;b.tower_hit({"type":"exorcist"},e,1)
	assert(e.silence==2.5 and is_equal_approx(b.guardian_interval(t),base))
	e.silence=0;e2.burn=0
	assert(b.place(Vector2i(2,1),"warder"))
	assert(is_equal_approx(b.guardian_interval(t),base))
	assert(not b.binder_source(b.towers[1]).is_empty())
	assert(b.sell(Vector2i(2,1)) and is_equal_approx(b.guardian_interval(t),base*1.25))
	print("NATIVE_BINDER PASS actual slower shot, nonstacking, burn/freeze/Seal counters and Warder protection")
	quit()

extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.gold=2000
	assert(b.place(Vector2i(1,1),"blade"))
	assert(b.place(Vector2i(2,1),"sun"))
	assert(b.place(Vector2i(0,1),"sun"))
	assert(b.place(Vector2i(8,7),"blade"))
	var t:Dictionary=b.towers[0]
	var sun:Dictionary=b.towers[1]
	assert(not b.sun_source(t).is_empty())
	assert(b.sun_source(sun).is_empty())
	assert(is_equal_approx(b.guardian_interval(t),float(catalog.towers.blade.interval)*0.85))
	assert(is_equal_approx(b.guardian_interval(b.towers[3]),float(catalog.towers.blade.interval)))
	b.begin_wave();b.spawn("scout");b.enemies[0].progress=1.0
	b.step(0.01)
	assert(is_equal_approx(t.cooldown,float(catalog.towers.blade.interval)*0.85))
	assert(b.sell(Vector2i(2,1)));assert(not b.sun_source(t).is_empty())
	assert(b.sell(Vector2i(0,1)));assert(b.sun_source(t).is_empty())
	assert(is_equal_approx(b.guardian_interval(t),float(catalog.towers.blade.interval)))
	print("NATIVE_SUN PASS real shot interval, aura radius, nonstacking, excludes Sun and removes on sale")
	quit()

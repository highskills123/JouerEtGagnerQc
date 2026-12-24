extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	assert(b.place(Vector2i(2,1),"bell"))
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	for i in range(3):b.spawn("scout")
	var first:Dictionary=b.enemies[0];var nearby:Dictionary=b.enemies[1];var escape:Dictionary=b.enemies[2]
	first.progress=2.0;nearby.progress=1.8;escape.progress=1.7
	for e in b.enemies:e.hp=200;e.max_hp=200
	b.step(0.01)
	assert(b.bell_echoes.size()==1 and first.hp==200 and nearby.hp==200)
	var echo:Dictionary=b.bell_echoes[0]
	assert(echo.time==0.55 and echo.radius==1.2)
	# One target leaves the original ring, while the other two stay.
	escape.progress=8.0
	b.update_bell_echoes(0.30);assert(first.hp==200 and b.bell_echoes.size()==1)
	assert(b.sell(Vector2i(2,1)))
	b.update_bell_echoes(0.25)
	assert(b.bell_echoes.is_empty() and first.hp==177 and nearby.hp==177 and escape.hp==200)
	assert(first.slow==1.8 and nearby.slow==1.8 and escape.slow==0.0)
	print("NATIVE_BELL PASS delayed fixed-area echo, two targets hit, escaped target safe, source sale retains already-rung echo")
	quit()

extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.gold=2000;assert(b.place(Vector2i(1,1),"harp"));assert(b.place(Vector2i(2,1),"blade"))
	var harp:Dictionary=b.towers[0];var blade:Dictionary=b.towers[1]
	b.begin_wave();b.queue.clear();b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.progress=1
	b.tower_hit(harp,e,10);assert(e.harp_time==3 and e.harp_source==harp.id)
	b.tower_hit(harp,e,10);assert(e.hp==980 and e.harp_time==3)
	b.hit(e,10);assert(e.hp==970 and e.harp_time==3)
	b.tower_hit(blade,e,10);assert(e.hp==957 and e.harp_time==0)
	b.tower_hit(blade,e,10);assert(e.hp==947)
	b.tower_hit(harp,e,10);var old_source:int=harp.id
	assert(b.sell(Vector2i(1,1)) and b.place(Vector2i(1,1),"harp"))
	var new_harp:Dictionary=b.towers[-1];assert(new_harp.id!=old_source)
	b.tower_hit(new_harp,e,10);assert(e.hp==924 and e.harp_source==new_harp.id)
	b.hero_attack_cd=100
	for t in b.towers:t.cooldown=100
	b.step(3.1);assert(e.harp_time==0)
	print("NATIVE_HARP PASS mark duration, different guardian bonus, hero/same-source exclusion, distinct redeployed ID")
	quit()

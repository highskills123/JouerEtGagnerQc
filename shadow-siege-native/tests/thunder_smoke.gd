extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	assert(b.place(Vector2i(2,1),"thunder"))
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	for i in range(4):b.spawn("scout")
	var first:Dictionary=b.enemies[0];var second:Dictionary=b.enemies[1];var third:Dictionary=b.enemies[2];var far:Dictionary=b.enemies[3]
	first.progress=3;second.progress=4.5;third.progress=5.9;far.progress=12
	for e in b.enemies:e.hp=1000
	var t:Dictionary=b.towers[0]
	b.set_priority(t.cell,"near")
	# Set the first target nearer than its neighbors and still within guardian range.
	assert(is_same(b.target_for(t),first))
	b.step(0.01)
	var damage:=float(catalog.towers.thunder.damage)
	assert(is_equal_approx(first.hp,1000-damage))
	assert(is_equal_approx(second.hp,1000-damage*0.76))
	assert(is_equal_approx(third.hp,1000-damage*0.76*0.76))
	assert(far.hp==1000 and b.attack_fx.size()==3)
	print("NATIVE_THUNDER PASS actual direct shot, two chained hits, decaying damage, range and unique targets")
	quit()

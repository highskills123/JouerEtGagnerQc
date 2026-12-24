extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("husk")
	var e:Dictionary=b.enemies[0];e.progress=3.0
	var gold:int=b.gold
	b.hit(e,e.hp+1);b.step(0.01)
	assert(b.enemies.size()==2 and b.enemies[0].type=="splinter" and b.enemies[1].type=="splinter")
	assert(is_equal_approx(b.enemies[0].progress,3.0) and is_equal_approx(b.enemies[1].progress,2.68))
	assert(b.gold==gold+int(catalog.enemies.husk.bounty))
	for child in b.enemies:assert(catalog.enemies[child.type].bounty==0)
	b.enemies.clear();b.spawn("husk");e=b.enemies[0];e.hp=1;e.burn=0.01;e.burn_dps=100
	b.step(0.05);assert(b.enemies.is_empty())
	assert(b.phase=="build")
	b.begin_wave();b.queue.clear();b.spawn("husk");e=b.enemies[0];e.hp=1
	assert(b.place(Vector2i(1,1),"flame"));var t:Dictionary=b.tower_at(Vector2i(1,1))
	b.tower_hit(t,e,10);assert(e.charred);b.step(0.01);assert(b.enemies.is_empty())
	b.begin_wave();b.queue.clear();b.spawn("husk");e=b.enemies[0];e.hp=1
	assert(b.cast(Vector2i(b.point(e).round())));assert(e.charred);b.step(0.01);assert(b.enemies.is_empty())
	print("NATIVE_HUSK PASS two fast zero-bounty offspring; lethal fire, last burn tick and Akira skill prevent splitting")
	quit()

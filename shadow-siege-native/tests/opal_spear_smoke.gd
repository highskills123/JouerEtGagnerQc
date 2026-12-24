extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0,"normal","ren");b.gold=600
	assert(b.place(Vector2i(1,1),"etcher") and b.place(Vector2i(2,1),"opalspear"))
	b.begin_wave();b.queue.clear()
	b.spawn("scout");b.spawn("scout")
	var e:Dictionary=b.enemies[0];var other:Dictionary=b.enemies[1]
	e.progress=1.0;other.progress=2.8
	e.hp=1000;e.max_hp=1000;other.hp=1000;other.max_hp=1000
	var spear:Dictionary=b.towers[1]
	assert(spear.priority=="etched" and b.target_for(spear).id==other.id)
	b.tower_hit(b.towers[0],e,1.0)
	assert(b.target_for(spear).id==e.id)
	var before:float=e.hp;var mark:float=e.etcher_time
	b.tower_hit(spear,e,30.0)
	assert(is_equal_approx(before-e.hp,45.0) and e.etcher_time==mark and b.opal_marked_hits==1)
	b.tower_hit(spear,e,30.0);assert(b.opal_marked_hits==1 and e.etcher_time==mark)
	before=other.hp;b.tower_hit(spear,other,30.0)
	assert(is_equal_approx(before-other.hp,30.0))
	b.tower_hit(b.towers[0],other,1.0);b.tower_hit(spear,other,30.0)
	assert(b.opal_marked_hits==2)
	assert(b.cast(Vector2i(2,2)) and e.etcher_time==0 and other.etcher_time==0)
	assert(b.target_for(spear).id==other.id)
	print("NATIVE_OPAL_SPEAR PASS actual etched priority, +50% damage, distinct count, preserved and consumed mark")
	quit()

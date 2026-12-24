extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.begin_wave()
	for kind in ["warden","warden","scout","boss","scout"]:b.spawn(kind)
	var w:Dictionary=b.enemies[0];var w2:Dictionary=b.enemies[1];var e:Dictionary=b.enemies[2];var boss:Dictionary=b.enemies[3];var far:Dictionary=b.enemies[4]
	w.progress=1;w2.progress=1;e.progress=1.2;boss.progress=1;far.progress=10
	e.hp=1000;far.hp=1000
	assert(not b.lantern_source(e).is_empty())
	assert(b.lantern_source(w).is_empty() and b.lantern_source(boss).is_empty() and b.lantern_source(far).is_empty())
	b.hit(e,100);assert(e.hp==930)
	b.hit(e,100,0,true);assert(e.hp==830)
	w2.freeze=2
	b.tower_hit({"type":"prism"},w,1)
	assert(w.ward_muted==2.4 and b.lantern_source(e).is_empty())
	b.hit(e,100);assert(e.hp==730)
	w.ward_muted=0
	assert(not b.lantern_source(e).is_empty())
	w.hp=0;assert(b.lantern_source(e).is_empty())
	print("NATIVE_WARDEN PASS 30% damage prevention, no stacking, Prism/freeze, no boss/self, Ren bypass")
	quit()

extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0,"normal","ren");b.gold=700
	assert(b.place(Vector2i(2,1),"weaver") and b.place(Vector2i(1,1),"exorcist"))
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("leech");b.spawn("leech")
	var e:Dictionary=b.enemies[0];var other:Dictionary=b.enemies[1]
	e.progress=1.5;other.progress=1.6;e.hp=1000;other.hp=1000
	for t in b.towers:t.cooldown=100
	assert(not b.hero_leech_source().is_empty() and is_equal_approx(b.hero_skill_recovery(),0.72))
	b.skill_cd=10
	var view:=SiegeRuneLeechFX.link_state(b)
	assert(view.active and view.source_id==e.id and view.recovering and is_equal_approx(view.recovery,.72))
	assert(SiegeRuneLeechFX.pose_for(e,view,0.0)==1 and SiegeRuneLeechFX.pose_for(e,view,.5)==2 and SiegeRuneLeechFX.pose_for(other,view,.5)==0)
	var a:=Vector2(2,5);var z:=Vector2(8,11)
	var points:=SiegeRuneLeechFX.tether_points(a,z,1.0,3.0)
	assert(points.size()==13 and points[0]==a and points[-1]==z)
	b.hero_seal_time=4.0;assert(not SiegeRuneLeechFX.link_state(b).active and is_equal_approx(SiegeRuneLeechFX.link_state(b).recovery,0.0))
	b.hero_seal_time=0.0
	b.step(1.0)
	assert(is_equal_approx(b.skill_cd,9.28))
	e.freeze=2;other.freeze=2
	assert(b.hero_leech_source().is_empty() and is_equal_approx(b.hero_skill_recovery(),1.2) and not SiegeRuneLeechFX.link_state(b).active)
	assert(SiegeRuneLeechFX.pose_for(e,SiegeRuneLeechFX.link_state(b),1.0)==3)
	e.freeze=0;other.freeze=0
	b.tower_hit(b.towers[1],e,1);b.tower_hit(b.towers[1],other,1)
	assert(e.silence==2.5 and other.silence==2.5 and b.hero_leech_source().is_empty() and SiegeRuneLeechFX.pose_for(other,SiegeRuneLeechFX.link_state(b),1.0)==3)
	e.silence=0;other.silence=0
	assert(b.move_hero(Vector2i(b.path[8])))
	assert(b.hero_leech_source().is_empty() and not SiegeRuneLeechFX.link_state(b).active)
	print("NATIVE_RUNE_LEECH PASS real recovery 72%, nonstack, freeze/silence/move counter")
	quit()

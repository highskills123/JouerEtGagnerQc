extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	assert(b.place(Vector2i(1,1),"blade"))
	b.begin_wave();b.spawn("titan")
	b.enemies[0].progress=1.0
	b.hero_attack_cd=100.0
	b.step(0.01)
	assert(b.blade_frame(b.towers[0].id)==0 and b.attack_fx.is_empty())
	b.step(0.14)
	assert(b.attack_fx.size()==1)
	var shot:Dictionary=b.attack_fx[0]
	assert(shot.kind=="sword_impact" and shot.origin==Vector2(1,1) and shot.target.distance_to(Vector2(1,2))<0.25)
	assert(b.cast(Vector2i(1,2)))
	assert(b.attack_fx.size()==3 and b.attack_fx[-1].kind=="skill" and b.attack_fx.any(func(f):return f.kind=="shield_break"))
	b.phase="build"
	b.step(1.0)
	assert(b.attack_fx.is_empty())
	for i in range(110):b.add_fx(Vector2.ZERO,Vector2.ONE,Color.WHITE,"shot",1)
	assert(b.attack_fx.size()==96)
	b.tick_fx(1.1)
	assert(b.attack_fx.is_empty())
	print("NATIVE_EFFECTS PASS real tower shot and skill effects, expiry and bounded pool")
	quit()

extends SceneTree
func _initialize()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var script=load("res://scripts/battle.gd")
	var sora=script.new(data,0,"normal","sora")
	sora.begin_wave()
	sora.spawn("phantom")
	sora.spawn("titan")
	var foe:Dictionary=sora.enemies[0]
	var titan:Dictionary=sora.enemies[1]
	foe.progress=2.0;titan.progress=2.0
	assert(sora.cast(Vector2i(2,2)))
	assert(is_equal_approx(foe.progress,1.15) and foe.slow==1.4 and foe.push_guard==3.0)
	assert(titan.progress==2.0)
	var hana=script.new(data,0,"normal","hana")
	assert(hana.place(Vector2i(1,1),"blade"))
	hana.towers[0].cooldown=0.6
	hana.begin_wave()
	assert(not hana.cast(Vector2i(1,2)) and hana.towers[0].cooldown==0.6)
	hana.spawn("titan")
	assert(hana.cast(Vector2i(1,2)) and is_equal_approx(hana.towers[0].cooldown,0.3))
	var aiko=script.new(data,0,"normal","aiko")
	assert(aiko.place(Vector2i(1,1),"blade"))
	aiko.begin_wave();aiko.spawn("titan")
	assert(aiko.cast(Vector2i(1,2)))
	assert(aiko.towers[0].weave==4 and is_equal_approx(aiko.guardian_range(aiko.towers[0]),1.98))
	var mira=script.new(data,0,"normal","mira")
	mira.begin_wave();mira.spawn("titan")
	assert(mira.move_hero(Vector2i(1,2)) and mira.hero_cd>0)
	assert(mira.cast(Vector2i(0,2)) and mira.hero_cd==0)
	var akira=script.new(data,0,"normal","akira")
	akira.begin_wave()
	akira.spawn("titan");akira.spawn("titan");akira.spawn("titan")
	assert(akira.cast(Vector2i(0,2)))
	var target:Dictionary=akira.enemies[0]
	var near:Dictionary=akira.enemies[1]
	akira.enemies[2].progress=7.0
	var distant:Dictionary=akira.enemies[2]
	var health:float=near.hp
	var far_health:float=distant.hp
	akira.guardian_hit(target,10)
	assert(target.ember==0 and near.hp<health and distant.hp==far_health)
	health=near.hp
	akira.guardian_hit(target,10)
	assert(near.hp==health)
	print("NATIVE_SUPPORT_SKILLS PASS Sora push, Hana recharge, Aiko range, Mira movement, Akira ember")
	quit()

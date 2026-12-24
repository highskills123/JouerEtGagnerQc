extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.begin_wave()
	b.spawn("healer");b.spawn("armor");b.spawn("scout");b.spawn("shield")
	var shaman:Dictionary=b.enemies[0]
	var ally:Dictionary=b.enemies[1]
	var far:Dictionary=b.enemies[2]
	var dead:Dictionary=b.enemies[3]
	shaman.progress=2;ally.progress=2.5;far.progress=8;dead.progress=2.2
	shaman.hp=20;ally.hp=20;far.hp=10;dead.hp=0
	var expected:float=20+roundf(ally.max_hp*0.08)
	b.update_shaman(shaman,0.05)
	assert(ally.hp==expected and shaman.hp==20 and far.hp==10 and dead.hp==0)
	assert(b.attack_fx.size()==1 and b.attack_fx[0].kind=="heal")
	b.update_shaman(shaman,2.2)
	assert(ally.hp==expected)
	b.update_shaman(shaman,0.2)
	assert(ally.hp>expected)
	ally.hp=ally.max_hp-1
	shaman.heal_cd=0
	b.update_shaman(shaman,0.05)
	assert(ally.hp==ally.max_hp)
	shaman.hp=0;ally.hp=10;shaman.heal_cd=0
	b.update_shaman(shaman,0.05)
	assert(ally.hp==10)
	# Actual simulation step triggers healing, not only the isolated helper.
	b.enemies.clear();b.queue.clear();b.spawn("healer");b.spawn("armor")
	b.enemies[1].hp=10;b.hero_attack_cd=10
	b.step(0.05)
	assert(b.enemies[1].hp>10)
	print("NATIVE_SHAMAN PASS allied healing, pulse cooldown, radius, cap, no resurrection/self heal, actual tick")
	quit()

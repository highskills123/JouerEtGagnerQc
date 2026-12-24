extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0);b.gold=1000
	assert(b.place(Vector2i(2,1),"beacon") and b.place(Vector2i(1,1),"beacon"))
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("stalker");b.spawn("stalker")
	var a:Dictionary=b.enemies[0];var far:Dictionary=b.enemies[1]
	a.progress=2.0;far.progress=9.0
	for e in b.enemies:e.hp=e.max_hp*0.54
	for t in b.towers:t.cooldown=100
	b.step(0.01)
	assert(a.phase_used and not b.phase_veiled(a) and b.phase_veiled(far) and b.stalkers_revealed==1)
	assert(b.towers[0].cooldown>90 and b.towers[1].cooldown>90)
	b.step(0.01);assert(b.stalkers_revealed==1 and not b.phase_veiled(a))
	far.progress=2.0;b.step(0.01)
	assert(not b.phase_veiled(far) and b.stalkers_revealed==2)
	b.step(0.01);assert(b.stalkers_revealed==2)
	print("NATIVE_BEACON PASS passive reveal with both towers cooling, outside radius preserved, nonstacking and one count per foe")
	quit()

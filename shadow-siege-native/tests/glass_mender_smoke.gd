extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	for type in ["glassmender","shield","scarab","shield","boss"]:b.spawn(type)
	var m:Dictionary=b.enemies[0];var a:Dictionary=b.enemies[1];var blocked:Dictionary=b.enemies[2];var far:Dictionary=b.enemies[3];var boss:Dictionary=b.enemies[4]
	m.progress=1;a.progress=1.2;blocked.progress=1.3;far.progress=9;boss.progress=1
	for e in [a,blocked,far,boss]:e.shield=0
	boss.max_shield=100
	blocked.repair_block=5;blocked.shell_delay=5
	b.update_glass_mender(m,2.3);assert(a.shield==0)
	b.update_glass_mender(m,0.2)
	assert(a.shield==roundf(a.max_shield*0.2) and blocked.shield==0 and far.shield==0 and boss.shield==0)
	assert(b.attack_fx[-1].kind=="heal")
	m.freeze=3;m.glass_cd=0
	b.update_glass_mender(m,3);assert(a.shield==roundf(a.max_shield*0.2))
	m.freeze=0;b.tower_hit({"type":"exorcist"},m,1)
	assert(m.silence==2.5)
	b.update_glass_mender(m,3);assert(a.shield==roundf(a.max_shield*0.2))
	m.silence=0;m.glass_cd=0;a.shield=a.max_shield-1
	b.step(0.01);assert(a.shield==a.max_shield)
	print("NATIVE_GLASS_MENDER PASS actual repair pulse, cap, radius, Obsidian, freeze/Seal, boss exclusion")
	quit()

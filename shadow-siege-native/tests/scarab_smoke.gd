extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.begin_wave();b.spawn("scarab");b.spawn("boss")
	var e:Dictionary=b.enemies[0];var boss:Dictionary=b.enemies[1]
	var full:float=e.max_shield
	b.hit(e,20)
	assert(e.shield<full and e.shell_delay==2.5)
	var damaged:float=e.shield
	b.update_shell(e,2.4);assert(e.shield==damaged)
	b.update_shell(e,0.2);assert(e.shield>damaged)
	b.update_shell(e,20);assert(e.shield==full)
	e.shield=0;e.burn=2
	b.update_shell(e,1);assert(e.shield==0)
	e.burn=0;b.tower_hit({"type":"obsidian"},e,1)
	assert(e.repair_block==3)
	b.update_shell(e,2.6);assert(e.shield==0)
	b.update_shell(e,0.5);assert(e.shield>0)
	b.tower_hit({"type":"obsidian"},boss,1);assert(boss.repair_block==0)
	b.enemies.clear();b.queue.clear();b.spawn("scarab");b.enemies[0].shield=0;b.hero_attack_cd=10
	b.step(0.05);assert(b.enemies[0].shield>0)
	print("NATIVE_SCARAB PASS recharge, hit delay, burn, Obsidian counter, boss immunity, actual tick")
	quit()

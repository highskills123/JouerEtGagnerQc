extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.gold=1000;assert(b.place(Vector2i(1,1),"moon"))
	var t:Dictionary=b.towers[0]
	b.begin_wave();b.spawn("scout");b.spawn("scout")
	var e:Dictionary=b.enemies[0];var other:Dictionary=b.enemies[1]
	e.hp=1000;other.hp=1000
	for i in range(2):b.tower_hit(t,e,10)
	assert(e.hp==980 and t.moon_hits==2)
	b.tower_hit(t,e,10)
	assert(e.hp==960 and t.moon_hits==0 and b.attack_fx[-1].kind=="moon")
	b.tower_hit(t,e,10);b.tower_hit(t,e,10)
	b.tower_hit(t,other,10)
	assert(other.hp==990 and t.moon_hits==1)
	b.tower_hit(t,e,10);assert(e.hp==930 and t.moon_hits==1)
	b.phase="build";assert(b.begin_wave());assert(t.moon_hits==0 and t.moon_target==-1)
	# Ordinary simulation uses the same tracked shot logic.
	b.enemies.clear();b.queue.clear();b.spawn("scout");b.enemies[0].progress=1;b.enemies[0].hp=1000
	b.hero_attack_cd=100
	for i in range(3):
		t.cooldown=0;b.step(0.01)
	assert(t.moon_hits==0 and b.enemies[0].hp<930)
	print("NATIVE_MOON PASS third direct strike, switching identity, wave reset and actual shot sequence")
	quit()

extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,0);b.gold=1000
	assert(b.place(Vector2i(1,1),"spirit"))
	assert(b.begin_wave());b.queue.clear();b.hero_attack_cd=100;b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.max_hp=1000
	b.step(0.02)
	assert(b.archer_frame(b.towers[0].id)==0 and b.arrows.is_empty() and e.hp==1000)
	for i in range(30):
		b.step(0.01)
		if not b.arrows.is_empty():break
	assert(b.arrows.size()==1 and e.hp==1000)
	var projectile:Dictionary=b.arrows[0];var origin:Vector2=projectile.origin
	b.step(0.06)
	assert(b.arrows.size()==1 and projectile.position.distance_to(origin)>0.0 and e.hp==1000)
	assert(projectile.position.distance_to(projectile.target)>0.0)
	for i in range(40):
		b.step(0.02)
		if b.arrows.is_empty():break
	assert(b.arrows.is_empty() and e.hp<1000 and b.attack_fx.any(func(f):return f.kind=="arrow_impact"))
	print("NATIVE_ARCHER_ARROW PASS actual shot flight, moving target and damage only on arrival")
	quit()

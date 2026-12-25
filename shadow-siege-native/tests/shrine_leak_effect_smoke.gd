extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func impacts(b)->Array:
	return b.attack_fx.filter(func(fx):return fx.kind=="shrine_hit")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,3,"siege")
	assert(b.begin_wave())
	b.spawn("scout",0)
	b.enemies[-1].hp=0
	b.step(.1)
	assert(impacts(b).is_empty())
	var before:int=b.lives
	for lane in [0,1]:
		b.spawn("scout",lane)
		var e:Dictionary=b.enemies[-1]
		e.progress=float(b.enemy_route(e).size())-1.01
	b.step(.1)
	var hits:=impacts(b)
	assert(hits.size()==1 and int(hits[0].loss)==before-b.lives)
	assert(hits[0].target==b.path[-1] and hits[0].target==b.alternate_path[-1])
	var old_time:float=hits[0].time
	before=b.lives
	b.spawn("scout",0);b.enemies[-1].progress=float(b.path.size())-1.01
	b.step(.05)
	assert(impacts(b).size()==1 and int(hits[0].loss)>before-b.lives and float(hits[0].time)<old_time)
	b.tick_fx(.7);assert(impacts(b).is_empty())
	b.lives=1
	b.spawn("scout",1);b.enemies[-1].progress=float(b.alternate_path.size())-1.01
	b.step(.1)
	assert(b.lives==0 and b.phase=="lost" and impacts(b).size()==1 and impacts(b)[0].loss==1)
	print("NATIVE_SHRINE_LEAK_EFFECT PASS actual dual-lane loss, coalescing, expiry and defeat clamp")
	quit()

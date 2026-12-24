extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.begin_wave());b.queue.clear();b.hero_attack_cd=100;b.spawn("shield")
	var e:Dictionary=b.enemies[0]
	var start:float=e.shield
	assert(start>3 and e.hp>0)
	b.hit(e,1.0)
	assert(e.shield<start and not b.attack_fx.any(func(f):return f.kind=="shield_break"))
	b.hit(e,1.0,0.0,true)
	assert(e.shield>0 and not b.attack_fx.any(func(f):return f.kind=="shield_break"))
	b.hit(e,e.shield)
	assert(e.shield<=0 and b.attack_fx.filter(func(f):return f.kind=="shield_break").size()==1)
	b.hit(e,.5)
	assert(b.attack_fx.filter(func(f):return f.kind=="shield_break").size()==1)
	e.shield=3.0;b.hit(e,3.0)
	assert(b.attack_fx.filter(func(f):return f.kind=="shield_break").size()==2)
	b.step(.4)
	assert(not b.attack_fx.any(func(f):return f.kind=="shield_break"))
	print("NATIVE_SHIELD_SHATTER PASS actual first shield depletion, no bypass/partial duplicate, genuine recharge can break again")
	quit()

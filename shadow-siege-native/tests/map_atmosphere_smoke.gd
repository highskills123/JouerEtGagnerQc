extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var f=scene.field
	assert(f.AMBIENT_THEMES.size()==25 and f.ambient_budget()==12)
	var styles:Dictionary={}
	for realm in range(25):
		f.realm_index=realm
		var first:Dictionary=f.ambient_mote(2,1.0)
		var next:Dictionary=f.ambient_mote(2,2.0)
		styles[first.kind]=true
		assert(first==f.ambient_mote(2,1.0) and first.position!=next.position)
		assert(Rect2(Vector2.ZERO,f.size).has_point(first.position))
		assert(first.color.a<=0.22 and first.color.a>=0)
	assert(styles.size()==5)
	f.realm_index=0
	assert(f.ambient_mote(0,1.0).kind=="petal")
	f.visual_quality="balanced";assert(f.ambient_budget()==4)
	var initial_gold:int=scene.battle.gold
	assert(scene.battle.begin_wave())
	scene.battle.step(0.1);f.queue_redraw();await process_frame
	var clock:float=scene.battle.elapsed
	var stopped:Dictionary=f.ambient_mote(0,clock)
	assert(stopped==f.ambient_mote(0,clock))
	assert(scene.battle.wave==1 and scene.battle.gold==initial_gold)
	print("NATIVE_MAP_ATMOSPHERE PASS 25 map palettes, five distinct motifs, deterministic time, bounded opacity, balanced budget, real wave unchanged")
	quit()

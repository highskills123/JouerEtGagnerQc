extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.chosen_hero="sora";scene.start(0);await process_frame
	var b=scene.battle;var f=scene.field
	scene.set_process(false)
	scene.launch.pressed.emit();b.queue.clear()
	for i in range(11):
		b.spawn("scout")
		var e:Dictionary=b.enemies[-1];e.progress=1.0+float(i%3)*0.05;e.hp=1000;e.max_hp=1000
	b.spawn("scout");b.enemies[-1].progress=12.0
	var outside:Dictionary=b.enemies[-1]
	var tile:Vector2i=Vector2i(b.point(b.enemies[0]).round())
	var actual:Array[Dictionary]=b.skill_targets(tile)
	assert(actual.size()==11)
	var expected:=PackedVector2Array()
	for i in range(8):expected.append(b.point(actual[i]))
	var before:float=outside.hp
	assert(b.cast(tile))
	var fx:Dictionary=b.attack_fx[-1]
	assert(fx.hero_spell=="sora" and fx.hit_total==11 and fx.hit_points==expected and fx.hit_points.size()==8)
	assert(outside.hp==before and b.skill_cd>0 and b.point(actual[0])!=expected[0])
	var fx_count:int=b.attack_fx.size()
	assert(not b.cast(tile) and b.attack_fx.size()==fx_count)
	f.queue_redraw();await process_frame
	print("NATIVE_SPELL_CONTACTS PASS bounded exact real pre-push impact positions, actual hit count, unrelated enemy unaffected and cooldown protected")
	quit()

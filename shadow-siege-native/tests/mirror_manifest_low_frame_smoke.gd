extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(9,true);scene.field.set_process(false);await process_frame
	var b=scene.battle;var f=scene.field
	assert(b.begin_wave())
	for i in range(1600):
		b.step(.025)
		if b.enemies.any(func(e):return e.type=="empress"):break
	var queen:Dictionary={}
	for e in b.enemies:
		if e.type=="empress":queen=e;break
	assert(not queen.is_empty())
	b.hit(queen,queen.max_hp*.45,1.0,true);b.update_boss(queen,.01)
	# Guard timing is mechanical and immediate; slower visual pacing is independent.
	assert(queen.boss_phase==1 and b.mirror_guards(queen).size()==2)
	var visible:Dictionary={}
	for i in range(8):
		visible[f.mirror_manifest_pose(queen)]=true
		b.update_boss(queen,.25)
	assert(visible.size()==4 and visible.has(0) and visible.has(1) and visible.has(2) and visible.has(3))
	assert(b.mirror_guards(queen).size()==2 and f.mirror_manifest_pose(queen)==3)
	for guard in b.mirror_guards(queen):b.hit(guard,guard.max_hp*2,1.0,true)
	b.update_boss(queen,.01)
	assert(queen.boss_phase==2 and f.mirror_manifest_pose(queen)==-1)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_MIRROR_MANIFEST_LOW_FRAME PASS all four distinct poses sampled at four FPS, immediate real ward and immediate break unchanged")
	quit()

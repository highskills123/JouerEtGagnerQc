extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var f=scene.field
	var b=scene.battle
	f.set_process(false)
	f.enemy_pose_cache.clear();f.enemy_pose_partial.clear();f.planned_enemy_wave=-1
	var expected:Array[String]=f.needed_enemy_families(b.wave_queue(1))
	assert(expected.size()>0 and f.enemy_pose_cache.is_empty())
	var gold:int=b.gold
	f.prewarm_enemy_step(.10)
	assert(f.enemy_pose_cache.is_empty() and f.enemy_pose_partial.size()==1)
	assert(f.enemy_pose_partial[expected[0]].size()==2)
	f.prewarm_enemy_step(.10)
	assert(f.enemy_pose_partial[expected[0]].size()==3)
	var first:Texture2D=f.enemy_pose_partial[expected[0]][1]
	scene.launch.pressed.emit()
	assert(b.phase=="wave" and b.wave==1 and b.gold==gold)
	assert(f.enemy_pose_cache.size()==expected.size() and f.enemy_pose_partial.is_empty())
	assert(f.enemy_pose_cache[expected[0]][1]==first)
	for k in expected:assert(f.enemy_pose_cache[k].size()==4)
	var queues:Array=b.queue.duplicate()
	f.prewarm_enemy_step(1.0)
	assert(b.queue==queues and b.gold==gold)
	scene.show_menu();scene.start(0,false,true);await process_frame
	f=scene.field;b=scene.battle
	f.set_process(false);f.enemy_pose_cache.clear();f.enemy_pose_partial.clear();f.planned_enemy_wave=-1
	var families:Array[String]=f.needed_enemy_families(b.wave_queue(1))
	for i in range(20):f.prewarm_enemy_step(.10)
	assert(f.enemy_pose_cache.size()==families.size() and f.enemy_pose_partial.is_empty())
	assert(b.wave==0 and b.phase=="build" and b.gold==420)
	print("NATIVE_ENEMY_PREWARM PASS incremental actual queue texture preparation, immediate launch completes partial cache, combat untouched")
	quit()

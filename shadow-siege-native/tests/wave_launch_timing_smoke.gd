extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var f=scene.field;var b=scene.battle
	f.set_process(false)
	var queue:Array=b.wave_queue(1)
	f.enemy_pose_cache.clear();f.enemy_pose_partial.clear();f.planned_enemy_wave=-1
	var initial:int=f.missing_enemy_frames(queue)
	assert(initial>0)
	for i in range(24):f.prewarm_enemy_step(.10)
	assert(f.missing_enemy_frames(queue)==0)
	var elapsed:float=b.elapsed
	scene.launch.pressed.emit()
	assert(b.phase=="wave" and b.wave==1 and b.queue==queue and b.elapsed==elapsed)
	assert(scene.last_wave_launch.remaining_frames==0 and scene.last_wave_launch.sim_elapsed==elapsed)
	assert(scene.last_wave_launch.command_ms>=scene.last_wave_launch.warm_ms)
	var snapshot:Dictionary=scene.last_wave_launch.duplicate()
	scene.launch_battle_wave()
	assert(scene.last_wave_launch==snapshot and b.wave==1)
	scene.show_menu();scene.start(0,false,true);await process_frame
	assert(scene.last_wave_launch.is_empty())
	f=scene.field;b=scene.battle;f.set_process(false);f.enemy_pose_cache.clear();f.enemy_pose_partial.clear()
	var cold:int=f.missing_enemy_frames(b.wave_queue(1))
	scene.launch_battle_wave()
	assert(cold>0 and scene.last_wave_launch.remaining_frames==cold and b.elapsed==0.0 and b.wave==1)
	assert(f.missing_enemy_frames(b.queue)==0)
	print("NATIVE_WAVE_LAUNCH_TIMING PASS actual queue prepared before wave, warm/cold measured separately, simulation unchanged")
	quit()

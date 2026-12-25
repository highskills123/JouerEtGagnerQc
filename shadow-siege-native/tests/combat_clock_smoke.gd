extends SceneTree
func _initialize()->void:call_deferred("run")
func sample(scene:Control,frames:int,interval:float)->Dictionary:
	scene.start(0)
	scene.launch.pressed.emit()
	var b:SiegeBattle=scene.battle
	var steps:=0
	for i in range(frames):
		steps+=scene.advance_battle_clock(interval)
	assert(steps==60 and is_equal_approx(b.elapsed,2.0))
	var best:=0
	var cell:=Vector2i(-1,-1)
	for c in b.skill_target_counts():
		var count:int=b.skill_target_counts()[c]
		if count>best:
			best=count;cell=c
	assert(best>0 and b.cast(cell))
	assert(b.attack_fx.any(func(f):return f.get("hero_spell","")=="akira"))
	for i in range(frames):
		steps+=scene.advance_battle_clock(interval)
	assert(steps==120 and is_equal_approx(b.elapsed,4.0))
	var foes:Array=[]
	for e in b.enemies:foes.append([e.type,e.hp,e.progress,e.burn])
	return {"foes":foes,"gold":b.gold,"kills":b.kills,"lives":b.lives,"cd":b.skill_cd,"queue":b.queue.duplicate()}
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var normal:=sample(scene,120,1.0/60.0)
	var low:=sample(scene,12,1.0/6.0)
	var very_low:=sample(scene,8,0.25)
	assert(normal==low and low==very_low)
	scene.start(0);scene.launch.pressed.emit()
	var b:SiegeBattle=scene.battle
	scene.advance_battle_clock(0.02)
	scene.toggle_pause()
	assert(scene.advance_battle_clock(30.0)==0 and is_zero_approx(b.elapsed) and is_zero_approx(scene.combat_clock_remainder))
	scene.toggle_pause()
	assert(scene.advance_battle_clock(0.0)==0 and is_zero_approx(b.elapsed))
	# At x3, four 250 ms frame intervals advance exactly three game seconds.
	scene.speed=3.0
	var total:=0
	for i in range(4): total+=scene.advance_battle_clock(0.25)
	assert(total==90 and is_equal_approx(b.elapsed,3.0))
	scene._notification(NOTIFICATION_APPLICATION_PAUSED)
	assert(scene.paused and scene.advance_battle_clock(5.0)==0 and is_equal_approx(b.elapsed,3.0))
	scene._notification(NOTIFICATION_APPLICATION_RESUMED)
	assert(scene.paused and scene.advance_battle_clock(0.25)==0)
	scene.toggle_pause()
	scene.speed=1.0
	assert(scene.advance_battle_clock(30.0)==7 and is_equal_approx(b.elapsed,3.0+7.0/30.0))
	assert(scene.advance_battle_clock(0.0)==0)
	# Wave end drops any remainder and does not run the next preparation.
	b.queue.clear();b.enemies.clear()
	assert(scene.advance_battle_clock(0.25)==1 and b.phase=="build" and is_zero_approx(scene.combat_clock_remainder))
	var finished:=b.elapsed
	assert(scene.advance_battle_clock(0.25)==0 and is_equal_approx(b.elapsed,finished))
	scene.show_menu()
	assert(scene.advance_battle_clock(60.0)==0)
	print("NATIVE_COMBAT_CLOCK PASS equal real Dragon Slash at 60/6/4 FPS, pause/resume, 3x speed, bounded stall, wave boundary")
	quit()

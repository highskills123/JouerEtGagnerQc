extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var args:=OS.get_cmdline_user_args()
	var cap:=int(args[0])
	var quality:=args[1]
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.visual_quality=quality
	scene.start(0);await process_frame
	Engine.max_fps=cap
	scene.launch.pressed.emit()
	var b:SiegeBattle=scene.battle
	var started:=Time.get_ticks_usec()
	var last:=started;var largest:=0.0;var frames:=0
	while b.elapsed<2.0 and Time.get_ticks_usec()-started<15000000:
		await process_frame
		var now:=Time.get_ticks_usec()
		largest=maxf(largest,float(now-last)/1000.0);last=now;frames+=1
	var elapsed:=float(Time.get_ticks_usec()-started)/1000000.0
	var best:=0;var tile:=Vector2i(-1,-1)
	var counts:=b.skill_target_counts()
	for c in counts:
		if int(counts[c])>best:best=counts[c];tile=c
	assert(best>0 and b.cast(tile) and b.attack_fx.any(func(f):return f.get("hero_spell","")=="akira"))
	print("DRAGON_BENCH cap=",cap," quality=",quality," wall=",elapsed," sim=",b.elapsed," frames=",frames," max-frame-ms=",largest," actual-cast=1")
	quit()

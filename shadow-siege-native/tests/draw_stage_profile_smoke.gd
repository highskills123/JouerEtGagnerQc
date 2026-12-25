extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var f=scene.field
	assert(not f.cpu_profile_enabled)
	assert(f.record_draw_stage("terrain",Time.get_ticks_usec())==0 and f.stage_cpu_samples.is_empty())
	f.cpu_profile_enabled=true
	assert(f.record_draw_stage("terrain",0)==0 and f.stage_cpu_samples.is_empty())
	var stamp:=Time.get_ticks_usec()
	for stage in f.DRAW_STAGES:
		stamp=f.record_draw_stage(stage,stamp)
		assert(stamp>0 and f.stage_cpu_samples[stage].size()==1)
		assert(f.stage_stats(stage).x>=0.0)
	for i in range(f.CPU_SAMPLE_CAP+15):
		f.record_draw_stage("terrain",Time.get_ticks_usec())
	assert(f.stage_cpu_samples.terrain.size()==f.CPU_SAMPLE_CAP)
	f.record_draw_stage("bad_stage",Time.get_ticks_usec())
	assert(not f.stage_cpu_samples.has("bad_stage"))
	f.clear_cpu_samples()
	assert(f.stage_cpu_samples.is_empty() and f.draw_cpu_samples.is_empty())
	print("NATIVE_DRAW_STAGE_PROFILE PASS four actual rendering CPU categories, cap, disabled and window reset")
	quit()

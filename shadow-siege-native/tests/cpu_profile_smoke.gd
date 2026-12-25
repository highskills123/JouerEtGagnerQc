extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var f=scene.field
	assert(not f.cpu_profile_enabled)
	f.record_cpu_sample("draw",3.0)
	assert(f.draw_cpu_samples.is_empty())
	f.cpu_profile_enabled=true
	for i in range(250):f.record_cpu_sample("draw",float(i)/100)
	assert(f.draw_cpu_samples.size()==f.CPU_SAMPLE_CAP)
	assert(is_equal_approx(f.draw_cpu_samples[0],0.10))
	var stats:Vector2=f.frame_interval_stats(f.draw_cpu_samples)
	assert(stats.x>1 and stats.y>2)
	f.record_cpu_sample("draw",-1.0);f.record_cpu_sample("draw",700.0)
	assert(f.draw_cpu_samples.size()==f.CPU_SAMPLE_CAP)
	f.clear_cpu_samples()
	assert(f.draw_cpu_samples.is_empty() and f.simulation_cpu_samples.is_empty())
	var b=scene.battle
	assert(b.begin_wave())
	assert(scene.advance_battle_clock(0.1)==3)
	assert(f.simulation_cpu_samples.size()==1 and f.simulation_cpu_samples[0]>=0)
	scene.paused=true
	assert(scene.advance_battle_clock(0.1)==0 and f.simulation_cpu_samples.size()==1)
	f.clear_cpu_samples()
	assert(f.simulation_cpu_samples.is_empty())
	print("NATIVE_CPU_PROFILE PASS bounded samples, actual simulation work, no pause sampling")
	quit()

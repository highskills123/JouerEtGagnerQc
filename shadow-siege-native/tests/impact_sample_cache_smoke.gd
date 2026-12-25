extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var f=scene.field
	var pairs:Array[Dictionary]=f.cached_impact_sample_pairs(10,7)
	var samples:Array[Vector2]=f.fx_particle_samples(10,7)
	assert(pairs.size()==samples.size())
	for i in range(pairs.size()):
		assert(pairs[i].sample.is_equal_approx(samples[i]))
		assert(pairs[i].direction.is_equal_approx(samples[i].normalized()))
	var built:int=f.spark_sample_builds
	for i in range(80):
		var alpha:=float(i)/80
		var at:=Vector2(i,30)
		var segments:PackedVector2Array=f.impact_spark_segments(at,60,alpha,7,10)
		assert(segments.size()==20)
		var exact:Vector2=at+samples[0]*60*(0.15+(1-alpha)*.91)
		assert(segments[1].is_equal_approx(exact))
	assert(f.spark_sample_builds==built)
	for seed in range(100):f.cached_impact_sample_pairs(8,seed)
	assert(f.spark_sample_cache.size()==f.SPARK_SAMPLE_CACHE_CAP)
	assert(f.cached_impact_sample_pairs(10,7)[0].sample.is_equal_approx(samples[0]))
	assert(f.spark_sample_cache.size()==f.SPARK_SAMPLE_CACHE_CAP)
	print("NATIVE_IMPACT_SAMPLE_CACHE PASS exact deterministic geometry, live origin/alpha, bounded reuse")
	quit()

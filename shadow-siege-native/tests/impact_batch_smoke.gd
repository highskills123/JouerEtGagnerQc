extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var f=scene.field
	for count in [0,3,5,8,10,12,100]:
		for seed in [0,7,11,365,2199]:
			for alpha in [1.0,0.7,0.1,0.0]:
				var center:=Vector2(340,270)
				var extent:=64.0
				var samples:Array[Vector2]=f.fx_particle_samples(count,seed)
				var segments:PackedVector2Array=f.impact_spark_segments(center,extent,alpha,seed,count)
				assert(segments.size()==samples.size()*2)
				for i in range(samples.size()):
					var sample:=samples[i]
					var point:Vector2=center+sample*extent*(0.15+(1-alpha)*0.91)
					var tail:Vector2=point-sample.normalized()*extent*(0.12+alpha*0.18)
					assert(segments[i*2].is_equal_approx(tail))
					assert(segments[i*2+1].is_equal_approx(point))
	# Real combat drives an actual impact event, not a decorative trigger.
	var b=scene.battle
	assert(b.begin_wave());b.spawn("scout")
	var foe:Dictionary=b.enemies[-1]
	var original:float=foe.hp
	assert(b.cast(Vector2i(b.path[0])))
	assert(float(foe.hp)<original)
	assert(not b.attack_fx.is_empty() and b.attack_fx[-1].kind=="skill")
	print("NATIVE_IMPACT_BATCH PASS exact spark segments, particle caps, real combat event")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.chosen_difficulty="siege";scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field;var unit:=64.0
	var entry:Dictionary=f.static_shrine_entry(unit)
	assert(entry.at==f.center(b.path[-1]) and entry.image==f.landmark_rect(entry.at,unit))
	assert(entry.shadow==f.contact_shadow_rect(entry.at+Vector2(0,unit*.46*.34),unit*.46,.38))
	assert(entry.tint==Color.WHITE and not f.shrine_low_health_band())
	var normal:String=f.static_cache_signature()
	b.lives-=1
	assert(f.static_cache_signature()==normal and f.static_shrine_entry(unit)==entry)
	b.lives=floori(float(b.max_lives)*.35)
	var low:String=f.static_cache_signature()
	assert(low!=normal and f.shrine_low_health_band() and f.static_shrine_entry(unit).tint==Color("#ffc1c1"))
	b.lives=maxi(1,b.lives-1)
	assert(f.static_cache_signature()==low)
	b.lives=b.max_lives
	assert(f.static_cache_signature()==normal and f.static_shrine_entry(unit)==entry)
	assert(b.begin_wave() and f.static_cache_signature()!=normal)
	print("NATIVE_STATIC_SHRINE_BASE PASS exact geometry and low-health tint, key changes only on threshold/phase while live health ratio remains dynamic")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(25):assert(scene.campaign.record_win(i,15,15))
	scene.start(21);await process_frame;scene.set_process(false);scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(f.guardian_impact_cache.is_empty())
	assert(f.tide_pulse_art_texture({"kind":"shot"})==null and f.etcher_mark_texture({"kind":"shot"})==null and f.glacier_slash_texture({"kind":"shot"})==null)
	assert(f.guardian_impact_cache.is_empty())
	for pair in [["tide",Vector2i(0,5)],["etcher",Vector2i(1,7)],["glacier",Vector2i(6,1)]]:
		assert(b.place(pair[1],pair[0]));var t:Dictionary=b.tower_at(pair[1]);f.prepare_guardian_art(t)
		assert(f.guardian_impact_cache.has(pair[0]) and f.guardian_impact_cache[pair[0]]!=null)
	assert(f.guardian_impact_cache.size()==3)
	assert(f.tide_pulse_art_texture({"kind":"tide_pulse","radius":1.0})==f.guardian_impact_cache.tide)
	assert(f.etcher_mark_texture({"kind":"etcher_mark"})==f.guardian_impact_cache.etcher)
	assert(f.glacier_slash_texture({"kind":"glacier_strike"})==f.guardian_impact_cache.glacier)
	assert(f.guardian_impact_cache.size()==3)
	scene.show_menu();scene.start(21);await process_frame
	assert(scene.field.guardian_impact_cache.is_empty())
	print("NATIVE_GUARDIAN_IMPACT_MEMORY PASS load only placed families, reuse textures, new battlefield starts empty")
	quit()

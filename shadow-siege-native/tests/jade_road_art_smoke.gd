extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in [8,1]:
		scene.chosen_difficulty="siege";scene.start(realm);await process_frame
		var f=scene.field;var b=scene.battle;f.set_process(false)
		assert(f.realm_road_key==("jade" if realm==8 else "default"))
		assert(f.realm_road_art.get_size()==Vector2(1024,1024))
		if realm==8:
			assert(f.realm_road_art.resource_path.ends_with("jade-road-stone-hd.webp"))
			assert(f.route_edge_color(false)!=f.route_edge_color(true))
			assert(f.route_surface_tint(f.route_edge_color(false),false)!=f.route_surface_tint(f.route_edge_color(true),true))
			var im:Image=f.realm_road_art.get_image()
			if im.is_compressed():im.decompress()
			assert(im.get_pixel(12,20)!=im.get_pixel(500,500))
		var uv:PackedVector2Array=f.road_uv(PackedVector2Array([Vector2.ZERO,f.size]))
		assert(uv[0]==Vector2.ZERO and uv[1].is_equal_approx(Vector2.ONE))
		assert(f.route_geometry().size()==b.path.size() and b.alternate_path.size()>2)
		assert(not b.place(Vector2i(b.alternate_path[1]),"blade"))
		assert(b.begin_wave())
	scene.show_menu();await process_frame;scene.start(8,true);await process_frame
	assert(scene.jade_trial and scene.field.jade_throne and scene.field.realm_road_key=="jade")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_JADE_ROAD_ART PASS original 1024px jade paving with distinct real Siege lanes and actual Trial, unchanged route geometry")
	quit()

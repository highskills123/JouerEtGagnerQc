extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in [3,15,21,0]:
		scene.chosen_difficulty="siege";scene.start(realm);await process_frame
		var f=scene.field
		var b=scene.battle
		var frost:bool=realm in [3,15]
		assert(f.realm_road_key==("frost" if frost else ("tide" if realm==21 else "default")))
		assert(f.realm_road_art.get_size()==Vector2(1024,1024))
		if frost:
			assert(f.realm_road_art.resource_path.ends_with("frost-road-stone-hd.webp"))
			assert(f.route_edge_color(false)!=f.route_edge_color(true))
			assert(f.route_surface_tint(f.route_edge_color(false),false)!=f.route_surface_tint(f.route_edge_color(true),true))
			var img:Image=f.realm_road_art.get_image()
			if img.is_compressed():img.decompress()
			assert(img.get_pixel(12,20)!=img.get_pixel(500,500))
			assert(f.realm_portal_key=="frost" and f.realm_shrine_key=="frost")
		var uv:PackedVector2Array=f.road_uv(PackedVector2Array([Vector2.ZERO,f.size]))
		assert(uv[0]==Vector2.ZERO and uv[1].is_equal_approx(Vector2.ONE))
		assert(f.route_geometry().size()==b.path.size() and b.alternate_path.size()>2)
		assert(not b.place(Vector2i(b.alternate_path[1]),"blade"))
		assert(b.begin_wave())
	print("NATIVE_FROST_ROAD_ART PASS painted frozen slate, icy lane colors, tide/default isolation and exact route mechanics")
	quit()

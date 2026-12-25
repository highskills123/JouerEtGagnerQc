extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in [7,16,3,21,1]:
		scene.chosen_difficulty="siege";scene.start(realm);await process_frame
		var f=scene.field
		var b=scene.battle
		var ember:bool=realm in [7,16]
		assert(f.realm_road_key==("ember" if ember else ("frost" if realm==3 else ("tide" if realm==21 else "default"))))
		assert(f.realm_road_art.get_size()==Vector2(1024,1024))
		if ember:
			assert(f.realm_road_art.resource_path.ends_with("ember-road-stone-hd.webp"))
			assert(f.route_edge_color(false)!=f.route_edge_color(true))
			assert(f.route_surface_tint(f.route_edge_color(false),false)!=f.route_surface_tint(f.route_edge_color(true),true))
			var img:Image=f.realm_road_art.get_image()
			if img.is_compressed():img.decompress()
			assert(img.get_pixel(12,20)!=img.get_pixel(500,500))
			assert(f.realm_portal_key=="ember" and f.realm_shrine_key=="ember")
		var uv:PackedVector2Array=f.road_uv(PackedVector2Array([Vector2.ZERO,f.size]))
		assert(uv[0]==Vector2.ZERO and uv[1].is_equal_approx(Vector2.ONE))
		assert(f.route_geometry().size()==b.path.size() and b.alternate_path.size()>2)
		assert(not b.place(Vector2i(b.alternate_path[1]),"blade"))
		assert(b.begin_wave())
	print("NATIVE_EMBER_ROAD_ART PASS painted volcanic paving, isolated visual themes, roads and placement unchanged")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in [0,1,3,16,21]:
		scene.chosen_difficulty="siege";scene.start(realm);await process_frame
		var f=scene.field
		var b=scene.battle
		var key:String="sakura" if realm==0 else ("frost" if realm==3 else ("ember" if realm==16 else ("tide" if realm==21 else "default")))
		assert(f.realm_road_key==key and f.realm_road_art.get_size()==Vector2(1024,1024))
		if realm==0:
			assert(f.realm_road_art.resource_path.ends_with("sakura-road-stone-hd.webp"))
			assert(f.route_edge_color(false)!=f.route_edge_color(true))
			assert(f.route_surface_tint(f.route_edge_color(false),false)!=f.route_surface_tint(f.route_edge_color(true),true))
			var img:Image=f.realm_road_art.get_image()
			if img.is_compressed():img.decompress()
			assert(img.get_pixel(12,20)!=img.get_pixel(500,500))
		var uv:PackedVector2Array=f.road_uv(PackedVector2Array([Vector2.ZERO,f.size]))
		assert(uv[0]==Vector2.ZERO and uv[1].is_equal_approx(Vector2.ONE))
		assert(f.route_geometry().size()==b.path.size() and b.alternate_path.size()>2)
		assert(not b.place(Vector2i(b.alternate_path[1]),"blade"))
		assert(b.begin_wave())
	print("NATIVE_SAKURA_ROAD_ART PASS original moss and petal paving on real opening map routes, theme isolation and unchanged geometry")
	quit()

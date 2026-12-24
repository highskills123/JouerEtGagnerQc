extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.chosen_difficulty="siege";scene.start(0);await process_frame
	var f=scene.field
	var b=scene.battle
	var image:Image=f.ROAD_STONE_HD.get_image()
	if image.is_compressed():image.decompress()
	assert(image.get_width()==1024 and image.get_height()==1024 and image.get_pixel(20,20)!=image.get_pixel(500,500))
	assert(f.route_geometry().size()==b.path.size() and b.alternate_path.size()>2)
	var points:=PackedVector2Array([Vector2.ZERO,Vector2(f.size.x,f.size.y)])
	var uv:PackedVector2Array=f.road_uv(points)
	assert(uv[0]==Vector2.ZERO and uv[1].is_equal_approx(Vector2.ONE))
	assert(not b.place(Vector2i(b.alternate_path[1]),"blade"))
	assert(b.begin_wave())
	print("NATIVE_ROAD_HD PASS original textured route, continuous UVs, unchanged gate and placement")
	quit()

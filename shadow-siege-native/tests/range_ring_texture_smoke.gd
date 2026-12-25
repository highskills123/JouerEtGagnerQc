extends SceneTree
func _initialize()->void:call_deferred("run")
func verify(f,cell:Vector2i,radius:float)->void:
	var rect:Rect2=f.selected_range_texture_rect(cell,radius)
	assert(rect.get_center().is_equal_approx(f.center(Vector2(cell))))
	var actual:=rect.size*250.0/512.0
	assert(actual.is_equal_approx(Vector2(f.size.x/10.0,f.size.y/8.0)*radius))
	var points:PackedVector2Array=f.aim_ring_points("range",cell,radius,64)
	assert(points[0].is_equal_approx(rect.get_center()+Vector2(actual.x,0)))
	assert(points[16].is_equal_approx(rect.get_center()+Vector2(0,actual.y)))
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;await process_frame
	var f=scene.field;var b=scene.battle;var cell:=Vector2i(1,1)
	assert(b.place(cell,"spirit"));f.selected_cell=cell
	var radius:float=f.selected_range();assert(radius>0);verify(f,cell,radius)
	var art:Image=f.GUARDIAN_RANGE_RING.get_image()
	assert(art.get_size()==Vector2i(512,512))
	assert(art.get_pixel(0,0).a==0 and absf(art.get_pixel(256,256).a-.12)<.01)
	assert(art.get_pixel(506,256).a>.75)
	f.size+=Vector2(125,80);verify(f,cell,radius)
	f.selected_cell=Vector2i(-1,-1);assert(f.selected_range()==0)
	print("NATIVE_RANGE_RING_TEXTURE PASS exact selected radius in native grid, transparent vector centerline and geometry at new resolution")
	quit()

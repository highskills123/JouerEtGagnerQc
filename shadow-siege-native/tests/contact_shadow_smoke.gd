extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var f=scene.field
	var image:Image=f.GROUND_SHADOW.get_image()
	if image.is_compressed():image.decompress()
	assert(image.get_size()==Vector2i(128,128))
	assert(image.get_pixel(64,64).a>0.95)
	assert(image.get_pixel(3,3).a<0.01)
	assert(image.get_pixel(64,8).a>0.05 and image.get_pixel(64,8).a<0.55)
	for ratio in [0.35,0.38,1.0]:
		var at:=Vector2(123,456)
		var rect:Rect2=f.contact_shadow_rect(at,40,ratio)
		assert(rect.get_center().is_equal_approx(at))
		assert(rect.size.is_equal_approx(Vector2(80,80*ratio)))
	var b=scene.battle
	assert(b.begin_wave());b.spawn("scout")
	var at:Vector2=f.center(b.point(b.enemies[-1]))
	var initial:Rect2=f.contact_shadow_rect(at,20,0.35)
	b.enemies[-1].progress=0.5
	var after:Rect2=f.contact_shadow_rect(f.center(b.point(b.enemies[-1])),20,0.35)
	assert(initial.size==after.size and initial.position!=after.position)
	print("NATIVE_CONTACT_SHADOW PASS true alpha gradient, original bounds, actual moving enemy")
	quit()

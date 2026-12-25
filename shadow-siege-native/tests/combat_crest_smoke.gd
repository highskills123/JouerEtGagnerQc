extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var f=scene.field
	var art:Texture2D=f.skin_ornament
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	var hashes:Dictionary={}
	for id in f.ORNAMENT_IDS:
		var source:Rect2=f.combat_crest_source(id)
		assert(source.has_area() and Rect2(Vector2.ZERO,Vector2(art.get_size())).encloses(source))
		var pixels:=img.get_region(Rect2i(source))
		assert(pixels.get_used_rect().has_area())
		hashes[hash(pixels.get_data())]=true
		var base:=Vector2(300,300)
		var dest:Rect2=f.combat_crest_rect(id,base,64)
		assert(dest.size.x<=64*0.34+0.01 and dest.size.y<=64*0.34+0.01)
		assert(dest.get_center().x<base.x and dest.get_center().y>base.y)
		assert(Rect2(base-Vector2(32,32),Vector2(64,64)).encloses(dest))
		assert(is_equal_approx(dest.size.x/dest.size.y,source.size.x/source.size.y))
	assert(hashes.size()==6 and not f.combat_crest_rect("default",Vector2.ZERO,64).has_area())
	scene.show_collection();await process_frame
	assert(scene.collection_ornaments.moon.texture.region==Rect2(0,256,256,256))
	print("NATIVE_COMBAT_CREST PASS six unique compact pedestal emblems, no floating full-size preview art, gallery layers preserved")
	quit()

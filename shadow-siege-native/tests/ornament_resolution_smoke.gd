extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var art:Texture2D=load("res://assets/skin-ornaments.svg")
	assert(art.get_width()==256 and art.get_height()==1536)
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	var hashes:Dictionary={}
	for i in range(6):
		var layer:Image=img.get_region(Rect2i(0,i*256,256,256))
		assert(layer.get_used_rect().has_area() and layer.detect_alpha()!=Image.ALPHA_NONE)
		hashes[hash(layer.get_data())]=true
	assert(hashes.size()==6)
	scene.show_collection();await process_frame
	for i in range(scene.ORNAMENT_IDS.size()):
		var id=scene.ORNAMENT_IDS[i]
		assert(scene.collection_ornaments[id].texture.region==Rect2(0,i*256,256,256))
	scene.show_skin_detail("moon");await process_frame
	assert(scene.skin_detail_art.get_child(0).texture.region==Rect2(0,256,256,256))
	assert(is_equal_approx(scene.skin_detail_art.get_child(0).self_modulate.a,0.66))
	scene.start(0);await process_frame
	assert(scene.field.skin_ornament==art)
	print("NATIVE_ORNAMENT_RESOLUTION PASS six distinct 4x SVG layers, gallery and field correct crops")
	quit()

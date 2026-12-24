extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	scene.start(0);await process_frame
	assert(scene.field.backdrop_path.ends_with("sakura-gate-painted.webp"))
	var texture:Texture2D=scene.field.backdrop
	assert(texture.get_width()==1920 and texture.get_height()==1536)
	var image:Image=texture.get_image()
	if image.is_compressed():image.decompress()
	assert(image.get_pixel(25,25)!=image.get_pixel(480,380))
	var route:PackedVector2Array=scene.field.route_geometry()
	assert(route.size()==scene.catalog.maps[0].path.size())
	assert(scene.battle.place(Vector2i(1,1),"blade"))
	scene.show_menu();await process_frame
	scene.home_modes.pressed.emit();await process_frame;scene.home_survival.pressed.emit();await process_frame
	assert(scene.field.backdrop_path.ends_with("sakura-gate-painted.webp") and scene.battle.survival)
	scene.show_menu();await process_frame
	scene.campaign.unlocked=2
	scene.start(1);await process_frame
	assert(scene.field.backdrop_path.ends_with("moon-district-painted.webp"))
	print("NATIVE_PAINTED_SAKURA PASS original painted bitmap in actual campaign and Survival; other realm unaffected")
	quit()

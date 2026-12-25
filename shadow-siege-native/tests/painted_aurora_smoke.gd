extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.show_realms();await process_frame
	assert(scene.realm_buttons[12].icon.resource_path.ends_with("aurora-observatory-painted.webp"))
	scene.show_training_hall();await process_frame
	assert(scene.training_hall_buttons[12].icon.resource_path.ends_with("aurora-observatory-painted.webp"))
	scene.training_hall_buttons[12].pressed.emit();await process_frame
	assert(scene.astral_trial and scene.field.backdrop_path.ends_with("aurora-observatory-painted.webp"))
	var art:Texture2D=scene.field.backdrop
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==1920 and art.get_height()==1536 and img.get_pixel(20,20)!=img.get_pixel(480,380))
	assert(scene.field.route_geometry().size()==31 and scene.battle.towers.size()==2)
	assert(scene.battle.begin_wave())
	scene.show_menu();await process_frame
	scene.campaign.unlocked=13;scene.start(12);await process_frame
	assert(not scene.training and scene.field.backdrop==art and scene.battle.map.waves==22)
	assert(scene.battle.place(Vector2i(1,5),"blade"))
	print("NATIVE_PAINTED_AURORA PASS actual trial/campaign terrain and gallery, 31 cells/22 campaign waves unchanged")
	quit()

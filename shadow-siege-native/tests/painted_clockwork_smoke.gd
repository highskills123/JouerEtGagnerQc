extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.campaign.unlocked=14
	scene.show_realms();await process_frame
	assert(scene.realm_buttons[13].icon.resource_path.ends_with("clockwork-bastion-painted.webp"))
	scene.realm_buttons[13].pressed.emit();await process_frame
	assert(scene.field.backdrop_path.ends_with("clockwork-bastion-painted.webp") and scene.battle.map.name=="Clockwork Bastion")
	var img:Image=scene.field.backdrop.get_image()
	if img.is_compressed():img.decompress()
	assert(img.get_width()==1920 and img.get_height()==1536 and img.get_pixel(25,25)!=img.get_pixel(480,380))
	assert(scene.field.route_geometry().size()==scene.catalog.maps[13].path.size() and scene.battle.map.waves==24)
	scene.start(13,true);await process_frame
	assert(scene.clockwork_trial and scene.field.backdrop_path.ends_with("clockwork-bastion-painted.webp") and scene.battle.hero_id=="sora")
	assert(scene.battle.begin_wave())
	print("NATIVE_PAINTED_CLOCKWORK PASS campaign gallery, 24 waves, Sora fixed trial and real wave")
	quit()

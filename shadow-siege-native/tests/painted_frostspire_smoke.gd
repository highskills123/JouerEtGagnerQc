extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.campaign.unlocked=16
	scene.show_realms();await process_frame
	assert(scene.realm_buttons[15].icon.resource_path.ends_with("frostspire-citadel-painted.webp"))
	scene.realm_buttons[15].pressed.emit();await process_frame
	assert(scene.field.backdrop_path.ends_with("frostspire-citadel-painted.webp") and scene.battle.map.name=="Frostspire Citadel")
	var img:Image=scene.field.backdrop.get_image()
	if img.is_compressed():img.decompress()
	assert(img.get_width()==1920 and img.get_height()==1536 and img.get_pixel(25,25)!=img.get_pixel(960,760))
	assert(scene.field.route_geometry().size()==scene.catalog.maps[15].path.size() and scene.battle.map.waves==28)
	scene.start(15,true);await process_frame
	assert(scene.frostspire_trial and scene.field.backdrop_path.ends_with("frostspire-citadel-painted.webp") and scene.battle.hero_id=="yuki")
	assert(scene.battle.begin_wave())
	print("NATIVE_PAINTED_FROSTSPIRE PASS campaign gallery, 28-wave realm, live Yuki trial")
	quit()

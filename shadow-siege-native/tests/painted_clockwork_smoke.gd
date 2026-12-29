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
	var portal:Texture2D=scene.field.realm_portal_art
	var shrine:Texture2D=scene.field.realm_shrine_art
	assert(scene.field.realm_portal_key=="clockwork" and scene.field.realm_shrine_key=="clockwork")
	assert(portal.resource_path.ends_with("clockwork-portal-landmark-hd.webp") and shrine.resource_path.ends_with("clockwork-shrine-landmark-hd.webp"))
	assert(portal.get_size()==Vector2(768,768) and shrine.get_size()==Vector2(768,768))
	scene.start(13,true);await process_frame
	assert(scene.clockwork_trial and scene.field.backdrop_path.ends_with("clockwork-bastion-painted.webp") and scene.battle.hero_id=="sora")
	assert(scene.field.realm_portal_art==portal and scene.field.realm_shrine_art==shrine)
	assert(scene.battle.begin_wave())
	scene.set_process(false);scene.battle.step(.11)
	assert(not scene.battle.gate_spawn_pulses.is_empty() and scene.field.gate_pulse_color()==Color("#8ffbf0"))
	scene.start(0);await process_frame
	assert(scene.field.realm_portal_key=="sakura" and scene.field.realm_shrine_key=="sakura")
	print("NATIVE_PAINTED_CLOCKWORK PASS campaign gallery, 24 waves, original coherent gate/shrine family, Sora fixed trial and genuine wave pulse")
	quit()

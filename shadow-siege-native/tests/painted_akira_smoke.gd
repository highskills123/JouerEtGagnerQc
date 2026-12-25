extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var art:Texture2D=scene.hero_portrait("akira")
	var image:Image=art.get_image()
	if image.is_compressed():image.decompress()
	assert(art.get_width()==768 and art.get_height()==768 and image.detect_alpha()!=Image.ALPHA_NONE)
	assert(image.get_pixel(0,0).a==0.0 and image.get_used_rect().size.x>400)
	assert(scene.hero_portrait("hana").get_width()==768 and scene.hero_portrait("hana")!=art)
	scene.show_heroes();await process_frame
	assert(scene.hero_buttons.akira.icon==art)
	scene.show_collection();await process_frame
	assert(scene.collection_previews.ember.texture==scene.hero_portrait("akira","ember") and scene.collection_previews.ember.texture!=art and scene.collection_ornaments.size()==6)
	scene.show_menu();await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	assert(scene.field.hero_texture()==art)
	assert(b.begin_wave())
	var world:Vector2=b.hero_cell
	b.add_fx(world,world+Vector2(1,0),Color.WHITE,"hero",0.22)
	b.attack_fx[-1].time=0.11
	assert(scene.field.hero_visual_offset().x>5 and b.hero_cell==world)
	scene.show_menu();await process_frame
	scene.chosen_hero="ren";scene.start(0);await process_frame
	assert(scene.field.hero_texture()!=art)
	print("NATIVE_PAINTED_AKIRA PASS actual alpha art in hero card, skin preview and native field; visual lunge only, Ren remains distinct")
	quit()

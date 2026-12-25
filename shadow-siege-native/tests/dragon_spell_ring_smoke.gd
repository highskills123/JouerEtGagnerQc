extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var f=scene.field;var b=scene.battle
	assert(f.dragon_spell_ring_texture({"kind":"skill","hero_spell":"yuki"})==null)
	assert(b.begin_wave());b.spawn("scout")
	var hp:float=b.enemies[0].hp
	assert(b.cast(Vector2i(b.path[0])) and b.enemies[0].hp<hp)
	var event:Dictionary=b.attack_fx[-1]
	assert(event.hero_spell=="akira" and f.spell_art_texture(event)!=null)
	f.visual_quality="cinematic"
	var cinematic:Texture2D=f.dragon_spell_ring_texture(event)
	f.visual_quality="balanced"
	var balanced:Texture2D=f.dragon_spell_ring_texture(event)
	assert(cinematic!=balanced and cinematic.get_width()==256 and balanced.get_width()==256)
	for texture in [cinematic,balanced]:
		var image:Image=texture.get_image()
		if image.is_compressed():image.decompress()
		assert(image.get_pixel(128,128).a<.01 and image.detect_alpha()!=Image.ALPHA_NONE)
	print("NATIVE_DRAGON_SPELL_RING PASS real damage trigger, existing painted spell, two transparent quality rings")
	quit()

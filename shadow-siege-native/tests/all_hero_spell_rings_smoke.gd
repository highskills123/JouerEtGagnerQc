extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var paths:Dictionary={}
	for hero in ["akira","yuki","ren","hana","mira","aiko","sora"]:
		scene.chosen_hero=hero;scene.start(0);await process_frame
		var f=scene.field;var b=scene.battle
		assert(b.hero_id==hero and f.active_spell_count()==1 and f.active_spell_ring_count()==2)
		assert(b.begin_wave());b.spawn("scout")
		assert(b.cast(Vector2i(b.path[0])))
		var fx:Dictionary=b.attack_fx[-1]
		assert(fx.hero_spell==hero and f.spell_art_texture(fx)!=null)
		for quality in ["balanced","cinematic"]:
			f.visual_quality=quality
			var texture:Texture2D=f.hero_spell_ring_texture(fx)
			assert(texture!=null and texture.get_width()==256)
			var img:Image=texture.get_image()
			if img.is_compressed():img.decompress()
			assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_pixel(128,128).a<.01)
			paths[texture.resource_path]=true
		assert(f.hero_spell_ring_texture({"kind":"skill","hero_spell":"not-selected"})==null)
	assert(paths.size()==14)
	print("NATIVE_ALL_HERO_SPELL_RINGS PASS exact real casts, 14 distinct transparent quality motifs, only selected pair loaded")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	for quality in ["cinematic","balanced"]:
		scene.show_menu();await process_frame;await process_frame;scene.visual_quality=quality;scene.start(0);await process_frame;await process_frame;scene.field.set_process(false)
		var b=scene.battle
		assert(not scene.spell_edge.visible and scene.spell_edge.mouse_filter==Control.MOUSE_FILTER_IGNORE)
		assert(b.begin_wave() and not b.cast(Vector2i(0,2)) and not scene.spell_edge.visible)
		b.spawn("scout");var enemy:Dictionary=b.enemies[-1];var at:=Vector2i(b.point(enemy).round())
		assert(b.cast(at) and b.skill_cd>0)
		assert(b.attack_fx[-1].hero_spell==b.hero_id)
		assert(scene.spell_edge.visible==(quality=="cinematic"))
		if quality=="cinematic":
			assert(scene.spell_edge.texture.get_size()==Vector2(512,512))
			var art:Image=scene.spell_edge.texture.get_image()
			assert(art.get_pixel(256,256).a<.02 and art.get_pixel(256,2).a>.4)
			assert(scene.spell_edge.modulate.a>0.5)
			await create_timer(.8).timeout
			assert(not scene.spell_edge.visible)
		assert(not b.cast(at) and not scene.spell_edge.visible)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.45).timeout
	print("NATIVE_CINEMATIC_SPELL_EDGE PASS actual successful hero spell only, bounded original edge accent, fade, Balanced excluded and zero touch interception")
	quit()

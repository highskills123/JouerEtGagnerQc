extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	assert(scene.campaign.record_win(0,15,15) and scene.campaign.record_win(1,15,15))
	assert(scene.campaign.equip_skin("hero","moon"))
	scene.show_heroes();await process_frame
	for id in ["akira","yuki","ren","sora","aiko","mira","hana"]:
		scene.hero_buttons[id].pressed.emit();var before:String=scene.campaign.export_backup()
		scene.hero_spotlight_button.pressed.emit();await process_frame;await process_frame
		assert(scene.hero_art_dialog.visible and scene.hero_art_kind==id and scene.hero_art_image.texture==scene.hero_portrait(id,"moon"))
		assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(scene.hero_art_dialog.get_ok_button().get_global_rect()))
		assert(scene.hero_art_image.size.y>=350 and scene.hero_art_frames.is_empty())
		for mode in ["attack","move"]:
			scene.play_hero_art(mode);assert(scene.hero_art_frames.size()==4 and scene.hero_art_mode==mode)
			var prefix:String=scene.hero_art_prefix(id,"moon",mode)
			var hashes:Dictionary={}
			for i in range(4):
				var art:Texture2D=scene.hero_art_image.texture
				assert(art.resource_path.ends_with("%s-%d.webp" % [prefix,i]))
				var im:=art.get_image();if im.is_compressed():im.decompress()
				hashes[hash(im.get_data())]=true
				scene.advance_hero_art()
			assert(hashes.size()==4 and scene.hero_art_timer.is_stopped() and scene.hero_art_frames.is_empty())
			assert(scene.hero_art_image.texture==scene.hero_portrait(id,"moon"))
		scene.hero_art_dialog.confirmed.emit();await process_frame
		assert(scene.campaign.export_backup()==before and scene.chosen_hero==id and scene.battle==null)
	print("NATIVE_HERO_ART_MOTION_PREVIEW PASS all seven real attack and relocation pose families, Moonlight Akira variants, true art and no loadout mutation")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var stable:String=scene.campaign.export_backup()
	var idle:Texture2D=scene.guardian_portrait("exorcist")
	assert(idle.get_width()==768 and idle.get_height()==768 and scene.guardian_preview_family("exorcist","default")=="exorcist")
	scene.show_guardian_guide();await process_frame
	scene.guardian_inspect_buttons.exorcist.pressed.emit();await process_frame
	assert(scene.guardian_preview_art.texture==idle and scene.guardian_preview_frames.is_empty())
	scene.guardian_preview_motion.pressed.emit()
	var hashes:Dictionary={}
	for i in range(4):
		var art:Texture2D=scene.guardian_preview_art.texture
		var img:=art.get_image()
		if img.is_compressed():assert(img.decompress()==OK)
		assert(img.get_size()==Vector2i(768,768) and img.detect_alpha()!=Image.ALPHA_NONE)
		var h:=HashingContext.new();h.start(HashingContext.HASH_SHA256);h.update(img.get_data());hashes[h.finish().hex_encode()]=true
		scene.advance_guardian_preview_frame()
	assert(hashes.size()==4 and scene.guardian_preview_timer.is_stopped() and scene.guardian_preview_art.texture==idle)
	scene.guardian_preview_dialog.confirmed.emit();await process_frame
	scene.start(14,true);await process_frame
	var b=scene.battle;var f=scene.field
	assert(scene.roster_buttons.exorcist.icon==idle and f.guardian_texture("exorcist")==idle)
	assert(b.place(Vector2i(1,0),"exorcist"))
	var t:Dictionary=b.tower_at(Vector2i(1,0))
	assert(f.guardian_attack_texture(t)==idle and b.begin_wave())
	var frames:Array[Texture2D]=f.guardian_pose_family("exorcist")
	var shown:Dictionary={};var genuine_silence:=false
	for i in range(5000):
		b.step(1.0/30.0)
		var pose:int=b.seal_pose(t)
		assert(f.guardian_attack_texture(t)==frames[pose]);shown[pose]=true
		for e in b.enemies:
			if SiegeSealFX.is_silenced(e):genuine_silence=true
		if shown.size()==4 and genuine_silence:break
	assert(shown.size()==4 and genuine_silence and frames[0]==idle and scene.campaign.export_backup()==stable)
	print("NATIVE_PAINTED_SEAL_MONK PASS original four distinct 768px alpha cast poses, actual support silence in Rune Watch, shared roster and Codex")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	quit()

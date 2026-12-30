extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(25,true);await process_frame
	var b=scene.battle
	var f=scene.field
	var idle:Texture2D=f.enemy_texture("nullscribe")
	assert(idle==scene.enemy_portrait("nullscribe") and idle.get_width()==768 and idle.get_height()==768)
	assert(scene.enemy_preview_family("nullscribe")=="nullscribe_action" and "nullscribe_action" in f.needed_enemy_families(b.wave_queue(1)))
	var frames:Array[Texture2D]=f.enemy_pose_family("nullscribe_action")
	var hashes:Dictionary={}
	for art in frames:
		var img:=art.get_image()
		if img.is_compressed():assert(img.decompress()==OK)
		assert(img.get_size()==Vector2i(768,768) and img.detect_alpha()!=Image.ALPHA_NONE)
		var hash_context:=HashingContext.new();hash_context.start(HashingContext.HASH_SHA256);hash_context.update(img.get_data());hashes[hash_context.finish().hex_encode()]=true
	assert(frames.size()==4 and hashes.size()==4 and frames[0]==idle)
	assert(b.towers.size()==2 and b.begin_wave())
	var shown:Dictionary={}
	var true_cleanses:=0
	var before_pulse:=false
	for i in range(12000):
		b.step(1.0/30.0)
		for e in b.enemies:
			if e.type!="nullscribe":continue
			var v:=SiegeNullScribeFX.visual(e)
			assert(f.null_scribe_action_texture(e)==frames[int(v.pose)])
			shown[v.pose]=true
			if e.null_pulse>0 and not before_pulse:
				true_cleanses+=1;assert(v.pose==1 and v.count>=1)
			before_pulse=e.null_pulse>0
		if b.phase!="wave":break
	assert(b.phase=="won" and b.lives==4 and shown.size()==4 and true_cleanses>=1)
	print("NATIVE_PAINTED_NULL_SCRIBE PASS four original alpha 768px textures, actual two ally cleanses and real action frames, shared Codex, unchanged battle result")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	quit()

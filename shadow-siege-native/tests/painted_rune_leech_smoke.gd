extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var stable:String=scene.campaign.export_backup()
	scene.start(14,true);await process_frame
	var b=scene.battle;var f=scene.field
	var idle:Texture2D=f.enemy_texture("leech")
	assert(idle==scene.enemy_portrait("leech") and idle.get_width()==768 and idle.get_height()==768)
	assert(scene.enemy_preview_family("leech")=="leech_action" and "leech_action" in f.needed_enemy_families(b.wave_queue(1)))
	var frames:Array[Texture2D]=f.enemy_pose_family("leech_action")
	var hashes:Dictionary={}
	for art in frames:
		var img:=art.get_image()
		if img.is_compressed():assert(img.decompress()==OK)
		assert(img.get_size()==Vector2i(768,768) and img.detect_alpha()!=Image.ALPHA_NONE)
		var h:=HashingContext.new();h.start(HashingContext.HASH_SHA256);h.update(img.get_data());hashes[h.finish().hex_encode()]=true
	assert(frames.size()==4 and hashes.size()==4 and frames[0]==idle)
	assert(b.towers.size()==2 and b.begin_wave())
	var cast_once:=false;var shown:Dictionary={};var active_ticks:=0;var reduced:=false
	for i in range(15000):
		if not cast_once and not b.enemies.is_empty():cast_once=b.cast(Vector2i(b.point(b.enemies[0]).round()))
		b.step(1.0/30.0)
		var view:=SiegeRuneLeechFX.link_state(b)
		for e in b.enemies:
			if e.type!="leech":continue
			var pose:=SiegeRuneLeechFX.pose_for(e,view,b.elapsed)
			assert(f.rune_leech_action_texture(e,view,b.elapsed)==frames[pose] and f.enemy_walk_texture(e)==frames[pose])
			shown[pose]=true
		if view.active:
			active_ticks+=1
			if view.recovering and view.recovery<1.0:reduced=true
		if b.phase!="wave":break
	assert(cast_once and b.phase=="lost" and shown.size()==4 and active_ticks>0 and reduced)
	assert(scene.rune_journal.clears==0 and scene.campaign.export_backup()==stable)
	print("NATIVE_PAINTED_RUNE_LEECH PASS four original 768px transparent poses, actual selected drain, legal skill interruption and ordinary actual wave with no false mastery")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var stable:String=scene.campaign.export_backup()
	scene.start(26,true);await process_frame
	var b=scene.battle;var f=scene.field
	var idle:Texture2D=f.enemy_texture("ink")
	assert(idle==scene.enemy_portrait("ink") and idle.get_width()==768 and idle.get_height()==768)
	assert(scene.enemy_preview_family("ink")=="ink_veil" and "ink_veil" in f.needed_enemy_families(b.wave_queue(1)))
	var frames:Array[Texture2D]=f.enemy_pose_family("ink_veil")
	var hashes:Dictionary={}
	for art in frames:
		var img:=art.get_image()
		if img.is_compressed():assert(img.decompress()==OK)
		assert(img.get_size()==Vector2i(768,768) and img.detect_alpha()!=Image.ALPHA_NONE)
		var h:=HashingContext.new();h.start(HashingContext.HASH_SHA256);h.update(img.get_data());hashes[h.finish().hex_encode()]=true
	assert(frames.size()==4 and frames[0]==idle and hashes.size()==4)
	for cell in [Vector2i(1,4),Vector2i(3,6),Vector2i(5,5),Vector2i(7,5),Vector2i(7,4),Vector2i(5,3)]:assert(b.place(cell,"spirit"))
	assert(b.begin_wave())
	var shown:Dictionary={};var real_ghost:=false
	for i in range(10000):
		if b.hero_cd<=0:
			var target:Dictionary={}
			for e in b.enemies:
				if b.ink_veiled(e) and (target.is_empty() or e.progress>target.progress):target=e
			if not target.is_empty() and b.hero_cell.distance_to(b.point(target))>1.0:
				var nearest:Vector2=b.path[0]
				for tile in b.path:
					if tile.distance_to(b.point(target))<nearest.distance_to(b.point(target)):nearest=tile
				b.move_hero(Vector2i(nearest))
		b.step(0.05)
		for e in b.enemies:
			if e.type=="ink":
				var v:=SiegeInkFX.visual(e)
				assert(f.ink_shade_action_texture(e)==frames[int(v.pose)])
				shown[v.pose]=true
		for ghost in b.defeat_fx:
			if ghost.type=="ink" and ghost.ink_hits>=2:
				assert(f.ink_shade_action_texture(ghost)==frames[3]);real_ghost=true
		if b.phase!="wave":break
	assert(b.phase=="won" and b.lives==15 and b.ink_veils_broken>=3 and shown.size()==4 and real_ghost)
	assert(scene.ink_journal.clears==1 and scene.ink_journal.perfect==1 and scene.campaign.export_backup()==stable)
	print("NATIVE_PAINTED_INK_SHADE PASS four original 768px alpha poses, real hero-driven shell rupture/reveal and truthful defeat sprite, actual perfect Inkbreaker")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	quit()

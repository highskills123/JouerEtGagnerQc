extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(25,true);await process_frame
	var b=scene.battle
	var art:Texture2D=scene.field.enemy_texture("archivist")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==896 and art.get_height()==896 and img.detect_alpha()!=Image.ALPHA_NONE and scene.enemy_portrait("archivist")==art)
	assert(scene.field.enemy_texture("matriarch")!=art)
	assert(b.next_wave_intel().any(func(r):return r.type=="archivist"))
	assert("archivist_charge" in scene.field.needed_enemy_families(b.wave_queue(1)) and scene.enemy_preview_family("archivist")=="archivist_charge")
	var frames:Array[Texture2D]=scene.field.enemy_pose_family("archivist_charge")
	var hashes:Dictionary={}
	for frame in frames:
		var f:=frame.get_image()
		if f.is_compressed():assert(f.decompress()==OK)
		assert(f.get_size()==Vector2i(896,896) and f.detect_alpha()!=Image.ALPHA_NONE)
		var h:=HashingContext.new();h.start(HashingContext.HASH_SHA256);h.update(f.get_data());hashes[h.finish().hex_encode()]=true
	assert(frames.size()==4 and hashes.size()==4 and frames[0]==art)
	assert(b.begin_wave());b.hero_attack_cd=100
	var e:Dictionary={}
	for i in range(1000):
		b.step(0.05)
		for foe in b.enemies:
			if foe.type=="archivist":e=foe;break
		if not e.is_empty():break
	assert(not e.is_empty())
	b.step(0.1)
	var logic:Vector2=b.point(e);var offset:Vector2=scene.field.enemy_visual_offset(e)
	e.freeze=1.0;b.step(0.1)
	assert(b.point(e)==logic and scene.field.enemy_visual_offset(e)==offset)
	# The actual boss HP thresholds trigger charging and recovery artwork.
	assert(scene.field.archivist_action_texture(e)==frames[0])
	e.hp=e.max_hp*.64;b.update_archivist(e,.01)
	assert(e.study_charge==3.2 and scene.field.archivist_action_texture(e)==frames[1])
	b.update_archivist(e,1.7)
	assert(scene.field.archivist_action_texture(e)==frames[2])
	b.update_archivist(e,float(e.study_charge))
	assert(scene.field.archivist_action_texture(e)==frames[3] and b.hero_seal_time==4.0)
	b.update_archivist(e,1.2)
	assert(scene.field.archivist_action_texture(e)==frames[0])
	print("NATIVE_PAINTED_ARCHIVIST PASS real boss spawn, shared scout/field, four distinct 896px actual ritual poses, real skill seal and frozen movement")
	quit()

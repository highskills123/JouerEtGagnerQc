extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var f=load("res://scripts/field.gd").new()
	assert(f.hourglass_art==null and f.missing_enemy_frames(["hourglass"])==5)
	f.prepare_enemy_wave(["hourglass"])
	assert(f.hourglass_art!=null and f.missing_enemy_frames(["hourglass"])==0 and "hourglass" in f.SHADOWED_ENEMIES)
	var arena:=SiegeRankedArena.new();arena.setup(scene.catalog,SiegeRankedDuel.CLOCKWORK_RULESET)
	var art:Texture2D=f.enemy_texture("hourglass")
	assert(art==arena.enemy_art("hourglass",0.0) and art==scene.enemy_portrait("hourglass"))
	assert(art.get_size()==Vector2(896,896) and art.get_image().get_pixel(0,0).a==0.0)
	assert(arena.enemy_extent("hourglass",60)<arena.enemy_extent("chronarch",60))
	assert(scene.enemy_preview_family("hourglass")=="hourglass_action")
	var unique:Dictionary={}
	for pose in range(4):
		var frame:Texture2D=f.enemy_pose_family("hourglass_action")[pose]
		assert(frame==arena.enemy_art("hourglass",0.0,0.0,pose) and frame.get_size()==Vector2(896,896))
		var img:=frame.get_image();assert(img.get_pixel(0,0).a==0.0);unique[img.get_data().hex_encode().sha256_text()]=true
	assert(unique.size()==4)
	f.free();arena.free();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_HOURGLASS_ART PASS original transparent art, actual forecast prewarm and shared portrait")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var f=load("res://scripts/field.gd").new()
	assert(f.cog_art==null and f.missing_enemy_frames(["cog"])==5)
	f.prepare_enemy_wave(["cog"])
	assert(f.cog_art!=null and f.missing_enemy_frames(["cog"])==0 and "cog" in f.SHADOWED_ENEMIES)
	var arena:=SiegeRankedArena.new();arena.setup(scene.catalog,SiegeRankedDuel.CLOCKWORK_RULESET)
	var art:Texture2D=f.enemy_texture("cog")
	assert(art==arena.texture("cog-revenant-painted") and art==scene.enemy_portrait("cog"))
	assert(art.get_size()==Vector2(896,896) and art.get_image().get_pixel(0,0).a==0.0)
	# The newer elongated Hourglass action sheet needs a slightly wider
	# transparent canvas. Cog must remain distinct and larger than scouts,
	# while neither specialist obscures the actual Clockwork boss.
	assert(arena.enemy_extent("cog",60)>arena.enemy_extent("scout",60))
	assert(arena.enemy_extent("cog",60)<arena.enemy_extent("chronarch",60))
	assert(not is_equal_approx(arena.enemy_extent("cog",60),arena.enemy_extent("hourglass",60)))
	assert(scene.enemy_preview_family("cog")=="cog")
	var unique:Dictionary={}
	for pose in range(4):
		var e:Dictionary={"type":"cog","progress":float(pose)*.25}
		var frame:Texture2D=f.enemy_walk_texture(e)
		assert(frame==arena.enemy_art("cog",e.progress) and frame.get_size()==Vector2(896,896))
		assert(frame.resource_path.ends_with("cog-revenant-walk-%d.webp"%pose))
		var img:=frame.get_image()
		assert(img.get_pixel(0,0).a==0.0)
		unique[img.get_data().hex_encode().sha256_text()]=true
	assert(unique.size()==4)
	assert(not arena.cog_guard_visual({"kind":"cog"}) and not arena.cog_guard_visual({"kind":"scout","cog_guarded":true}))
	f.free();arena.free();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_COG_ART PASS original art and exact shared portrait, real wave lazy preparation, readable different silhouette; optional guard state only for Cog")
	quit()

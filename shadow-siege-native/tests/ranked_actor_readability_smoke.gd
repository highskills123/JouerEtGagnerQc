extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var duel:=SiegeRankedDuel.new(data)
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena);arena.size=Vector2(692,688)
	await process_frame
	var unit:=minf(arena.tile_size().x,arena.tile_size().y)
	var at:=arena.point(Vector2(4,3))
	assert(arena.guardian_extent("spirit",unit)>=unit*1.24 and arena.hero_extent(unit)>unit*1.40 and arena.enemy_extent("scout",unit)>unit)
	assert(arena.guardian_extent("prism",unit)==unit*1.4)
	assert(arena.enemy_extent("titan",unit)>arena.enemy_extent("hound",unit))
	# Canvas anchor is identical across distinct actual poses; visible feet
	# are near the target cell baseline rather than moving with sword width.
	var r:=arena.actor_rect(at,arena.hero_extent(unit))
	assert(is_equal_approx(r.get_center().x,at.x) and r.end.y<at.y+unit*.55)
	for i in range(4):
		var art:=arena.unit_art("hero",i)
		var img:=art.get_image()
		if img.is_compressed():assert(img.decompress()==OK)
		var rect:=img.get_used_rect()
		assert(rect.size.y>0 and float(rect.size.y)/img.get_height()*r.size.y>unit*.90)
	var arrow:=arena.unit_art("spirit",0).get_image()
	if arrow.is_compressed():assert(arrow.decompress()==OK)
	assert(float(arrow.get_used_rect().size.y)/arrow.get_height()*arena.guardian_extent("spirit",unit)>unit*.88)
	var edge:=arena.point(Vector2(0,0))
	assert(arena.enemy_bar_rect(edge,arena.enemy_extent("titan",unit),unit).position.y>=1.0)
	var before:=duel.state_for(0)
	assert(duel.submit(0,{"seq":0,"op":"place","kind":"spirit","x":1,"y":3}).ok)
	arena.selected=Vector2i(1,3);arena.apply_snapshot(duel.state_for(0))
	assert(arena.selected_range()==duel.boards[0].guardian_range(duel.boards[0].towers[0]))
	assert(duel.state_for(0).gold==before.gold-int(data.towers.spirit.cost))
	arena.queue_free();await process_frame
	print("NATIVE_RANKED_ACTOR_READABILITY PASS real painted pose silhouette height, stable ground anchor, larger guardians/hero/enemies, clamped health bar and unchanged server range/resources")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var duel:=SiegeRankedDuel.new(data)
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena);arena.size=Vector2(690,552)
	var board:=duel.boards[0]
	var kinds:=["spirit","frost","flame"]
	var cells:=[Vector2i(4,2),Vector2i(5,2),Vector2i(5,3)]
	for i in range(3):assert(duel.submit(0,{"seq":i,"op":"place","x":cells[i].x,"y":cells[i].y,"kind":kinds[i]}).ok)
	assert(duel.submit(0,{"seq":3,"op":"ready"}).ok)
	assert(duel.submit(1,{"seq":0,"op":"ready"}).ok)
	var seen:Dictionary={}
	for i in range(600):
		duel.advance_tick()
		var state:=duel.state_for(0)
		for shot in state.projectiles:
			var art:=arena.projectile_art(shot.kind)
			assert(art.get_width()>=256 and shot.has("tx") and shot.has("ox"))
			var motion:=arena.point(Vector2(shot.x,shot.y))-arena.point(Vector2(shot.px,shot.py))
			var direction:=arena.projectile_direction(shot)
			assert(is_equal_approx(direction.length(),1.0))
			if motion.length_squared()>.0001:assert(direction.dot(motion.normalized())>.999)
			seen[shot.kind]=art.resource_path
		arena.apply_snapshot(state)
		if seen.size()==3:break
	assert(seen.size()==3 and seen.spirit.contains("arrow-projectile") and seen.frost.contains("frost-bolt") and seen.flame.contains("flame-bolt"))
	arena.queue_free();await process_frame
	print("NATIVE_RANKED_PROJECTILE_ART PASS real server arrows, flame and frost bolt art, actual flight direction")
	quit()

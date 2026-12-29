extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data)
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena);arena.size=Vector2(690,552)
	var b:=d.boards[0]
	var origin:=Vector2i(b.hero_cell)
	var target:=Vector2i(4,0)
	assert(d.submit(0,{"seq":0,"op":"move","x":target.x,"y":target.y}).ok)
	var poses:Dictionary={}
	for i in range(15):
		var s:=d.state_for(0);var hero:Dictionary=s.hero
		assert(Vector2i(int(hero.x),int(hero.y))==target)
		assert(Vector2i(d.boards[1].hero_cell)==origin and s.gold==720 and d.combat_ticks[0]==0)
		var motion:Dictionary=hero.movement
		if not motion.is_empty():
			assert(Vector2i(int(motion.origin[0]),int(motion.origin[1]))==origin and Vector2i(int(motion.target[0]),int(motion.target[1]))==target)
			var route:Array=motion.route
			assert(route.size()>=2)
			for j in range(1,route.size()):
				assert(absi(int(route[j][0])-int(route[j-1][0]))+absi(int(route[j][1])-int(route[j-1][1]))==1)
			var art:=arena.move_art(hero)
			assert(art!=null and art.resource_path.ends_with("akira-relocate-%d.webp"%int(motion.pose)))
			poses[art.resource_path]=true
		d.advance_tick()
	assert(poses.size()==4 and d.state_for(0).hero.movement.is_empty() and b.hero_cell==Vector2(target))
	assert(d.boards[0].phase=="build" and d.boards[0].wave==0)
	arena.queue_free();await process_frame
	print("NATIVE_RANKED_RELOCATION PASS real authoritative destination, connected road echo, four painted movement poses, build animation ages without combat ticks")
	quit()

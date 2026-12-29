extends SceneTree
func _initialize()->void:call_deferred("run")
func place(d:SiegeRankedDuel,x:int,y:int,kind:String)->bool:
	return d.submit(0,{"op":"place","seq":d.next_seq[0],"x":x,"y":y,"kind":kind}).ok
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data)
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena);arena.size=Vector2(690,552)
	await process_frame
	for t in [[4,2,"spirit"],[5,2,"frost"],[7,2,"tide"],[7,0,"prism"],[2,3,"blade"],[4,3,"spirit"]]:assert(place(d,t[0],t[1],t[2]))
	d.advance_tick()
	assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
	var started:=0
	var observed:=false
	var incoming_shield:=false
	var shielded:Dictionary={}
	for i in range(SiegeRankedDuel.MAX_TICKS):
		var b:=d.boards[0]
		if b.phase=="build" and b.wave>started:
			started=b.wave
			if b.wave==1:
				assert(place(d,5,3,"flame"));place(d,8,0,"spirit")
			elif b.wave==2:
				assert(place(d,8,2,"glacier"))
				d.submit(0,{"op":"upgrade","seq":d.next_seq[0],"x":7,"y":0})
			assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
		d.advance_tick()
		var snap:=d.state_for(0)
		for e in snap.enemies:
			if e.kind=="titan" and e.shield>0:
				assert(e.max_shield>=e.shield and arena.titan_shield_fraction(e)>0.0 and arena.titan_shield_fraction(e)<=1.0)
				assert(arena.enemy_art(e.kind,float(e.progress),float(e.shield)).resource_path.contains("titan-walk"))
				shielded[int(e.id)]=true;incoming_shield=true
		arena.apply_snapshot(snap)
		for fx in arena.titan_shatters:
			for e in snap.enemies:
				if int(e.id)==int(fx.id) and e.kind=="titan" and e.shield==0.0 and shielded.has(int(e.id)):
					assert(arena.titan_shield_fraction(e)==0.0)
					assert(arena.enemy_art(e.kind,float(e.progress),float(e.shield)).resource_path.contains("titan-fractured"))
					var count:=arena.titan_shatters.size()
					arena.apply_snapshot(snap);assert(arena.titan_shatters.size()==count)
					observed=true
		if b.phase in ["won","lost"]:break
	assert(incoming_shield and observed and d.boards[0].phase=="won")
	arena.apply_snapshot(d.state_for(0))
	arena.queue_free();await process_frame
	print("NATIVE_RANKED_TITAN_SHIELD PASS actual 3-wave competitive Titan shield cap, true shield loss on legal combat, one visual shatter per real transition, genuine board victory")
	quit()

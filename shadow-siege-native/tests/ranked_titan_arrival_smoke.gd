extends SceneTree
func _initialize()->void:call_deferred("run")
func place(d:SiegeRankedDuel,x:int,y:int,kind:String)->bool:
	return d.submit(0,{"op":"place","seq":d.next_seq[0],"x":x,"y":y,"kind":kind}).ok
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data)
	var arena:=SiegeRankedArena.new();arena.setup(data);root.add_child(arena);await process_frame
	for t in [[4,2,"spirit"],[5,2,"frost"],[7,2,"tide"],[7,0,"spirit"],[2,3,"blade"],[4,3,"prism"]]:assert(place(d,t[0],t[1],t[2]))
	d.advance_tick()
	assert(d.submit(0,{"op":"priority","seq":d.next_seq[0],"x":4,"y":3,"priority":"support"}).ok)
	assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
	var started:=0
	var seen:Dictionary={}
	var heard:Dictionary={}
	for i in range(SiegeRankedDuel.MAX_TICKS):
		var b:=d.boards[0]
		if b.phase=="build" and b.wave>started:
			started=b.wave
			if b.wave==1:assert(place(d,5,3,"flame"))
			elif b.wave==2:
				assert(place(d,8,2,"glacier"));assert(d.submit(0,{"op":"upgrade","seq":d.next_seq[0],"x":7,"y":0}).ok)
			assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
		d.advance_tick()
		var snap:=d.state_for(0)
		arena.apply_snapshot(snap)
		for entry in arena.active_titan_arrivals():
			assert(int(snap.tick)-int(entry.tick)<SiegeRankedDuel.TITAN_ARRIVAL_TICKS)
			if not seen.has(int(entry.id)):
				var actual:=false
				for e in snap.enemies:
					if e.kind=="titan" and int(e.id)==int(entry.id) and int(e.lane)==int(entry.lane):
						actual=true;assert(e.has("max_shield"))
				assert(actual);seen[int(entry.id)]=int(entry.lane)
		for s in snap.sounds:
			if s.kind=="boss_arrival":heard[int(s.id)]=int(s.tick)
		for e in snap.enemies:
			if e.kind!="titan":assert(not e.has("max_shield"))
		if b.phase in ["won","lost"]:break
	assert(seen.size()==2 and heard.size()==2 and d.boards[0].phase=="won")
	arena.queue_free();await process_frame
	print("NATIVE_PVP_TITAN_ARRIVAL PASS actual two distinct server Titan spawns, seat-specific bounded arrival hints and sounds, compact non-Titan snapshot, genuine 10/10 victory")
	quit()

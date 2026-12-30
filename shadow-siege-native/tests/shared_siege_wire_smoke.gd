extends SceneTree
func _initialize()->void:call_deferred("run")
func round_trip(v:Variant)->Variant:return JSON.parse_string(JSON.stringify(v))
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for size in [2,4]:
		var m:=SiegeSharedMatch.new(catalog,size);var b:=m.boards[0]
		var geo:Dictionary=round_trip(SiegeSharedProjection.geometry(b))
		assert(SiegeSharedWire.geometry(geo,size))
		var broken:=geo.duplicate(true);broken.routes[0][1]=broken.routes[0][0]
		assert(not SiegeSharedWire.geometry(broken,size))
		broken=geo.duplicate(true);broken.routes[1]=broken.routes[0].duplicate(true)
		assert(not SiegeSharedWire.geometry(broken,size))
		assert(b.place_for(0,b.shrine+Vector2i(-1,-1),"spirit") and b.place_for(1,b.shrine+Vector2i(1,-1),"prism"))
		var snap:Dictionary=round_trip(SiegeSharedProjection.snapshot(m,0))
		assert(SiegeSharedWire.frame(snap,geo))
		var rejected:int=0
		for key in ["tick","gold","lives","team_size","phase","pending_lanes","members","towers","enemies","projectiles","effects","defeats","arrivals","gate_pulses","shrine_guardian","own_score"]:
			var altered:=snap.duplicate(true);altered.erase(key);assert(not SiegeSharedWire.frame(altered,geo));rejected+=1
		for pair in [["owner",size],["cell",geo.shrine],["kind","../invalid"],["level",999],["pose",100],["face",0],["upgrade_cost",INF]]:
			var altered:=snap.duplicate(true);altered.towers[0][pair[0]]=pair[1];assert(not SiegeSharedWire.frame(altered,geo));rejected+=1
		var altered:=snap.duplicate(true);altered.towers[1]["sell_value"]=100;assert(not SiegeSharedWire.frame(altered,geo));rejected+=1
		altered=snap.duplicate(true);altered.towers[1]["cell"]=altered.towers[0].cell;assert(not SiegeSharedWire.frame(altered,geo));rejected+=1
		altered=snap.duplicate(true);altered.members[0]["offline_ticks"]=9999;assert(not SiegeSharedWire.frame(altered,geo));rejected+=1
		# Check all actual simulation frames after serialization, including
		# real enemy motion, attack visuals, waves and true end result.
		for i in range(size*2):m.ready[i]=true
		var frames:=0
		for i in range(3000):
			m.advance_tick()
			for seat in [0,1,size]:
				var state:Dictionary=round_trip(SiegeSharedProjection.snapshot(m,seat))
				assert(SiegeSharedWire.frame(state,geo),"Invalid legitimate frame at %d seat %d"%[i,seat])
				frames+=1
			if m.phase=="build":
				for seat in range(size*2):m.ready[seat]=true
			if m.finished:break
		if not m.finished:m.forfeit(0);m.forfeit(1);m.finish("timeout")
		var ending:Dictionary=round_trip(SiegeSharedProjection.snapshot(m,0));var result:Dictionary=round_trip(m.result)
		assert(SiegeSharedWire.frame(ending,geo) and SiegeSharedWire.result(result,ending))
		result.team_scores[0][1]+=1;assert(not SiegeSharedWire.result(result,ending))
		print("SHARED_WIRE_REAL ",size," ",frames," true frames; ",rejected," invalid mutations rejected")
	print("NATIVE_SHARED_WIRE PASS strict shape, real round-trip snapshots and result validation")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func best(b:SiegeSharedBoard,seat:int,kind:String)->Vector2i:
	var cell:=Vector2i(-1,-1);var high:float=0;var reach:=float(b.data.towers[kind].range)
	for x in range(b.extent.x):
		for y in range(b.extent.y):
			var p:=Vector2i(x,y)
			if not b.can_build_for(seat,p) or not b.tower_at(p).is_empty():continue
			var score:=0.0
			for lane in range(b.team_size):
				for at in b.routes[lane]:
					if Vector2(p).distance_to(at)<=reach:score+=1.0 if lane==seat else .35
			if score>high:high=score;cell=p
	return cell
func send(m:SiegeSharedMatch,seat:int,op:String,extra:Dictionary={})->bool:
	var cmd:=extra.duplicate();cmd["op"]=op;cmd["seq"]=m.next_seq[seat]
	return m.submit(seat,cmd).ok
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var before:=JSON.stringify(data)
	var old:=SiegeSharedMatch.new(data,4);assert(old.boards[0].extent==Vector2i(21,21) and not old.grand_shared)
	var m:=SiegeSharedMatch.new(data,4,true);assert(m.grand_shared)
	for b in m.boards:
		assert(b.extent==Vector2i(27,27) and b.routes.size()==4 and b.shrine==Vector2i(13,13))
		var geometry:=SiegeSharedProjection.geometry(b);assert(geometry.name==SiegeGrandSharedBoard.GRAND_NAME and SiegeSharedWire.geometry(geometry,4))
		assert(b.extent.x*b.extent.y==729 and b.routes[0].size()>old.boards[0].routes[0].size())
		for lane in range(4):
			assert(b.routes[lane].back()==Vector2(b.shrine))
			for i in range(1,b.routes[lane].size()):assert(b.routes[lane][i].distance_to(b.routes[lane][i-1])==1.0)
		var bad:=geometry.duplicate(true);bad.extent=[26,27];assert(not SiegeSharedWire.geometry(bad,4))
	for seat in range(8):
		var b:=m.boards[m.team_of(seat)];var local:=seat%4
		for i in range(5 if seat<4 else 3):
			var kind:="spirit" if i<4 else "frost"
			var p:=best(b,local,kind);assert(p.x>=0 and send(m,seat,"place",{"kind":kind,"x":p.x,"y":p.y}))
		assert(b.owned_count(local)==(5 if seat<4 else 3))
	var g:=SiegeSharedProjection.geometry(m.boards[0]);var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(680,680);await process_frame
	assert(a.setup(g) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and a.extent==Vector2i(27,27))
	var bad_frame:=SiegeSharedProjection.snapshot(m,0);bad_frame.erase("grand");assert(not SiegeSharedWire.frame(bad_frame,g));bad_frame["grand"]=1;assert(not SiegeSharedWire.frame(bad_frame,g))
	var seen:Dictionary={}
	for i in range(SiegeSharedMatch.MAX_TICKS):
		if m.phase=="build":
			for seat in range(8):
				var b:=m.boards[m.team_of(seat)];var local:=seat%4
				if b.phase=="build" and b.wave>0 and not m.ready.has(seat):
					for t in b.towers:
						if int(b.owner_by_tower[t.id])==local and b.upgrade_price_for_tower(t)>0 and b.seat_gold[local]>=b.upgrade_price_for_tower(t):send(m,seat,"upgrade",{"x":t.cell.x,"y":t.cell.y});break
				if not m.ready.has(seat):send(m,seat,"ready")
		m.advance_tick()
		for e in m.boards[0].enemies:seen[e.lane]=true
		if i%30==0:assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		if m.finished:break
	assert(m.finished and m.result.get("arena")=="grand" and m.winner==0 and seen.size()==4)
	assert(SiegeSharedWire.result(m.result,SiegeSharedProjection.snapshot(m,0)))
	var rec:=SiegeCustomRecords.new("user://grand-record.json");assert(rec.record_team(m) and rec.get_record("shared:grand:4").plays==1 and rec.get_record("shared:4").plays==0)
	assert(JSON.stringify(data)==before)
	a.queue_free();await process_frame
	print("NATIVE_GRAND_SHARED PASS actual larger 729-cell 4v4 board with four longer unique routes, eight real paid formations, true live native frame and genuine result, isolated practice record")
	quit()

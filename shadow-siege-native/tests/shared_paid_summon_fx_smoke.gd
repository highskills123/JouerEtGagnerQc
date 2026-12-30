extends SceneTree
func _initialize()->void:call_deferred("run")
func pick(b:SiegeSharedBoard,seat:int)->Vector2i:
	for x in range(b.extent.x):
		for y in range(b.extent.y):
			var p:=Vector2i(x,y)
			if b.can_build_for(seat,p) and b.tower_at(p).is_empty():return p
	return Vector2i(-1,-1)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for size in [2,4]:
		var m:=SiegeSharedMatch.new(data,size);var b:=m.boards[0]
		var existing:=pick(b,0);assert(b.place_for(0,existing,"blade"))
		var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(690,690);await process_frame
		assert(a.setup(SiegeSharedProjection.geometry(b)) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		assert(a.actors.summon_burst_view(int(b.tower_at(existing).id)).is_empty())
		var cell:=pick(b,0);var gold:=b.seat_gold[0]
		assert(b.place_for(0,cell,"spirit") and b.seat_gold[0]==gold-int(data.towers.spirit.cost))
		assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		var id:=int(b.tower_at(cell).id);var view:=a.actors.summon_burst_view(id)
		assert(view.phase==0 and view.kind=="spirit" and view.owner==0 and view.point.is_equal_approx(a.point(Vector2(cell))))
		assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and a.actors.summon_burst_view(id)==view)
		for phase in [1,2]:
			for tick in range(12):m.advance_tick()
			assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and a.actors.summon_burst_view(id).phase==phase)
			await process_frame
		for tick in range(12):m.advance_tick()
		assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and a.actors.summon_burst_view(id).is_empty())
		var ally:=pick(b,1);assert(b.place_for(1,ally,"frost") and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		var ally_id:=int(b.tower_at(ally).id)
		assert(a.actors.summon_burst_view(ally_id).owner==1 and a.actors.summon_burst_view(ally_id).kind=="frost")
		assert(b.upgrade_for(1,ally) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		assert(a.actors.summon_burst_view(ally_id).is_empty() and a.actors.upgrade_burst_view(ally_id).level==2)
		assert(b.sell_for(1,ally) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and a.actors.upgrade_burst_view(ally_id).is_empty())
		a.queue_free();await process_frame
	print("NATIVE_SHARED_PAID_SUMMON_FX PASS actual paid local and ally placements, all three phases, no initial snapshot, duplicate, expired or upgraded ghost")
	quit()

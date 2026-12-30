extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for size in [2,4]:
		var m:=SiegeSharedMatch.new(data,size);var b:=m.boards[0]
		var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(690,690);await process_frame
		assert(a.setup(SiegeSharedProjection.geometry(b)) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		var cell:=Vector2i(-1,-1)
		for x in range(b.extent.x):
			for y in range(b.extent.y):
				var p:=Vector2i(x,y)
				if b.can_build_for(0,p) and cell.x<0:cell=p
		assert(cell.x>=0 and b.place_for(0,cell,"spirit") and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		var id:=int(b.tower_at(cell).id);var gold:=b.seat_gold[0];var price:=b.upgrade_price_for_tower(b.tower_at(cell))
		assert(a.actors.upgrade_burst_view(id).is_empty() and b.upgrade_for(0,cell) and b.seat_gold[0]==gold-price)
		assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		var view:=a.actors.upgrade_burst_view(id)
		assert(view.id==id and view.level==2 and view.phase==0 and view.owner==0 and view.point.is_equal_approx(a.point(Vector2(cell))))
		assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and a.actors.upgrade_burst_view(id)==view)
		for phase in [1,2]:
			for tick in range(14):m.advance_tick()
			assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
			view=a.actors.upgrade_burst_view(id)
			assert(view.phase==phase and view.level==2 and view.alpha>0)
			await process_frame
		for tick in range(14):m.advance_tick()
		assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and a.actors.upgrade_burst_view(id).is_empty())
		assert(b.upgrade_for(0,cell) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		assert(a.actors.upgrade_burst_view(id).level==3)
		assert(b.sell_for(0,cell) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		assert(a.actors.upgrade_burst_view(id).is_empty())
		a.queue_free();await process_frame
	print("NATIVE_SHARED_PAID_UPGRADE_FX PASS actual paid tier transitions at exact guardian cell, all three phases in 2v2/4v4, no placement/repeated/sold ghost effects")
	quit()

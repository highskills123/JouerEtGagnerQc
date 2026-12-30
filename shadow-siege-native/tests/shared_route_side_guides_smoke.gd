extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for variant in [[2,false],[4,false],[4,true]]:
		var m:=SiegeSharedMatch.new(data,int(variant[0]),bool(variant[1]))
		var b:=m.boards[0];var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(690,690);await process_frame
		assert(a.setup(SiegeSharedProjection.geometry(b)) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		var gold:=b.seat_gold[0]
		a.set_placement_guide(true)
		assert(a.placement_guide_cells().is_empty())
		assert(a.focus_sector(0))
		var marks:=a.placement_guide_cells()
		assert(not marks.is_empty() and b.seat_gold[0]==gold and b.towers.is_empty())
		var rebuilds:=a.placement_guide_rebuilds
		for query in range(1000):assert(a.placement_guide_cells()==marks)
		assert(a.placement_guide_rebuilds==rebuilds)
		for tick in range(3):m.advance_tick();assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		assert(a.placement_guide_cells()==marks and a.placement_guide_rebuilds==rebuilds)
		var seen:Dictionary={}
		for mark in marks:
			var cell:Vector2i=mark.cell
			assert(not seen.has(cell) and b.can_build_for(0,cell) and b.tower_at(cell).is_empty())
			assert(a.visible_cell(cell) and not b.path_cells.has(cell))
			assert([Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN].any(func(off):return b.path_cells.has(cell+off)))
			assert(bool(mark.shared)==(b.sector_for(cell)<0))
			seen[cell]=true
		var chosen:Vector2i=marks[0].cell
		assert(b.place_for(0,chosen,"spirit") and b.seat_gold[0]==gold-int(data.towers.spirit.cost))
		assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		assert(not a.placement_guide_cells().any(func(mark):return mark.cell==chosen))
		assert(a.placement_guide_rebuilds==rebuilds+1)
		rebuilds=a.placement_guide_rebuilds;a.set_zoom(2,Vector2(chosen))
		assert(not a.placement_guide_cells().is_empty() and a.placement_guide_rebuilds==rebuilds+1)
		a.selected=chosen
		for t in a.state.towers:
			if Vector2i(t.cell[0],t.cell[1])==chosen:a.set_selected_range(t)
		assert(not a.current_selected_range().is_empty() and a.placement_guide_cells().is_empty())
		a.selected=Vector2i(-1,-1);a.set_selected_range({})
		a.set_placement_guide(false)
		assert(a.placement_guide_cells().is_empty())
		a.set_placement_guide(true);a.set_zoom(0)
		assert(a.placement_guide_cells().is_empty())
		print("SHARED_ROUTE_SIDE_REAL ",variant," ",marks.size()," paid ",chosen," gold ",b.seat_gold[0])
		a.queue_free();await process_frame
	print("NATIVE_SHARED_ROUTE_SIDE_GUIDES PASS real 2v2, 4v4 and 27x27 Grand projected route-side legal placements, actual paid occupation, no guides during tower inspection/overview")
	quit()

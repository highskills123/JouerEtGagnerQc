extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var art:=load(SiegeLegionArena.WORKER_ART) as Texture2D
	assert(art!=null and art.get_width()==1024 and art.get_height()==1024)
	var img:=art.get_image();assert(img!=null)
	for pose in range(4):
		var c:=img.get_region(Rect2i(Vector2i(pose%2,pose/2)*512,Vector2i.ONE*512))
		var bounds:=c.get_used_rect()
		assert(bounds.size.x>180 and bounds.size.y>280 and c.get_pixel(0,0).a<.01)
		assert(bounds.end.y>465 and bounds.end.y<500)
	var depot:=load(SiegeLegionArena.DEPOT_ART) as Texture2D
	assert(depot!=null and depot.get_width()==768 and depot.get_height()==576)
	var depot_image:=depot.get_image();assert(depot_image!=null)
	var depot_bounds:=depot_image.get_used_rect()
	assert(depot_bounds.size.x>680 and depot_bounds.size.y>500 and depot_image.get_pixel(0,0).a<.01)
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for players in [1,4]:
		var m:=SiegeLegionMatch.new(data,"free",42,6,players)
		var g:=SiegeLegionProjection.geometry(m)
		var a:=SiegeLegionArena.new();root.add_child(a);a.size=Vector2(692,668);assert(a.setup_legion(g))
		var own:=int(players)-1;var other:=int(players)*2-1
		assert(a.apply_legion(SiegeLegionProjection.snapshot(m,own)) and a.worker_rows().is_empty())
		var depots:=a.depot_rows()
		assert(depots.size()==players*2)
		for row in depots:
			assert(a.focus_camp_square(row.side,row.seat))
			var local:=a.overview_cell(row.side,row.at)
			var cell:=Vector2i(local.round())
			assert(SiegeLegionGeometry.owner_at(cell)==row.seat)
			for raw in g.routes[row.seat]:assert(cell!=Vector2i(raw[0],raw[1]))
			for raw in g.pads[row.seat]:assert(cell!=Vector2i(raw[0],raw[1]))
			var sector:=SiegeLegionGeometry.sector(row.seat)
			var p:=sector.position
			if row.side==1:p.x=a.extent.x-sector.end.x
			var rect:=Rect2(a.board_rect.position+Vector2(p)*a.tile,Vector2(sector.size)*a.tile)
			var target:=a.depot_target(row.at)
			assert(rect.encloses(target) and Rect2(Vector2.ZERO,a.size).encloses(target))
			# Both axes of the entire visual destination are mapped back
			# to the nonrecruitable outside row, not merely the center.
			for corner in [target.position+Vector2(.001,.001),target.end-Vector2(.001,.001)]:
				var world:=Vector2i(((Vector2(corner)-a.board_rect.position)/a.tile).floor())
				var local_corner:=Vector2i(a.overview_cell(row.side,Vector2(world)).round())
				assert(SiegeLegionGeometry.owner_at(local_corner)==row.seat)
				for raw in g.pads[row.seat]:assert(local_corner!=Vector2i(raw[0],raw[1]))
				for raw in g.routes[row.seat]:assert(local_corner!=Vector2i(raw[0],raw[1]))
		assert(m.submit(own,{"op":"worker","seq":m.next_seq[own]}).ok)
		for i in range(2):assert(m.submit(other,{"op":"worker","seq":m.next_seq[other]}).ok)
		assert(m.boards[0].seat_gold[own]==540 and m.boards[1].seat_gold[other%players]==455)
		assert(m.ember_rate(own)==5 and m.ember_rate(other)==8)
		var observed:Dictionary={};var initial_at:=Vector2.ZERO
		for i in range(125):
			var f:=SiegeLegionProjection.snapshot(m,own)
			assert(a.apply_legion(f) and a.depot_rows()==depots)
			var rows:=a.worker_rows();assert(rows.size()==1 and f.workers==1)
			a.focus_my_square()
			var r:=rows[0];observed[r.pose]=true
			# The whole original pose, not just an intersecting sliver, must
			# be visible from the regular MY SQUARE shortcut.
			assert(Rect2(Vector2.ZERO,a.size).encloses(a.worker_target(r.at)))
			if i==0:initial_at=r.at
			if i==65:assert(r.at.distance_to(initial_at)>.1)
			var cell:=Vector2i(Vector2(r.at).round())
			assert(a.owned_pad_at(cell)==-1 and SiegeLegionGeometry.owner_at(cell)==own)
			for raw in g.routes[own]:assert(cell!=Vector2i(raw[0],raw[1]))
			var other_frame:=SiegeLegionProjection.snapshot(m,other)
			assert(a.apply_legion(other_frame))
			rows=a.worker_rows();assert(rows.size()==2 and not other_frame.camps[0].has("workers") and not other_frame.camps[1].has("workers"))
			a.focus_my_square()
			for row in rows:
				assert(Rect2(Vector2.ZERO,a.size).encloses(a.worker_target(row.at)))
				var mirrored:=a.overview_cell(1,row.at)
				var local_cell:=Vector2i(mirrored.round())
				assert(a.owned_pad_at(Vector2i(Vector2(row.at).round()))==-1 and SiegeLegionGeometry.owner_at(local_cell)==other%players)
				for raw in g.routes[other%players]:assert(local_cell!=Vector2i(raw[0],raw[1]))
			m.advance_tick()
		assert(observed.has_all([0,1,2,3]) and m.embers[own]==20 and m.embers[other]==32)
		if players==4:
			assert(a.apply_legion(SiegeLegionProjection.snapshot(m,0)) and a.worker_rows().is_empty())
		a.queue_free();await process_frame
	print("LEGION_WORKER_ART PASS static public depot on all 2/8 non-recruitable rims, original four alpha poses, actual paid own count, all tick-driven poses/movement, no pad or road occupancy, mirrored right camp and private count, real +5/+8 lumber/s without cosmetic income")
	quit()

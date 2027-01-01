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
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for players in [1,4]:
		var m:=SiegeLegionMatch.new(data,"free",42,6,players)
		var g:=SiegeLegionProjection.geometry(m)
		var a:=SiegeLegionArena.new();root.add_child(a);a.size=Vector2(692,668);assert(a.setup_legion(g))
		var own:=int(players)-1;var other:=int(players)*2-1
		assert(a.apply_legion(SiegeLegionProjection.snapshot(m,own)) and a.worker_rows().is_empty())
		assert(m.submit(own,{"op":"worker","seq":m.next_seq[own]}).ok)
		for i in range(2):assert(m.submit(other,{"op":"worker","seq":m.next_seq[other]}).ok)
		assert(m.boards[0].seat_gold[own]==540 and m.boards[1].seat_gold[other%players]==455)
		assert(m.ember_rate(own)==5 and m.ember_rate(other)==8)
		var observed:Dictionary={};var initial_at:=Vector2.ZERO
		for i in range(125):
			var f:=SiegeLegionProjection.snapshot(m,own)
			assert(a.apply_legion(f))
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
	print("LEGION_WORKER_ART PASS original four alpha poses, actual paid own count, all tick-driven poses/movement, no pad or road occupancy, mirrored right camp and private count, real +5/+8 lumber/s without cosmetic income")
	quit()

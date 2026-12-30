extends SceneTree
func _initialize()->void:call_deferred("run")
func play(data:Dictionary,n:int)->void:
	var m:=SiegeSharedMatch.new(data,n)
	var board:=m.boards[0]
	for seat in range(n):
		var p:=Vector2i(-1,-1)
		for x in range(board.extent.x):
			for y in range(board.extent.y):
				var cell:=Vector2i(x,y)
				if board.can_build_for(seat,cell) and board.tower_at(cell).is_empty():p=cell;break
			if p.x>=0:break
		assert(p.x>=0 and board.place_for(seat,p,"blade"))
	var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(680,680);await process_frame
	assert(a.setup(SiegeSharedProjection.geometry(board)) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
	var map:=SiegeSharedMinimap.new();a.add_child(map);map.size=Vector2(170,140);map.setup(a);await process_frame
	assert(map.routes_cache.size()==n)
	var forecast:=map.forecast_markers()
	assert(forecast.size()==n)
	for row in forecast:
		assert(row.waiting==board.upcoming_lane_counts()[int(row.lane)] and row.raid==0 and row.caption==str(row.waiting))
		assert(row.gate.is_equal_approx(map.map_point(board.routes[row.lane][0])) and Rect2(Vector2.ZERO,map.size).has_point(row.point))
	var owners:Dictionary={}
	for row in map.marker_rows():
		if row.kind=="guardian":owners[row.owner]=true
	assert(owners.size()==n)
	var taps:Array[Vector2i]=[];a.cell_pressed.connect(func(p):taps.append(p))
	var gold:=board.seat_gold.duplicate();var count:=board.towers.size()
	var cursor:=map.map_point(Vector2(board.routes[n-1][0]))
	var touch:=InputEventScreenTouch.new();touch.index=0;touch.position=cursor;touch.pressed=true;map._gui_input(touch);touch.pressed=false;map._gui_input(touch)
	assert(a.zoom_index==1 and a.visible_cell(Vector2i(board.routes[n-1][0])) and taps.is_empty())
	assert(board.seat_gold==gold and board.towers.size()==count and map.view_rect().size.x<map.map_rect().size.x)
	a.set_zoom(0);assert(map.view_rect().is_equal_approx(map.map_rect()))
	var saw:=false;var threatened:=false
	for i in range(7000):
		if m.phase=="build":
			for seat in range(n*2):m.ready[seat]=true
		m.advance_tick()
		if i%10!=0:continue
		var f:=SiegeSharedProjection.snapshot(m,0)
		assert(a.apply_frame(f))
		if m.phase=="wave":assert(map.forecast_markers().is_empty())
		var expected:=0
		for enemy in f.enemies:
			if map.near_shrine(enemy):expected+=1
		assert(a.shrine_threat_count==expected and a.threat_lanes.reduce(func(total,n):return total+n,0)==expected)
		for e in f.enemies:
			var actual:=map.map_point(Vector2(e.at[0],e.at[1]))
			assert(map.marker_rows().any(func(row):return row.kind in ["enemy","boss"] and row.point.is_equal_approx(actual)))
			assert(map.near_shrine(e)==(float(e.progress)>=float(board.routes[int(e.lane)].size()-1)-2.5))
			saw=true
			if map.near_shrine(e):threatened=true
		if saw and threatened:break
		if m.finished:break
	assert(saw and threatened)
	a.queue_free();await process_frame
	print("REAL SHARED MINIMAP ",n," owner colors, live route markers, genuine near-shrine threat, camera-only touch")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	await play(data,2);await play(data,4)
	print("NATIVE_SHARED_MINIMAP PASS actual 2v2/4v4 shared geometry and live snapshots, own team only, real threat and no purchase on map touch")
	quit()

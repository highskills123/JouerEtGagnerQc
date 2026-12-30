class_name SiegeSharedMinimap
extends Control
## Camera-only overview of the actual shared team board. No rival positions
## are requested or stored. Touches cannot emit combat or placement actions.
var arena:SiegeSharedArena
var routes_cache:Array[PackedVector2Array]=[]
var reported_threat:int=-1
var reported_owners:int=-1
var reported_forecast:String=""
func setup(board:SiegeSharedArena)->void:
	arena=board;mouse_filter=Control.MOUSE_FILTER_STOP;clip_contents=true;z_index=8
	tooltip_text="Tap the map to focus your camera. No battle action."
	resized.connect(rebuild_geometry);arena.camera_changed.connect(refresh);arena.snapshot_changed.connect(refresh)
	rebuild_geometry()
func refresh()->void:
	if is_visible_in_tree():queue_redraw()
func map_rect()->Rect2:
	if not is_instance_valid(arena) or arena.extent.x<=0:return Rect2()
	var available:=size-Vector2(10,10);var scale_value:=minf(available.x/arena.extent.x,available.y/arena.extent.y)
	var fit:=Vector2(arena.extent)*maxf(0.0,scale_value)
	return Rect2((size-fit)*.5,fit)
func map_point(cell:Vector2)->Vector2:
	var r:=map_rect();return r.position+(cell+Vector2(.5,.5))/Vector2(arena.extent)*r.size
func rebuild_geometry()->void:
	routes_cache.clear()
	if not is_instance_valid(arena):return
	for route in arena.geometry.get("routes",[]):
		var pts:=PackedVector2Array()
		for p in route:pts.append(map_point(Vector2(float(p[0]),float(p[1]))))
		routes_cache.append(pts)
	refresh()
func view_rect()->Rect2:
	if arena.board_rect.size.x<=0 or arena.board_rect.size.y<=0:return Rect2()
	var shown:=arena.board_rect.intersection(Rect2(Vector2.ZERO,arena.size))
	var rect:=map_rect()
	return Rect2(rect.position+(shown.position-arena.board_rect.position)/arena.board_rect.size*rect.size,shown.size/arena.board_rect.size*rect.size)
func near_shrine(e:Dictionary)->bool:return arena.enemy_near_shrine(e)
func marker_rows()->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	if not is_instance_valid(arena):return rows
	for t in arena.state.get("towers",[]):
		rows.append({"kind":"guardian","owner":int(t.owner),"point":map_point(Vector2(t.cell[0],t.cell[1]))})
	for e in arena.state.get("enemies",[]):
		rows.append({"kind":"boss" if str(e.kind) in SiegeBattle.BOSS_TYPES else "enemy","near":near_shrine(e),"sent":bool(e.get("sent",false)),"point":map_point(Vector2(e.at[0],e.at[1]))})
	var guard:Dictionary=arena.state.get("shrine_guardian",{})
	if not guard.is_empty():rows.append({"kind":"hero","point":map_point(Vector2(guard.at[0],guard.at[1]))})
	return rows
func focus_from_map(p:Vector2)->bool:
	var rect:=map_rect()
	if not is_instance_valid(arena) or not rect.has_point(p) or rect.size.x<=0:return false
	var norm:=((p-rect.position)/rect.size).clamp(Vector2.ZERO,Vector2.ONE)
	var cell:=norm*Vector2(arena.extent)-Vector2(.5,.5)
	arena.set_zoom(maxi(1,arena.zoom_index),cell)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_SHARED_MINIMAP_FOCUS ",roundi(cell.x)," ",roundi(cell.y))
	return true
## Exact next-wave lane totals from the accepted own-team snapshot.
## Raid badges retain the +paid count instead of showing it twice.
func forecast_markers()->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	if not is_instance_valid(arena) or arena.state.get("phase")!="build" or arena.state.get("board_phase")!="build" or arena.state.get("finished",false):return rows
	if map_rect().size.x<=0:return rows
	var queued:Array=arena.state.get("pending_lanes",[])
	for lane in range(mini(routes_cache.size(),queued.size())):
		var route:=routes_cache[lane]
		var waiting:=int(queued[lane])
		if route.size()<2 or waiting<=0:continue
		var raid:int=arena.raid_queued_lanes[lane] if lane<arena.raid_queued_lanes.size() else 0
		var d:=(route[1]-route[0]).normalized()
		var position:=(route[0]+d*12.0).clamp(Vector2(14,10),size-Vector2(14,10))
		rows.append({"lane":lane,"gate":route[0],"point":position,"waiting":waiting,"raid":raid,"caption":"+%d"%raid if raid>0 else str(waiting)})
	return rows
func draw_forecast()->void:
	var rows:=forecast_markers()
	if rows.is_empty():reported_forecast="";return
	var keys:Array[String]=[]
	for row in rows:
		var p:Vector2=row.point;var ink:=Color("#ffb290") if int(row.raid)>0 else SiegeSharedTerrain.COLORS[int(row.lane)]
		var caption:String=row.caption;var font:=ThemeDB.fallback_font
		var width:=maxf(14.0,font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x+6.0)
		var badge:=Rect2(p-Vector2(width*.5,7),Vector2(width,14))
		draw_rect(badge,Color("#171323"));draw_rect(badge,ink,false,1.0)
		draw_string(font,p+Vector2(-font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x*.5,4),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,11,ink.lightened(.20))
		keys.append(caption)
	var key:="%d %s"%[int(arena.state.wave)+1," ".join(keys)]
	if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree() and reported_forecast!=key:
		reported_forecast=key
		print("SS_NATIVE_SHARED_MINIMAP_FORECAST ",key)
func _draw()->void:
	if not is_instance_valid(arena):return
	var rect:=map_rect()
	if rect.size.x<=0:return
	draw_rect(Rect2(Vector2.ZERO,size),Color(.054,.066,.12,.96))
	if is_instance_valid(arena.terrain) and arena.terrain.art:draw_texture_rect(arena.terrain.art,rect,false,Color(.62,.62,.76,1))
	for lane in range(routes_cache.size()):
		var line:=routes_cache[lane]
		if line.size()>1:
			draw_polyline(line,Color("#161824"),3.5,true)
			draw_polyline(line,SiegeSharedTerrain.COLORS[lane],1.5,true)
			draw_circle(line[0],3.4,SiegeSharedTerrain.COLORS[lane])
			var queued:int=arena.raid_queued_lanes[lane] if lane<arena.raid_queued_lanes.size() else 0
			if queued>0:
				draw_arc(line[0],5.7,0,TAU,16,Color("#ffb290"),1.8,true)
	var crop:=view_rect();draw_rect(crop,Color(1.0,.88,.62,.10))
	var owners:Dictionary={};var threats:=arena.shrine_threat_count
	for row in marker_rows():
		var p:Vector2=row.point
		match row.kind:
			"guardian":
				owners[int(row.owner)]=true
				draw_rect(Rect2(p-Vector2.ONE*2.4,Vector2.ONE*4.8),Color("#171927"))
				draw_rect(Rect2(p-Vector2.ONE*1.6,Vector2.ONE*3.2),SiegeSharedTerrain.COLORS[int(row.owner)])
			"enemy","boss":
				if row.near or row.sent:draw_arc(p,4.0,0,TAU,14,Color("#ffe1a0") if row.near else Color("#ffb290"),1.0,true)
				draw_circle(p,3.2 if row.kind=="boss" else 1.65,Color("#ff907f"))
			"hero":
				var r:=3.7
				draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p+Vector2(-r,0)]),Color("#ffe09a"))
	for ping in arena.state.get("pings",[]):
		var raw:Array=arena.geometry.routes[int(ping.gate)][0]
		var p:=map_point(Vector2(raw[0],raw[1]));var ink:=SiegeSharedTerrain.COLORS[int(ping.seat)]
		draw_arc(p,6.7,0,TAU,20,Color("#18253a"),3.0,true)
		draw_arc(p,6.7,0,TAU,20,ink,1.7,true)
	var shrine:=map_point(Vector2(arena.shrine))
	if threats>0:
		draw_circle(shrine,8.0,Color(1,.30,.20,.32));draw_arc(shrine,8.0,0,TAU,20,Color("#ffae86"),1.6,true)
		draw_string(ThemeDB.fallback_font,shrine+Vector2(6,-6),str(threats),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#fff2ca"))
	draw_forecast()
	draw_rect(crop,Color("#fff0c3"),false,1.8);draw_rect(Rect2(Vector2.ONE,size-Vector2.ONE*2),Color("#b6c9e9"),false,1.6)
	if OS.is_debug_build() and OS.has_feature("android"):
		if reported_threat!=threats:reported_threat=threats;print("SS_NATIVE_SHARED_MINIMAP_THREAT ",threats)
		if reported_owners!=owners.size():reported_owners=owners.size();print("SS_NATIVE_SHARED_MINIMAP_OWNERS ",owners.size())
func _gui_input(event:InputEvent)->void:
	if event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION:accept_event();return
	if (event is InputEventScreenTouch and event.pressed and not event.canceled) or (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT):
		focus_from_map(event.position);accept_event()
	elif event is InputEventScreenTouch or event is InputEventScreenDrag or event is InputEventMouseButton:accept_event()

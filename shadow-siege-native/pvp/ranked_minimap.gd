class_name SiegeRankedMinimap
extends Control
## Native overview of the actual arena art and routes. Camera navigation
## only: never emits a battle action, places a tower, or reveals rival data.
signal focus_requested(focus:Vector2)
var arena:SiegeRankedArena
var viewport_region:=Rect2(Vector2.ZERO,Vector2.ONE)
var reported_threat_count:int=-1
const SHRINE_ALERT_STEPS:float=2.0
func setup(board:SiegeRankedArena)->void:
	arena=board;mouse_filter=Control.MOUSE_FILTER_STOP;clip_contents=true
	z_index=5;tooltip_text="Tap the map to move the battle camera. No combat action."
	resized.connect(queue_redraw)
	arena.snapshot_changed.connect(refresh_markers)
func refresh_markers()->void:
	# No per-frame polling or hidden minimap rendering. Snapshot changes
	# are coalesced by CanvasItem; opening the map redraws current state.
	if is_visible_in_tree():queue_redraw()
func marker_rows()->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	if not is_instance_valid(arena):return rows
	# Exactly the currently rendered board (own or an allowed local ally).
	# No query or network subscription; the opponent summary has no positions.
	var current:=arena.state
	for tower in current.get("towers",[]):
		rows.append({"type":"guardian","point":map_point(Vector2(float(tower.x),float(tower.y)))})
	for enemy in current.get("enemies",[]):
		var lane:=int(enemy.get("lane",0))
		# Progress is the server-owned route distance, not a screen-distance
		# estimate. Crossing a parallel road cannot incorrectly warn.
		var route:Array=arena.routes[lane] if lane>=0 and lane<arena.routes.size() else []
		var close:=route.size()>1 and float(enemy.get("progress",0.0))>=float(route.size()-1)-SHRINE_ALERT_STEPS
		rows.append({"type":"boss" if str(enemy.kind) in SiegeBattle.BOSS_TYPES else "hostile","point":map_point(Vector2(float(enemy.x),float(enemy.y))),"near_shrine":close,"lane":lane})
	var hero:Dictionary=current.get("hero",{})
	if not hero.is_empty():rows.append({"type":"hero","point":map_point(Vector2(float(hero.x),float(hero.y)))})
	return rows
func shrine_threats(rows:Array[Dictionary])->Dictionary:
	var threats:Dictionary={}
	for row in rows:
		if not bool(row.get("near_shrine",false)):continue
		var route:Array=arena.routes[int(row.lane)]
		var shrine:=Vector2(route[-1])
		threats[shrine]=int(threats.get(shrine,0))+1
	return threats
func draw_shrine_alerts(rows:Array[Dictionary])->void:
	var threats:=shrine_threats(rows)
	var endpoints:Dictionary={}
	var total:=0
	for route in arena.routes:
		if route.is_empty():continue
		var end:=Vector2(route[-1])
		if endpoints.has(end):continue
		endpoints[end]=true
		var p:=map_point(end)
		var count:=int(threats.get(end,0));total+=count
		if count>0:
			draw_circle(p,6.8,Color(1.0,.26,.16,.32))
			draw_arc(p,6.5,0,TAU,16,Color("#ff8a62"),1.8,true)
		var diamond:=PackedVector2Array([p+Vector2(0,-3.7),p+Vector2(3.7,0),p+Vector2(0,3.7),p+Vector2(-3.7,0)])
		draw_colored_polygon(diamond,Color("#ff9b62") if count>0 else Color("#d1e6ff"))
	if OS.is_debug_build() and OS.has_feature("android") and total!=reported_threat_count:
		reported_threat_count=total
		print("SS_NATIVE_PVP_MINIMAP_THREAT_DRAW ",total)
func draw_live_markers(rows:Array[Dictionary])->void:
	for row in rows:
		var p:Vector2=row.point
		if bool(row.get("near_shrine",false)):draw_arc(p,4.6,0,TAU,16,Color("#fff1a0"),1.2,true)
		match row.type:
			"guardian":
				draw_rect(Rect2(p-Vector2.ONE*3,Vector2.ONE*6),Color("#141220"))
				draw_rect(Rect2(p-Vector2.ONE*2,Vector2.ONE*4),Color("#75eddf"))
			"hostile":
				draw_circle(p,2.5,Color("#391a31"));draw_circle(p,1.6,Color("#ff918c"))
			"boss":
				draw_circle(p,4.1,Color("#431728"));draw_circle(p,3.1,Color("#fa594f"))
				draw_arc(p,4.3,0,TAU,16,Color("#ffe2a0"),1.0,true)
			"hero":
				var diamond:=PackedVector2Array([p+Vector2(0,-4.5),p+Vector2(4.5,0),p+Vector2(0,4.5),p+Vector2(-4.5,0)])
				draw_colored_polygon(diamond,Color("#ffde91"))
				diamond.append(diamond[0]);draw_polyline(diamond,Color("#241a20"),1.1,true)
func gate_callout_point()->Vector2:
	var cue:=arena.gate_callout() if is_instance_valid(arena) else {}
	return Vector2(-1,-1) if cue.is_empty() else map_point(cue.cell)
func draw_gate_callout()->void:
	var at:=gate_callout_point()
	if at.x<0.0 or at.y<0.0:return
	draw_arc(at,7.0,0,TAU,20,Color(.03,.13,.22,.95),3.4,true)
	draw_arc(at,7.0,0,TAU,20,Color("#7af6ff"),1.8,true)
	draw_circle(at,2.7,Color("#d7ffff"))
func map_rect()->Rect2:
	return Rect2(Vector2(5,5),size-Vector2(10,10))
func map_point(cell:Vector2)->Vector2:
	var rect:=map_rect()
	return rect.position+(cell+Vector2(.5,.5))/Vector2(10,8)*rect.size
func update_view(view:Vector2,board_size:Vector2,offset:Vector2)->void:
	if board_size.x<=0 or board_size.y<=0:return
	viewport_region=Rect2((-offset/board_size).clamp(Vector2.ZERO,Vector2.ONE),(view/board_size).clamp(Vector2.ZERO,Vector2.ONE))
	queue_redraw()
func viewport_rect_on_map()->Rect2:
	var rect:=map_rect()
	return Rect2(rect.position+viewport_region.position*rect.size,viewport_region.size*rect.size)
func _draw()->void:
	if not is_instance_valid(arena) or map_rect().size.x<1 or map_rect().size.y<1:return
	var rect:=map_rect()
	draw_rect(Rect2(Vector2.ZERO,size),Color("#141220"))
	if is_instance_valid(arena.terrain) and arena.terrain.background:
		draw_texture_rect(arena.terrain.background,rect,false,Color(.64,.64,.72,1.0))
	for lane in range(arena.routes.size()):
		var path:PackedVector2Array=PackedVector2Array()
		for cell in arena.routes[lane]:path.append(map_point(cell))
		if path.size()>1:
			draw_polyline(path,Color("#111021"),3.5,true)
			draw_polyline(path,Color("#f4c780") if lane==0 else Color("#9edcff"),1.8,true)
	for cell in arena.blocked:
		draw_rect(Rect2(map_point(Vector2(cell))-Vector2.ONE*1.8,Vector2.ONE*3.6),Color("#ef9aaa"))
	var crop:=viewport_rect_on_map()
	draw_rect(crop,Color(.96,.86,.61,.1))
	var rows:=marker_rows()
	draw_shrine_alerts(rows)
	draw_live_markers(rows)
	draw_gate_callout()
	draw_rect(crop,Color("#fff4d0"),false,2.0)
	draw_rect(Rect2(Vector2(1,1),size-Vector2(2,2)),Color("#e2b878"),false,2.0)
func _gui_input(event:InputEvent)->void:
	if event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION:
		accept_event();return
	if (event is InputEventScreenTouch and event.pressed and not event.canceled) or (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT):
		var rect:=map_rect()
		if rect.has_point(event.position):focus_requested.emit(((event.position-rect.position)/rect.size).clamp(Vector2.ZERO,Vector2.ONE))
		accept_event()
	elif event is InputEventScreenTouch or event is InputEventScreenDrag or event is InputEventMouseButton:accept_event()

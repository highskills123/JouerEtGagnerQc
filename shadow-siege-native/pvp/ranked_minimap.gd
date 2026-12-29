class_name SiegeRankedMinimap
extends Control
## Native overview of the actual arena art and routes. Camera navigation
## only: never emits a battle action, places a tower, or reveals rival data.
signal focus_requested(focus:Vector2)
var arena:SiegeRankedArena
var viewport_region:=Rect2(Vector2.ZERO,Vector2.ONE)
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
		rows.append({"type":"boss" if str(enemy.kind) in SiegeBattle.BOSS_TYPES else "hostile","point":map_point(Vector2(float(enemy.x),float(enemy.y)))})
	var hero:Dictionary=current.get("hero",{})
	if not hero.is_empty():rows.append({"type":"hero","point":map_point(Vector2(float(hero.x),float(hero.y)))})
	return rows
func draw_live_markers()->void:
	for row in marker_rows():
		var p:Vector2=row.point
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
	draw_live_markers()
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

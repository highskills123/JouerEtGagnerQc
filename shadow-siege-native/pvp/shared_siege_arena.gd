class_name SiegeSharedArena
extends Control
## Native shared battlefield camera and touch surface. This control never
## simulates combat or spends resources; it consumes validated snapshots.
signal cell_pressed(cell:Vector2i)
signal camera_changed
signal snapshot_changed
const ZOOM_LEVELS:Array[float]=[1.0,1.7,2.35]
const DRAG_THRESHOLD:float=9.0
var geometry:Dictionary={}
var state:Dictionary={}
var extent:=Vector2i.ZERO
var shrine:=Vector2i.ZERO
var road:Dictionary={}
var terrain:SiegeSharedTerrain
var actors:SiegeSharedActors
var zoom_index:int=0
var focus:=Vector2.ZERO
var board_rect:=Rect2()
var tile:float=0.0
var pointer:int=-2
var dragged:bool=false
var accumulated:=Vector2.ZERO
var selected:=Vector2i(-1,-1)
var shrine_threat_count:int=0
var threat_lanes:Array[int]=[]
func _ready()->void:
	clip_contents=true;mouse_filter=Control.MOUSE_FILTER_STOP
	custom_minimum_size=Vector2(0,360)
	resized.connect(update_camera)
func setup(g:Dictionary)->bool:
	if not SiegeSharedWire.integer(g.get("team_size"),2,4) or not SiegeSharedWire.geometry(g,int(g.team_size)):return false
	geometry=g.duplicate(true);state={};refresh_shrine_threats();road.clear();selected=Vector2i(-1,-1);zoom_index=0;cancel_gesture()
	extent=Vector2i(int(g.extent[0]),int(g.extent[1]));shrine=Vector2i(int(g.shrine[0]),int(g.shrine[1]));focus=Vector2(shrine)
	for route in g.routes:
		for p in route:road[Vector2i(int(p[0]),int(p[1]))]=true
	if terrain==null:
		terrain=SiegeSharedTerrain.new();terrain.show_behind_parent=true;add_child(terrain)
	terrain.setup(g)
	if actors==null:
		actors=SiegeSharedActors.new();actors.show_behind_parent=true;add_child(actors)
	actors.setup(g)
	update_camera();return true
func apply_frame(s:Dictionary)->bool:
	if geometry.is_empty() or not SiegeSharedWire.frame(s,geometry):return false
	if not state.is_empty() and (int(s.tick)<int(state.tick) or s.team!=state.team or s.seat!=state.seat or s.team_size!=state.team_size):return false
	state=s.duplicate(true);refresh_shrine_threats()
	if is_instance_valid(actors):actors.set_frame(state)
	queue_redraw();snapshot_changed.emit();return true
## One bounded scan of the accepted real snapshot. The full HUD and
## optional minimap both consume this same route-distance projection.
func enemy_near_shrine(e:Dictionary)->bool:
	var lane:=int(e.get("lane",0));var routes:Array=geometry.get("routes",[])
	return lane>=0 and lane<routes.size() and float(e.get("progress",0))>=float(routes[lane].size()-1)-2.5
func refresh_shrine_threats()->void:
	shrine_threat_count=0;threat_lanes.clear();threat_lanes.resize(geometry.get("routes",[]).size());threat_lanes.fill(0)
	for e in state.get("enemies",[]):
		if not enemy_near_shrine(e):continue
		shrine_threat_count+=1;threat_lanes[int(e.lane)]+=1
func clamp_origin(origin:Vector2,board_size:Vector2)->Vector2:
	var result:=origin
	if board_size.x<=size.x:result.x=(size.x-board_size.x)*.5
	else:result.x=clampf(result.x,size.x-board_size.x,0.0)
	if board_size.y<=size.y:result.y=(size.y-board_size.y)*.5
	else:result.y=clampf(result.y,size.y-board_size.y,0.0)
	return result
func update_camera()->void:
	if extent.x<=0 or size.x<=0 or size.y<=0:return
	tile=minf(size.x/extent.x,size.y/extent.y)*ZOOM_LEVELS[zoom_index]
	var board_size:=Vector2(extent)*tile
	var origin:=clamp_origin(size*.5-(focus+Vector2(.5,.5))*tile,board_size)
	board_rect=Rect2(origin,board_size)
	focus=(size*.5-origin)/tile-Vector2(.5,.5)
	if is_instance_valid(terrain):terrain.set_view(board_rect,tile)
	if is_instance_valid(actors):actors.set_view(board_rect,tile,size)
	queue_redraw();camera_changed.emit()
func set_zoom(index:int,at:Vector2=Vector2(-1,-1))->void:
	if extent.x<=0:return
	zoom_index=clampi(index,0,ZOOM_LEVELS.size()-1)
	focus=Vector2(shrine) if zoom_index==0 else (at if at.x>=0 and at.y>=0 else focus)
	cancel_gesture();update_camera()
func focus_gate(lane:int)->bool:
	if geometry.is_empty() or lane<0 or lane>=geometry.routes.size():return false
	var p:Array=geometry.routes[lane][0];set_zoom(maxi(1,zoom_index),Vector2(float(p[0]),float(p[1])));return true
func focus_shrine()->void:set_zoom(maxi(1,zoom_index),Vector2(shrine))
func pan_by(delta:Vector2)->void:
	if zoom_index==0 or tile<=0:return
	focus-=delta/tile;update_camera()
func point(cell:Vector2)->Vector2:return board_rect.position+(cell+Vector2(.5,.5))*tile
func cell_at(screen:Vector2)->Vector2i:
	if tile<=0 or not Rect2(Vector2.ZERO,size).has_point(screen) or not board_rect.has_point(screen):return Vector2i(-1,-1)
	var c:=Vector2i(((screen-board_rect.position)/tile).floor())
	return c if Rect2i(Vector2i.ZERO,extent).has_point(c) else Vector2i(-1,-1)
func visible_cell(cell:Vector2i)->bool:return tile>0 and Rect2(Vector2.ZERO,size).has_point(point(Vector2(cell)))
func owner_at(cell:Vector2i)->int:
	for t in state.get("towers",[]):
		if Vector2i(int(t.cell[0]),int(t.cell[1]))==cell:return int(t.owner)
	return -1
func build_hint(cell:Vector2i)->bool:
	if state.is_empty() or int(state.seat)<0 or state.get("board_phase") not in ["build","wave"] or not Rect2i(Vector2i.ZERO,extent).has_point(cell) or road.has(cell) or owner_at(cell)>=0:return false
	var owner:=SiegeSharedBoard.sector_at(cell,shrine,int(state.team_size))
	return owner<0 or owner==int(state.seat)
func cancel_gesture()->void:pointer=-2;dragged=false;accumulated=Vector2.ZERO
func press(index:int)->void:
	if pointer!=-2:return
	pointer=index;dragged=false;accumulated=Vector2.ZERO
func drag(index:int,delta:Vector2)->void:
	if pointer!=index:return
	accumulated+=delta
	if not dragged and accumulated.length()>=DRAG_THRESHOLD:
		dragged=true;pan_by(accumulated)
	elif dragged:pan_by(delta)
func release(index:int,at:Vector2)->void:
	if pointer!=index:return
	var tap:=not dragged;cancel_gesture()
	if not tap:return
	var cell:=cell_at(at)
	if cell.x<0:return
	selected=cell;queue_redraw();cell_pressed.emit(cell)
func _gui_input(event:InputEvent)->void:
	if event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION:accept_event();return
	if event is InputEventScreenTouch:
		if event.canceled:
			if pointer==event.index:cancel_gesture()
		elif event.pressed:press(event.index)
		else:release(event.index,event.position)
		accept_event()
	elif event is InputEventScreenDrag:drag(event.index,event.relative);accept_event()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:press(-1)
		else:release(-1,event.position)
		accept_event()
	elif event is InputEventMouseMotion and pointer==-1:drag(-1,event.relative);accept_event()
func _draw()->void:
	if tile<=0 or selected.x<0:return
	var at:=point(Vector2(selected))
	var color:=Color("#f8d29a") if build_hint(selected) else Color("#eea2ac")
	draw_rect(Rect2(at-Vector2.ONE*tile*.48,Vector2.ONE*tile*.96),Color(color,.15))
	draw_rect(Rect2(at-Vector2.ONE*tile*.48,Vector2.ONE*tile*.96),color,false,maxf(2.0,tile*.05))

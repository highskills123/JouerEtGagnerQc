class_name SiegeSharedArena
extends Control
## Native shared battlefield camera and touch surface. This control never
## simulates combat or spends resources; it consumes validated snapshots.
signal cell_pressed(cell:Vector2i)
signal camera_changed
signal snapshot_changed
signal combat_sound_requested(kind:String)
const ZOOM_LEVELS:Array[float]=[1.0,1.7,2.35]
const DRAG_THRESHOLD:float=9.0
const PINCH_IN:float=1.26
const PINCH_OUT:float=.79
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
var auto_zoom_on_drag:bool=false
var gesture_origin:Vector2=Vector2.ZERO
var dragged:bool=false
var accumulated:=Vector2.ZERO
var selected:=Vector2i(-1,-1)
var touch_points:Dictionary={}
var pinching:bool=false
var pinch_span:float=0.0
var pinch_center:=Vector2.ZERO
var shrine_threat_count:int=0
var threat_lanes:Array[int]=[]
var boss_lanes:Array[int]=[]
var active_boss_count:int=0
var raid_queued_lanes:Array[int]=[]
var raid_live_lanes:Array[int]=[]
var raid_next_wave:int=0
var raid_markers_reported:String=""
var formation_index:Dictionary={}
var formation_counts:Array[int]=[]
var formation_tick:int=-1
var formation_revision:int=0
var selected_range_view:Dictionary={}
var selected_range_key:String=""
var selected_range_updates:int=0
var selected_range_drawn:String=""
# Route-side placement hints are visual only and follow the exact team
# sector/occupancy rules. No new command and no fabricated legal cells.
var route_side_cells:Array[Vector2i]=[]
var placement_guide_enabled:bool=false
var placement_guide_drawn:String=""
var placement_guide_cache_key:Array=[]
var placement_guide_cache:Array[Dictionary]=[]
var placement_guide_rebuilds:int=0
func _ready()->void:
	clip_contents=true;mouse_filter=Control.MOUSE_FILTER_STOP
	custom_minimum_size=Vector2(0,360)
	resized.connect(update_camera)
func setup(g:Dictionary)->bool:
	if not SiegeSharedWire.integer(g.get("team_size"),2,4) or not SiegeSharedWire.geometry(g,int(g.team_size)):return false
	geometry=g.duplicate(true);state={};selected_range_view.clear();selected_range_key="";selected_range_updates=0;selected_range_drawn="";raid_markers_reported="";refresh_shrine_threats();formation_index.clear();formation_counts.clear();formation_tick=-1;formation_revision=0;road.clear();selected=Vector2i(-1,-1);zoom_index=0;cancel_gesture()
	extent=Vector2i(int(g.extent[0]),int(g.extent[1]));shrine=Vector2i(int(g.shrine[0]),int(g.shrine[1]));focus=Vector2(shrine)
	for route in g.routes:
		for p in route:road[Vector2i(int(p[0]),int(p[1]))]=true
	route_side_cells.clear();placement_guide_enabled=false;placement_guide_drawn="";placement_guide_cache_key.clear();placement_guide_cache.clear();placement_guide_rebuilds=0
	var near:Dictionary={}
	for cell in road:
		for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var p:Vector2i=cell+offset
			if Rect2i(Vector2i.ZERO,extent).has_point(p) and not road.has(p):near[p]=true
	for p in near:route_side_cells.append(p)
	route_side_cells.sort()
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
	var sounds:Array[String]=[]
	if not combat_sound_requested.get_connections().is_empty():sounds=SiegeSharedCombatSound.events(state,s)
	state=s.duplicate(true);refresh_shrine_threats();refresh_formation_index()
	for kind in sounds:combat_sound_requested.emit(kind)
	if is_instance_valid(actors):actors.set_frame(state)
	queue_redraw();snapshot_changed.emit();return true
## One bounded scan of the accepted real snapshot. The full HUD and
## optional minimap both consume this same route-distance projection.
func enemy_near_shrine(e:Dictionary)->bool:
	var lane:=int(e.get("lane",0));var routes:Array=geometry.get("routes",[])
	return lane>=0 and lane<routes.size() and float(e.get("progress",0))>=float(routes[lane].size()-1)-2.5
func refresh_shrine_threats()->void:
	shrine_threat_count=0;threat_lanes.clear();threat_lanes.resize(geometry.get("routes",[]).size());threat_lanes.fill(0)
	active_boss_count=0;boss_lanes.clear();boss_lanes.resize(threat_lanes.size());boss_lanes.fill(0)
	raid_queued_lanes.resize(threat_lanes.size());raid_queued_lanes.fill(0)
	raid_live_lanes.resize(threat_lanes.size());raid_live_lanes.fill(0);raid_next_wave=0
	var wars:Dictionary=state.get("tower_wars",{})
	if not wars.is_empty() and state.get("phase")=="build" and not state.get("finished",false):
		raid_next_wave=int(wars.next_wave)
		for lane in range(mini(raid_queued_lanes.size(),wars.incoming.size())):
			raid_queued_lanes[lane]=int(wars.incoming[lane])
	for e in state.get("enemies",[]):
		var lane:=int(e.get("lane",-1))
		if lane<0 or lane>=boss_lanes.size():continue
		if not wars.is_empty() and bool(e.get("sent",false)) and float(e.get("hp",0))>0:
			raid_live_lanes[lane]+=1
		if e.get("kind")=="sovereign" and float(e.get("hp",0))>0:
			boss_lanes[lane]+=1;active_boss_count+=1
		if not enemy_near_shrine(e):continue
		shrine_threat_count+=1;threat_lanes[lane]+=1
func boss_gate_caption()->String:
	var gates:Array[String]=[]
	for i in range(boss_lanes.size()):
		if boss_lanes[i]>0:gates.append("G%d%s"%[i+1,("×%d"%boss_lanes[i]) if boss_lanes[i]>1 else ""])
	return "BOSS • "+"/".join(gates) if not gates.is_empty() else ""
func raid_gate_caption()->String:
	var queued:Array[String]=[];var live:Array[String]=[]
	for lane in range(raid_queued_lanes.size()):
		if raid_queued_lanes[lane]>0:queued.append("G%d+%d"%[lane+1,raid_queued_lanes[lane]])
		if raid_live_lanes[lane]>0:live.append("G%d×%d"%[lane+1,raid_live_lanes[lane]])
	if not live.is_empty():return "RAID LIVE • "+"/".join(live)
	if not queued.is_empty():return "RAID W%d • "%raid_next_wave+"/".join(queued)
	return ""
func clamp_origin(origin:Vector2,board_size:Vector2)->Vector2:
	var result:=origin
	if board_size.x<=size.x:result.x=(size.x-board_size.x)*.5
	else:result.x=clampf(result.x,size.x-board_size.x,0.0)
	if board_size.y<=size.y:result.y=(size.y-board_size.y)*.5
	else:result.y=clampf(result.y,size.y-board_size.y,0.0)
	return result
## Preserve the same actual touch tile density as the 21-cell field
## while Grand overview still reveals all 729 cells at once.
func zoom_scale(index:int)->float:
	var level:=ZOOM_LEVELS[clampi(index,0,ZOOM_LEVELS.size()-1)]
	return level*float(extent.x)/21.0 if index>0 and extent==SiegeGrandSharedBoard.GRAND_EXTENT else level
func update_camera()->void:
	if extent.x<=0 or size.x<=0 or size.y<=0:return
	tile=minf(size.x/extent.x,size.y/extent.y)*zoom_scale(zoom_index)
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
func focus_sector(seat:int)->bool:
	if geometry.is_empty() or seat<0 or seat>=geometry.routes.size():return false
	var route:Array=geometry.routes[seat]
	if route.size()<2:return false
	var midpoint:Array=route[clampi(roundi(float(route.size()-1)*.55),0,route.size()-1)]
	set_zoom(maxi(1,zoom_index),Vector2(float(midpoint[0]),float(midpoint[1])));return true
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
func refresh_formation_index()->void:
	var next_index:Dictionary={}
	formation_counts.resize(int(state.team_size));formation_counts.fill(0);formation_tick=int(state.tick)
	for t in state.towers:
		var owner:=int(t.owner);next_index[Vector2i(int(t.cell[0]),int(t.cell[1]))]=owner;formation_counts[owner]+=1
	# Enemy movement, gold, and same-cell tier updates don't change which
	# route-side pads are available. Same-tick placements/sales still do.
	if next_index!=formation_index:formation_revision+=1;formation_index=next_index
func has_formation_index()->bool:
	return state.get("protocol")==SiegeSharedProjection.PROTOCOL and int(state.get("tick",-2))==formation_tick
func formation_count(seat:int)->int:
	if has_formation_index() and seat>=0 and seat<formation_counts.size():return formation_counts[seat]
	var total:=0
	for t in state.get("towers",[]):
		if int(t.owner)==seat:total+=1
	return total
func owner_at(cell:Vector2i)->int:
	if has_formation_index():return int(formation_index.get(cell,-1))
	for t in state.get("towers",[]):
		if Vector2i(int(t.cell[0]),int(t.cell[1]))==cell:return int(t.owner)
	return -1
func build_hint(cell:Vector2i)->bool:
	if state.is_empty() or int(state.seat)<0 or state.get("board_phase") not in ["build","wave"] or not Rect2i(Vector2i.ZERO,extent).has_point(cell) or road.has(cell) or owner_at(cell)>=0:return false
	if formation_count(int(state.seat))>=SiegeSharedBoard.PLAYER_TOWER_CAP:return false
	var owner:=SiegeSharedBoard.sector_at(cell,shrine,int(state.team_size))
	return owner<0 or owner==int(state.seat)
func cancel_gesture()->void:
	pointer=-2;dragged=false;accumulated=Vector2.ZERO;gesture_origin=Vector2.ZERO
	touch_points.clear();pinching=false;pinch_span=0.0;pinch_center=Vector2.ZERO
func touch_press(index:int,at:Vector2)->void:
	if touch_points.has(index):return
	touch_points[index]=at
	if touch_points.size()==1 and not pinching:press(index,at);return
	if touch_points.size()==2 and not pinching:
		pinching=true;pointer=-2;dragged=true
		var values:=touch_points.values();var p:Vector2=values[0];var q:Vector2=values[1]
		pinch_center=(p+q)*.5;pinch_span=maxf(20.0,p.distance_to(q))
func zoom_about(index:int,old_center:Vector2,new_center:Vector2)->void:
	if tile<=0:return
	var world:Vector2=(old_center-board_rect.position)/tile
	zoom_index=clampi(index,0,ZOOM_LEVELS.size()-1)
	var unit:=minf(size.x/extent.x,size.y/extent.y)*zoom_scale(zoom_index)
	var origin:=clamp_origin(new_center-world*unit,Vector2(extent)*unit)
	focus=(size*.5-origin)/unit-Vector2(.5,.5)
	update_camera()
func touch_drag(index:int,at:Vector2,delta:Vector2)->void:
	if not touch_points.has(index):return
	touch_points[index]=at
	if not pinching:drag(index,delta);return
	if touch_points.size()!=2:return
	var values:=touch_points.values();var p:Vector2=values[0];var q:Vector2=values[1]
	var span:=maxf(20.0,p.distance_to(q));var center:Vector2=(p+q)*.5
	var next:=zoom_index
	if span>=pinch_span*PINCH_IN:next=mini(zoom_index+1,ZOOM_LEVELS.size()-1)
	elif span<=pinch_span*PINCH_OUT:next=maxi(zoom_index-1,0)
	if next!=zoom_index:
		zoom_about(next,pinch_center,center);pinch_span=span
	elif zoom_index>0:pan_by(center-pinch_center)
	pinch_center=center
func touch_release(index:int,at:Vector2)->void:
	if not touch_points.has(index):return
	touch_points.erase(index)
	if pinching:
		# Swallow every release until the whole pinch gesture has ended.
		# Neither the second finger nor the remaining finger can purchase.
		if touch_points.is_empty():cancel_gesture()
		return
	release(index,at)
func press(index:int,at:Vector2=Vector2.ZERO)->void:
	if pointer!=-2:return
	pointer=index;dragged=false;accumulated=Vector2.ZERO;gesture_origin=at
func drag(index:int,delta:Vector2)->void:
	if pointer!=index:return
	accumulated+=delta
	if not dragged and accumulated.length()>=DRAG_THRESHOLD:
		dragged=true
		# A deliberate one-finger drag in overview feels like a fixed map if
		# the whole board fits. Vanguard can opt into zooming about the touched
		# world point, then pan continuously without ever turning drag into tap.
		if auto_zoom_on_drag and zoom_index==0 and board_rect.has_point(gesture_origin):
			zoom_about(1,gesture_origin,gesture_origin+accumulated)
		else:pan_by(accumulated)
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
			if touch_points.has(event.index) or pointer==event.index:cancel_gesture()
		elif event.pressed:touch_press(event.index,event.position)
		else:touch_release(event.index,event.position)
		accept_event()
	elif event is InputEventScreenDrag:touch_drag(event.index,event.position,event.relative);accept_event()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:press(-1,event.position)
		else:release(-1,event.position)
		accept_event()
	elif event is InputEventMouseMotion and pointer==-1:drag(-1,event.relative);accept_event()
func queued_raid_markers()->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if tile<=0:return result
	for lane in range(raid_queued_lanes.size()):
		var count:=raid_queued_lanes[lane]
		if count<=0:continue
		var route:Array=geometry.routes[lane]
		if route.size()<2:continue
		var origin:=Vector2(float(route[0][0]),float(route[0][1]))
		var follow:=Vector2(float(route[1][0]),float(route[1][1]))
		# Badge stays just inside the genuine gate and follows camera/zoom.
		var position:=point(origin.lerp(follow,.65))
		if not Rect2(Vector2.ZERO,size).has_point(position):continue
		result.append({"lane":lane,"count":count,"point":position})
	return result
func draw_queued_raid_gates()->void:
	var shown:=queued_raid_markers()
	var keys:Array[String]=[]
	for marker in shown:
		var center:Vector2=marker.point;var count:int=marker.count
		var radius:=clampf(tile*.33,9.0,19.0)
		var gold:=Color("#ffcb83")
		draw_circle(center,radius+2,Color("#422236"))
		draw_arc(center,radius+1,0,TAU,24,gold,2.0,true)
		var value:="+"+str(count);var font:=ThemeDB.fallback_font;var pts:=clampi(roundi(radius*1.05),11,19)
		var width:=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x
		draw_string(font,center+Vector2(-width*.5,pts*.34),value,HORIZONTAL_ALIGNMENT_LEFT,-1,pts,gold)
		keys.append("%d:%d"%[marker.lane,count])
	var key:="|".join(keys)
	if OS.is_debug_build() and OS.has_feature("android") and key!=raid_markers_reported:
		raid_markers_reported=key
		for marker in shown:print("SS_NATIVE_SHARED_RAID_GATE_DRAW ",int(marker.lane)," ",int(marker.count))
# Called only by the real shared-match lobby with an accepted server
# tower row. No wire additions, no input/action, no simulation mutation.
func set_selected_range(row:Dictionary)->void:
	if row.is_empty() or not row.has("range") or not row.has("cell") or not row.has("id"):
		if not selected_range_view.is_empty():selected_range_view.clear();selected_range_key="";selected_range_drawn="";queue_redraw()
		return
	var at:=Vector2i(int(row.cell[0]),int(row.cell[1]));var reach:=float(row.range)
	if at!=selected or reach<=0.0 or not is_finite(reach) or reach>12.0 or geometry.is_empty():
		if not selected_range_view.is_empty():selected_range_view.clear();selected_range_key="";selected_range_drawn="";queue_redraw()
		return
	var k:="%d:%d:%d:%d:%d:%.5f"%[int(row.id),int(row.owner),at.x,at.y,int(row.level),reach]
	if k==selected_range_key:return
	selected_range_key=k;selected_range_updates+=1
	selected_range_view=SiegeSharedRangeCoverage.project(geometry.routes,at,reach)
	selected_range_view.merge({"id":int(row.id),"owner":int(row.owner),"cell":at,"level":int(row.level),"range":reach})
	queue_redraw()
func current_selected_range()->Dictionary:
	if selected_range_view.is_empty() or selected_range_view.cell!=selected:return {}
	return selected_range_view
func draw_selected_shared_range()->void:
	var v:=current_selected_range()
	if v.is_empty() or tile<=0:return
	var center:=point(Vector2(v.cell));var radius:=float(v.range)*tile
	var owner:=clampi(int(v.owner),0,SiegeSharedTerrain.COLORS.size()-1);var tint:=SiegeSharedTerrain.COLORS[owner]
	draw_circle(center,radius,Color(tint,.035))
	draw_arc(center,radius,0,TAU,64,Color(.03,.04,.09,.80),maxf(3.0,tile*.12),true)
	draw_arc(center,radius,0,TAU,64,Color(tint,.9),maxf(1.8,tile*.06),true)
	for lane in range(v.by_lane.size()):
		for cell in v.by_lane[lane]:
			var at:=point(Vector2(cell));draw_circle(at,maxf(2.0,tile*.115),Color("#181324"),true,-1,true)
			draw_circle(at,maxf(1.5,tile*.072),SiegeSharedTerrain.COLORS[lane],true,-1,true)
	if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree() and visible_cell(v.cell) and selected_range_key!=selected_range_drawn:
		selected_range_drawn=selected_range_key
		print("SS_NATIVE_SHARED_RANGE_DRAW ",v.id," ",v.owner," ",v.cell.x," ",v.cell.y," ",v.level," ",roundi(float(v.range)*1000)," ",v.unique_cells)
func set_placement_guide(enabled:bool)->void:
	if placement_guide_enabled==enabled:return
	placement_guide_enabled=enabled;placement_guide_drawn="";queue_redraw()
func placement_guide_cells()->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if not placement_guide_enabled or zoom_index<=0 or state.get("board_phase")!="build" or state.get("phase")!="build" or state.get("finished",false):return result
	if not current_selected_range().is_empty():return result
	var key:Array=[formation_revision,int(state.seat),zoom_index,board_rect,size]
	if key==placement_guide_cache_key:return placement_guide_cache
	for p in route_side_cells:
		if not visible_cell(p) or not build_hint(p):continue
		var owner:=SiegeSharedBoard.sector_at(p,shrine,int(state.team_size))
		result.append({"cell":p,"shared":owner<0})
	placement_guide_cache_key=key;placement_guide_cache=result;placement_guide_rebuilds+=1
	return result
func draw_placement_guide()->void:
	var cells:=placement_guide_cells()
	if cells.is_empty():placement_guide_drawn="";return
	var local_color:=SiegeSharedTerrain.COLORS[int(state.seat)]
	var shared_color:=Color("#f0d8a4")
	var span:=tile*.24
	var weight:=maxf(1.3,tile*.035)
	var own:=0;var common:=0
	for item in cells:
		var at:=point(Vector2(item.cell))
		var ink:=Color(shared_color if item.shared else local_color,.67)
		# A tiny open corner bracket, never a filled tile covering the art.
		var low:=at-Vector2.ONE*span;var high:=at+Vector2.ONE*span
		draw_polyline(PackedVector2Array([low+Vector2(0,span*.62),low,low+Vector2(span*.62,0)]),ink,weight,true)
		draw_polyline(PackedVector2Array([high-Vector2(0,span*.62),high,high-Vector2(span*.62,0)]),ink,weight,true)
		if item.shared:common+=1
		else:own+=1
	var key:="%d:%d:%d:%d"%[int(state.seat),zoom_index,own,common]
	if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree() and placement_guide_drawn!=key:
		placement_guide_drawn=key
		print("SS_NATIVE_SHARED_PLACEMENT_GUIDE ",int(state.seat)," ",zoom_index," ",own," ",common)
func _draw()->void:
	draw_placement_guide()
	draw_selected_shared_range()
	draw_queued_raid_gates()
	if tile<=0 or selected.x<0:return
	var at:=point(Vector2(selected))
	var color:=Color("#f8d29a") if build_hint(selected) else Color("#eea2ac")
	draw_rect(Rect2(at-Vector2.ONE*tile*.48,Vector2.ONE*tile*.96),Color(color,.15))
	draw_rect(Rect2(at-Vector2.ONE*tile*.48,Vector2.ONE*tile*.96),color,false,maxf(2.0,tile*.05))

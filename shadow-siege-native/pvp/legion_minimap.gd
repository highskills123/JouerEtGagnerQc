class_name SiegeLegionMinimap
extends Control
## Compact, permanently visible navigation map for the actual two-camp
## field. Geometry and living combat markers come from existing public
## projections; no private economy, queued sends or draft data is used.
signal focus_requested(world:Vector2)
var arena:SiegeLegionArena
var routes_cache:Array[PackedVector2Array]=[]
var touch_index:int=-1
var mouse_held:bool=false
var last_drawn:String=""
var last_threat_drawn:String=""
var last_viewport_drawn:String=""
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_STOP;clip_contents=true
	custom_minimum_size=Vector2(206,118)
	tooltip_text="Tap or drag to move the camera. Blue: your camp. Red: rivals. Gold: your build square. White: your camera. Amber dots: enemies; pink diamonds: arrived paid raids. King ring: approaching/attacking enemies."
func setup(board:SiegeLegionArena)->void:
	arena=board
	resized.connect(rebuild_geometry)
	arena.camera_changed.connect(refresh)
	rebuild_geometry()
func refresh()->void:
	if is_visible_in_tree():queue_redraw()
func map_rect()->Rect2:
	if not is_instance_valid(arena) or arena.extent.x<=0:return Rect2()
	var available:=(size-Vector2(12,26)).max(Vector2.ZERO)
	var unit:=minf(available.x/arena.extent.x,available.y/arena.extent.y)
	var fit:=Vector2(arena.extent)*unit
	return Rect2(Vector2((size.x-fit.x)*.5,20+(available.y-fit.y)*.5),fit)
func map_point(cell:Vector2)->Vector2:
	var r:=map_rect()
	return r.position+(cell+Vector2(.5,.5))/Vector2(arena.extent)*r.size
func world_at(local:Vector2,clamp_edge:bool=false)->Vector2:
	var rect:=map_rect()
	if rect.size.x<=0 or (not clamp_edge and not rect.has_point(local)):return Vector2(-1,-1)
	var n:=((local-rect.position)/rect.size).clamp(Vector2.ZERO,Vector2.ONE)
	return (n*Vector2(arena.extent)-Vector2(.5,.5)).clamp(Vector2.ZERO,Vector2(arena.extent-Vector2i.ONE))
func focus_from_map(local:Vector2,clamp_edge:bool=false)->bool:
	if not is_instance_valid(arena):return false
	var world:=world_at(local,clamp_edge)
	if world.x<0:return false
	focus_requested.emit(world)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_LEGION_MINIMAP_FOCUS ",snappedf(world.x,.1)," ",snappedf(world.y,.1))
	return true
func rebuild_geometry()->void:
	routes_cache.clear()
	if not is_instance_valid(arena):return
	for side in range(2):
		for route in arena.camp_geometry.routes:
			var line:=PackedVector2Array()
			for p in route:line.append(map_point(arena.overview_cell(side,Vector2(float(p[0]),float(p[1])))))
			routes_cache.append(line)
	refresh()
func view_rect()->Rect2:
	if not is_instance_valid(arena) or arena.board_rect.size.x<=0 or arena.board_rect.size.y<=0:return Rect2()
	var shown:=arena.board_rect.intersection(Rect2(Vector2.ZERO,arena.size))
	var r:=map_rect()
	return Rect2(r.position+(shown.position-arena.board_rect.position)/arena.board_rect.size*r.size,shown.size/arena.board_rect.size*r.size)
func seat_rect(side:int,lane:int)->Rect2:
	var square:=SiegeLegionGeometry.sector(lane);var p:=square.position
	if side==1:p.x=arena.extent.x-square.end.x
	var r:=map_rect();var unit:=r.size/Vector2(arena.extent)
	return Rect2(r.position+Vector2(p)*unit,Vector2(square.size)*unit)
func marker_rows()->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	if not is_instance_valid(arena) or arena.legion_frame.is_empty():return rows
	for side in range(2):
		var camp:Dictionary=arena.legion_frame.camps[side]
		for actor in camp.fighters:
			if float(actor.hp)<=0:continue
			rows.append({"kind":"fighter","side":side,"id":int(actor.id),"point":map_point(arena.overview_cell(side,Vector2(actor.at[0],actor.at[1])))})
		for actor in camp.enemies:
			if float(actor.hp)<=0:continue
			rows.append({"kind":"enemy","side":side,"id":int(actor.id),"sent":bool(actor.get("sent",false)),"point":map_point(arena.overview_cell(side,Vector2(actor.at[0],actor.at[1])))})
		var throne:=Vector2(arena.camp_geometry.shrine[0],arena.camp_geometry.shrine[1])
		var threat:Dictionary=arena.king_threats[side] if arena.king_threats.size()==2 else {}
		rows.append({"kind":"king","side":side,"hp":int(camp.lives),"approaching":int(threat.get("approaching",0)),"attackers":int(threat.get("attackers",0)),"point":map_point(arena.overview_cell(side,throne))})
	return rows
func team_color(side:int)->Color:
	return Color("#81d8ff") if side==int(arena.legion_frame.team) else Color("#ff9885")
func _draw()->void:
	if not is_instance_valid(arena) or arena.legion_frame.is_empty():return
	var rect:=map_rect()
	if rect.size.x<=0:return
	var font:=ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ONE,size-Vector2.ONE*2),Color("#121a29"))
	draw_rect(Rect2(Vector2.ONE,size-Vector2.ONE*2),Color("#7586a1"),false,1)
	draw_string(font,Vector2(8,15),"MINI-MAP",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#ffe7b0"))
	var tip:="TAP / DRAG";var tw:=font.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
	draw_string(font,Vector2(size.x-tw-7,15),tip,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#9eb4cf"))
	draw_rect(rect,Color("#080d17"))
	var viewer:=int(arena.legion_frame.team);var own:=int(arena.legion_frame.seat)
	var camp_width:=int(arena.camp_geometry.extent[0])
	var unit:=rect.size/Vector2(arena.extent)
	for side in range(2):
		var ink:=team_color(side)
		var start:=0 if side==0 else arena.extent.x-camp_width
		draw_rect(Rect2(rect.position+Vector2(start,0)*unit,Vector2(camp_width,arena.extent.y)*unit),Color(ink,.13))
		for seat in range(int(arena.camp_geometry.team_size)):
			var square:=seat_rect(side,seat)
			var local:=side==viewer and seat==own
			draw_rect(square,Color(ink,.10))
			draw_rect(square,Color("#ffe0a0") if local else Color(ink,.67),false,1.5 if local else .8)
	for index in range(routes_cache.size()):
		var line:=routes_cache[index]
		if line.size()<2:continue
		var side:=index/int(arena.camp_geometry.team_size)
		draw_polyline(line,Color("#121621"),2.8,true)
		draw_polyline(line,Color(team_color(side),.85),1.15,true)
		draw_circle(line[0],1.8,team_color(side))
	var crop:=view_rect()
	draw_rect(crop,Color(1,.88,.45,.08))
	var fighters:=0;var enemies:=0;var kings:=0;var arrived_raids:=0
	var alert_counts:Array[int]=[0,0,0,0]
	for row in marker_rows():
		var p:Vector2=row.point
		match row.kind:
			"fighter":
				fighters+=1;draw_circle(p,1.65,Color("#d2ffd4") if int(row.side)==viewer else Color("#f8c2cd"))
			"enemy":
				enemies+=1
				if row.sent:
					arrived_raids+=1
					var d:=2.7
					draw_colored_polygon(PackedVector2Array([p+Vector2(0,-d),p+Vector2(d,0),p+Vector2(0,d),p+Vector2(-d,0)]),Color("#ff8dd2"))
				else:draw_circle(p,1.7,Color("#ffba60"))
			"king":
				kings+=1
				var attack:=int(row.attackers);var near:=int(row.approaching)
				if row.hp>0 and (attack>0 or near>0):
					alert_counts[int(row.side)*2]=near;alert_counts[int(row.side)*2+1]=attack
					var ink:=Color("#ff726d") if attack>0 else Color("#ffc874")
					var pulse:=.68+.22*sin(float(arena.legion_frame.tick)*.22)
					draw_circle(p,6.2,Color(ink,.24))
					draw_arc(p,6.2,0,TAU,20,Color(ink,pulse),1.6,true)
					var caption:=str(attack if attack>0 else near)
					var txt_w:=font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
					var at:=p+Vector2(8,-3)
					if at.x+txt_w>rect.end.x:at.x=p.x-8-txt_w
					draw_rect(Rect2(at-Vector2(2,10),Vector2(txt_w+4,12)),Color("#161b29"))
					draw_string(font,at,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,10,ink.lightened(.2))
				draw_circle(p,3.5,Color("#121621"));draw_circle(p,2.6,team_color(row.side) if row.hp>0 else Color("#686c79"))
	draw_rect(rect,Color("#8093ae"),false,1)
	# White camera frame is intentionally distinct from the fixed gold
	# owned-sector outline, even when both nearly coincide.
	draw_rect(crop,Color("#f8f7ef"),false,2.0)
	if OS.is_debug_build() and OS.has_feature("android"):
		var key:=str([arena.legion_frame.phase,fighters,enemies,kings])
		if key!=last_drawn:
			last_drawn=key
			print("SS_NATIVE_LEGION_MINIMAP_DRAW ",int(arena.camp_geometry.team_size)*2," ",kings," ",fighters," ",enemies," ",arena.legion_frame.phase)
		var tl:=get_screen_transform()*crop.position
		var br:=get_screen_transform()*crop.end
		var crop_key:=str([arena.zoom_index,snappedf(arena.focus.x,.01),snappedf(arena.focus.y,.01),roundi(tl.x),roundi(tl.y),roundi(br.x),roundi(br.y)])
		if crop_key!=last_viewport_drawn:
			last_viewport_drawn=crop_key
			# Exact screen rectangle of the line just drawn in this frame.
			# Installed evidence must also find its white edges in screenshot.
			print("SS_NATIVE_LEGION_MINIMAP_VIEWPORT ",arena.zoom_index," ",snappedf(arena.focus.x,.01)," ",snappedf(arena.focus.y,.01)," ",roundi(tl.x)," ",roundi(tl.y)," ",roundi(br.x)," ",roundi(br.y))
		var threat_key:=str([arrived_raids,alert_counts])
		if threat_key!=last_threat_drawn:
			last_threat_drawn=threat_key
			print("SS_NATIVE_LEGION_MINIMAP_ALERTS ",arrived_raids," ",alert_counts[0]," ",alert_counts[1]," ",alert_counts[2]," ",alert_counts[3])
func _gui_input(event:InputEvent)->void:
	if event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION:accept_event();return
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled and touch_index<0:
			if focus_from_map(event.position):touch_index=event.index
		elif touch_index==event.index:touch_index=-1
		accept_event()
	elif event is InputEventScreenDrag:
		if event.index==touch_index:focus_from_map(event.position,true)
		accept_event()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:mouse_held=focus_from_map(event.position)
		else:mouse_held=false
		accept_event()
	elif event is InputEventMouseMotion and mouse_held:
		focus_from_map(event.position,true);accept_event()

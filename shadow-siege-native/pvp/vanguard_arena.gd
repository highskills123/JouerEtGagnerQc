class_name SiegeVanguardArena
extends SiegeSharedArena
## Native display of one actual side of the distinct match. Recruitment
## uses one's own real route slots, not arbitrary shared tower cells.
var formation_preview:Dictionary={}
var formation_preview_key:String=""
var formation_preview_reported:String=""
func setup_vanguard(g:Dictionary)->bool:
	auto_zoom_on_drag=true
	if not SiegeVanguardWire.geometry(g):return false
	var n:=int(g.team_size)
	if g.routes.size()!=n or g.formation_slots.size()!=n:return false
	geometry=g.duplicate(true);state.clear();road.clear();raid_markers_reported="";formation_preview.clear();formation_preview_key="";formation_preview_reported="";refresh_shrine_threats()
	extent=Vector2i(int(g.extent[0]),int(g.extent[1]));shrine=Vector2i(int(g.shrine[0]),int(g.shrine[1]))
	focus=Vector2(extent-Vector2i.ONE)*.5;selected=Vector2i(-1,-1);zoom_index=0;cancel_gesture()
	for route in geometry.routes:
		for p in route:road[Vector2i(int(p[0]),int(p[1]))]=true
	if terrain==null:
		terrain=SiegeVanguardTerrain.new();terrain.show_behind_parent=true;add_child(terrain)
	(terrain as SiegeVanguardTerrain).setup_vanguard(geometry)
	if actors==null:
		actors=SiegeVanguardActors.new();actors.show_behind_parent=true;add_child(actors)
	actors.setup(geometry);update_camera();return true
func apply_vanguard(frame:Dictionary)->bool:
	if geometry.is_empty() or frame.get("protocol")!=SiegeVanguardProjection.PROTOCOL or frame.get("arena_variant","classic")!=geometry.get("arena_variant","classic") or int(frame.get("team_size",0))!=int(geometry.team_size) or int(frame.get("seat",-1)) not in range(int(geometry.team_size)):return false
	if not state.is_empty() and (int(frame.tick)<int(state.tick) or int(frame.seat)!=int(state.seat) or int(frame.team)!=int(state.team)):return false
	if not frame.get("fighters") is Array or frame.fighters.size()>int(geometry.team_size)*SiegeVanguardBoard.ROSTER_CAP:return false
	var sounds:Array[String]=[]
	if not combat_sound_requested.get_connections().is_empty():sounds=SiegeVanguardCombatSound.events(state,frame)
	state=frame.duplicate(true);refresh_shrine_threats();actors.set_frame(state)
	for kind in sounds:combat_sound_requested.emit(kind)
	queue_redraw();snapshot_changed.emit();return true
func own_slot(cell:Vector2i)->int:
	if geometry.is_empty() or state.is_empty():return -1
	var seat:=int(state.seat)
	for index in geometry.formation_slots[seat]:
		var p:Array=geometry.routes[seat][int(index)]
		if cell==Vector2i(int(p[0]),int(p[1])):return int(index)
	return -1
func fighter_at_slot(slot:int)->Dictionary:
	if slot<0 or state.is_empty():return {}
	for f in state.fighters:
		if int(f.owner)==int(state.seat) and int(f.home)==slot:return f
	return {}
func build_hint(cell:Vector2i)->bool:
	var slot:=own_slot(cell)
	return slot>=0 and state.get("phase")=="build" and state.get("board_phase")=="build" and fighter_at_slot(slot).is_empty() and int(state.vanguard.owned)<int(state.vanguard.capacity) and not state.members[int(state.seat)].ready
func threat_caption()->String:
	var parts:Array[String]=[]
	if shrine_threat_count>0:parts.append("SHRINE THREAT ×%d"%shrine_threat_count)
	var boss:=boss_gate_caption();var raid:=raid_gate_caption()
	if not boss.is_empty():parts.append(boss)
	if not raid.is_empty():parts.append(raid)
	return "GATES CLEAR" if parts.is_empty() else " • ".join(parts)
func route_position(route:Array,progress:float)->Vector2:
	var index:=clampi(floori(progress),0,route.size()-2);var a:Array=route[index];var b:Array=route[index+1]
	return Vector2(float(a[0]),float(a[1])).lerp(Vector2(float(b[0]),float(b[1])),clampf(progress-index,0,1))
## Initial contact envelope is route distance (the combat model's actual
## range), not a misleading circle. Warriors can later move autonomously.
func set_formation_preview(role:String,slot:int)->void:
	if state.is_empty() or state.get("phase")!="build" or state.get("board_phase")!="build" or slot<0 or not state.get("vanguard",{}).get("roles",{}).has(role):
		if not formation_preview.is_empty():formation_preview.clear();formation_preview_key="";formation_preview_reported="";queue_redraw()
		return
	var seat:=int(state.seat);var route:Array=geometry.routes[seat]
	if not geometry.formation_slots[seat].any(func(value):return int(value)==slot):return
	var fighter:=fighter_at_slot(slot);var kind:=str(fighter.get("kind",role));var attack_range:float=float(fighter.get("range",SiegeVanguardBoard.role_spec(kind).range))
	var key:="%d:%s:%d:%.3f"%[seat,kind,slot,attack_range]
	if formation_preview_key==key:return
	formation_preview_key=key;formation_preview_reported=""
	var low:=maxf(0.0,float(slot)-attack_range);var high:=minf(float(route.size()-1),float(slot)+attack_range)
	var points:=PackedVector2Array([route_position(route,low)])
	for step in range(ceili(low),floori(high)+1):
		if float(step)>low and float(step)<high:points.append(route_position(route,float(step)))
	points.append(route_position(route,high))
	formation_preview={"kind":kind,"slot":slot,"range":attack_range,"low":low,"high":high,"points":points};queue_redraw()
func draw_formation_preview()->void:
	if formation_preview.is_empty() or tile<=0:return
	var pts:=PackedVector2Array()
	for cell in formation_preview.points:pts.append(point(cell))
	if pts.size()<2:return
	var ink:=Color("#b6ffb6") if formation_preview.kind==SiegeVanguardBoard.SUPPORT_ROLE else (Color("#91e7df") if formation_preview.kind=="arcanist" else Color("#ffd995"))
	draw_polyline(pts,Color("#161c29",.65),tile*.36,true)
	draw_polyline(pts,Color(ink,.76),maxf(2.0,tile*.12),true)
	for p in [pts[0],pts[-1]]:draw_circle(p,maxf(3.2,tile*.12),ink,true,-1,true)
	if OS.is_debug_build() and OS.has_feature("android") and formation_preview_reported!=formation_preview_key:
		formation_preview_reported=formation_preview_key
		print("SS_NATIVE_VANGUARD_FORMATION_PREVIEW ",formation_preview.kind," ",formation_preview.slot," ",formation_preview.range," ",formation_preview.low," ",formation_preview.high)
func _draw()->void:
	if state.is_empty() or tile<=0:return
	if state.phase=="build":
		var seat:=int(state.seat);var ink:=SiegeSharedTerrain.COLORS[seat]
		for index in geometry.formation_slots[seat]:
			var p:Array=geometry.routes[seat][int(index)]
			var cell:=Vector2i(int(p[0]),int(p[1]))
			if not visible_cell(cell):continue
			var at:=point(Vector2(cell));var occupied:=not fighter_at_slot(int(index)).is_empty()
			draw_arc(at,tile*.36,0,TAU,24,Color(ink,.40 if occupied else .80),maxf(1.3,tile*.045),true)
			if not occupied:draw_line(at-Vector2(tile*.10,0),at+Vector2(tile*.10,0),Color(ink,.83),maxf(1.3,tile*.035),true)
	draw_formation_preview()
	draw_queued_raid_gates()
	if selected.x>=0:
		var at:=point(Vector2(selected));var color:=Color("#ffe1b0") if own_slot(selected)>=0 else Color("#f78080")
		draw_rect(Rect2(at-Vector2.ONE*tile*.47,Vector2.ONE*tile*.94),color,false,maxf(2.0,tile*.055))

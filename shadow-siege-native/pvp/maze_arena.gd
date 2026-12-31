class_name SiegeMazeArena
extends SiegeSharedArena
## Local native view: actual route preview from the same BFS used by the
## authoritative purchase. The preview never changes the real battle.
var battle:SiegeMazeBattle
var revision:int=-1
var proposed:Array[Vector2]=[]
var projected_delta:Dictionary={}
var delta_revision:int=-1
var last_delta_draw:String=""
var last_coverage_draw:String=""
var coverage_key:String=""
var projected_coverage:Dictionary={}
const ROUTE_FX_SECONDS:float=.90
var paid_route_fx:Dictionary={}
var paid_route_fx_left:float=0.0
var paid_route_fx_reported:int=-1
const GUARDIAN_FX_SECONDS:float=.90
var guardian_fx:Dictionary={}
var guardian_fx_left:float=0.0
var guardian_fx_reported:int=-1
func setup_battle(b:SiegeMazeBattle)->void:
	clear_guardian_fx();clear_paid_route_fx();battle=b;revision=-1;extent=b.board_extent();shrine=b.maze_shrine;focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1);proposed.clear();projected_delta.clear();delta_revision=-1;last_delta_draw="";last_coverage_draw="";coverage_key="";projected_coverage.clear()
	if terrain==null:
		terrain=SiegeMazeTerrain.new();terrain.show_behind_parent=true;add_child(terrain)
	if actors==null:
		actors=SiegeSharedActors.new();actors.show_behind_parent=true;add_child(actors)
	refresh_battle();update_camera()
func refit_route()->void:
	geometry={"team_size":1,"extent":[extent.x,extent.y],"shrine":[shrine.x,shrine.y],"routes":[[]]}
	road.clear()
	for p in battle.path:
		road[Vector2i(p)]=true;geometry.routes[0].append([int(p.x),int(p.y)])
	(terrain as SiegeMazeTerrain).setup_maze(battle);actors.setup(geometry)
	revision=battle.route_revision
func refresh_battle()->void:
	if battle==null:return
	if revision!=battle.route_revision:
		# Compare the prior actual committed geometry against the new
		# actual model route. A preview or rejected purchase never gets here.
		if revision>=0 and geometry.get("routes",[]).size()==1:
			var prior:Array[Vector2]=[]
			for cell in geometry.routes[0]:prior.append(Vector2(cell[0],cell[1]))
			var change:=SiegeMazeRouteDelta.compare(prior,battle.path)
			clear_paid_route_fx()
			if not change.is_empty() and (not change.added.is_empty() or not change.removed.is_empty()):
				paid_route_fx=change;paid_route_fx["revision"]=battle.route_revision
				paid_route_fx_left=ROUTE_FX_SECONDS;set_process(true)
		refit_route()
	state=project()
	actors.set_frame(state);queue_redraw();snapshot_changed.emit()
func clear_paid_route_fx()->void:
	paid_route_fx.clear();paid_route_fx_left=0;paid_route_fx_reported=-1;set_process(not guardian_fx.is_empty())
func advance_paid_route_fx(delta:float)->void:
	if paid_route_fx.is_empty():return
	paid_route_fx_left=maxf(0,paid_route_fx_left-maxf(0,delta))
	if paid_route_fx_left<=0:clear_paid_route_fx()
	queue_redraw()
func _process(delta:float)->void:
	advance_paid_route_fx(delta);advance_guardian_fx(delta)
func clear_guardian_fx()->void:
	guardian_fx.clear();guardian_fx_left=0;guardian_fx_reported=-1;set_process(not paid_route_fx.is_empty())
func start_guardian_fx(action:String,cell:Vector2i,row:Dictionary,amount:int)->void:
	if row.is_empty():return
	guardian_fx={"action":action,"cell":cell,"id":int(row.id),"level":int(row.level),"kind":str(row.type),"gold_delta":amount}
	guardian_fx_left=GUARDIAN_FX_SECONDS;guardian_fx_reported=-1;set_process(true);queue_redraw()
func advance_guardian_fx(delta:float)->void:
	if guardian_fx.is_empty():return
	guardian_fx_left=maxf(0,guardian_fx_left-maxf(0,delta))
	if guardian_fx_left<=0:clear_guardian_fx()
	queue_redraw()
func guardian_fx_view()->Dictionary:
	if guardian_fx.is_empty() or guardian_fx_left<=0:return {}
	var view:=guardian_fx.duplicate();var alpha:=clampf(guardian_fx_left/GUARDIAN_FX_SECONDS,0,1)
	view.merge({"alpha":alpha,"phase":clampi(floori((1.0-alpha)*3.0),0,2),"point":point(Vector2(guardian_fx.cell))})
	return view
func draw_guardian_fx()->void:
	var event:=guardian_fx_view()
	if tile<=0 or event.is_empty() or not visible_cell(event.cell):return
	var at:Vector2=event.point;var alpha:float=event.alpha;var progress:=1.0-alpha
	var ink:=Color("#8cfce3") if event.action=="summon" else Color("#ffe1a1")
	var r:=tile*(.90-.40*progress) if event.action=="summon" else tile*(.42+.50*progress)
	draw_circle(at,tile*.42,Color(ink,alpha*.10),true,-1,true)
	draw_arc(at,r,0,TAU,36,Color(ink,alpha*.88),maxf(1.5,tile*.055),true)
	for i in range(4):
		var d:=Vector2.from_angle(TAU*float(i)/4.0+progress*.65)
		draw_line(at+d*r,at+d*(r+tile*.12),Color(ink,alpha*.9),maxf(1.3,tile*.042),true)
	if event.action=="upgrade":
		var art:=SiegeGuardianTierFX.badge_icon(event.level);var width:=clampf(tile*.72,24.0,56.0)
		var p:=at-Vector2(0,tile*(.61+.50*progress))
		draw_texture_rect(art,Rect2(p-Vector2(width*.5,width*.25),Vector2(width,width*.5)),false,Color(1,1,1,alpha))
	elif event.action=="sell":
		# The guardian has actually gone; draw only a short refund label.
		var caption:="+%d G"%int(event.gold_delta);var font:=ThemeDB.fallback_font;var pts:=maxi(13,roundi(tile*.27))
		var w:=font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x
		var p:=at-Vector2(w*.5,tile*(.50+.34*progress))
		draw_string_outline(font,p,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pts,3,Color(.04,.05,.09,alpha))
		draw_string(font,p,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pts,Color(ink,alpha))
	if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree() and guardian_fx_reported!=int(event.phase):
		guardian_fx_reported=int(event.phase)
		print("SS_NATIVE_MAZE_GUARDIAN_FX ",event.action," ",event.id," ",event.cell.x," ",event.cell.y," ",event.level," ",event.gold_delta," ",event.phase)
func paid_route_fx_view()->Dictionary:
	if paid_route_fx.is_empty() or paid_route_fx_left<=0:return {}
	var view:=paid_route_fx.duplicate()
	var alpha:=clampf(paid_route_fx_left/ROUTE_FX_SECONDS,0,1)
	view.merge({"alpha":alpha,"phase":clampi(floori((1.0-alpha)*3.0),0,2)})
	return view
func draw_paid_route_fx()->void:
	var event:=paid_route_fx_view()
	if tile<=0 or event.is_empty() or not route_delta().is_empty():return
	var alpha:float=event.alpha
	for e in event.removed:draw_edge(e,Color(.95,.35,.44,alpha*.48),maxf(1.5,tile*.07),true)
	for e in event.added:
		draw_edge(e,Color(.27,.97,.85,alpha*.28),maxf(3.0,tile*.32))
		draw_edge(e,Color(.71,1.0,.92,alpha*.92),maxf(1.8,tile*.08),false,true)
	if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree() and paid_route_fx_reported!=int(event.phase):
		paid_route_fx_reported=int(event.phase)
		print("SS_NATIVE_MAZE_PAID_REROUTE_FX ",int(event.revision)," ",event.added.size()," ",event.removed.size()," ",event.phase," ",event.old_cells," ",event.new_cells)
func preview(cell:Vector2i)->Array[Vector2]:
	selected=cell;proposed=battle.candidate_route(cell)
	projected_delta=SiegeMazeRouteDelta.compare(battle.path,proposed);delta_revision=battle.route_revision;coverage_key="";projected_coverage.clear()
	queue_redraw();return proposed.duplicate()
func route_delta()->Dictionary:
	if battle==null or battle.phase!="build" or proposed.is_empty() or delta_revision!=battle.route_revision:return {}
	return projected_delta
## Actual initial guardian range rule from the battle engine. Coverage
## means candidate route cell centers in nominal range, not guaranteed DPS.
func set_preview_kind(kind:String)->void:
	if route_delta().is_empty() or not battle.guardian_available(kind):
		if not projected_coverage.is_empty():projected_coverage.clear();coverage_key="";queue_redraw()
		return
	var k:="%d:%d:%d:%s"%[delta_revision,selected.x,selected.y,kind]
	if k==coverage_key:return
	coverage_key=k
	var radius:=battle.guardian_range({"type":kind,"level":1,"weave":0.0,"cell":selected})
	var covered:Array[Vector2i]=[]
	for p in proposed:
		if Vector2(selected).distance_to(p)<=radius:covered.append(Vector2i(p))
	projected_coverage={"kind":kind,"range":radius,"covered":covered}
	queue_redraw()
func route_coverage()->Dictionary:
	if route_delta().is_empty():return {}
	return projected_coverage
## Same economic and capacity conditions as the actual Maze purchase.
## A legal route preview remains available even if it is unaffordable.
func purchase_state(kind:String)->String:
	if route_delta().is_empty() or not battle.guardian_available(kind):return "invalid"
	if battle.towers.size()>=battle.guardian_capacity:return "capacity"
	if battle.gold<int(battle.data.towers[kind].cost):return "gold"
	return "ready"
func build_hint(cell:Vector2i)->bool:return cell==selected and not proposed.is_empty() and battle!=null and battle.phase=="build"
func apply_purchase(kind:String)->bool:
	if battle==null or proposed.is_empty():return false
	var cell:=selected;var before:=battle.gold
	var ok:=battle.place(cell,kind)
	clear_preview();refresh_battle()
	if ok:start_guardian_fx("summon",cell,battle.tower_at(cell),before-battle.gold)
	return ok
func clear_preview()->void:
	proposed.clear();projected_delta.clear();delta_revision=-1;coverage_key="";projected_coverage.clear();queue_redraw()
func apply_upgrade(cell:Vector2i)->bool:
	if battle==null:return false
	var before:=battle.gold
	if not battle.upgrade(cell):return false
	refresh_battle();start_guardian_fx("upgrade",cell,battle.tower_at(cell),before-battle.gold)
	return true
func apply_sell(cell:Vector2i)->bool:
	if battle==null:return false
	var row:=battle.tower_at(cell).duplicate();var before:=battle.gold
	if not battle.sell(cell):return false
	clear_preview();refresh_battle();start_guardian_fx("sell",cell,row,battle.gold-before)
	return true
func project()->Dictionary:return SiegeLocalCombatProjection.snapshot(battle)
func draw_edge(e:Vector4i,tint:Color,width:float,dash:bool=false,arrow:bool=false)->void:
	var a:=point(Vector2(e.x,e.y));var z:=point(Vector2(e.z,e.w))
	if dash:
		draw_line(a.lerp(z,.18),a.lerp(z,.82),tint,width,true)
	else:draw_line(a,z,tint,width,true)
	if arrow:
		var u:=(z-a).normalized();var n:=u.orthogonal();var tip:=a.lerp(z,.75);var base:=tip-u*tile*.23
		draw_colored_polygon(PackedVector2Array([tip,base+n*tile*.12,base-n*tile*.12]),tint)
func _draw()->void:
	draw_paid_route_fx()
	draw_guardian_fx()
	var delta:=route_delta()
	if not delta.is_empty() and tile>0:
		# The existing road stays in place under this preview. Red crossbars
		# are segments removed by the candidate; teal arrows are new edges;
		# faint gold dashes retain shared stretches of the real route.
		for e in delta.retained:draw_edge(e,Color(.95,.84,.43,.56),maxf(1.5,tile*.055),true)
		for e in delta.removed:
			draw_edge(e,Color(.12,.04,.10,.86),maxf(3.0,tile*.19))
			draw_edge(e,Color("#ff8c96"),maxf(1.8,tile*.075),true)
			var a:=point(Vector2(e.x,e.y));var z:=point(Vector2(e.z,e.w));var mid:=a.lerp(z,.5);var n:=(z-a).normalized().orthogonal()*tile*.15
			draw_line(mid-n,mid+n,Color("#ffe2dd"),maxf(1.5,tile*.06),true)
		for e in delta.added:
			draw_edge(e,Color(.045,.13,.17,.90),maxf(3.0,tile*.20))
			draw_edge(e,Color("#8cfce3"),maxf(2.0,tile*.085),true,true)
		var coverage:=route_coverage()
		if not coverage.is_empty():
			var center:=point(Vector2(selected));var radius:=float(coverage.range)*tile
			draw_arc(center,radius,0,TAU,64,Color(.93,.82,.51,.64),maxf(1.4,tile*.04),true)
			for p in coverage.covered:
				var at:=point(Vector2(p));draw_circle(at,maxf(2.0,tile*.085),Color("#fff0b4"),true,-1,true)
		if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree() and visible_cell(selected):
			var k:="%d:%d:%d:%d:%d:%d"%[delta_revision,selected.x,selected.y,delta.added.size(),delta.removed.size(),delta.retained.size()]
			if k!=last_delta_draw:
				last_delta_draw=k
				print("SS_NATIVE_MAZE_DELTA_DRAW ",delta_revision," ",selected.x," ",selected.y," ",delta.added.size()," ",delta.removed.size()," ",delta.retained.size()," ",delta.old_cells," ",delta.new_cells)
			if not coverage.is_empty():
				var ck:="%s:%s:%d"%[k,coverage.kind,coverage.covered.size()]
				if ck!=last_coverage_draw:
					last_coverage_draw=ck
					print("SS_NATIVE_MAZE_COVERAGE_DRAW ",delta_revision," ",selected.x," ",selected.y," ",coverage.kind," ",coverage.covered.size()," ",roundi(float(coverage.range)*1000))
	else:last_delta_draw="";last_coverage_draw=""
	super()

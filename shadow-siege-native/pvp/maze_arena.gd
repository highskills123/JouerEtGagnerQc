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
func setup_battle(b:SiegeMazeBattle)->void:
	battle=b;revision=-1;extent=b.board_extent();shrine=b.maze_shrine;focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1);proposed.clear();projected_delta.clear();delta_revision=-1;last_delta_draw="";last_coverage_draw="";coverage_key="";projected_coverage.clear()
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
	if revision!=battle.route_revision:refit_route()
	state=project()
	actors.set_frame(state);queue_redraw();snapshot_changed.emit()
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
	var ok:=battle.place(selected,kind)
	proposed.clear();projected_delta.clear();delta_revision=-1;coverage_key="";projected_coverage.clear();refresh_battle();return ok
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

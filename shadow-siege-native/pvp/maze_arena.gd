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
func setup_battle(b:SiegeMazeBattle)->void:
	battle=b;extent=b.board_extent();shrine=SiegeMazeBattle.SHRINE;focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1);proposed.clear();projected_delta.clear();delta_revision=-1;last_delta_draw=""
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
	projected_delta=SiegeMazeRouteDelta.compare(battle.path,proposed);delta_revision=battle.route_revision
	queue_redraw();return proposed.duplicate()
func route_delta()->Dictionary:
	if battle==null or battle.phase!="build" or proposed.is_empty() or delta_revision!=battle.route_revision:return {}
	return projected_delta
func build_hint(cell:Vector2i)->bool:return cell==selected and not proposed.is_empty() and battle!=null and battle.phase=="build"
func apply_purchase(kind:String)->bool:
	if battle==null or proposed.is_empty():return false
	var ok:=battle.place(selected,kind)
	proposed.clear();projected_delta.clear();delta_revision=-1;refresh_battle();return ok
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
		if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree() and visible_cell(selected):
			var k:="%d:%d:%d:%d:%d:%d"%[delta_revision,selected.x,selected.y,delta.added.size(),delta.removed.size(),delta.retained.size()]
			if k!=last_delta_draw:
				last_delta_draw=k
				print("SS_NATIVE_MAZE_DELTA_DRAW ",delta_revision," ",selected.x," ",selected.y," ",delta.added.size()," ",delta.removed.size()," ",delta.retained.size()," ",delta.old_cells," ",delta.new_cells)
	else:last_delta_draw=""
	super()

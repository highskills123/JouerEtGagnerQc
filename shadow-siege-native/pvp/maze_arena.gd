class_name SiegeMazeArena
extends SiegeSharedArena
## Local native view: actual route preview from the same BFS used by the
## authoritative purchase. The preview never changes the real battle.
var battle:SiegeMazeBattle
var revision:int=-1
var proposed:Array[Vector2]=[]
func setup_battle(b:SiegeMazeBattle)->void:
	battle=b;extent=b.board_extent();shrine=SiegeMazeBattle.SHRINE;focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1);proposed.clear()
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
	queue_redraw();return proposed.duplicate()
func build_hint(cell:Vector2i)->bool:return cell==selected and not proposed.is_empty() and battle!=null and battle.phase=="build"
func apply_purchase(kind:String)->bool:
	if battle==null or proposed.is_empty():return false
	var ok:=battle.place(selected,kind)
	proposed.clear();refresh_battle();return ok
func project()->Dictionary:return SiegeLocalCombatProjection.snapshot(battle)
func _draw()->void:
	if proposed.size()>=2 and tile>0 and battle.phase=="build":
		var points:=PackedVector2Array()
		for p in proposed:points.append(point(p))
		draw_polyline(points,Color(.95,.84,.43,.27),tile*.30,true)
		for i in range(points.size()-1):
			var a:=points[i];var z:=points[i+1]
			draw_line(a.lerp(z,.22),a.lerp(z,.77),Color("#ffe39b"),maxf(2.0,tile*.075),true)
	super()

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
func project()->Dictionary:
	var b:=battle
	var towers:Array=[]
	for t in b.towers:
		var pose:=SiegeSharedProjection.tower_pose(b,t)
		var row:Dictionary={"id":t.id,"owner":0,"cell":[int(t.cell.x),int(t.cell.y)],"kind":t.type,"level":t.level,"pose":pose,"face":SiegeRankedDuel.guardian_facing(b,t,pose)}
		var cue:Dictionary=b.guardian_cues.get(int(t.id),{})
		if not cue.is_empty():row["cue"]=[cue.kind,cue.time]
		towers.append(row)
	var enemies:Array=[]
	for e in b.enemies:
		var row:Dictionary={"id":e.id,"kind":e.type,"lane":0,"at":SiegeSharedProjection.coord(b.point(e)),"progress":e.progress,"hp":e.hp,"max_hp":e.max_hp,"shield":e.shield,"frozen":e.freeze>0.0}
		if e.type=="sovereign":
			var left:=float(e.jade_charge);row["ritual_left"]=left;row["ritual_pose"]=-1 if left<=0 else clampi(floori((1.0-clampf(left/2.6,0,1))*4),0,3)
		if e.type=="hourglass":row["action_pose"]=SiegeHourglassFX.pose_for_phase(str(b.hourglass_visual_state(e).get("phase","idle")))
		enemies.append(row)
	var projectiles:Array=[]
	for arrow in b.arrows:projectiles.append({"at":SiegeSharedProjection.coord(arrow.position),"previous":SiegeSharedProjection.coord(arrow.previous),"kind":arrow.source.type,"target":SiegeSharedProjection.coord(arrow.target),"origin":SiegeSharedProjection.coord(arrow.origin)})
	var effects:Array=[]
	for fx in b.attack_fx:
		var row:Dictionary={"origin":SiegeSharedProjection.coord(fx.origin),"target":SiegeSharedProjection.coord(fx.target),"kind":fx.kind,"color":fx.color.to_html(),"time":fx.time,"duration":fx.duration,"radius":fx.radius}
		if fx.has("loss"):row["loss"]=fx.loss
		effects.append(row)
	var defeats:Array=[]
	for fx in b.defeat_fx:defeats.append({"id":fx.id,"kind":fx.type,"at":SiegeSharedProjection.coord(fx.position),"lane":0,"time":fx.time,"duration":fx.duration,"boss":fx.boss})
	var arrivals:Array=[]
	for fx in b.boss_arrivals:arrivals.append({"id":fx.id,"kind":fx.type,"at":SiegeSharedProjection.coord(fx.position),"lane":0,"time":fx.time})
	var gates:Array=[]
	if b.gate_spawn_pulses.has(0):gates.append([0,b.gate_spawn_pulses[0]])
	return {"seat":0,"towers":towers,"enemies":enemies,"projectiles":projectiles,"effects":effects,"defeats":defeats,"arrivals":arrivals,"gate_pulses":gates,"shrine_guardian":{"at":SiegeSharedProjection.coord(b.hero_cell),"pose":b.swing_frame(),"face":SiegeRankedDuel.hero_facing(b)}}
func _draw()->void:
	if proposed.size()>=2 and tile>0 and battle.phase=="build":
		var points:=PackedVector2Array()
		for p in proposed:points.append(point(p))
		draw_polyline(points,Color(.95,.84,.43,.27),tile*.30,true)
		for i in range(points.size()-1):
			var a:=points[i];var z:=points[i+1]
			draw_line(a.lerp(z,.22),a.lerp(z,.77),Color("#ffe39b"),maxf(2.0,tile*.075),true)
	super()

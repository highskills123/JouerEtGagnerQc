class_name SiegeRuneDraftNetworkArena
extends SiegeRuneDraftArena
## An arena for validated real server snapshots; no local battle instance,
## clock, gold or score simulation. Geometry is the original fixed route.
func setup_seeded()->void:
	battle=null;extent=SiegeRuneDraftBattle.EXTENT
	var route:=SiegeRuneDraftBattle.draft_route();shrine=route[-1]
	focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1);state={};road.clear()
	geometry={"team_size":1,"extent":[extent.x,extent.y],"shrine":[shrine.x,shrine.y],"routes":[[]]}
	var points:=PackedVector2Array()
	for p in route:road[p]=true;geometry.routes[0].append([p.x,p.y]);points.append(Vector2(p))
	if terrain==null:
		terrain=SiegeRuneDraftTerrain.new();terrain.show_behind_parent=true;add_child(terrain)
	(terrain as SiegeRuneDraftTerrain).setup_route(extent,points)
	if actors==null:
		actors=SiegeRuneDraftActors.new();(actors as SiegeRuneDraftActors).diagnostic_prefix="DRAFT_DUEL";actors.show_behind_parent=true;add_child(actors)
	actors.setup(geometry);update_camera()
func apply_draft(frame:Dictionary)->bool:
	if not SiegeRuneDraftWire.frame(frame):return false
	if not state.is_empty() and (frame.seed!=state.seed or frame.heroic!=state.heroic or frame.player_seat!=state.player_seat or frame.tick<state.tick):return false
	state=frame.duplicate(true);actors.set_frame(state);queue_redraw();snapshot_changed.emit();return true
func build_hint(cell:Vector2i)->bool:
	return not state.is_empty() and state.phase=="build" and state.board_phase=="build" and not state.ready and int(state.rival_offline_ticks)==0 and Rect2i(Vector2i.ZERO,extent).has_point(cell) and not road.has(cell) and owner_at(cell)<0 and state.towers.size()<int(state.capacity)
func _draw()->void:
	super()
	if selected.x<0 or tile<=0:return
	for t in state.get("towers",[]):
		if Vector2i(int(t.cell[0]),int(t.cell[1]))==selected:
			draw_arc(point(Vector2(selected)),float(t.range)*tile,0,TAU,48,Color(.82,.78,1.0,.44),maxf(1.3,tile*.045),true)
			break

class_name SiegeElementalCovenantArena
extends SiegeSharedArena
var battle:SiegeElementalCovenantBattle
func setup_battle(b:SiegeElementalCovenantBattle)->void:
	battle=b;extent=b.board_extent();shrine=Vector2i(b.path[-1]);focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1)
	geometry={"team_size":1,"extent":[extent.x,extent.y],"shrine":[shrine.x,shrine.y],"routes":[[],[]]}
	road.clear()
	for lane in range(2):
		var path:=b.path if lane==0 else b.alternate_path
		for p in path:road[Vector2i(p)]=true;geometry.routes[lane].append([int(p.x),int(p.y)])
	if terrain==null:
		terrain=SiegeElementalCovenantTerrain.new();terrain.show_behind_parent=true;add_child(terrain)
	(terrain as SiegeElementalCovenantTerrain).setup_covenant(b)
	if actors==null:
		actors=SiegeElementalCovenantActors.new();actors.show_behind_parent=true;add_child(actors)
	actors.setup(geometry);update_camera();refresh_battle()
func refresh_battle()->void:
	if battle==null:return
	state=SiegeLocalCombatProjection.snapshot(battle);actors.set_frame(state);queue_redraw();snapshot_changed.emit()
func build_hint(p:Vector2i)->bool:
	return battle!=null and battle.phase=="build" and Rect2i(Vector2i.ZERO,extent).has_point(p) and not road.has(p) and not battle.blocked_cells.has(p) and battle.tower_at(p).is_empty()
func _draw()->void:
	super()
	if battle==null or selected.x<0 or tile<=0:return
	var t:=battle.tower_at(selected)
	if not t.is_empty():draw_arc(point(Vector2(selected)),battle.guardian_range(t)*tile,0,TAU,48,Color(.9,.88,.66,.58),maxf(1.3,tile*.045),true)

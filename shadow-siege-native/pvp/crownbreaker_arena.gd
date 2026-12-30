class_name SiegeCrownbreakerArena
extends SiegeSharedArena
var battle:SiegeCrownbreakerBattle
func setup_battle(b:SiegeCrownbreakerBattle)->void:
	battle=b;extent=b.board_extent();shrine=Vector2i(b.path[-1]);focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1)
	geometry={"team_size":1,"extent":[extent.x,extent.y],"shrine":[shrine.x,shrine.y],"routes":[[]]}
	road.clear()
	for p in b.path:road[Vector2i(p)]=true;geometry.routes[0].append([int(p.x),int(p.y)])
	if terrain==null:
		terrain=SiegeCrownbreakerTerrain.new();terrain.show_behind_parent=true;add_child(terrain)
	(terrain as SiegeCrownbreakerTerrain).setup_crown(b)
	if actors==null:
		actors=SiegeCrownbreakerActors.new();actors.show_behind_parent=true;add_child(actors)
	actors.setup(geometry);(actors as SiegeCrownbreakerActors).prewarm_boss(b.next_boss());update_camera();refresh_battle()
func refresh_battle()->void:
	if battle==null:return
	state=SiegeLocalCombatProjection.snapshot(battle);actors.set_frame(state);queue_redraw();snapshot_changed.emit()
func build_hint(p:Vector2i)->bool:
	return battle!=null and battle.phase=="build" and Rect2i(Vector2i.ZERO,extent).has_point(p) and not road.has(p) and not battle.blocked_cells.has(p) and battle.tower_at(p).is_empty()
func _draw()->void:
	super()
	if battle==null or selected.x<0 or tile<=0:return
	var t:=battle.tower_at(selected)
	if not t.is_empty():draw_arc(point(Vector2(selected)),battle.guardian_range(t)*tile,0,TAU,48,Color(.94,.82,.54,.53),maxf(1.3,tile*.045),true)

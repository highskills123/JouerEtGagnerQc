class_name SiegeCrossroadsArena
extends SiegeSharedArena
var battle:SiegeCrossroadsBattle
var displayed_route:int=-1
func setup_battle(b:SiegeCrossroadsBattle)->void:
	battle=b;extent=b.board_extent();shrine=b.SHRINE;focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1);displayed_route=-1
	road=b.path_cells.duplicate()
	if terrain==null:
		terrain=SiegeCrossroadsTerrain.new();terrain.show_behind_parent=true;add_child(terrain)
	if actors==null:
		var model:=SiegeRuneDraftActors.new();model.diagnostic_prefix="CROSSROADS";actors=model;actors.show_behind_parent=true;add_child(actors)
	refresh_battle();update_camera()
func refit_route()->void:
	geometry={"team_size":1,"extent":[extent.x,extent.y],"shrine":[shrine.x,shrine.y],"routes":[[]]}
	for p in battle.path:geometry.routes[0].append([int(p.x),int(p.y)])
	(terrain as SiegeCrossroadsTerrain).setup_crossroads(battle);actors.setup(geometry)
	displayed_route=battle.selected_route
func refresh_battle()->void:
	if battle==null:return
	if displayed_route!=battle.selected_route:refit_route()
	state=SiegeLocalCombatProjection.snapshot(battle);actors.set_frame(state);queue_redraw();snapshot_changed.emit()
func build_hint(cell:Vector2i)->bool:
	return battle!=null and battle.phase=="build" and Rect2i(Vector2i.ZERO,extent).has_point(cell) and not road.has(cell) and not battle.blocked_cells.has(cell) and battle.tower_at(cell).is_empty()
func _draw()->void:
	super()
	if battle==null or selected.x<0 or tile<=0:return
	var t:=battle.tower_at(selected)
	if not t.is_empty():draw_arc(point(Vector2(selected)),battle.guardian_range(t)*tile,0,TAU,48,Color(.93,.82,.56,.65),maxf(1.2,tile*.045),true)

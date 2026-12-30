class_name SiegeRuneDraftArena
extends SiegeSharedArena
var battle:SiegeRuneDraftBattle
var fusion_anchor:=Vector2i(-1,-1)
func setup_battle(b:SiegeRuneDraftBattle)->void:
	battle=b;extent=b.board_extent();shrine=Vector2i(b.path[-1]);focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1)
	geometry={"team_size":1,"extent":[extent.x,extent.y],"shrine":[shrine.x,shrine.y],"routes":[[]]}
	road.clear()
	for p in b.path:road[Vector2i(p)]=true;geometry.routes[0].append([int(p.x),int(p.y)])
	if terrain==null:
		terrain=SiegeRuneDraftTerrain.new();terrain.show_behind_parent=true;add_child(terrain)
	(terrain as SiegeRuneDraftTerrain).setup_draft(b)
	if actors==null:
		actors=SiegeRuneDraftActors.new();actors.show_behind_parent=true;add_child(actors)
	actors.setup(geometry);refresh_battle();update_camera()
func refresh_battle()->void:
	if battle==null:return
	state=SiegeLocalCombatProjection.snapshot(battle);actors.set_frame(state);queue_redraw();snapshot_changed.emit()
func build_hint(cell:Vector2i)->bool:
	return battle!=null and battle.phase=="build" and Rect2i(Vector2i.ZERO,extent).has_point(cell) and not road.has(cell) and not battle.blocked_cells.has(cell) and battle.tower_at(cell).is_empty()
func _draw()->void:
	super()
	if battle==null or selected.x<0 or tile<=0:return
	var t:=battle.tower_at(selected)
	if not t.is_empty():draw_arc(point(Vector2(selected)),battle.guardian_range(t)*tile,0,TAU,48,Color(.82,.78,1.0,.44),maxf(1.3,tile*.045),true)
	if battle is SiegeRuneFusionBattle and fusion_anchor.x>=0:
		for donor in (battle as SiegeRuneFusionBattle).fusion_neighbors(fusion_anchor):
			if not visible_cell(donor):continue
			var at:=point(Vector2(donor))
			draw_arc(at,tile*.45,0,TAU,28,Color("#ffd88e"),maxf(2.0,tile*.075),true)
			draw_line(point(Vector2(fusion_anchor)),at,Color("#ffd88e"),2.1,true)

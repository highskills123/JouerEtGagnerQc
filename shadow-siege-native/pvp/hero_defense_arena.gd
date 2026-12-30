class_name SiegeHeroDefenseArena
extends SiegeSharedArena
var battle:SiegeHeroDefenseBattle
func setup_battle(b:SiegeHeroDefenseBattle)->void:
	battle=b;extent=b.board_extent();shrine=Vector2i(b.path[-1]);focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1)
	geometry={"team_size":1,"extent":[extent.x,extent.y],"shrine":[shrine.x,shrine.y],"routes":[[]]}
	road.clear()
	for p in b.path:
		road[Vector2i(p)]=true;geometry.routes[0].append([int(p.x),int(p.y)])
	if terrain==null:
		terrain=SiegeHeroDefenseTerrain.new();terrain.show_behind_parent=true;add_child(terrain)
	(terrain as SiegeHeroDefenseTerrain).setup_echo(b)
	if actors==null:
		actors=SiegeSharedActors.new();actors.show_behind_parent=true;add_child(actors)
	actors.setup(geometry);refresh_battle();update_camera()
func refresh_battle()->void:
	if battle==null:return
	state=SiegeLocalCombatProjection.snapshot(battle);actors.set_frame(state);queue_redraw();snapshot_changed.emit()
func build_hint(_cell:Vector2i)->bool:return false
func _draw()->void:
	if battle==null or tile<=0:return
	# Move/attack radius is the actual run-local hero stat, not an
	# advertised placement range. Anchor on genuine battle position.
	var center:=point(battle.hero_cell);var radius:=float(battle.hero.range)*tile
	draw_arc(center,radius,0,TAU,40,Color(.73,.90,1.0,.32),maxf(1.0,tile*.025),true)

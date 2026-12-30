class_name SiegeCoopHeroArena
extends SiegeSharedArena
## A rendering-only board. Both local co-op and authenticated remote frames
## use the identical authoritative Echo Gate route and actor projection.
func setup_echo()->void:
	extent=SiegeHeroDefenseBattle.ARENA_EXTENT;var route:=SiegeHeroDefenseBattle.echo_route()
	shrine=route[-1];focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1)
	geometry={"extent":[extent.x,extent.y],"shrine":[shrine.x,shrine.y],"routes":[[]]}
	road.clear()
	for p in route:road[p]=true;geometry.routes[0].append([p.x,p.y])
	if terrain==null:
		terrain=SiegeHeroDefenseTerrain.new();terrain.show_behind_parent=true;add_child(terrain)
	(terrain as SiegeHeroDefenseTerrain).setup_echo_route(extent,PackedVector2Array(route))
	if actors==null:
		actors=SiegeSharedActors.new();actors.show_behind_parent=true;add_child(actors)
	actors.setup(geometry);state={};update_camera()
func apply_coop(s:Dictionary)->bool:
	if geometry.is_empty() or not s.get("heroes") is Array or s.heroes.size() not in [2,4] or not s.get("own") is Dictionary:return false
	if not state.is_empty() and (int(s.tick)<int(state.tick) or s.seat!=state.seat or s.heroes.size()!=state.heroes.size()):return false
	state=s.duplicate(true);actors.set_frame(state);queue_redraw();snapshot_changed.emit();return true
func build_hint(_cell:Vector2i)->bool:return false
func _draw()->void:
	if state.is_empty() or tile<=0:return
	var own:Dictionary=state.own;var cell:=Vector2(float(own.cell[0]),float(own.cell[1]))
	draw_arc(point(cell),float(own.range)*tile,0,TAU,40,Color(.73,.90,1.0,.34),maxf(1.0,tile*.025),true)

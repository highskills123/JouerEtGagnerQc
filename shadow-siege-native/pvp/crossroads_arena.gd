class_name SiegeCrossroadsArena
extends SiegeSharedArena
var battle:SiegeCrossroadsBattle
var displayed_route:int=-1
var observed_switches:int=0
const SWITCH_FX_DURATION:float=.85
var switch_fx:Dictionary={}
var switch_fx_age:float=0
var switch_fx_seen:bool=false
var drawn_fx_phases:Dictionary={}
func setup_battle(b:SiegeCrossroadsBattle)->void:
	battle=b;extent=b.board_extent();shrine=b.SHRINE;focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1);displayed_route=-1
	road=b.path_cells.duplicate();observed_switches=b.switches_used;switch_fx.clear();switch_fx_age=0;switch_fx_seen=false;drawn_fx_phases.clear()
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
	if displayed_route!=battle.selected_route:
		var prior:=displayed_route
		refit_route()
		if prior>=0:
			switch_fx={"prior":prior,"side":battle.selected_route,"paid":battle.switches_used>observed_switches,"serial":battle.switches_used,"wave":battle.wave}
			switch_fx_age=0;switch_fx_seen=false;drawn_fx_phases.clear()
	observed_switches=battle.switches_used
	state=SiegeLocalCombatProjection.snapshot(battle);actors.set_frame(state);queue_redraw();snapshot_changed.emit()
func build_hint(cell:Vector2i)->bool:
	return battle!=null and battle.phase=="build" and Rect2i(Vector2i.ZERO,extent).has_point(cell) and not road.has(cell) and not battle.blocked_cells.has(cell) and battle.tower_at(cell).is_empty()
## Nominal tier-one range across each real corridor. The alternate count
## is a planning aid, not a promise of damage or a hidden route change.
func coverage_preview(at:Vector2i,kind:String)->Dictionary:
	if not build_hint(at) or not battle.guardian_available(kind):return {}
	var reach:=float(battle.data.towers[kind].range)
	var counts:Array[int]=[0,0]
	for side in range(2):
		for p in battle.corridors[side]:
			if Vector2(at).distance_to(Vector2(p))<=reach:counts[side]+=1
	return {"north":counts[0],"south":counts[1],"range":reach,"active":battle.selected_route}
func current_switch_fx()->Dictionary:
	if switch_fx.is_empty() or switch_fx_age>=SWITCH_FX_DURATION:return {}
	var result:=switch_fx.duplicate();result.age=clampf(switch_fx_age/SWITCH_FX_DURATION,0,1);return result
func advance_switch_fx(delta:float)->void:
	if switch_fx.is_empty() or not switch_fx_seen:return
	switch_fx_age+=minf(maxf(delta,0),.18);switch_fx_seen=false
	if switch_fx_age>=SWITCH_FX_DURATION:switch_fx.clear()
	queue_redraw()
func _process(delta:float)->void:advance_switch_fx(delta)
func draw_switch_fx()->void:
	var event:=current_switch_fx()
	if event.is_empty() or tile<=0:return
	var age:float=event.age;var alpha:=1.0-age
	var ink:Color=SiegeCrossroadsTerrain.BRANCH_TINTS[int(event.side)]
	var at:=point(Vector2(3,6))
	draw_arc(at,tile*(.45+age*.8),0,TAU,40,Color(ink,alpha*.93),maxf(2.0,tile*.075),true)
	var route:Array=battle.corridors[int(event.side)]
	var end:=mini(route.size()-1,3+roundi(age*(route.size()-4)))
	for i in range(4,end+1):
		draw_line(point(Vector2(route[i-1])),point(Vector2(route[i])),Color(ink,alpha*.66),maxf(2.0,tile*.095),true)
	if end>=4:draw_circle(point(Vector2(route[end])),tile*.18,Color(ink,alpha),true,-1.0,true)
	switch_fx_seen=true
	var phase:=clampi(floori(age*3),0,2)
	if OS.is_debug_build() and OS.has_feature("android") and not drawn_fx_phases.has(phase):
		drawn_fx_phases[phase]=true
		print("SS_NATIVE_CROSSROADS_SWITCH_DRAW ",int(event.wave)," ",int(event.prior)," ",int(event.side)," ",str(event.paid)," ",int(event.serial)," ",phase)
func _draw()->void:
	super()
	draw_switch_fx()
	if battle==null or selected.x<0 or tile<=0:return
	var t:=battle.tower_at(selected)
	if not t.is_empty():draw_arc(point(Vector2(selected)),battle.guardian_range(t)*tile,0,TAU,48,Color(.93,.82,.56,.65),maxf(1.2,tile*.045),true)

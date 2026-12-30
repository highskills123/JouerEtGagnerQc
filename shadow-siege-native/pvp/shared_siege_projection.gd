class_name SiegeSharedProjection
extends RefCounted
## Versioned read-only wire projection for the isolated shared arena.
## All animated positions and status come from the same server-owned board.
const PROTOCOL:String="shared-siege-v2"
const MAX_FRAME_BYTES:int=90000
static func geometry(b:SiegeSharedBoard)->Dictionary:
	var routes:Array=[]
	for route in b.routes:
		var points:Array=[]
		for at in route:points.append([int(at.x),int(at.y)])
		routes.append(points)
	return {"protocol":PROTOCOL,"name":str(b.map.name),"extent":[b.extent.x,b.extent.y],"shrine":[b.shrine.x,b.shrine.y],"routes":routes,"team_size":b.team_size,"max_lives":b.max_lives,"waves":int(b.map.waves)}
static func tower_pose(b:SiegeBattle,t:Dictionary)->int:
	if b is SiegeTimedGuardianBattle and t.type in SiegeTimedGuardianBattle.TIMED_GUARDIANS:return (b as SiegeTimedGuardianBattle).draft_cast_pose(t)
	match str(t.type):
		"blade":return b.blade_frame(t.id)
		"spirit","frost","flame":return b.archer_frame(t.id)
		"prism":return b.prism_pose(t)
		"tide":return b.tide_pose(t)
		"glacier":return b.glacier_pose(t)
		"thunder":return b.thunder_pose(t)
		"etcher":return b.etcher_pose(t)
		"quill":return b.quill_pose(t)
		"exorcist":return b.seal_pose(t)
	return -1
static func coord(p:Vector2)->Array:return [snappedf(p.x,.001),snappedf(p.y,.001)]
static func snapshot(m:SiegeSharedMatch,seat:int)->Dictionary:
	if not m.valid_seat(seat):return {}
	var side:=m.team_of(seat);var local:=seat%m.team_size
	var b:=m.boards[side]
	var towers:Array=[]
	for t in b.towers:
		var pose:=tower_pose(b,t)
		var row:Dictionary={"id":int(t.id),"owner":int(b.owner_by_tower.get(int(t.id),-1)),"cell":[int(t.cell.x),int(t.cell.y)],"kind":str(t.type),"level":int(t.level),"priority":str(t.priority),"pose":pose,"face":SiegeRankedDuel.guardian_facing(b,t,pose),"range":b.guardian_range(t)}
		if int(row.owner)==local:row["upgrade_cost"]=b.upgrade_price_for_tower(t);row["sell_value"]=b.sell_value_for_tower(t)
		var cue:Dictionary=b.guardian_cues.get(int(t.id),{})
		if not cue.is_empty() and float(cue.time)>0:row["cue"]=[str(cue.kind),snappedf(cue.time,.001)]
		towers.append(row)
	var enemies:Array=[]
	for e in b.enemies:
		var row:Dictionary={"id":int(e.id),"kind":str(e.type),"lane":int(e.lane),"at":coord(b.point(e)),"progress":snappedf(e.progress,.001),"hp":snappedf(e.hp,.01),"max_hp":snappedf(e.max_hp,.01),"shield":snappedf(e.shield,.01),"frozen":float(e.freeze)>0.0}
		if e.get("tower_wars_sent",false):row["sent"]=true
		if e.type=="sovereign":
			var left:=float(e.get("jade_charge",0.0))
			row["ritual_pose"]=-1 if left<=0.0 else clampi(floori((1.0-clampf(left/2.6,0.0,1.0))*4.0),0,3)
			row["ritual_left"]=snappedf(left,.001)
		enemies.append(row)
	var projectiles:Array=[]
	for arrow in b.arrows:
		projectiles.append({"at":coord(arrow.position),"previous":coord(arrow.previous),"kind":str(arrow.source.type),"target":coord(arrow.target),"origin":coord(arrow.origin)})
	var effects:Array=[]
	for fx in b.attack_fx:
		var row:Dictionary={"origin":coord(fx.origin),"target":coord(fx.target),"kind":str(fx.kind),"color":fx.color.to_html(),"time":snappedf(fx.time,.001),"duration":fx.duration,"radius":fx.radius}
		if fx.kind=="shrine_hit" and int(fx.get("loss",0))>0:row["loss"]=int(fx.loss)
		effects.append(row)
	var defeats:Array=[]
	for fx in b.defeat_fx:
		if float(fx.time)>0.0:defeats.append({"id":int(fx.id),"kind":str(fx.type),"at":coord(fx.position),"lane":int(fx.lane),"time":snappedf(fx.time,.001),"duration":fx.duration,"boss":bool(fx.boss)})
	var arrivals:Array=[]
	for fx in b.boss_arrivals:
		if float(fx.time)>0.0:arrivals.append({"id":int(fx.id),"kind":str(fx.type),"at":coord(fx.position),"lane":int(fx.lane),"time":snappedf(fx.time,.001)})
	var gates:Array=[]
	for lane in b.gate_spawn_pulses:
		var left:=float(b.gate_spawn_pulses[lane])
		if left>0:gates.append([int(lane),snappedf(left,.001)])
	var members:Array=[]
	for i in range(m.team_size):
		var global_seat:=side*m.team_size+i
		members.append({"seat":i,"ready":m.ready.has(global_seat),"forfeited":m.forfeited.has(global_seat)})
	var frame:Dictionary={"protocol":PROTOCOL,"tick":m.tick,"team":side,"seat":local,"team_size":m.team_size,"phase":m.phase,"board_phase":b.phase,"wave":b.wave,"gold":b.seat_gold[local],"lives":b.lives,"max_lives":b.max_lives,"kills":b.kills,"build_ticks":m.build_left,"next_seq":m.next_seq[seat],"members":members,"pending_lanes":b.upcoming_lane_counts(),"active_lanes":b.active_lane_counts(),"towers":towers,"enemies":enemies,"projectiles":projectiles,"effects":effects,"defeats":defeats,"arrivals":arrivals,"gate_pulses":gates,"shrine_guardian":{"at":coord(b.hero_cell),"pose":b.swing_frame(),"face":SiegeRankedDuel.hero_facing(b)},"own_score":m.score(b),"rival_score":m.score(m.boards[1-side]),"own_combat_ticks":m.combat_ticks[side],"rival_combat_ticks":m.combat_ticks[1-side],"finished":m.finished,"winner":m.winner}

	frame["pings"]=m.signals_for(side)
	if m.grand_shared:frame["grand"]=true
	if m.grand_marathon:frame["marathon"]=true
	if m is SiegeTowerWarsMatch:frame["tower_wars"]=(m as SiegeTowerWarsMatch).wars_view(seat)
	return frame

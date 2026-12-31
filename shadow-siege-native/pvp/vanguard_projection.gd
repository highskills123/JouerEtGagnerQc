class_name SiegeVanguardProjection
extends RefCounted
## Dedicated detached read-only projection: only the seat's team's
## actual warriors and horde, relative rival score, private wallet and
## current authoritative sequence. No opposing formation or wallet.
const PROTOCOL:String="vanguard-clash-v2"
static func geometry(b:SiegeVanguardBoard)->Dictionary:
	var g:=SiegeSharedProjection.geometry(b);g.protocol=PROTOCOL
	var slots:Array=[]
	for local in range(b.team_size):slots.append(b.formation_slots(local))
	g["formation_slots"]=slots
	if b.support_roster:g["support_roster"]=true
	if b.arena_variant!="classic":g["arena_variant"]=b.arena_variant
	return g
static func snapshot(m:SiegeVanguardMatch,seat:int)->Dictionary:
	if m==null or not m.valid_seat(seat):return {}
	var b:=m.boards[m.team_of(seat)] as SiegeVanguardBoard;var local:=seat%m.team_size
	var frame:=SiegeSharedProjection.snapshot(m,seat)
	frame.protocol=PROTOCOL
	if b.support_roster:frame["support_roster"]=true
	if b.arena_variant!="classic":frame["arena_variant"]=b.arena_variant
	frame.erase("shrine_guardian");frame["heroes"]=[]
	var fighters:Array=[]
	for f in b.fighters:
		var pose:=-1;var mode:="idle"
		if f.hp<=0:mode="fallen"
		elif float(f.attack_fx)>0:
			mode="attack";pose=clampi(floori((1.0-clampf(float(f.attack_fx)/.27,0,1))*4.0),0,3)
		elif f.walk:
			mode="walk";pose=posmod(floori(float(f.progress)*8.0),4)
		var spec:=b.fighter_stats(str(f.kind),int(f.level))
		var row:Dictionary={"id":int(f.id),"owner":int(f.owner),"kind":str(f.kind),"home":int(f.home),"at":SiegeSharedProjection.coord(b.fighter_position(f)),"progress":snappedf(float(f.progress),.001),"level":int(f.level),"hp":snappedf(float(f.hp),.01),"max_hp":float(f.max_hp),"range":float(spec.range),"mode":mode,"pose":pose,"face":int(f.face)}
		if int(f.owner)==local:
			row["forge_cost"]=b.upgrade_price_fighter(local,int(f.home))
			row["refund"]=floori(float(f.spent)*.60)
		fighters.append(row)
	frame["fighters"]=fighters
	if not m.round_receipts[seat].is_empty():frame["round_recap"]=m.round_receipts[seat].duplicate(true)
	frame["vanguard"]={"roles":SiegeVanguardBoard.roster(b.support_roster),"capacity":SiegeVanguardBoard.ROSTER_CAP,"owned":b.fighter_count(local),"worker_cost":m.worker_price(seat),"workers":m.workers[seat],"embers":m.embers[seat],"ember_rate":m.ember_rate(seat),"income":m.income_rates[seat],"income_paid":m.income_paid[seat]}
	return frame

class_name SiegeLegionProjection
extends RefCounted
## Both camps' visible builds and combat are public, but no rival or
## allied wallets, private drafts, forge prices, unplayed summons, or
## account information is exposed. Only the local seat's private field.
const PROTOCOL:String="legion-camps-v1"
static func geometry(m:SiegeLegionMatch)->Dictionary:
	var b:=m.boards[0] as SiegeLegionBoard
	var roads:Array=[];var squares:Array=[];var pads:Array=[]
	for seat in range(m.team_size):
		var route:Array=[]
		for p in b.routes[seat]:route.append([int(p.x),int(p.y)])
		roads.append(route)
		var zone:=SiegeLegionGeometry.sector(seat)
		squares.append([zone.position.x,zone.position.y,zone.size.x,zone.size.y])
		var slots:Array=[]
		for c in b.owned_pads[seat]:slots.append([int(c.x),int(c.y)])
		pads.append(slots)
	return {"protocol":PROTOCOL,"extent":[b.extent.x,b.extent.y],"combined":[b.extent.x*2+SiegeLegionGeometry.CAMP_GAP,b.extent.y],"shrine":[b.shrine.x,b.shrine.y],"routes":roads,"squares":squares,"pads":pads,"team_size":m.team_size,"rounds":m.round_count}
static func public_camp(m:SiegeLegionMatch,side:int)->Dictionary:
	var b:=m.boards[side] as SiegeLegionBoard
	var f:=SiegeVanguardProjection.snapshot(m,side*m.team_size)
	var fighters:Array=[]
	for row in f.fighters:
		var copy:Dictionary=row.duplicate(true);copy.erase("forge_cost");copy.erase("refund")
		var actual:=b.fighter_by_id(int(copy.id));copy["pad"]=int(actual.pad);copy["deploying"]=b.fighter_deploying(actual);fighters.append(copy)
	return {"tick":m.tick,"team":side,"team_size":m.team_size,"seat":0,"wave":b.wave,"phase":m.phase,"board_phase":b.phase,"lives":b.lives,"max_lives":b.max_lives,"score":m.score(b),"members":f.members,"fighters":fighters,"enemies":f.enemies,"projectiles":f.projectiles,"effects":f.effects,"defeats":f.defeats,"arrivals":f.arrivals,"gate_pulses":f.gate_pulses,"towers":[],"heroes":[],"pings":[],"king_upgrades":b.king_upgrades.duplicate(),"king_pose":b.king_pose(),"king_attacks":b.king_attacks,"king_damage_taken":b.king_damage_taken,"finished":m.finished}
static func snapshot(m:SiegeLegionMatch,seat:int,public_frames:Array=[],include_recap:bool=false)->Dictionary:
	if not m.valid_seat(seat):return {}
	var side:=m.team_of(seat);var local:=seat%m.team_size;var b:=m.boards[side] as SiegeLegionBoard
	var original:=SiegeVanguardProjection.snapshot(m,seat)
	var own:Array=[]
	for row in original.fighters:
		if int(row.owner)!=local:continue
		var actual:=b.fighter_by_id(int(row.id));var copy:Dictionary=row.duplicate(true)
		copy["pad"]=actual.pad;copy["forge_cost"]=b.upgrade_price_fighter(local,int(actual.pad));copy["refund"]=floori(float(actual.spent)*.60);own.append(copy)
	var wars:=m.wars_view(seat)
	var upgrade_prices:Dictionary={}
	for kind in b.king_upgrades:upgrade_prices[kind]=b.king_upgrade_price(kind)
	# Only planned attacks purchased by this local seat; never expose
	# opponent upcoming sends by kind/gate or the opponent's draft.
	var raid:Dictionary={"available":wars.available,"next_wave":wars.next_wave,"prices":wars.prices,"unlocks":wars.unlocks,"used":wars.used,"last":wars.last,"own_sent":wars.team_sent[0]}
	var result:Dictionary={"protocol":PROTOCOL,"tick":m.tick,"phase":m.phase,"finished":m.finished,"team":side,"seat":local,"rounds":m.round_count,"wave":b.wave,"policy":m.draft_policy,"build_ticks":m.build_left,"ready":m.ready.has(seat),"next_seq":m.next_seq[seat],"gold":b.seat_gold[local],"lumber":m.embers[seat],"workers":m.workers[seat],"worker_cost":m.worker_price(seat),"lumber_rate":m.ember_rate(seat),"income":m.income_rates[seat],"choices":b.choices_for(local),"own_fighters":own,"raid":raid,"king_upgrade_prices":upgrade_prices,"camps":public_frames if public_frames.size()==2 else [public_camp(m,0),public_camp(m,1)],"winner":m.winner}
	if include_recap:result["round_recap"]=m.recap(seat)
	return result

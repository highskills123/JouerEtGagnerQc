class_name SiegeVanguardWire
extends RefCounted
## Dedicated bounded local-test wire contract. Accept only known exact
## board layouts and actual finite values, not an arbitrary shared frame.
const MAX_BYTES:=120000
static func integer(v:Variant,lo:int,hi:int)->bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and v>=lo and v<=hi
static func number(v:Variant,lo:float,hi:float)->bool:return (v is int or v is float) and is_finite(float(v)) and float(v)>=lo and float(v)<=hi
static func coord(v:Variant,w:int,h:int)->bool:
	return v is Array and v.size()==2 and number(v[0],-.001,float(w-1)+.001) and number(v[1],-.001,float(h-1)+.001)
static func exact_cell(v:Variant,p:Vector2i)->bool:
	return v is Array and v.size()==2 and integer(v[0],p.x,p.x) and integer(v[1],p.y,p.y)
static func geometry(g:Variant)->bool:
	if not g is Dictionary or g.get("protocol")!=SiegeVanguardProjection.PROTOCOL or g.get("name")!=SiegeVanguardBoard.BOARD_NAME or not integer(g.get("team_size"),1,4):return false
	if g.has("support_roster") and g.support_roster!=true:return false
	var n:=int(g.team_size)
	if n not in [1,2,4] or not integer(g.get("waves"),6,6) or not integer(g.get("max_lives"),10*n,10*n):return false
	var variant:Variant=g.get("arena_variant","classic")
	if variant not in ["classic",SiegeVanguardBoard.PORTRAIT_DUEL] or (variant!= "classic" and n!=1):return false
	var extent:=Vector2i(27,27) if n>1 else (Vector2i(13,17) if variant==SiegeVanguardBoard.PORTRAIT_DUEL else Vector2i(21,13))
	var shrine:=Vector2i(13,13) if n>1 else (Vector2i(6,16) if variant==SiegeVanguardBoard.PORTRAIT_DUEL else Vector2i(20,6))
	if not exact_cell(g.get("extent"),extent) or not exact_cell(g.get("shrine"),shrine):return false
	if not g.get("routes") is Array or g.routes.size()!=n or not g.get("formation_slots") is Array or g.formation_slots.size()!=n:return false
	var routes:Array=[]
	if n==1:routes.append(SiegeVanguardBoard.portrait_route() if variant==SiegeVanguardBoard.PORTRAIT_DUEL else SiegeVanguardBoard.duel_route())
	else:
		var full:=SiegeGrandEconomyBoard.grand_routes()
		for i in ([0,2] if n==2 else [0,1,2,3]):routes.append(full[i])
	for lane in range(n):
		if not g.routes[lane] is Array or g.routes[lane].size()!=routes[lane].size():return false
		for i in range(routes[lane].size()):
			if not exact_cell(g.routes[lane][i],Vector2i(routes[lane][i])):return false
		var slots:Variant=g.formation_slots[lane]
		if not slots is Array or slots.size()!=routes[lane].size()-6:return false
		for i in range(slots.size()):
			if not integer(slots[i],4+i,4+i):return false
	return true
static func score(row:Variant,n:int)->bool:
	return row is Array and row.size()==3 and integer(row[0],0,6) and integer(row[1],0,10*n) and integer(row[2],0,1000000)
static func frame(f:Variant,g:Dictionary)->bool:
	if not geometry(g) or not f is Dictionary or f.get("protocol")!=SiegeVanguardProjection.PROTOCOL or f.get("arena_variant","classic")!=g.get("arena_variant","classic"):return false
	if f.get("support_roster",false)!=g.get("support_roster",false):return false
	var roles:=SiegeVanguardBoard.roster(bool(g.get("support_roster",false)))
	var n:=int(g.team_size);var w:=int(g.extent[0]);var h:=int(g.extent[1])
	if not integer(f.get("team_size"),n,n) or not integer(f.get("team"),0,1) or not integer(f.get("seat"),0,n-1) or not integer(f.get("tick"),0,SiegeVanguardMatch.VANGUARD_TICKS) or not integer(f.get("next_seq"),0,SiegeVanguardMatch.VANGUARD_TICKS*SiegeSharedMatch.ACTIONS_PER_TICK):return false
	if f.get("phase") not in ["build","wave","finished"] or f.get("board_phase") not in ["build","wave","won","lost"] or not integer(f.get("wave"),0,6):return false
	if not integer(f.get("lives"),0,10*n) or not integer(f.get("max_lives"),10*n,10*n) or not integer(f.get("gold"),0,1000000) or not integer(f.get("kills"),0,1000000) or not integer(f.get("build_ticks"),0,SiegeSharedMatch.BUILD_TICKS):return false
	if not f.get("finished") is bool or not integer(f.get("winner"),-2,1) or (bool(f.finished)!=(f.phase=="finished")) or (bool(f.finished)!=(int(f.winner)!=-2)):return false
	if not score(f.get("own_score"),n) or not score(f.get("rival_score"),n) or not integer(f.get("own_combat_ticks"),0,SiegeVanguardMatch.VANGUARD_TICKS) or not integer(f.get("rival_combat_ticks"),0,SiegeVanguardMatch.VANGUARD_TICKS):return false
	if f.has("rival_fighters") or f.has("rival_gold") or f.has("rival_embers") or f.has("shrine_guardian"):return false
	if not f.get("towers") is Array or not f.towers.is_empty() or not f.get("heroes") is Array or not f.heroes.is_empty():return false
	if not f.get("members") is Array or f.members.size()!=n:return false
	for seat in range(n):
		var row=f.members[seat]
		if not row is Dictionary or not integer(row.get("seat"),seat,seat) or not row.get("ready") is bool or not row.get("forfeited") is bool:return false
	for key in ["pending_lanes","active_lanes"]:
		if not f.get(key) is Array or f[key].size()!=n or not f[key].all(func(v):return integer(v,0,128)):return false
	if not f.get("fighters") is Array or f.fighters.size()>n*SiegeVanguardBoard.ROSTER_CAP:return false
	var ids:Dictionary={};var slots:Dictionary={}
	for row in f.fighters:
		if not row is Dictionary or not row.get("kind") is String or not roles.has(row.kind) or not integer(row.get("id"),1,100000) or ids.has(int(row.id)) or not integer(row.get("owner"),0,n-1):return false
		var owner:=int(row.owner);var route:Array=g.routes[owner]
		if not integer(row.get("home"),4,route.size()-3) or slots.has(Vector2i(owner,int(row.home))) or not integer(row.get("level"),1,SiegeVanguardBoard.MAX_LEVEL):return false
		if not number(row.get("hp"),0,100000) or not number(row.get("max_hp"),1,100000) or float(row.hp)>float(row.max_hp)+.02 or not number(row.get("range"),0,4):return false
		if not number(row.get("progress"),0,route.size()-1) or not coord(row.get("at"),w,h) or row.get("mode") not in ["idle","walk","attack","fallen"] or not integer(row.get("pose"),-1,3) or not integer(row.get("face"),-1,1) or int(row.face)==0:return false
		var progress:=float(row.progress);var j:=clampi(floori(progress),0,route.size()-2)
		var p0:=Vector2(float(route[j][0]),float(route[j][1]));var p1:=Vector2(float(route[j+1][0]),float(route[j+1][1]))
		if p0.lerp(p1,clampf(progress-j,0,1)).distance_to(Vector2(float(row.at[0]),float(row.at[1])))>.004:return false
		if owner==int(f.seat):
			if not integer(row.get("forge_cost"),-1,100000) or not integer(row.get("refund"),0,100000):return false
		elif row.has("forge_cost") or row.has("refund"):return false
		ids[int(row.id)]=true;slots[Vector2i(owner,int(row.home))]=true
	if not f.get("enemies") is Array or f.enemies.size()>128:return false
	for row in f.enemies:
		if not row is Dictionary or not row.get("kind") is String or row.kind.length()>40 or not integer(row.get("id"),1,1000000) or not integer(row.get("lane"),0,n-1) or not coord(row.get("at"),w,h) or not number(row.get("progress"),0,64) or not number(row.get("hp"),0,1000000) or not number(row.get("max_hp"),1,1000000) or not number(row.get("shield"),0,1000000) or not row.get("frozen") is bool:return false
	for key in ["projectiles","effects","defeats","arrivals","gate_pulses","pings"]:
		if not f.get(key) is Array or f[key].size()>512:return false
	for row in f.projectiles:
		if not row is Dictionary or not coord(row.get("at"),w,h) or not coord(row.get("target"),w,h) or not coord(row.get("origin"),w,h) or not coord(row.get("previous"),w,h) or not row.get("kind") is String:return false
	for row in f.effects:
		if not row is Dictionary or not coord(row.get("origin"),w,h) or not coord(row.get("target"),w,h) or not row.get("kind") is String or not row.get("color") is String or not number(row.get("time"),0,10) or not number(row.get("duration"),.001,10) or not number(row.get("radius"),0,10):return false
	for row in f.defeats:
		if not row is Dictionary or not row.get("kind") is String or not coord(row.get("at"),w,h) or not integer(row.get("lane"),0,n-1) or not number(row.get("time"),0,10) or not number(row.get("duration"),.001,10) or not row.get("boss") is bool:return false
	for row in f.arrivals:
		if not row is Dictionary or not row.get("kind") is String or not coord(row.get("at"),w,h) or not integer(row.get("lane"),0,n-1) or not number(row.get("time"),0,10):return false
	for row in f.gate_pulses:
		if not row is Array or row.size()!=2 or not integer(row[0],0,n-1) or not number(row[1],0,10):return false
	if f.pings.size()>n:return false
	var ping_seats:Dictionary={}
	for row in f.pings:
		if not row is Dictionary or row.size()!=4 or not integer(row.get("seat"),0,n-1) or ping_seats.has(int(row.seat)) or not integer(row.get("gate"),0,n-1) or row.get("kind") not in SiegeSharedMatch.PING_KINDS or not integer(row.get("left"),1,SiegeSharedMatch.PING_DURATION):return false
		ping_seats[int(row.seat)]=true
	var v=f.get("vanguard")
	if not v is Dictionary or not integer(v.get("workers"),0,SiegeVanguardMatch.WORKER_CAP) or not integer(v.get("embers"),0,SiegeVanguardMatch.EMBER_CAP) or not integer(v.get("capacity"),8,8) or not integer(v.get("owned"),0,8) or not integer(v.get("worker_cost"),-1,300) or not integer(v.get("ember_rate"),70,310) or not integer(v.get("income"),0,SiegeWarEconomyMatch.INCOME_CAP) or not integer(v.get("income_paid"),0,100000):return false
	if not v.get("roles") is Dictionary or v.roles.size()!=roles.size():return false
	for kind in roles:
		if not v.roles.has(kind) or not v.roles[kind] is Dictionary or not integer(v.roles[kind].get("cost"),int(roles[kind].cost),int(roles[kind].cost)):return false
	var wars=f.get("tower_wars")
	if not wars is Dictionary or wars.get("ruleset")!=SiegeVanguardMatch.VANGUARD_RULESET or wars.get("send_currency")!="ember" or wars.get("embers")!=v.embers or wars.get("workers")!=v.workers or not wars.get("available") is bool or not integer(wars.get("next_wave"),1,7) or not integer(wars.get("used"),0,SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT):return false
	for key in ["incoming","outgoing"]:
		if not wars.get(key) is Array or wars[key].size()!=n or not wars[key].all(func(x):return integer(x,0,n*SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT)):return false
	for key in ["prices","unlocks"]:
		if not wars.get(key) is Dictionary or not wars[key].has_all(SiegeTowerWarsMatch.PRICES.keys()):return false
	if not wars.get("last") is Dictionary:return false
	if not wars.get("team_sent") is Array or wars.team_sent.size()!=2 or not wars.team_sent.all(func(x):return integer(x,0,n*(SiegeVanguardBoard.WAVES-1)*SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT)):return false
	if f.has("round_recap"):
		var recap=f.round_recap
		var fields:=["wave","gold_earned","income_earned","embers_earned","team_kills","shrine_lost","fighters_alive","fighters_total"]
		if not recap is Dictionary or recap.size()!=fields.size() or not recap.has_all(fields):return false
		if not integer(recap.wave,1,int(f.wave)) or not integer(recap.gold_earned,0,1000000) or not integer(recap.income_earned,0,SiegeWarEconomyMatch.INCOME_CAP) or float(recap.income_earned)>float(recap.gold_earned) or not integer(recap.embers_earned,0,SiegeVanguardMatch.EMBER_CAP) or not integer(recap.team_kills,0,1000000) or not integer(recap.shrine_lost,0,int(f.max_lives)) or not integer(recap.fighters_total,0,SiegeVanguardBoard.ROSTER_CAP) or not integer(recap.fighters_alive,0,int(recap.fighters_total)):return false
	return true
static func same_score(a:Variant,b:Variant,n:int)->bool:
	if not score(a,n) or not score(b,n):return false
	for i in range(3):
		if int(a[i])!=int(b[i]):return false
	return true

static func result(r:Variant,f:Dictionary)->bool:
	if not r is Dictionary or not f.get("finished",false) or not integer(f.get("team"),0,1) or not integer(f.get("team_size"),1,4):return false
	var n:=int(f.team_size);var side:=int(f.team)
	if n not in [1,2,4] or r.get("support_roster",false)!=f.get("support_roster",false) or r.get("ruleset")!=SiegeVanguardMatch.VANGUARD_RULESET or r.get("arena")!="vanguard" or r.get("arena_variant","classic")!=f.get("arena_variant","classic"):return false
	if not integer(r.get("team_size"),n,n) or not integer(r.get("winner"),-1,1) or int(r.winner)!=int(f.winner) or not integer(r.get("ticks"),int(f.tick),int(f.tick)):return false
	if not r.get("team_scores") is Array or r.team_scores.size()!=2 or not same_score(r.team_scores[side],f.get("own_score"),n) or not same_score(r.team_scores[1-side],f.get("rival_score"),n):return false
	for key in ["team_combat_ticks","team_sent","fighter_hits","fighter_deaths"]:
		if not r.get(key) is Array or r[key].size()!=2:return false
		var limit:int=1000000
		if key=="team_combat_ticks":limit=int(r.ticks)
		elif key=="team_sent":limit=n*(SiegeVanguardBoard.WAVES-1)*SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT
		elif key=="fighter_deaths":limit=n*SiegeVanguardBoard.ROSTER_CAP*SiegeVanguardBoard.WAVES
		if not r[key].all(func(x):return integer(x,0,limit)):return false
	if int(r.team_combat_ticks[side])!=int(f.get("own_combat_ticks",-1)) or int(r.team_combat_ticks[1-side])!=int(f.get("rival_combat_ticks",-1)):return false
	var public_sends=f.get("tower_wars",{}).get("team_sent")
	if not public_sends is Array or public_sends.size()!=2 or int(r.team_sent[side])!=int(public_sends[0]) or int(r.team_sent[1-side])!=int(public_sends[1]):return false
	if f.get("support_roster",false):
		if not r.get("healing_casts") is Array or r.healing_casts.size()!=2 or not r.healing_casts.all(func(x):return integer(x,0,1000000)):return false
	elif r.has("healing_casts"):return false
	var reason=r.get("reason")
	if reason=="invalid_state":return int(r.winner)==-1
	if reason=="team_forfeit":return true
	if reason not in ["battle_complete","combat_time","timeout"]:return false
	if reason=="timeout" and int(r.ticks)!=SiegeVanguardMatch.VANGUARD_TICKS:return false
	for i in range(2):
		if int(r.team_scores[0][i])!=int(r.team_scores[1][i]):return reason!="combat_time" and int(r.winner)==(0 if int(r.team_scores[0][i])>int(r.team_scores[1][i]) else 1)
	if int(r.team_scores[0][0])==SiegeVanguardBoard.WAVES and int(r.team_combat_ticks[0])!=int(r.team_combat_ticks[1]):
		return reason=="combat_time" and int(r.winner)==(0 if int(r.team_combat_ticks[0])<int(r.team_combat_ticks[1]) else 1)
	return reason!="combat_time" and int(r.winner)==-1

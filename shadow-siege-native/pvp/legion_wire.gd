class_name SiegeLegionWire
extends RefCounted
## Exact, independent Legion Camps protocol; never accepts classic/Vanguard
## frames or any extra private data masquerading as a public camp.
const MAX_BYTES:int=120000
const MAX_TICKS:int=3600*30
const W=preload("res://pvp/vanguard_wire.gd")
static func fields(row:Variant,required:Array,optional:Array=[])->bool:
	return row is Dictionary and row.has_all(required) and row.keys().all(func(k):return k in required or k in optional)
static func integer(v:Variant,lo:int,hi:int)->bool:return W.integer(v,lo,hi)
static func number(v:Variant,lo:float,hi:float)->bool:return W.number(v,lo,hi)
static func coord(v:Variant,g:Dictionary)->bool:return W.coord(v,int(g.extent[0]),int(g.extent[1]))
static func max_king_hp(size:int)->int:return 1200 if size==4 else 520
static func room(v:Variant)->bool:return SiegeVanguardLabServer.room_valid(v)
static func geometry(g:Variant)->bool:
	if not fields(g,["protocol","extent","combined","shrine","routes","squares","pads","team_size","rounds"]) or g.protocol!=SiegeLegionProjection.PROTOCOL or not integer(g.team_size,1,4) or int(g.team_size) not in [1,4] or not integer(g.rounds,6,30) or int(g.rounds) not in [6,30]:return false
	var n:=int(g.team_size);var extent:=SiegeLegionGeometry.EXTENT if n==4 else SiegeLegionGeometry.SOLO_EXTENT
	var shrine:=SiegeLegionGeometry.SHRINE if n==4 else SiegeLegionGeometry.SOLO_SHRINE
	if not W.exact_cell(g.extent,extent) or not W.exact_cell(g.combined,Vector2i(extent.x*2+SiegeLegionGeometry.CAMP_GAP,extent.y)) or not W.exact_cell(g.shrine,shrine):return false
	for k in ["routes","squares","pads"]:
		if not g[k] is Array or g[k].size()!=n:return false
	var routes:Array=SiegeLegionGeometry.routes() if n==4 else [SiegeLegionGeometry.duel_route()]
	for seat in range(n):
		var square:=SiegeLegionGeometry.sector(seat);var expected:=[square.position.x,square.position.y,13,13]
		if not g.squares[seat] is Array or g.squares[seat].size()!=4:return false
		for j in range(4):
			if not integer(g.squares[seat][j],expected[j],expected[j]):return false
		var pads:=SiegeLegionGeometry.pads(seat) if n==4 else SiegeLegionGeometry.duel_pads()
		for pair in [[g.routes[seat],routes[seat]],[g.pads[seat],pads]]:
			if not pair[0] is Array or pair[0].size()!=pair[1].size():return false
			for j in range(pair[1].size()):
				if not W.exact_cell(pair[0][j],Vector2i(pair[1][j])):return false
	return true
static func score(v:Variant,rounds:int,size:int)->bool:
	return v is Array and v.size()==3 and integer(v[0],0,rounds) and integer(v[1],0,max_king_hp(size)) and integer(v[2],0,1000000)
static func fighter(r:Variant,g:Dictionary,private:bool)->bool:
	var keys:=["id","owner","kind","home","at","progress","level","hp","max_hp","range","mode","pose","face","pad"]
	if private:keys.append_array(["forge_cost","refund"])
	else:keys.append("deploying")
	if not fields(r,keys) or not integer(r.owner,0,int(g.team_size)-1) or not integer(r.id,1,1000000) or r.kind not in SiegeLegionDraft.POOL:return false
	var owner:=int(r.owner);var route:Array=g.routes[owner]
	if not integer(r.pad,0,g.pads[owner].size()-1) or not integer(r.home,4,route.size()-3) or not integer(r.level,1,SiegeVanguardBoard.MAX_LEVEL) or not coord(r.at,g) or not number(r.progress,0,route.size()-1) or not number(r.hp,0,100000) or not number(r.max_hp,1,100000) or float(r.hp)>float(r.max_hp)+.02 or not number(r.range,0,4):return false
	if r.mode not in ["idle","walk","attack","fallen"] or not integer(r.pose,-1,3) or not integer(r.face,-1,1) or int(r.face)==0:return false
	return integer(r.forge_cost,-1,100000) and integer(r.refund,0,100000) if private else r.deploying is bool
static func camp(c:Variant,g:Dictionary,side:int,f:Dictionary)->bool:
	var n:=int(g.team_size)
	if not fields(c,["tick","team","team_size","seat","wave","phase","board_phase","lives","max_lives","score","members","fighters","enemies","projectiles","effects","defeats","arrivals","gate_pulses","towers","heroes","pings","king_upgrades","king_pose","king_attacks","king_damage_taken","finished"]):return false
	if not integer(c.tick,int(f.tick),int(f.tick)) or not integer(c.team,side,side) or not integer(c.team_size,n,n) or not integer(c.seat,0,0) or c.phase!=f.phase or c.finished!=f.finished or c.board_phase not in ["build","wave","won","lost"]:return false
	if not integer(c.wave,0,int(g.rounds)) or not score(c.score,int(g.rounds),n) or not fields(c.king_upgrades,["attack","health","regen"]) or not c.king_upgrades.values().all(func(k):return integer(k,0,5)):return false
	var expected_hp:=(800 if n==4 else 320)+(80 if n==4 else 40)*int(c.king_upgrades.health)
	if not integer(c.max_lives,expected_hp,expected_hp) or not integer(c.lives,0,int(c.max_lives)) or int(c.score[1])!=int(c.lives) or not integer(c.king_pose,0,3) or not integer(c.king_attacks,0,1000000) or not integer(c.king_damage_taken,0,1000000):return false
	for k in ["towers","heroes","pings"]:
		if not c[k] is Array or not c[k].is_empty():return false
	if not c.members is Array or c.members.size()!=n:return false
	for seat in range(n):
		var r=c.members[seat]
		if not fields(r,["seat","ready","forfeited"]) or not integer(r.seat,seat,seat) or not r.ready is bool or not r.forfeited is bool:return false
	if not c.fighters is Array or c.fighters.size()>8*n:return false
	var seen:Dictionary={};var pads:Dictionary={}
	for r in c.fighters:
		if not fighter(r,g,false) or seen.has(int(r.id)) or pads.has(Vector2i(int(r.owner),int(r.pad))):return false
		seen[int(r.id)]=true;pads[Vector2i(int(r.owner),int(r.pad))]=true
	if not c.enemies is Array or c.enemies.size()>64*n:return false
	for r in c.enemies:
		if not fields(r,["id","kind","lane","at","progress","hp","max_hp","shield","frozen"],["sent","ritual_pose","ritual_left"]) or not r.kind is String or r.kind.length()>40 or not integer(r.id,1,1000000) or not integer(r.lane,0,n-1) or not coord(r.at,g) or not number(r.progress,0,g.routes[int(r.lane)].size()-1) or not number(r.hp,0,1000000) or not number(r.max_hp,1,1000000) or not number(r.shield,0,1000000) or not r.frozen is bool:return false
	for k in ["projectiles","effects","defeats","arrivals","gate_pulses"]:
		if not c[k] is Array or c[k].size()>512:return false
	for r in c.projectiles:
		if not fields(r,["at","previous","kind","target","origin"]) or not r.kind is String or not [r.at,r.previous,r.target,r.origin].all(func(p):return coord(p,g)):return false
	for r in c.effects:
		if not fields(r,["origin","target","kind","color","time","duration","radius"],["loss"]) or not coord(r.origin,g) or not coord(r.target,g) or not r.kind is String or not r.color is String or not number(r.time,0,10) or not number(r.duration,.001,10) or not number(r.radius,0,10):return false
	for r in c.defeats:
		if not fields(r,["id","kind","at","lane","time","duration","boss"]) or not r.kind is String or not coord(r.at,g) or not integer(r.lane,0,n-1) or not number(r.time,0,10) or not number(r.duration,.001,10) or not r.boss is bool:return false
	for r in c.arrivals:
		if not fields(r,["id","kind","at","lane","time"]) or not r.kind is String or not coord(r.at,g) or not integer(r.lane,0,n-1) or not number(r.time,0,10):return false
	for r in c.gate_pulses:
		if not r is Array or r.size()!=2 or not integer(r[0],0,n-1) or not number(r[1],0,10):return false
	return true
static func frame(f:Variant,g:Dictionary)->bool:
	var n:=int(g.get("team_size",0))
	if n not in [1,4]:return false
	if not fields(f,["protocol","tick","phase","finished","team","seat","rounds","wave","policy","build_ticks","ready","next_seq","gold","lumber","workers","worker_cost","lumber_rate","income","choices","own_fighters","raid","king_upgrade_prices","camps","winner"],["round_recap"]) or f.protocol!=SiegeLegionProjection.PROTOCOL:return false
	if not integer(f.rounds,int(g.rounds),int(g.rounds)) or not integer(f.tick,0,MAX_TICKS) or f.phase not in ["build","wave","finished"] or not f.finished is bool or f.finished!=(f.phase=="finished") or not integer(f.winner,-2,1) or f.finished!=(int(f.winner)!=-2):return false
	if not integer(f.team,0,1) or not integer(f.seat,0,n-1) or not integer(f.wave,0,int(g.rounds)) or not f.policy is String or not SiegeLegionDraft.valid_policy(f.policy) or not integer(f.build_ticks,0,SiegeSharedMatch.BUILD_TICKS) or not f.ready is bool or not integer(f.next_seq,0,MAX_TICKS*SiegeSharedMatch.ACTIONS_PER_TICK):return false
	if not integer(f.gold,0,1000000) or not integer(f.lumber,0,SiegeVanguardMatch.EMBER_CAP) or not integer(f.workers,0,SiegeVanguardMatch.WORKER_CAP) or not integer(f.lumber_rate,2+3*int(f.workers),2+3*int(f.workers)) or not integer(f.worker_cost,-1,300) or not integer(f.income,0,SiegeWarEconomyMatch.INCOME_CAP):return false
	if not f.choices is Array or f.choices.size()!=(5 if f.policy=="random" else 12):return false
	var choices:Dictionary={}
	for k in f.choices:
		if k not in SiegeLegionDraft.POOL or choices.has(k):return false
		choices[k]=true
	if not f.camps is Array or f.camps.size()!=2 or not camp(f.camps[0],g,0,f) or not camp(f.camps[1],g,1,f):return false
	if f.has("round_recap") and not recap(f.round_recap,f):return false
	var own:Dictionary=f.camps[int(f.team)]
	if int(own.wave)!=int(f.wave) or own.members[int(f.seat)].ready!=f.ready:return false
	if not f.own_fighters is Array or f.own_fighters.size()>8:return false
	var actual:Array=own.fighters.filter(func(r):return int(r.owner)==int(f.seat))
	if f.own_fighters.size()!=actual.size():return false
	for r in f.own_fighters:
		if not fighter(r,g,true) or int(r.owner)!=int(f.seat):return false
		var matches:=actual.filter(func(a):return int(a.id)==int(r.id))
		if matches.size()!=1:return false
		var public_copy:Dictionary=matches[0].duplicate();public_copy.erase("deploying")
		var private_copy:Dictionary=r.duplicate();private_copy.erase("forge_cost");private_copy.erase("refund")
		if public_copy!=private_copy:return false
		actual.erase(matches[0])
	if not fields(f.king_upgrade_prices,["attack","health","regen"]):return false
	for k in own.king_upgrades:
		var expected:=-1 if int(own.king_upgrades[k])>=5 else 100+20*int(own.king_upgrades[k])
		if not integer(f.king_upgrade_prices[k],expected,expected):return false
	var raid=f.raid
	if not fields(raid,["available","next_wave","prices","unlocks","used","last","own_sent"]) or not raid.available is bool or not integer(raid.next_wave,1,int(g.rounds)+1) or not integer(raid.used,0,SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT) or not integer(raid.own_sent,0,n*int(g.rounds)*SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT):return false
	if not fields(raid.prices,SiegeTowerWarsMatch.PRICES.keys()) or not fields(raid.unlocks,SiegeTowerWarsMatch.UNLOCK_WAVE.keys()):return false
	for k in SiegeTowerWarsMatch.PRICES:
		if not integer(raid.prices[k],SiegeTowerWarsMatch.PRICES[k],SiegeTowerWarsMatch.PRICES[k]) or not integer(raid.unlocks[k],SiegeTowerWarsMatch.UNLOCK_WAVE[k],SiegeTowerWarsMatch.UNLOCK_WAVE[k]):return false
	if not raid.last is Dictionary:return false
	if not raid.last.is_empty():
		if not fields(raid.last,["wave","kind","gate","cost"]) or raid.last.kind not in SiegeTowerWarsMatch.PRICES or not integer(raid.last.wave,2,int(g.rounds)) or not integer(raid.last.gate,0,n-1) or not integer(raid.last.cost,SiegeTowerWarsMatch.PRICES[raid.last.kind],SiegeTowerWarsMatch.PRICES[raid.last.kind]):return false
	return true
## Opt-in extension; an old frame without the field is still valid.
static func recap(r:Variant,f:Dictionary)->bool:
	if not r is Dictionary:return false
	if r.is_empty():return true
	if not fields(r,["wave","gold_earned","income_earned","lumber_earned","team_kills","lane_leaks","team_leaks","king_damage","fighters_alive","fighters_total"]):return false
	var n:=int(f.camps[0].team_size)
	var last_wave:=int(f.wave)-(1 if f.phase=="wave" else 0)
	return integer(r.wave,1,last_wave) and integer(r.gold_earned,0,1000000) and integer(r.income_earned,0,SiegeWarEconomyMatch.INCOME_CAP) and int(r.income_earned)<=int(r.gold_earned) and integer(r.lumber_earned,0,SiegeVanguardMatch.EMBER_CAP) and integer(r.team_kills,0,64*n) and integer(r.team_leaks,0,64*n) and integer(r.lane_leaks,0,mini(64,int(r.team_leaks))) and integer(r.king_damage,0,1000000) and integer(r.fighters_total,0,SiegeVanguardBoard.ROSTER_CAP) and integer(r.fighters_alive,0,int(r.fighters_total))
static func result(r:Variant,f:Dictionary)->bool:
	var n:=int(f.camps[0].team_size)
	if n not in [1,4]:return false
	if not r is Dictionary or not f.finished or r.get("ruleset")!=SiegeLegionMatch.LEGION_RULESET or r.get("arena")!=("legion-camps" if n==4 else "legion-duel") or r.get("draft_policy")!=f.policy or not integer(r.get("rounds"),int(f.rounds),int(f.rounds)) or not integer(r.get("team_size"),n,n) or not integer(r.get("winner"),int(f.winner),int(f.winner)) or not integer(r.get("ticks"),int(f.tick),int(f.tick)):return false
	if not r.get("team_scores") is Array or r.team_scores.size()!=2:return false
	for side in range(2):
		if not score(r.team_scores[side],int(f.rounds),n) or r.team_scores[side]!=f.camps[side].score:return false
	for k in ["king_attacks","king_damage_taken","fighter_hits","fighter_deaths","team_sent","team_combat_ticks"]:
		if not r.get(k) is Array or r[k].size()!=2 or not r[k].all(func(v):return integer(v,0,1000000)):return false
	return r.reason in ["team_forfeit","timeout","battle_complete","combat_time","invalid_state"]

## The host's atomic receipt proves the exact paid cost even while
## periodic worker production changes the following HUD frame.
static func raid_receipt(r:Variant,size:int,seat:int,rounds:int)->bool:
	if size not in [1,4] or not fields(r,["seat","wave","kind","gate","cost","lumber_before","lumber_after"]):return false
	if not integer(r.seat,seat,seat) or not integer(r.wave,2,rounds) or r.kind not in SiegeTowerWarsMatch.PRICES or not integer(r.gate,0,size-1):return false
	var cost:=int(SiegeTowerWarsMatch.PRICES[r.kind])
	return integer(r.cost,cost,cost) and integer(r.lumber_before,cost,SiegeVanguardMatch.EMBER_CAP) and integer(r.lumber_after,0,SiegeVanguardMatch.EMBER_CAP) and int(r.lumber_before)-int(r.lumber_after)==cost

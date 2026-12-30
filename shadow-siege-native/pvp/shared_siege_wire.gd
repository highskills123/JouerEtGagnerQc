class_name SiegeSharedWire
extends RefCounted
## Validate every rendered lab frame before a mobile view can read it.
## Authenticated remote data is still data, not trusted Godot objects.
const KINDS:Array[String]=["scout","swift","armor","healer","hound","shield","warden","scarab","sovereign"]
const CUES:Array[String]=["deploy","upgrade"]
static func number(v:Variant,lo:float,hi:float)->bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)>=lo and float(v)<=hi
static func integer(v:Variant,lo:int,hi:int)->bool:return number(v,lo,hi) and floorf(float(v))==float(v)
static func point(v:Variant,extent:Array,exact:bool=false,margin:float=0.0)->bool:
	if not v is Array or v.size()!=2:return false
	if exact:return integer(v[0],0,int(extent[0])-1) and integer(v[1],0,int(extent[1])-1)
	return number(v[0],-margin,float(extent[0])-1+margin) and number(v[1],-margin,float(extent[1])-1+margin)
static func short_string(v:Variant,max_len:int=48)->bool:return v is String and not v.is_empty() and v.length()<=max_len
static func player_name(v:Variant)->bool:
	if not v is String or v.length()<3 or v.length()>20 or v.strip_edges()!=v:return false
	for i in range(v.length()):
		var c:int=v.unicode_at(i)
		if not (c>=48 and c<=57 or c>=65 and c<=90 or c>=97 and c<=122 or c in [32,45,95]):return false
	return true
static func private_room(v:Variant)->bool:
	if not v is Dictionary or v.size()!=6+int(v.has("marathon"))+int(v.has("economy"))+int(v.has("grand_economy")) or not SiegeSharedPrivateRoom.valid_code(v.get("code")) or not integer(v.get("team_size"),2,4) or int(v.team_size) not in [2,4] or not v.get("grand") is bool or (v.grand and int(v.team_size)!=4) or not v.get("full") is bool or not v.get("can_start") is bool:return false
	if v.has("marathon") and (not v.marathon is bool or not v.marathon or not v.grand):return false
	if v.has("economy") and (not v.economy is bool or not v.economy or v.grand or v.has("marathon")):return false
	if v.has("grand_economy") and (not v.grand_economy is bool or not v.grand_economy or not v.grand or int(v.team_size)!=4 or v.has("marathon") or v.has("economy")):return false
	var count:=int(v.team_size)
	if not v.get("members") is Array or v.members.size()!=2*count:return false
	var mine:=0;var hosts:=0;var filled:=0;var i:=0;var own_host:=false
	for row in v.members:
		if not row is Dictionary or row.size()!=5 or not integer(row.get("team"),i/count,i/count) or not integer(row.get("seat"),i%count,i%count) or not row.get("name") is String or not row.get("host") is bool or not row.get("you") is bool:return false
		i+=1
		if row.name.is_empty():
			if row.host or row.you:return false
		else:
			if not player_name(row.name):return false
			filled+=1
		if row.host:hosts+=1
		if row.you:mine+=1;own_host=row.host
	return mine==1 and hosts==1 and v.full==(filled==2*count) and v.can_start==(v.full and own_host)
static func id(v:Variant)->bool:return integer(v,1,100000)
static func counts(v:Variant,size:int,hi:int)->bool:
	if not v is Array or v.size()!=size:return false
	for x in v:
		if not integer(x,0,hi):return false
	return true
static func score(v:Variant,max_lives:int,max_waves:int=3)->bool:
	return v is Array and v.size()==3 and integer(v[0],0,max_waves) and integer(v[1],0,max_lives) and integer(v[2],0,100000)
static func geometry(g:Variant,size:int)->bool:
	if size not in [2,4] or not g is Dictionary or g.get("protocol")!=SiegeSharedProjection.PROTOCOL or not integer(g.get("team_size"),size,size) or not short_string(g.get("name")) or not g.get("extent") is Array or not g.get("routes") is Array:return false
	var marathon:bool=g.name==SiegeGrandMarathonBoard.MARATHON_NAME
	var grand_economy:bool=g.name==SiegeGrandEconomyBoard.GRAND_ECONOMY_NAME
	var economy:bool=g.name==SiegeWarEconomyBoard.ECONOMY_NAME or grand_economy
	var grand:bool=g.name==SiegeGrandSharedBoard.GRAND_NAME or marathon or grand_economy
	if grand and size!=4:return false
	var extent:=[27,27] if grand else ([17,13] if size==2 else [21,21])
	if g.extent.size()!=2 or not integer(g.extent[0],extent[0],extent[0]) or not integer(g.extent[1],extent[1],extent[1]) or g.routes.size()!=size:return false
	var waves:=8 if marathon or grand_economy else (6 if economy else 3)
	if not integer(g.get("max_lives"),size*10,size*10) or not integer(g.get("waves"),waves,waves):return false
	var shrine=g.get("shrine");var sx:=int((extent[0]-1)/2);var sy:=int((extent[1]-1)/2)
	if not point(shrine,extent,true) or int(shrine[0])!=sx or int(shrine[1])!=sy:return false
	var entrances:Dictionary={};var length:=-1
	for route in g.routes:
		if not route is Array or route.size()<2 or route.size()>80 or (length>=0 and route.size()!=length):return false
		length=route.size()
		var seen:Dictionary={}
		for p in route:
			if not point(p,extent,true):return false
			var cell:=Vector2i(int(p[0]),int(p[1]))
			if seen.has(cell):return false
			seen[cell]=true
		if route[-1]!=shrine:return false
		var entry:=Vector2i(int(route[0][0]),int(route[0][1]))
		if entrances.has(entry) or (entry.x not in [0,int(extent[0])-1] and entry.y not in [0,int(extent[1])-1]):return false
		entrances[entry]=true
		for i in range(1,route.size()):
			if absf(float(route[i][0])-float(route[i-1][0]))+absf(float(route[i][1])-float(route[i-1][1]))!=1.0:return false
	return true
static func frame(s:Variant,g:Dictionary)->bool:
	if not s is Dictionary or s.get("protocol")!=SiegeSharedProjection.PROTOCOL or not integer(s.get("team_size"),2,4) or int(s.team_size) not in [2,4]:return false
	var size:=int(s.team_size);var extent:Array=g.get("extent",[])
	var marathon:bool=g.get("name")==SiegeGrandMarathonBoard.MARATHON_NAME
	var grand_economy:bool=g.get("name")==SiegeGrandEconomyBoard.GRAND_ECONOMY_NAME
	var grand:bool=g.get("name")==SiegeGrandSharedBoard.GRAND_NAME or marathon or grand_economy
	var economy:bool=g.get("name")==SiegeWarEconomyBoard.ECONOMY_NAME or grand_economy
	var waves:=8 if marathon or grand_economy else (6 if economy else 3)
	var tick_limit:=SiegeGrandEconomyMatch.GRAND_ECONOMY_TICKS if grand_economy else (SiegeSharedMatch.MARATHON_MAX_TICKS if marathon else (SiegeWarEconomyMatch.ECONOMY_TICKS if economy else SiegeSharedMatch.MAX_TICKS))
	if marathon and (not s.get("marathon") is bool or not s.marathon or s.has("tower_wars")):return false
	if not marathon and s.has("marathon"):return false
	if grand and (not s.get("grand") is bool or not s.grand):return false
	if not grand and s.has("grand"):return false
	if extent.size()!=2 or g.get("team_size")!=size or not integer(s.get("seat"),0,size-1) or not integer(s.get("team"),0,1) or not integer(s.get("tick"),0,tick_limit) or not integer(s.get("next_seq"),0,tick_limit*SiegeSharedMatch.ACTIONS_PER_TICK):return false
	if s.get("phase") not in ["build","wave","finished"] or s.get("board_phase") not in ["build","wave","won","lost"] or not s.get("finished") is bool or s.finished!=(s.phase=="finished"):return false
	if not integer(s.get("winner"),-2,1) or (s.finished and int(s.winner)==-2) or (not s.finished and int(s.winner)!=-2):return false
	if not integer(s.get("wave"),0,waves) or not integer(s.get("gold"),0,1000000) or not integer(s.get("max_lives"),size*10,size*10) or not integer(s.get("lives"),0,size*10) or not integer(s.get("kills"),0,100000) or not integer(s.get("build_ticks"),0,SiegeSharedMatch.BUILD_TICKS):return false
	if not integer(s.get("own_combat_ticks"),0,int(s.tick)) or not integer(s.get("rival_combat_ticks"),0,int(s.tick)):return false
	if not counts(s.get("pending_lanes"),size,128) or not counts(s.get("active_lanes"),size,128) or not score(s.get("own_score"),size*10,waves) or not score(s.get("rival_score"),size*10,waves):return false
	var cleared:=int(s.wave) if s.board_phase in ["build","won"] else maxi(0,int(s.wave)-1)
	if int(s.own_score[0])!=cleared or int(s.own_score[1])!=int(s.lives) or int(s.own_score[2])!=int(s.kills):return false
	if not s.get("members") is Array or s.members.size()!=size:return false
	var seen_members:Dictionary={}
	for row in s.members:
		if not row is Dictionary or not integer(row.get("seat"),0,size-1) or seen_members.has(int(row.seat)) or not row.get("ready") is bool or not row.get("forfeited") is bool or not integer(row.get("offline_ticks",0),0,SiegeRankedServer.RECONNECT_TICKS):return false
		if row.has("name") and not player_name(row.name):return false
		seen_members[int(row.seat)]=true
	var road:Dictionary={}
	for route in g.routes:
		for p in route:road[Vector2i(int(p[0]),int(p[1]))]=true
	if not s.get("towers") is Array or s.towers.size()>size*SiegeSharedBoard.PLAYER_TOWER_CAP:return false
	var seen_cells:Dictionary={};var seen_ids:Dictionary={};var owner_counts:Array[int]=[];owner_counts.resize(size);owner_counts.fill(0)
	for t in s.towers:
		if not t is Dictionary or not id(t.get("id")) or seen_ids.has(int(t.id)) or not integer(t.get("owner"),0,size-1) or not point(t.get("cell"),extent,true) or t.get("kind") not in SiegeRankedDuel.KIT or not integer(t.get("level"),1,5) or t.get("priority") not in SiegeBattle.PRIORITIES or not integer(t.get("pose"),-1,3) or (not integer(t.get("face"),-1,1) or int(t.face)==0) or not number(t.get("range"),0.0,12.0):return false
		var cell:=Vector2i(int(t.cell[0]),int(t.cell[1]))
		if seen_cells.has(cell) or road.has(cell):return false
		seen_cells[cell]=true;seen_ids[int(t.id)]=true
		owner_counts[int(t.owner)]+=1
		if owner_counts[int(t.owner)]>SiegeSharedBoard.PLAYER_TOWER_CAP:return false
		if int(t.owner)==int(s.seat):
			if not integer(t.get("upgrade_cost"),-1,100000) or not integer(t.get("sell_value"),0,100000):return false
		elif t.has("upgrade_cost") or t.has("sell_value"):return false
		if t.has("cue"):
			var cue=t.cue
			if not cue is Array or cue.size()!=2 or cue[0] not in CUES or not number(cue[1],0.0,SiegeBattle.GUARDIAN_CUE_TIME):return false
	if not s.get("enemies") is Array or s.enemies.size()>128:return false
	seen_ids.clear()
	for e in s.enemies:
		if not e is Dictionary or not id(e.get("id")) or seen_ids.has(int(e.id)) or e.get("kind") not in KINDS or not integer(e.get("lane"),0,size-1) or not point(e.get("at"),extent) or not number(e.get("max_hp"),1.0,1000000.0) or not number(e.get("hp"),0.0,float(e.max_hp)+.02) or not number(e.get("shield"),0.0,1000000.0) or not e.get("frozen") is bool or not number(e.get("progress"),0.0,g.routes[int(e.lane)].size()-1+.001):return false
		seen_ids[int(e.id)]=true
		if e.has("sent") and (not e.sent is bool or not s.has("tower_wars")):return false
		if e.kind=="sovereign" and (not integer(e.get("ritual_pose"),-1,3) or not number(e.get("ritual_left"),0.0,3.0)):return false
	if not s.get("projectiles") is Array or s.projectiles.size()>256:return false
	for p in s.projectiles:
		if not p is Dictionary or p.get("kind") not in ["spirit","frost","flame"]:return false
		for key in ["at","previous","origin","target"]:
			if not point(p.get(key),extent,false,2.0):return false
	if not s.get("effects") is Array or s.effects.size()>96:return false
	for fx in s.effects:
		if not fx is Dictionary or not short_string(fx.get("kind")) or not point(fx.get("origin"),extent,false,2.0) or not point(fx.get("target"),extent,false,2.0) or not number(fx.get("duration"),.01,20.0) or not number(fx.get("time"),0.0,float(fx.duration)+.001) or not number(fx.get("radius"),0.0,12.0) or not short_string(fx.get("color"),8):return false
		if fx.has("loss") and (fx.kind!="shrine_hit" or not integer(fx.loss,1,size*10)):return false
	for key in ["defeats","arrivals"]:
		var rows=s.get(key)
		if not rows is Array or rows.size()>(40 if key=="defeats" else 3):return false
		for fx in rows:
			if not fx is Dictionary or not id(fx.get("id")) or fx.get("kind") not in KINDS or not point(fx.get("at"),extent) or not integer(fx.get("lane"),0,size-1) or not number(fx.get("time"),0.0,2.0):return false
			if key=="defeats" and (not fx.get("boss") is bool or not number(fx.get("duration"),.01,2.0)):return false
	if not s.get("gate_pulses") is Array or s.gate_pulses.size()>size:return false
	var gates:Dictionary={}
	for gate in s.gate_pulses:
		if not gate is Array or gate.size()!=2 or not integer(gate[0],0,size-1) or gates.has(int(gate[0])) or not number(gate[1],0.0,1.0):return false
		gates[int(gate[0])]=true
	var guard=s.get("shrine_guardian")
	if not guard is Dictionary or not point(guard.get("at"),extent) or not integer(guard.get("pose"),-1,3) or (not integer(guard.get("face"),-1,1) or int(guard.face)==0):return false
	# Optional capability keeps the existing shared-v2 wire compatible
	# with older clients; no client should display malformed pings.
	if s.has("pings"):
		if not s.pings is Array or s.pings.size()>size:return false
		var ping_seats:Dictionary={}
		for p in s.pings:
			if not p is Dictionary or p.size()!=4 or not integer(p.get("seat"),0,size-1) or ping_seats.has(int(p.seat)) or p.get("kind") not in SiegeSharedMatch.PING_KINDS or not integer(p.get("gate"),0,size-1) or not integer(p.get("left"),1,SiegeSharedMatch.PING_DURATION):return false
			ping_seats[int(p.seat)]=true
	if economy and not s.has("tower_wars"):return false
	if s.has("tower_wars") and not wars_view(s.tower_wars,size,economy,grand_economy):return false
	return JSON.stringify(s).to_utf8_buffer().size()<SiegeSharedProjection.MAX_FRAME_BYTES
static func wars_view(view:Variant,size:int,economy:bool=false,grand_economy:bool=false)->bool:
	if grand_economy and (not economy or size!=4):return false
	var waves:=8 if grand_economy else (6 if economy else 3)
	var ruleset:=SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET if grand_economy else (SiegeWarEconomyMatch.ECONOMY_RULESET if economy else SiegeTowerWarsMatch.RULESET)
	if not view is Dictionary or view.get("ruleset")!=ruleset or not view.get("available") is bool or not integer(view.get("next_wave"),1,waves+1) or not integer(view.get("used"),0,SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT) or not view.get("prices") is Dictionary or view.prices.size()!=SiegeTowerWarsMatch.PRICES.size():return false
	for kind in SiegeTowerWarsMatch.PRICES:
		var price:=int(SiegeTowerWarsMatch.PRICES[kind])
		if not integer(view.prices.get(kind),price,price):return false
	if not view.get("unlocks") is Dictionary or view.unlocks.size()!=SiegeTowerWarsMatch.UNLOCK_WAVE.size():return false
	for kind in SiegeTowerWarsMatch.UNLOCK_WAVE:
		var wave:int=SiegeTowerWarsMatch.UNLOCK_WAVE[kind]
		if not integer(view.unlocks.get(kind),wave,wave):return false
	if economy:
		if view.size()!=14 or not integer(view.get("income"),0,SiegeWarEconomyMatch.INCOME_CAP) or not integer(view.get("income_paid"),0,(waves-1)*SiegeWarEconomyMatch.INCOME_CAP) or not integer(view.get("income_cap"),SiegeWarEconomyMatch.INCOME_CAP,SiegeWarEconomyMatch.INCOME_CAP) or not view.get("income_steps") is Dictionary or view.income_steps.size()!=SiegeWarEconomyMatch.INCOME_STEP.size():return false
		for kind in SiegeWarEconomyMatch.INCOME_STEP:
			var gain:int=SiegeWarEconomyMatch.INCOME_STEP[kind]
			if not integer(view.income_steps.get(kind),gain,gain):return false
	elif view.has("income") or view.has("income_paid") or view.has("income_cap") or view.has("income_steps"):return false
	if not counts(view.get("team_sent"),2,size*(waves-1)*2) or not view.get("last") is Dictionary:return false
	for key in ["incoming","outgoing"]:
		var lanes=view.get(key)
		if not counts(lanes,size,size*2):return false
		var total:int=0
		for v in lanes:total+=int(v)
		if total>size*2:return false
	if not view.last.is_empty():
		var last:Dictionary=view.last
		if not integer(last.get("wave"),2,waves) or not integer(last.get("gate"),0,size-1) or last.get("kind") not in SiegeTowerWarsMatch.PRICES or not integer(last.get("cost"),int(view.prices[last.kind]),int(view.prices[last.kind])):return false
	return true
static func result(r:Variant,s:Dictionary)->bool:
	if not r is Dictionary or not s.get("finished",false) or r.get("team_size")!=s.team_size or r.get("winner")!=s.winner or r.get("ticks")!=s.tick or r.get("reason") not in ["battle_complete","combat_time","timeout","team_forfeit","invalid_state"] or not r.get("team_scores") is Array or r.team_scores.size()!=2:return false
	if not counts(r.get("team_combat_ticks"),2,int(s.tick)):return false
	var side:=int(s.team)
	if r.team_scores[side]!=s.own_score or r.team_scores[1-side]!=s.rival_score or r.team_combat_ticks[side]!=s.own_combat_ticks or r.team_combat_ticks[1-side]!=s.rival_combat_ticks:return false
	var grand_economy:bool=r.get("ruleset")==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET
	if grand_economy and (not s.get("grand",false) or int(s.team_size)!=4 or s.get("marathon",false)):return false
	if s.get("grand",false) and r.get("arena")!=("grand_economy" if grand_economy else ("grand_marathon" if s.get("marathon",false) else "grand")):return false
	if not s.get("grand",false) and r.has("arena"):return false
	var economy:bool=r.get("ruleset")==SiegeWarEconomyMatch.ECONOMY_RULESET or grand_economy
	var wars:bool=r.get("ruleset")==SiegeTowerWarsMatch.RULESET or economy
	if wars:
		if not s.has("tower_wars") or r.ruleset!=s.tower_wars.get("ruleset") or not counts(r.get("team_sent"),2,int(s.team_size)*(14 if grand_economy else (10 if economy else 4))) or r.team_sent[side]!=s.tower_wars.team_sent[0] or r.team_sent[1-side]!=s.tower_wars.team_sent[1]:return false
	elif s.has("tower_wars"):return false
	if r.reason=="combat_time":
		var equal:bool=int(s.own_score[0])==int(s.rival_score[0]) and int(s.own_score[1])==int(s.rival_score[1]) if wars else s.own_score==s.rival_score
		if not equal or int(s.own_score[0])!=(8 if s.get("marathon",false) or grand_economy else (6 if economy else 3)) or r.team_combat_ticks[0]==r.team_combat_ticks[1] or int(r.winner)!=(0 if r.team_combat_ticks[0]<r.team_combat_ticks[1] else 1):return false
	return true

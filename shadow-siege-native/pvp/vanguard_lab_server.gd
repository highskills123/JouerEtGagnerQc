class_name SiegeVanguardLabServer
extends SiegeRankedServer
## Private authenticated loopback-only competitive Vanguard test host.
## Distinct room code, selected teams, exact 1/2/4 roster; no ranked RP.
const VANGUARD_PROTOCOL:String=SiegeVanguardProjection.PROTOCOL
var vanguard_queue:Dictionary={}
var vanguard_matches:Dictionary={}
var competitive_queue:Dictionary={}
var competitive_ladder:SiegeVanguardLadder
# Explicit host-side capability before bind. Existing private labs remain
# exactly unranked; clients cannot toggle the capability.
func enable_competitive_lab()->bool:
	if tcp.is_listening() or not peers.is_empty():return false
	var candidate:=SiegeVanguardLadder.new(ladder,ladder.path+".vanguard-elo")
	if not candidate.healthy:return false
	competitive_ladder=candidate;return true
func competitive_enabled()->bool:return competitive_ladder!=null and competitive_ladder.healthy
func send_to(id:int,payload:Dictionary)->void:
	if payload.get("event") in ["registered","authenticated"]:
		payload=payload.duplicate()
		for key in ["arena_rulesets","ranked_mixed","ranked_forge","ranked_clockwork","queue_status","team_modes","team_mixed","team_party"]:payload.erase(key)
		payload["vanguard_protocol"]=VANGUARD_PROTOCOL;payload["vanguard_portrait"]=true;payload["vanguard_foundry"]=true
		if competitive_enabled():payload["vanguard_ranked_lab"]=true
	super(id,payload)
func stop()->void:
	vanguard_queue.clear();competitive_queue.clear();vanguard_matches.clear();super()
static func room_valid(v:Variant)->bool:
	if not v is String or v.length()<4 or v.length()>12:return false
	for c in v:
		if c not in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789":return false
	return true
static func variant_valid(variant:Variant,size:int)->bool:
	return variant is String and (variant=="classic" or (variant==SiegeVanguardBoard.PORTRAIT_DUEL and size==1))
## Foundry is a negotiated private-only extension, never part of Season 1.
static func private_variant_valid(variant:Variant,size:int)->bool:return SiegeVanguardBoard.valid_variant(size,variant)
static func peer_can_play_variant(p:Dictionary,variant:String)->bool:
	return variant!=SiegeVanguardBoard.FOUNDRY_DUEL or p.get("vanguard_foundry_enabled",false)==true
func vanguard_match_for(account:String)->String:
	for mid in vanguard_matches:
		if account in vanguard_matches[mid].accounts:return str(mid)
	return ""
func room_active(code:String)->bool:
	return vanguard_matches.values().any(func(row):return row.code==code)
func vanguard_peer(row:Dictionary,seat:int)->int:
	if row.offline.has(seat) or row.game.forfeited.has(seat):return -1
	var peer:=peer_for(row.accounts[seat])
	return peer if peer>=0 and peers[peer].get("vanguard_enabled",false) and peer_can_play_variant(peers[peer],str(row.game.arena_variant)) and (not row.get("ranked",false) or peers[peer].get("vanguard_ranked_enabled",false)) else -1
func send_frame(mid:String,row:Dictionary,seat:int,event:String,resumed:bool=false)->void:
	var peer:=vanguard_peer(row,seat)
	if peer<0:return
	var game:SiegeVanguardMatch=row.game
	var frame:=SiegeVanguardProjection.snapshot(game,seat)
	var ranked:=bool(row.get("ranked",false))
	var payload:Dictionary={"event":event,"match_id":mid,"state":frame,"ranked":ranked}
	if event=="vanguard_start":
		payload["geometry"]=SiegeVanguardProjection.geometry(game.boards[game.team_of(seat)])
		if not ranked:payload["room"]=row.code
		payload["resumed"]=resumed
	if event=="vanguard_end":
		payload["result"]=game.result
		if ranked:
			var changes:Array=row.get("changes",[])
			payload["ranking"]={"recorded":changes.size()==game.team_size*2}
			if changes.size()==game.team_size*2:
				payload.ranking["delta"]=changes[seat]
				payload.ranking["profile"]=competitive_ladder.profile(game.team_size,row.accounts[seat])
	if JSON.stringify(payload).to_utf8_buffer().size()>SiegeVanguardWire.MAX_BYTES:
		peers[peer].ws.close(1008,"vanguard frame limit");return
	send_to(peer,payload)
func handle(id:int,raw:Dictionary)->void:
	var op=raw.get("op")
	if op in ["register","auth"]:super(id,raw);return
	var p:Dictionary=peers[id]
	if server_tick-int(p.request_window)>=30:p.request_window=server_tick;p.request_count=0
	p.request_count=int(p.request_count)+1
	if p.request_count>50:p.ws.close(1008,"request rate");return
	var account:=str(p.account)
	if account.is_empty():send_error(id,"auth_required");return
	var mid:=vanguard_match_for(account)
	match op:
		"vanguard_support":
			if raw.size() not in [2,3,4] or raw.get("protocol")!=VANGUARD_PROTOCOL or not raw.keys().all(func(k):return k in ["op","protocol","ranked_lab","foundry"]) or (raw.has("ranked_lab") and (raw.ranked_lab!=true or not competitive_enabled())) or (raw.has("foundry") and raw.foundry!=true):send_error(id,"vanguard_update_required");return
			p["vanguard_foundry_enabled"]=raw.get("foundry",false)==true
			p["vanguard_ranked_enabled"]=raw.get("ranked_lab",false)==true
			var prior:=bool(p.get("vanguard_enabled",false));p["vanguard_enabled"]=true
			var resume:=false;var seat:=-1
			if not mid.is_empty():
				var row:Dictionary=vanguard_matches[mid];seat=row.accounts.find(account)
				resume=peer_can_play_variant(p,str(row.game.arena_variant)) and (not row.get("ranked",false) or p.vanguard_ranked_enabled) and not row.game.forfeited.has(seat) and ((row.offline.has(seat) and int(row.offline[seat])>server_tick) or (prior and vanguard_peer(row,seat)==id))
			var ack:Dictionary={"event":"vanguard_support","protocol":VANGUARD_PROTOCOL,"ranked":false,"resumable":resume}
			if p.vanguard_ranked_enabled:ack["ranked_lab"]=true
			if p.vanguard_foundry_enabled:ack["foundry"]=true
			send_to(id,ack)
			if resume:vanguard_matches[mid].offline.erase(seat);send_frame(mid,vanguard_matches[mid],seat,"vanguard_start",true)
		"vanguard_queue":
			if not p.get("vanguard_enabled",false) or raw.size() not in [4,5] or not mid.is_empty() or not room_valid(raw.get("room")) or not SiegeVanguardWire.integer(raw.get("size"),1,4) or int(raw["size"]) not in [1,2,4] or not SiegeVanguardWire.integer(raw.get("team"),0,1) or room_active(str(raw.room)):send_error(id,"vanguard_unavailable");return
			var size:=int(raw["size"]);var variant:Variant=raw.get("arena_variant","classic")
			if (raw.size()==5 and not raw.has("arena_variant")) or not private_variant_valid(variant,size) or not peer_can_play_variant(p,str(variant)):send_error(id,"vanguard_room_variant");return
			# A room code identifies exactly one selected size and arena.
			for existing in vanguard_queue:
				if existing==id or vanguard_queue[existing].code!=raw.room:continue
				if int(vanguard_queue[existing].size)!=size:send_error(id,"vanguard_room_size");return
				if str(vanguard_queue[existing].variant)!=variant:send_error(id,"vanguard_room_variant");return
			competitive_queue.erase(id)
			vanguard_queue[id]={"size":size,"team":int(raw.team),"code":str(raw.room),"variant":variant}
			var ack:Dictionary={"event":"vanguard_queued","size":size,"team":int(raw.team),"room":str(raw.room),"ranked":false}
			if variant!="classic":ack["arena_variant"]=variant
			send_to(id,ack)
		"vanguard_leave":
			if raw.size()!=1 or not p.get("vanguard_enabled",false):send_error(id,"vanguard_unavailable");return
			vanguard_queue.erase(id);competitive_queue.erase(id);send_to(id,{"event":"vanguard_left"})
		"vanguard_ranked_queue":
			if not competitive_enabled() or not p.get("vanguard_ranked_enabled",false) or raw.size()!=3 or not mid.is_empty() or not SiegeVanguardWire.integer(raw.get("size"),1,4) or int(raw["size"]) not in [1,2,4] or not variant_valid(raw.get("arena_variant"),int(raw["size"])):send_error(id,"vanguard_ranked_unavailable");return
			var size:=int(raw["size"]);var variant:=str(raw.arena_variant)
			vanguard_queue.erase(id)
			# Retries cannot refresh or move the position of an identical pick.
			var current:Dictionary=competitive_queue.get(id,{})
			if current.get("size")!=size or current.get("variant")!=variant:
				competitive_queue[id]={"size":size,"variant":variant,"joined":server_tick}
			send_to(id,{"event":"vanguard_ranked_queued","size":size,"arena_variant":variant,"ranked":true})
		"vanguard_ranked_standings":
			if not competitive_enabled() or not p.get("vanguard_ranked_enabled",false) or raw.size()!=2 or not SiegeVanguardWire.integer(raw.get("size"),1,4) or int(raw["size"]) not in [1,2,4]:send_error(id,"vanguard_ranked_unavailable");return
			var size:=int(raw["size"])
			send_to(id,{"event":"vanguard_ranked_standings","size":size,"season":SiegeVanguardLadder.SEASON,"profile":competitive_ladder.profile(size,account),"rows":competitive_ladder.leaderboard(size,30),"history":competitive_ladder.personal_history(size,account),"standing":competitive_ladder.personal_standing(size,account)})
		"vanguard_action":
			if not p.get("vanguard_enabled",false) or raw.size()!=3 or not raw.has("command") or mid.is_empty() or raw.get("match_id")!=mid:send_error(id,"vanguard_unavailable");return
			var row:Dictionary=vanguard_matches[mid];var seat:int=row.accounts.find(account)
			if vanguard_peer(row,seat)!=id:send_error(id,"vanguard_unavailable");return
			var response:Dictionary=row.game.submit(seat,raw.command)
			send_to(id,{"event":"vanguard_ack","match_id":mid,"response":response,"next_seq":row.game.next_seq[seat]})
		_:send_error(id,"vanguard_lab_only")
func start_vanguard_matches()->void:
	var codes:Dictionary={}
	for peer in vanguard_queue:
		var pick:Dictionary=vanguard_queue[peer];codes[pick.code]={"size":int(pick.size),"variant":str(pick.variant)}
	for code in codes:
		if room_active(code):continue
		var size:int=codes[code].size;var variant:String=codes[code].variant;var teams:Array=[[],[]]
		for peer in vanguard_queue:
			var pick:Dictionary=vanguard_queue[peer]
			if pick.code!=code or int(pick.size)!=size or str(pick.variant)!=variant or not peers.has(peer):continue
			var team:=int(pick.team);var account:=str(peers[peer].account)
			if teams[team].size()>=size or account.is_empty() or not vanguard_match_for(account).is_empty() or peer_for(account)!=peer or not peers[peer].get("vanguard_enabled",false) or not peer_can_play_variant(peers[peer],variant):continue
			teams[team].append(int(peer))
		if teams[0].size()!=size or teams[1].size()!=size:continue
		var group:Array=teams[0]+teams[1];var accounts:Array[String]=[]
		for peer in group:accounts.append(str(peers[peer].account))
		var mid:=crypto.generate_random_bytes(16).hex_encode()
		if vanguard_matches.has(mid):continue
		var row:Dictionary={"accounts":accounts,"game":SiegeVanguardMatch.new(catalog,size,variant,true),"offline":{},"code":code}
		vanguard_matches[mid]=row
		for peer in group:vanguard_queue.erase(peer)
		for seat in range(size*2):send_frame(mid,row,seat,"vanguard_start")
func disconnect_peer(id:int)->void:
	if not peers.has(id):return
	var account:=str(peers[id].account);var owns_connection:=not account.is_empty() and int(account_peer_index.get(account,-1))==id
	vanguard_queue.erase(id);competitive_queue.erase(id)
	if owns_connection:
		var mid:=vanguard_match_for(account)
		if not mid.is_empty():
			var row:Dictionary=vanguard_matches[mid];var seat:int=row.accounts.find(account)
			if not row.offline.has(seat) and not row.game.forfeited.has(seat):row.offline[seat]=server_tick+RECONNECT_TICKS
	super(id)
# Oldest eligible cohort per arena/mode. Choose the minimum exact
# total rating difference across equal-size partitions; deterministic tie.
func balanced_group(group:Array,size:int)->Array:
	var ratings:Array[int]=[]
	for peer in group:ratings.append(int(competitive_ladder.profile(size,str(peers[peer].account)).rating))
	var total:int=0
	for rating in ratings:total+=rating
	var best_mask:=0;var best_gap:=10000000
	for mask in range(1,1<<(size*2),2):
		var count:=0;var score:=0
		for i in range(size*2):
			if mask&(1<<i):count+=1;score+=ratings[i]
		if count!=size:continue
		var gap:=absi(total-2*score)
		if gap<best_gap:best_gap=gap;best_mask=mask
	var a:Array=[];var b:Array=[]
	for i in range(group.size()):
		if best_mask&(1<<i):a.append(group[i])
		else:b.append(group[i])
	return a+b
func start_competitive_matches()->void:
	if not competitive_enabled():return
	for size in [1,2,4]:
		for variant in (["classic",SiegeVanguardBoard.PORTRAIT_DUEL] if size==1 else ["classic"]):
			var waiting:Array=[]
			for peer in competitive_queue:
				var pick:Dictionary=competitive_queue[peer]
				if int(pick.size)!=size or pick.variant!=variant or not peers.has(peer):continue
				var account:=str(peers[peer].account)
				if account.is_empty() or peer_for(account)!=peer or not peers[peer].get("vanguard_ranked_enabled",false) or not vanguard_match_for(account).is_empty():continue
				waiting.append(peer)
			waiting.sort_custom(func(a,b):return int(competitive_queue[a].joined)<int(competitive_queue[b].joined) if competitive_queue[a].joined!=competitive_queue[b].joined else int(a)<int(b))
			while waiting.size()>=size*2:
				var group:=balanced_group(waiting.slice(0,size*2),size)
				waiting=waiting.slice(size*2)
				var accounts:Array[String]=[]
				for peer in group:accounts.append(str(peers[peer].account))
				var mid:=crypto.generate_random_bytes(16).hex_encode()
				if vanguard_matches.has(mid) or competitive_ladder.match_ids.has(mid):continue
				var row:Dictionary={"accounts":accounts,"game":SiegeVanguardMatch.new(catalog,size,variant),"offline":{},"code":"","ranked":true}
				vanguard_matches[mid]=row
				for peer in group:competitive_queue.erase(peer)
				for seat in range(size*2):send_frame(mid,row,seat,"vanguard_start")
func advance_tick()->void:
	super();start_vanguard_matches();start_competitive_matches()
	for mid in vanguard_matches.keys():
		var row:Dictionary=vanguard_matches[mid];var game:SiegeVanguardMatch=row.game
		for seat in row.offline.keys():
			if int(row.offline[seat])<=server_tick:game.forfeit(int(seat));row.offline.erase(seat)
		game.advance_tick()
		if game.finished:
			if row.get("ranked",false) and competitive_enabled():row["changes"]=competitive_ladder.record_match(mid,row.accounts,game)
			for seat in range(game.team_size*2):send_frame(mid,row,seat,"vanguard_end")
			vanguard_matches.erase(mid)
		elif server_tick%3==0:
			for seat in range(game.team_size*2):send_frame(mid,row,seat,"vanguard_state")

class_name SiegeCoopHeroLabServer
extends SiegeRankedServer
## Separate authenticated loopback-only unranked cooperative test service.
const COOP_PROTOCOL:String="echo-coop-v1"
const MAX_COOP_FRAME:int=65536
var coop_queue:Dictionary={}
var coop_matches:Dictionary={}
func send_to(id:int,payload:Dictionary)->void:
	if payload.get("event") in ["registered","authenticated"]:
		payload=payload.duplicate()
		for key in ["arena_rulesets","ranked_mixed","ranked_forge","ranked_clockwork","queue_status","team_modes","team_mixed","team_party"]:payload.erase(key)
		payload["coop_protocol"]=COOP_PROTOCOL
	super(id,payload)
func stop()->void:
	coop_queue.clear();coop_matches.clear();super()
func coop_match_for(account:String)->String:
	for mid in coop_matches:
		if account in coop_matches[mid].accounts:return str(mid)
	return ""
func coop_peer(row:Dictionary,seat:int)->int:
	if row.offline.has(seat):return -1
	var peer:=peer_for(row.accounts[seat])
	return peer if peer>=0 and peers[peer].get("coop_enabled",false) else -1
func send_frame(mid:String,row:Dictionary,seat:int,event:String,resumed:bool=false)->void:
	var peer:=coop_peer(row,seat)
	if peer<0:return
	var game:SiegeCoopHeroMatch=row.game
	var payload:Dictionary={"event":event,"match_id":mid,"state":game.frame(seat),"ranked":false}
	if event=="coop_start":payload["resumed"]=resumed
	if event=="coop_end":payload["result"]=game.result
	if JSON.stringify(payload).to_utf8_buffer().size()>MAX_COOP_FRAME:
		peers[peer].ws.close(1008,"coop frame limit");return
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
	var mid:=coop_match_for(account)
	match op:
		"coop_support":
			if raw.size()!=2 or raw.get("protocol")!=COOP_PROTOCOL:send_error(id,"coop_update_required");return
			var was_enabled:=bool(p.get("coop_enabled",false));p["coop_enabled"]=true
			var resume:=false;var seat:=-1
			if not mid.is_empty():
				var row:Dictionary=coop_matches[mid];seat=row.accounts.find(account)
				resume=(row.offline.has(seat) and int(row.offline[seat])>server_tick) or (was_enabled and coop_peer(row,seat)==id)
			send_to(id,{"event":"coop_support","protocol":COOP_PROTOCOL,"ranked":false,"resumable":resume})
			if resume:coop_matches[mid].offline.erase(seat);send_frame(mid,coop_matches[mid],seat,"coop_start",true)
		"coop_queue":
			if not p.get("coop_enabled",false) or raw.size()!=4 or not mid.is_empty() or not valid_team_size(raw.get("size")) or not raw.get("hero") is String or not catalog.heroes.has(raw.hero) or not raw.get("heroic") is bool:send_error(id,"coop_unavailable");return
			coop_queue[id]={"size":int(raw["size"]),"hero":str(raw.hero),"heroic":bool(raw.heroic)}
			send_to(id,{"event":"coop_queued","size":int(raw["size"]),"hero":str(raw.hero),"heroic":bool(raw.heroic),"ranked":false})
		"coop_leave":
			if raw.size()!=1 or not p.get("coop_enabled",false):send_error(id,"coop_unavailable");return
			coop_queue.erase(id);send_to(id,{"event":"coop_left"})
		"coop_action":
			if not p.get("coop_enabled",false) or raw.size()!=3 or not raw.has("command") or mid.is_empty() or raw.get("match_id")!=mid:send_error(id,"coop_unavailable");return
			var row:Dictionary=coop_matches[mid];var seat:int=row.accounts.find(account)
			if coop_peer(row,seat)!=id:send_error(id,"coop_unavailable");return
			var response:Dictionary=row.game.submit(seat,raw.command)
			send_to(id,{"event":"coop_ack","match_id":mid,"response":response,"next_seq":row.game.next_seq[seat]})
		_:send_error(id,"coop_lab_only")
func start_coop_matches()->void:
	for size in [2,4]:
		for hard in [false,true]:
			var group:Array[int]=[];var heroes:Array[String]=[]
			for peer in coop_queue:
				var pick:Dictionary=coop_queue[peer]
				if pick.size!=size or pick.heroic!=hard or not peers.has(peer) or pick.hero in heroes:continue
				var account:=str(peers[peer].account)
				if account.is_empty() or not coop_match_for(account).is_empty() or peer_for(account)!=peer or not peers[peer].get("coop_enabled",false):continue
				group.append(int(peer));heroes.append(pick.hero)
				if group.size()==size:break
			if group.size()!=size:continue
			var accounts:Array[String]=[]
			for peer in group:accounts.append(str(peers[peer].account))
			var mid:=crypto.generate_random_bytes(16).hex_encode()
			if coop_matches.has(mid):continue
			var row:Dictionary={"accounts":accounts,"game":SiegeCoopHeroMatch.new(catalog,heroes,hard),"offline":{}}
			coop_matches[mid]=row
			for peer in group:coop_queue.erase(peer)
			for seat in range(size):send_frame(mid,row,seat,"coop_start")
func disconnect_peer(id:int)->void:
	if not peers.has(id):return
	var account:=str(peers[id].account)
	var owns_connection:=not account.is_empty() and int(account_peer_index.get(account,-1))==id
	coop_queue.erase(id)
	if owns_connection:
		var mid:=coop_match_for(account)
		if not mid.is_empty():
			var row:Dictionary=coop_matches[mid];var seat:int=row.accounts.find(account)
			if not row.offline.has(seat):row.offline[seat]=server_tick+RECONNECT_TICKS
	super(id)
func advance_tick()->void:
	super();start_coop_matches()
	for mid in coop_matches.keys():
		var row:Dictionary=coop_matches[mid];var game:SiegeCoopHeroMatch=row.game
		for seat in row.offline:
			if int(row.offline[seat])<=server_tick:game.finish("teammate_disconnected");break
		# Pause the co-op wave during a bounded reconnect grace. This is an
		# isolated unranked co-op test, never a competitive ladder advantage.
		if row.offline.is_empty():game.advance_tick()
		if game.finished:
			for seat in range(game.game.team_size):send_frame(mid,row,seat,"coop_end")
			coop_matches.erase(mid)
		elif server_tick%3==0:
			for seat in range(game.game.team_size):send_frame(mid,row,seat,"coop_state")

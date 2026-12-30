class_name SiegeRuneDraftLabServer
extends SiegeRankedServer
## Authenticated, loopback-only, unranked seeded duel pool. Never exposes
## or modifies the existing ranked ladder, team queues or public funding.
const DRAFT_PROTOCOL:String="runeforge-duel-v1"
const FRAME_LIMIT:int=90000
var draft_queue:Dictionary={}
var draft_matches:Dictionary={}
func send_to(id:int,payload:Dictionary)->void:
	if payload.get("event") in ["registered","authenticated"]:
		payload=payload.duplicate()
		for key in ["arena_rulesets","ranked_mixed","ranked_forge","ranked_clockwork","queue_status","team_modes","team_mixed","team_party"]:payload.erase(key)
		payload["draft_protocol"]=DRAFT_PROTOCOL
	super(id,payload)
func stop()->void:draft_queue.clear();draft_matches.clear();super()
func draft_match_for(account:String)->String:
	for mid in draft_matches:
		if account in draft_matches[mid].accounts:return str(mid)
	return ""
func draft_peer(row:Dictionary,seat:int)->int:
	if row.offline.has(seat):return -1
	var peer:=peer_for(row.accounts[seat])
	return peer if peer>=0 and peers[peer].get("draft_enabled",false) else -1
func send_frame(mid:String,row:Dictionary,seat:int,event:String,resumed:bool=false)->void:
	var peer:=draft_peer(row,seat)
	if peer<0:return
	var game:SiegeRuneDraftMatch=row.game;var f:=game.frame(seat)
	f["rival_offline_ticks"]=maxi(0,int(row.offline.get(1-seat,server_tick))-server_tick)
	var payload:Dictionary={"event":event,"match_id":mid,"state":f,"ranked":false}
	if event=="draft_start":payload["resumed"]=resumed
	if event=="draft_end":payload["result"]=game.result
	if JSON.stringify(payload).to_utf8_buffer().size()>FRAME_LIMIT:
		peers[peer].ws.close(1008,"draft frame limit");return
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
	var mid:=draft_match_for(account)
	match op:
		"draft_support":
			if raw.size()!=2 or raw.get("protocol")!=DRAFT_PROTOCOL:send_error(id,"draft_update_required");return
			var enabled:=bool(p.get("draft_enabled",false));p["draft_enabled"]=true
			var resume:=false;var seat:=-1
			if not mid.is_empty():
				var row:Dictionary=draft_matches[mid];seat=row.accounts.find(account)
				resume=(row.offline.has(seat) and int(row.offline[seat])>server_tick) or (enabled and draft_peer(row,seat)==id)
			send_to(id,{"event":"draft_support","protocol":DRAFT_PROTOCOL,"ranked":false,"resumable":resume})
			if resume:draft_matches[mid].offline.erase(seat);send_frame(mid,draft_matches[mid],seat,"draft_start",true)
		"draft_queue":
			if not p.get("draft_enabled",false) or raw.size()!=3 or not mid.is_empty() or not SiegeSharedWire.integer(raw.get("seed"),1,2147483646) or not raw.get("heroic") is bool:send_error(id,"draft_unavailable");return
			draft_queue[id]={"seed":int(raw.seed),"heroic":bool(raw.heroic)}
			send_to(id,{"event":"draft_queued","seed":int(raw.seed),"heroic":bool(raw.heroic),"ranked":false})
		"draft_leave":
			if raw.size()!=1 or not p.get("draft_enabled",false):send_error(id,"draft_unavailable");return
			draft_queue.erase(id);send_to(id,{"event":"draft_left"})
		"draft_action":
			if not p.get("draft_enabled",false) or raw.size()!=3 or not raw.has("command") or mid.is_empty() or raw.get("match_id")!=mid:send_error(id,"draft_unavailable");return
			var row:Dictionary=draft_matches[mid];var seat:int=row.accounts.find(account)
			if draft_peer(row,seat)!=id:send_error(id,"draft_unavailable");return
			var result:Dictionary={"ok":false,"reason":"reconnect_pause"} if not row.offline.is_empty() else row.game.submit(seat,raw.command)
			send_to(id,{"event":"draft_ack","match_id":mid,"response":result,"next_seq":row.game.next_seq[seat]})
		"draft_forfeit":
			if not p.get("draft_enabled",false) or raw.size()!=2 or mid.is_empty() or raw.get("match_id")!=mid:send_error(id,"draft_unavailable");return
			var row:Dictionary=draft_matches[mid];var seat:int=row.accounts.find(account)
			if draft_peer(row,seat)!=id:send_error(id,"draft_unavailable");return
			row.game.forfeit(seat)
		_:send_error(id,"draft_lab_only")
func valid_queue_peer(peer:int)->bool:
	if not peers.has(peer) or not draft_queue.has(peer) or not peers[peer].get("draft_enabled",false):return false
	var account:=str(peers[peer].account)
	return not account.is_empty() and draft_match_for(account).is_empty() and peer_for(account)==peer
func start_draft_matches()->void:
	for a in draft_queue.keys():
		if not valid_queue_peer(a):continue
		for b in draft_queue.keys():
			if a==b or not valid_queue_peer(b) or draft_queue[a]!=draft_queue[b]:continue
			var pick:Dictionary=draft_queue[a];var mid:=crypto.generate_random_bytes(16).hex_encode()
			if draft_matches.has(mid):continue
			var row:Dictionary={"accounts":[str(peers[a].account),str(peers[b].account)],"game":SiegeRuneDraftMatch.new(catalog,pick.seed,pick.heroic),"offline":{}}
			draft_matches[mid]=row;draft_queue.erase(a);draft_queue.erase(b)
			for seat in range(2):send_frame(mid,row,seat,"draft_start")
			break
func disconnect_peer(id:int)->void:
	if not peers.has(id):return
	var account:=str(peers[id].account);var owns:=not account.is_empty() and int(account_peer_index.get(account,-1))==id
	draft_queue.erase(id)
	if owns:
		var mid:=draft_match_for(account)
		if not mid.is_empty():
			var row:Dictionary=draft_matches[mid];var seat:int=row.accounts.find(account)
			if not row.offline.has(seat):row.offline[seat]=server_tick+RECONNECT_TICKS
	super(id)
func advance_tick()->void:
	super();start_draft_matches()
	for mid in draft_matches.keys():
		var row:Dictionary=draft_matches[mid];var game:SiegeRuneDraftMatch=row.game
		for seat in row.offline:
			if int(row.offline[seat])<=server_tick:
				if row.offline.size()==2:game.finish("abandoned")
				else:game.forfeit(int(seat),"opponent_disconnected")
				break
		if row.offline.is_empty():game.advance_tick()
		if game.finished:
			for seat in range(2):send_frame(mid,row,seat,"draft_end")
			draft_matches.erase(mid)
		elif server_tick%3==0:
			for seat in range(2):send_frame(mid,row,seat,"draft_state")

class_name SiegeLegionLabServer
extends SiegeRankedServer
## Private loopback-only server, no classic queues, no RP. A room
## negotiates exact draft policy and length before allocating eight seats.
var legion_queue:Dictionary={}
var legion_matches:Dictionary={}
var legion_ranked_queue:Dictionary={}
var legion_ranked_store:SiegeLegionLadder
func enable_local_ranked()->bool:
	if tcp.is_listening() or not peers.is_empty():return false
	legion_ranked_store=SiegeLegionLadder.new(ladder,ladder.path+".legion-ranked")
	return ranked_enabled()
func ranked_enabled()->bool:return legion_ranked_store!=null and legion_ranked_store.healthy
func send_to(id:int,payload:Dictionary)->void:
	if payload.get("event") in ["registered","authenticated"]:
		payload=payload.duplicate()
		for k in ["arena_rulesets","ranked_mixed","ranked_forge","ranked_clockwork","queue_status","team_modes","team_mixed","team_party"]:payload.erase(k)
		payload["legion_protocol"]=SiegeLegionProjection.PROTOCOL;payload["legion_duel"]=true;payload["legion_recap"]=true
		if ranked_enabled():payload["legion_ranked"]=true
	super(id,payload)
func stop()->void:
	legion_queue.clear();legion_ranked_queue.clear();legion_matches.clear();super()
func legion_match_for(account:String)->String:
	for mid in legion_matches:
		if account in legion_matches[mid].accounts:return str(mid)
	return ""
func room_active(code:String)->bool:
	return legion_matches.values().any(func(r):return r.code==code)
func legion_peer(row:Dictionary,seat:int)->int:
	if row.offline.has(seat) or row.game.forfeited.has(seat):return -1
	var peer:=peer_for(row.accounts[seat])
	return peer if peer>=0 and peers[peer].get("legion_enabled",false) and (row.game.team_size!=1 or peers[peer].get("legion_duel",false)) and (not row.get("ranked",false) or peers[peer].get("legion_ranked",false)) else -1
func send_frame(mid:String,row:Dictionary,seat:int,event:String,resumed:bool=false,public_frames:Array=[])->void:
	var peer:=legion_peer(row,seat)
	if peer<0:return
	var game:SiegeLegionMatch=row.game
	var payload:Dictionary={"event":event,"match_id":mid,"state":SiegeLegionProjection.snapshot(game,seat,public_frames,bool(peers[peer].get("legion_recap",false))),"ranked":bool(row.get("ranked",false))}
	if event=="legion_start":
		payload["geometry"]=row.geometry;payload["resumed"]=resumed
		if not payload.ranked:payload["room"]=row.code
	if event=="legion_end":
		payload["result"]=game.result
		if payload.ranked:
			var changes:Array=row.get("rating_changes",[])
			var receipt:Dictionary={"recorded":changes.size()==game.team_size*2}
			if receipt.recorded:
				receipt["delta"]=int(changes[seat]);receipt["profile"]=legion_ranked_store.profile(game.team_size,game.draft_policy,row.accounts[seat])
			payload["ranked_receipt"]=receipt
	if JSON.stringify(payload).to_utf8_buffer().size()>SiegeLegionWire.MAX_BYTES:
		peers[peer].ws.close(1008,"legion frame limit");return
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
	var mid:=legion_match_for(account)
	match op:
		"legion_support":
			if not SiegeLegionWire.fields(raw,["op","protocol"],["duel","ranked_client","recap"]) or raw.protocol!=SiegeLegionProjection.PROTOCOL or (raw.has("recap") and raw.recap!=true) or (raw.has("duel") and raw.duel!=true) or (raw.has("ranked_client") and (raw.ranked_client!=true or not ranked_enabled())):send_error(id,"legion_update_required");return
			var prior:=bool(p.get("legion_enabled",false));p["legion_enabled"]=true;p["legion_duel"]=raw.get("duel",false);p["legion_ranked"]=raw.get("ranked_client",false);p["legion_recap"]=raw.get("recap",false)
			var resume:=false;var seat:=-1
			if not mid.is_empty():
				var row:Dictionary=legion_matches[mid];seat=row.accounts.find(account)
				resume=(row.game.team_size!=1 or p.legion_duel) and (not row.get("ranked",false) or p.legion_ranked) and not row.game.forfeited.has(seat) and ((row.offline.has(seat) and int(row.offline[seat])>server_tick) or (prior and legion_peer(row,seat)==id))
			var support:Dictionary={"event":"legion_support","protocol":SiegeLegionProjection.PROTOCOL,"ranked":false,"resumable":resume}
			if p.legion_duel:support["duel"]=true
			if p.legion_recap:support["recap"]=true
			if p.legion_ranked:support["ranked_client"]=true
			send_to(id,support)
			if resume:
				legion_matches[mid].offline.erase(seat);send_frame(mid,legion_matches[mid],seat,"legion_start",true)
		"legion_queue":
			if not p.get("legion_enabled",false) or not mid.is_empty() or not SiegeLegionWire.fields(raw,["op","room","team","policy","rounds"],["size"]) or not SiegeLegionWire.room(raw.room) or not SiegeLegionWire.integer(raw.team,0,1) or not raw.policy is String or not SiegeLegionDraft.valid_policy(raw.policy) or not SiegeLegionWire.integer(raw.rounds,6,30) or int(raw.rounds) not in [6,30] or room_active(str(raw.room)):
				send_error(id,"legion_unavailable");return
			var requested_size:Variant=raw.get("size",4)
			if not SiegeLegionWire.integer(requested_size,1,4) or int(requested_size) not in [1,4] or (int(requested_size)==1 and not p.get("legion_duel",false)):
				send_error(id,"legion_duel_unavailable");return
			for other in legion_queue:
				if other==id or legion_queue[other].code!=raw.room:continue
				var q:Dictionary=legion_queue[other]
				if q.policy!=raw.policy or int(q.rounds)!=int(raw.rounds) or int(q.size)!=int(requested_size):send_error(id,"legion_room_rules");return
			legion_ranked_queue.erase(id)
			legion_queue[id]={"code":str(raw.room),"team":int(raw.team),"policy":str(raw.policy),"rounds":int(raw.rounds),"size":int(requested_size)}
			var ack:Dictionary={"event":"legion_queued","room":raw.room,"team":int(raw.team),"policy":raw.policy,"rounds":int(raw.rounds),"ranked":false}
			if raw.has("size"):ack["size"]=int(requested_size)
			send_to(id,ack)
		"legion_leave":
			if raw.size()!=1 or not p.get("legion_enabled",false):send_error(id,"legion_unavailable");return
			legion_queue.erase(id);legion_ranked_queue.erase(id);send_to(id,{"event":"legion_left"})
		"legion_ranked_queue":
			if not ranked_enabled() or not p.get("legion_enabled",false) or not p.get("legion_ranked",false) or not mid.is_empty() or not SiegeLegionWire.fields(raw,["op","size","policy"]) or not SiegeLegionWire.integer(raw.size,1,4) or int(raw.size) not in [1,4] or not raw.policy is String or not SiegeLegionDraft.valid_policy(raw.policy) or (int(raw.size)==1 and not p.get("legion_duel",false)):
				send_error(id,"legion_ranked_unavailable");return
			var profile:=legion_ranked_store.profile(int(raw.size),raw.policy,account)
			if profile.is_empty():send_error(id,"legion_ranked_unavailable");return
			legion_queue.erase(id)
			var existing:Dictionary=legion_ranked_queue.get(id,{})
			var joined:=int(existing.joined) if existing.get("size")==int(raw.size) and existing.get("policy")==raw.policy else server_tick
			legion_ranked_queue[id]={"account":account,"size":int(raw.size),"policy":raw.policy,"rating":int(profile.rating),"joined":joined}
			send_to(id,{"event":"legion_queued","size":int(raw.size),"policy":raw.policy,"rounds":30,"ranked":true})
		"legion_ranked_status":
			if not ranked_enabled() or not p.get("legion_ranked",false) or not SiegeLegionWire.fields(raw,["op","size","policy"]) or not SiegeLegionWire.integer(raw.size,1,4) or int(raw.size) not in [1,4] or not raw.policy is String or not SiegeLegionDraft.valid_policy(raw.policy):send_error(id,"legion_ranked_unavailable");return
			send_to(id,{"event":"legion_ranked_status","size":int(raw.size),"policy":raw.policy,"profile":legion_ranked_store.profile(int(raw.size),raw.policy,account),"leaderboard":legion_ranked_store.leaderboard(int(raw.size),raw.policy),"history":legion_ranked_store.personal_history(int(raw.size),raw.policy,account)})
		"legion_action":
			if not p.get("legion_enabled",false) or not SiegeLegionWire.fields(raw,["op","match_id","command"]) or mid.is_empty() or raw.match_id!=mid or not raw.command is Dictionary:
				send_error(id,"legion_unavailable");return
			var row:Dictionary=legion_matches[mid];var seat:int=row.accounts.find(account)
			if legion_peer(row,seat)!=id:send_error(id,"legion_unavailable");return
			if raw.command.get("op") not in ["recruit","forge","release","worker","send","ready","king_upgrade"]:
				send_error(id,"legion_action_invalid");return
			var response:Dictionary=row.game.submit(seat,raw.command)
			send_to(id,{"event":"legion_ack","match_id":mid,"response":response,"next_seq":row.game.next_seq[seat]})
		_:send_error(id,"legion_lab_only")
func start_legion_matches()->void:
	var codes:Dictionary={}
	for peer in legion_queue:codes[legion_queue[peer].code]=legion_queue[peer]
	for code in codes:
		if room_active(code):continue
		var choice:Dictionary=codes[code];var n:=int(choice.size);var sides:Array=[[],[]]
		for peer in legion_queue:
			var q:Dictionary=legion_queue[peer]
			if q.code!=code or q.policy!=choice.policy or q.rounds!=choice.rounds or q.size!=n or not peers.has(peer):continue
			var account:=str(peers[peer].account);var side:=int(q.team)
			if sides[side].size()>=n or account.is_empty() or peer_for(account)!=peer or not peers[peer].get("legion_enabled",false) or (n==1 and not peers[peer].get("legion_duel",false)) or not legion_match_for(account).is_empty():continue
			sides[side].append(peer)
		if sides[0].size()!=n or sides[1].size()!=n:continue
		var group:Array=sides[0]+sides[1];var accounts:Array[String]=[]
		for peer in group:accounts.append(str(peers[peer].account))
		var mid:=crypto.generate_random_bytes(16).hex_encode()
		if legion_matches.has(mid):continue
		var seed_value:=int(crypto.generate_random_bytes(4).hex_encode().hex_to_int())
		var game:=SiegeLegionMatch.new(catalog,choice.policy,seed_value,choice.rounds,n)
		var row:Dictionary={"accounts":accounts,"game":game,"code":code,"offline":{},"geometry":SiegeLegionProjection.geometry(game)}
		legion_matches[mid]=row
		for peer in group:legion_queue.erase(peer)
		var public_frames:=[SiegeLegionProjection.public_camp(game,0),SiegeLegionProjection.public_camp(game,1)]
		for seat in range(game.team_size*2):send_frame(mid,row,seat,"legion_start",false,public_frames)
func start_ranked_legion_matches()->void:
	if not ranked_enabled() or legion_ranked_queue.is_empty():return
	var eligible:Array=[];var by_account:Dictionary={}
	for peer in legion_ranked_queue:
		var q:Dictionary=legion_ranked_queue[peer]
		if not peers.has(peer) or peer_for(q.account)!=peer or not peers[peer].get("legion_ranked",false) or not legion_match_for(q.account).is_empty():continue
		var profile:=legion_ranked_store.profile(q.size,q.policy,q.account)
		if profile.is_empty():continue
		q.rating=int(profile.rating);eligible.append(q);by_account[q.account]=peer
	for match_value in SiegeLegionMatchmaker.select_groups(eligible,server_tick):
		var mid:=crypto.generate_random_bytes(16).hex_encode()
		if legion_matches.has(mid):continue
		var seed_value:=int(crypto.generate_random_bytes(4).hex_encode().hex_to_int())
		var game:=SiegeLegionMatch.new(catalog,match_value.policy,seed_value,30,int(match_value.size))
		if not game.authorize_ranked():continue
		var row:Dictionary={"accounts":match_value.accounts.duplicate(),"game":game,"code":"","offline":{},"geometry":SiegeLegionProjection.geometry(game),"ranked":true}
		legion_matches[mid]=row
		for account in row.accounts:legion_ranked_queue.erase(by_account[account])
		var public_frames:=[SiegeLegionProjection.public_camp(game,0),SiegeLegionProjection.public_camp(game,1)]
		for seat in range(game.team_size*2):send_frame(mid,row,seat,"legion_start",false,public_frames)
func disconnect_peer(id:int)->void:
	if not peers.has(id):return
	var account:=str(peers[id].account);var owns_connection:=not account.is_empty() and int(account_peer_index.get(account,-1))==id
	legion_queue.erase(id);legion_ranked_queue.erase(id)
	if owns_connection:
		var mid:=legion_match_for(account)
		if not mid.is_empty():
			var row:Dictionary=legion_matches[mid];var seat:int=row.accounts.find(account)
			if not row.offline.has(seat) and not row.game.forfeited.has(seat):row.offline[seat]=server_tick+RECONNECT_TICKS
	super(id)
func advance_tick()->void:
	super();start_legion_matches();start_ranked_legion_matches()
	for mid in legion_matches.keys():
		var row:Dictionary=legion_matches[mid];var game:SiegeLegionMatch=row.game
		for seat in row.offline.keys():
			if int(row.offline[seat])<=server_tick:game.forfeit(int(seat));row.offline.erase(seat)
		game.advance_tick()
		if game.finished:
			if row.get("ranked",false) and ranked_enabled():row["rating_changes"]=legion_ranked_store.record_match(mid,row.accounts,game)
			var public_frames:=[SiegeLegionProjection.public_camp(game,0),SiegeLegionProjection.public_camp(game,1)]
			for seat in range(game.team_size*2):send_frame(mid,row,seat,"legion_end",false,public_frames)
			legion_matches.erase(mid)
		elif server_tick%6==0:
			var public_frames:=[SiegeLegionProjection.public_camp(game,0),SiegeLegionProjection.public_camp(game,1)]
			for seat in range(game.team_size*2):send_frame(mid,row,seat,"legion_state",false,public_frames)

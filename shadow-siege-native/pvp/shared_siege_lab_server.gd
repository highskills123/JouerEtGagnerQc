class_name SiegeSharedLabServer
extends SiegeRankedServer
## Deliberately separate loopback-only, unranked lab service. The normal
## ranked server, its queues and all ranking persistence remain untouched.
var shared_queue:Dictionary={}
var grand_queue:Dictionary={}
var shared_matches:Dictionary={}
var private_rooms:Dictionary={}
const MAX_PRIVATE_ROOMS:int=64
const SHARED_SNAPSHOT_EVERY:int=3
func send_to(id:int,payload:Dictionary)->void:
	# Reuse existing authenticated transport, but do not advertise the
	# legacy ranked/parallel pools that this lab does not serve.
	if payload.get("event") in ["registered","authenticated"]:
		payload=payload.duplicate()
		for key in ["arena_rulesets","ranked_mixed","ranked_forge","ranked_clockwork","queue_status","team_modes","team_mixed","team_party"]:payload.erase(key)
		payload["shared_protocol"]=SiegeSharedProjection.PROTOCOL
		payload["shared_private_rooms"]=true
		if supports_grand():payload["shared_grand"]=true;payload["shared_marathon"]=true
		if supports_economy():payload["shared_economy"]=true
		if supports_grand_economy():payload["shared_grand_economy"]=true
	super(id,payload)
func supports_grand()->bool:return true
func supports_economy()->bool:return false
func supports_grand_economy()->bool:return false
func stop()->void:
	shared_queue.clear();grand_queue.clear();shared_matches.clear();private_rooms.clear();super()
func private_room_for(account:String)->SiegeSharedPrivateRoom:
	if account.is_empty():return null
	for room in private_rooms.values():
		if room.slot_for(account)>=0:return room
	return null
func broadcast_room(room:SiegeSharedPrivateRoom)->void:
	for account in room.slots:
		if account.is_empty():continue
		var peer:=peer_for(account)
		if peer>=0 and peers[peer].get("shared_enabled",false):
			send_to(peer,{"event":"shared_room","room":room.view(account,func(a):return ladder.public_profile(a).name)})
func leave_room(account:String)->void:
	var room:=private_room_for(account)
	if room==null:return
	if not room.leave(account):return
	if room.host.is_empty():private_rooms.erase(room.code)
	else:broadcast_room(room)
func room_available(id:int,account:String,mid:String)->bool:
	return bool(peers[id].get("shared_enabled",false)) and mid.is_empty() and not shared_queue.has(id) and private_room_for(account)==null
func shared_match_for(account:String)->String:
	for mid in shared_matches:
		if account in shared_matches[mid].accounts:return str(mid)
	return ""
func shared_peer(row:Dictionary,seat:int)->int:
	if row.offline.has(seat) or row.game.forfeited.has(seat):return -1
	var peer:=peer_for(row.accounts[seat])
	return peer if peer>=0 and bool(peers[peer].get("shared_enabled",false)) and (not row.game.grand_marathon or peers[peer].get("marathon_enabled",false)) and (not row.game is SiegeWarEconomyMatch or peers[peer].get("economy_enabled",false)) and (not row.game is SiegeGrandEconomyMatch or peers[peer].get("grand_economy_enabled",false)) else -1
func shared_state(row:Dictionary,seat:int)->Dictionary:
	var snap:=SiegeSharedProjection.snapshot(row.game,seat)
	var side:int=row.game.team_of(seat)
	for member in snap.members:
		var global_seat:=side*int(row.game.team_size)+int(member.seat)
		member["offline_ticks"]=maxi(0,int(row.offline.get(global_seat,server_tick))-server_tick)
		if row.has("names"):member["name"]=row.names[global_seat]
	return snap
func send_shared_frame(peer:int,payload:Dictionary)->void:
	if JSON.stringify(payload).to_utf8_buffer().size()>SiegeSharedProjection.MAX_FRAME_BYTES:
		if peers.has(peer):peers[peer].ws.close(1008,"shared frame limit")
		return
	send_to(peer,payload)
func send_shared_start(mid:String,row:Dictionary,seat:int,reconnected:bool)->void:
	var peer:=shared_peer(row,seat)
	if peer<0:return
	var board:SiegeSharedBoard=row.game.boards[row.game.team_of(seat)]
	send_shared_frame(peer,{"event":"shared_start","match_id":mid,"geometry":SiegeSharedProjection.geometry(board),"state":shared_state(row,seat),"reconnected":reconnected,"ranked":false})
func can_resume(row:Dictionary,seat:int)->bool:
	return seat>=0 and not row.game.forfeited.has(seat) and row.offline.has(seat) and int(row.offline[seat])>server_tick
func handle(id:int,raw:Dictionary)->void:
	var op=raw.get("op")
	if op in ["register","auth"]:
		super(id,raw);return
	var p:Dictionary=peers[id]
	if server_tick-int(p.request_window)>=30:p.request_window=server_tick;p.request_count=0
	p.request_count=int(p.request_count)+1
	if p.request_count>50:p.ws.close(1008,"request rate");return
	var account:=str(p.account)
	if account.is_empty():send_error(id,"auth_required");return
	if not op is String:send_error(id,"bad_op");return
	var mid:=shared_match_for(account)
	match op:
		"shared_support":
			if raw.size()!=2+int(raw.has("marathon"))+int(raw.has("economy"))+int(raw.has("grand_economy")) or raw.get("protocol")!=SiegeSharedProjection.PROTOCOL or (raw.has("marathon") and (not raw.marathon is bool or not raw.marathon or not supports_grand())):send_error(id,"shared_update_required");return
			if raw.has("economy") and (not raw.economy is bool or not raw.economy or not supports_economy() or raw.has("marathon")):send_error(id,"shared_update_required");return
			if raw.has("grand_economy") and (not raw.grand_economy is bool or not raw.grand_economy or not supports_grand_economy() or raw.get("economy",false)!=true or raw.has("marathon")):send_error(id,"shared_update_required");return
			p["marathon_enabled"]=raw.get("marathon",false);p["economy_enabled"]=raw.get("economy",false);p["grand_economy_enabled"]=raw.get("grand_economy",false)
			if not mid.is_empty() and ((shared_matches[mid].game.grand_marathon and not p.marathon_enabled) or (shared_matches[mid].game is SiegeWarEconomyMatch and not p.economy_enabled) or (shared_matches[mid].game is SiegeGrandEconomyMatch and not p.grand_economy_enabled)):send_error(id,"shared_update_required");return
			var was_enabled:=bool(p.get("shared_enabled",false))
			p["shared_enabled"]=true
			var resume:=false;var seat:=-1
			if not mid.is_empty():
				seat=shared_matches[mid].accounts.find(account)
				resume=can_resume(shared_matches[mid],seat) or (was_enabled and shared_peer(shared_matches[mid],seat)==id)
			send_to(id,{"event":"shared_support","protocol":SiegeSharedProjection.PROTOCOL,"modes":[2,4],"resumable":resume,"queued_size":int(shared_queue.get(id,0)),"grand_supported":supports_grand(),"queued_grand":grand_queue.has(id),"ranked":false})
			if resume:
				shared_matches[mid].offline.erase(seat)
				send_shared_start(mid,shared_matches[mid],seat,true)
		"shared_queue":
			if not p.get("shared_enabled",false) or raw.size()!=2 or not mid.is_empty() or private_room_for(account)!=null or not valid_team_size(raw.get("size")):send_error(id,"shared_not_available");return
			if not shared_queue.has(id):shared_queue[id]=int(raw["size"])
			send_to(id,{"event":"shared_queued","size":int(shared_queue[id]),"grand":grand_queue.has(id),"ranked":false})
		"shared_grand_queue":
			if not supports_grand() or not p.get("shared_enabled",false) or raw.size()!=1 or not mid.is_empty() or shared_queue.has(id) or private_room_for(account)!=null:send_error(id,"grand_not_available");return
			shared_queue[id]=4;grand_queue[id]=true
			send_to(id,{"event":"shared_queued","size":4,"grand":true,"ranked":false})
		"shared_leave":
			if raw.size()!=1 or not p.get("shared_enabled",false):send_error(id,"shared_not_available");return
			shared_queue.erase(id);grand_queue.erase(id);send_to(id,{"event":"shared_left"})
		"shared_room_create":
			if raw.size()!=3+int(raw.has("marathon"))+int(raw.has("economy"))+int(raw.has("grand_economy")) or not room_available(id,account,mid) or not valid_team_size(raw.get("size")) or not raw.get("grand") is bool or (raw.grand and (int(raw["size"])!=4 or (not supports_grand() and not raw.has("grand_economy")))) or private_rooms.size()>=MAX_PRIVATE_ROOMS:send_error(id,"room_not_available");return
			if raw.has("marathon") and (not raw.marathon is bool or not raw.marathon or not raw.grand or not p.get("marathon_enabled",false)):send_error(id,"room_not_available");return
			if raw.has("economy") and (not raw.economy is bool or not raw.economy or raw.grand or raw.has("marathon") or not p.get("economy_enabled",false)):send_error(id,"room_not_available");return
			if raw.has("grand_economy") and (not raw.grand_economy is bool or not raw.grand_economy or not raw.grand or int(raw["size"])!=4 or not supports_grand_economy() or not p.get("grand_economy_enabled",false) or raw.has("marathon") or raw.has("economy")):send_error(id,"room_not_available");return
			var code:=""
			for attempt in range(8):
				code=crypto.generate_random_bytes(4).hex_encode().to_upper()
				if not private_rooms.has(code):break
			if private_rooms.has(code):send_error(id,"room_not_available");return
			var room:=SiegeSharedPrivateRoom.new(code,int(raw["size"]),raw.grand,account,raw.get("marathon",false),raw.get("economy",false),raw.get("grand_economy",false));private_rooms[code]=room;broadcast_room(room)
		"shared_room_join":
			if raw.size()!=3 or not room_available(id,account,mid) or not SiegeSharedPrivateRoom.valid_code(raw.get("code")) or not SiegeSharedWire.integer(raw.get("side"),-1,1) or not private_rooms.has(raw.code):send_error(id,"room_not_available");return
			var room:SiegeSharedPrivateRoom=private_rooms[raw.code]
			if (room.marathon and not p.get("marathon_enabled",false)) or (room.economy and not p.get("economy_enabled",false)) or (room.grand_economy and not p.get("grand_economy_enabled",false)):send_error(id,"shared_update_required");return
			if not room.join(account,int(raw.side)):send_error(id,"room_slot_unavailable");return
			broadcast_room(room)
		"shared_room_move":
			var room:=private_room_for(account)
			if raw.size()!=2 or room==null or not p.get("shared_enabled",false) or not SiegeSharedWire.integer(raw.get("side"),0,1) or not room.move(account,int(raw.side)):send_error(id,"room_slot_unavailable");return
			broadcast_room(room)
		"shared_room_leave":
			if raw.size()!=1 or private_room_for(account)==null or not p.get("shared_enabled",false):send_error(id,"room_not_available");return
			leave_room(account);send_to(id,{"event":"shared_room_left"})
		"shared_room_start":
			var room:=private_room_for(account)
			if raw.size()!=1 or room==null or not p.get("shared_enabled",false) or not room.can_start(account):send_error(id,"room_not_ready");return
			for member in room.slots:
				var peer:=peer_for(member)
				if peer<0 or not peers[peer].get("shared_enabled",false) or not shared_match_for(member).is_empty() or shared_queue.has(peer) or (room.marathon and not peers[peer].get("marathon_enabled",false)) or (room.economy and not peers[peer].get("economy_enabled",false)) or (room.grand_economy and not peers[peer].get("grand_economy_enabled",false)):send_error(id,"room_not_ready");return
			var members:=room.start(account)
			var mid_new:=launch_shared_match(members,room.team_size,room.grand,room.code,room.marathon,room.economy,room.grand_economy)
			if mid_new.is_empty():room.started=false;send_error(id,"room_not_available");return
			private_rooms.erase(room.code)
		"shared_action":
			if not p.get("shared_enabled",false) or raw.size()!=3 or not raw.has("command") or mid.is_empty() or raw.get("match_id")!=mid:send_error(id,"shared_not_available");return
			var row:Dictionary=shared_matches[mid];var seat:int=row.accounts.find(account)
			if shared_peer(row,seat)!=id:send_error(id,"shared_not_available");return
			var response:Dictionary=row.game.submit(seat,raw.command)
			send_to(id,{"event":"shared_ack","match_id":mid,"response":response,"next_seq":row.game.next_seq[seat]})
		_:send_error(id,"shared_lab_only")
func make_shared_match(size:int)->SiegeSharedMatch:return SiegeSharedMatch.new(catalog,size)
func start_shared_matches()->void:
	for size in [2,4]:start_shared_group(size,false)
	if supports_grand():start_shared_group(4,true)
func start_shared_group(size:int,grand:bool)->void:
	var group:Array[int]=[]
	for peer in shared_queue:
		if int(shared_queue[peer])!=size or not peers.has(peer) or grand_queue.has(peer)!=grand:continue
		var account:=str(peers[peer].account)
		if account.is_empty() or not shared_match_for(account).is_empty() or peer_for(account)!=peer or not peers[peer].get("shared_enabled",false):continue
		group.append(int(peer))
		if group.size()==size*2:break
	if group.size()!=size*2:return
	# Separate opt-in queue; older standard clients never enter a grand
	# geometry. Both pools remain authenticated, loopback and unranked.
	var accounts:Array[String]=[]
	for side in range(2):
		for i in range(size):accounts.append(str(peers[group[i*2+side]].account))
	var mid:=launch_shared_match(accounts,size,grand)
	if not mid.is_empty():
		for peer in group:shared_queue.erase(peer);grand_queue.erase(peer)
func launch_shared_match(accounts:Array[String],size:int,grand:bool,room_code:String="",marathon:bool=false,economy:bool=false,grand_economy:bool=false)->String:
	var mid:=crypto.generate_random_bytes(16).hex_encode()
	if shared_matches.has(mid):return ""
	var game:SiegeSharedMatch=SiegeGrandEconomyMatch.new(catalog) if grand_economy else (SiegeWarEconomyMatch.new(catalog,size) if economy else (SiegeSharedMatch.new(catalog,4,true,marathon) if grand else make_shared_match(size)))
	var names:Array[String]=[]
	for account in accounts:names.append(str(ladder.public_profile(account).name))
	var row:Dictionary={"accounts":accounts,"names":names,"game":game,"offline":{}}
	shared_matches[mid]=row
	if not room_code.is_empty():
		for account in accounts:
			var peer:=peer_for(account)
			if peer>=0:
				var starting:Dictionary={"event":"shared_room_starting","code":room_code,"size":size,"grand":grand}
				if marathon:starting["marathon"]=true
				if economy:starting["economy"]=true
				if grand_economy:starting["grand_economy"]=true
				send_to(peer,starting)
	for seat in range(size*2):send_shared_start(mid,row,seat,false)
	return mid
func disconnect_peer(id:int)->void:
	if not peers.has(id):return
	var account:=str(peers[id].account)
	var owns_connection:=not account.is_empty() and int(account_peer_index.get(account,-1))==id
	shared_queue.erase(id);grand_queue.erase(id)
	if owns_connection:
		leave_room(account)
		var mid:=shared_match_for(account)
		if not mid.is_empty():
			var row:Dictionary=shared_matches[mid];var seat:int=row.accounts.find(account)
			if not row.offline.has(seat) and not row.game.forfeited.has(seat):row.offline[seat]=server_tick+RECONNECT_TICKS
	super(id)
func advance_tick()->void:
	# The base transport's server clock, rate windows and auth expiry remain
	# unchanged; its other pools are never populated by this lab.
	super()
	start_shared_matches()
	for mid in shared_matches.keys():
		var row:Dictionary=shared_matches[mid];var game:SiegeSharedMatch=row.game
		for seat in row.offline.keys():
			if int(row.offline[seat])<=server_tick:
				game.forfeit(int(seat));row.offline.erase(seat)
		game.advance_tick()
		if game.finished:
			for seat in range(game.team_size*2):
				var peer:=shared_peer(row,seat)
				if peer>=0:send_shared_frame(peer,{"event":"shared_end","match_id":mid,"state":shared_state(row,seat),"result":game.result,"ranked":false})
			shared_matches.erase(mid)
		elif game.tick%SHARED_SNAPSHOT_EVERY==0:
			for seat in range(game.team_size*2):
				var peer:=shared_peer(row,seat)
				if peer>=0:send_shared_frame(peer,{"event":"shared_state","match_id":mid,"state":shared_state(row,seat)})

class_name SiegeRankedServer
extends RefCounted
## Loopback development service. Never binds a public interface; production
## authentication, TLS/rate limits and operational deployment are separate.
const TeamMatch=preload("res://pvp/ranked_team_match.gd")
const TeamLadder=preload("res://pvp/ranked_team_ladder.gd")
const MAX_PEERS:int=16
const MAX_PACKET:int=4096
const RECONNECT_TICKS:int=30*15
const SNAPSHOT_EVERY:int=2
const ROOM_TICKS:int=30*300
var tcp:=TCPServer.new()
var peers:Dictionary={}
var queue:Dictionary={}
var mixed_queue:Dictionary={}
var mixed_rotation:int=0
var forge_queue:Dictionary={}
var forge_rotation:int=0
var clockwork_queue:Dictionary={}
var clockwork_rotation:int=0
var matches:Dictionary={}
var team_matches:Dictionary={}
var team_queue:Dictionary={}
var team_rotation:Dictionary={2:0,4:0}
var team_ladder:RefCounted
var rooms:Dictionary={}
var next_peer:int=1
var server_tick:int=0
var catalog:Dictionary
var ladder:SiegeRankedLadder
var crypto:=Crypto.new()
var invite_hash:String=""
const AVAILABLE_ARENAS:Array[String]=[SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET]
# Aggregate operational counters only. Never sent to player clients.
var state_messages:int=0
var state_bytes:int=0
var max_state_bytes:int=0
var active_tick_count:int=0
var slow_tick_count:int=0
var max_tick_us:int=0
func _init(data:Dictionary,store:SiegeRankedLadder)->void:
	catalog=data;ladder=store;team_ladder=TeamLadder.new(store,store.path+".teams")
func require_beta_invite(code:String)->bool:
	if code.length()<32 or code.length()>128:return false
	invite_hash=code.sha256_text();return true
func valid_invite(code:Variant)->bool:
	if invite_hash.is_empty():return code==null
	if not code is String or code.length()<32 or code.length()>128:return false
	var hash_text:String=str(code).sha256_text()
	var mismatch:=0
	for i in range(64):mismatch|=hash_text.unicode_at(i)^invite_hash.unicode_at(i)
	return mismatch==0
func start(port:int=0)->Error:
	if not ladder.healthy:return ERR_FILE_CORRUPT
	return tcp.listen(port,"127.0.0.1")
func port()->int:return tcp.get_local_port()
func stop()->void:
	for id in peers:
		peers[id].ws.close(1000,"dev server stopped")
	peers.clear();queue.clear();mixed_queue.clear();forge_queue.clear();clockwork_queue.clear();matches.clear();team_matches.clear();team_queue.clear();rooms.clear();tcp.stop()
func send_to(id:int,payload:Dictionary)->void:
	if not peers.has(id):return
	var ws:WebSocketPeer=peers[id].ws
	if ws.get_ready_state()!=WebSocketPeer.STATE_OPEN:return
	if ws.get_current_outbound_buffered_amount()>100000:
		ws.close(1008,"slow dev client");return
	var encoded:=JSON.stringify(payload)
	var sent:=ws.send_text(encoded)
	if sent==OK and payload.get("event") in ["state","team_state"]:
		var size_bytes:=encoded.to_utf8_buffer().size()
		state_messages+=1;state_bytes+=size_bytes;max_state_bytes=maxi(max_state_bytes,size_bytes)
func send_error(id:int,reason:String)->void:send_to(id,{"event":"error","reason":reason})
func peer_for(account:String)->int:
	for id in peers:
		if peers[id].account==account and peers[id].ws.get_ready_state()==WebSocketPeer.STATE_OPEN:return int(id)
	return -1
func match_for(account:String)->String:
	for id in matches:
		if account in matches[id].accounts:return str(id)
	return ""
func state_for_peer(m:Dictionary,seat:int)->Dictionary:
	var state:Dictionary=m.duel.state_for(seat)
	state["opponent_offline_ticks"]=maxi(0,int(m.offline.get(1-seat,server_tick))-server_tick)
	return state
func peer_supports_arena(peer:int,ruleset:String)->bool:
	if not peers.has(peer):return false
	return ruleset==SiegeRankedDuel.RULESET or (ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET and bool(peers[peer].get("moonbridge",false))) or (ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET and bool(peers[peer].get("thunderforge",false))) or (ruleset==SiegeRankedDuel.CLOCKWORK_RULESET and bool(peers[peer].get("clockwork",false)))
func peer_supports_match(peer:int,m:Dictionary)->bool:
	if not peer_supports_arena(peer,m.duel.ruleset):return false
	if not bool(m.get("ranked",true)):return true
	if m.duel.ruleset==SiegeRankedDuel.CLOCKWORK_RULESET:return bool(peers[peer].get("clockwork_ranked",false))
	if m.duel.ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET:return bool(peers[peer].get("mixed_ranked",false))
	if m.duel.ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET:return bool(peers[peer].get("forge_ranked",false))
	return true
func match_peer(m:Dictionary,seat:int)->int:
	if m.offline.has(seat):return -1
	var peer:=peer_for(m.accounts[seat])
	return peer if peer_supports_match(peer,m) else -1
func attach_account(peer:int,account:String)->void:
	peers[peer].account=account
	resume_account(peer,account)
func resume_account(peer:int,account:String)->void:
	var mid:=match_for(account)
	if not mid.is_empty():
		var m:Dictionary=matches[mid]
		var seat:int=m.accounts.find(account)
		# An older application may authenticate with valid credentials but
		# never receives a different map, nor can it reset an offline grace.
		if not peer_supports_match(peer,m) or not m.offline.has(seat) or int(m.offline[seat])<=server_tick:return
		m.offline.erase(seat)
		send_to(match_peer(m,1-seat),{"event":"opponent_reconnected","match_id":mid})
		send_to(peer,{"event":"match_start","match_id":mid,"state":state_for_peer(m,seat),"opponent":ladder.public_profile(m.accounts[1-seat]),"reconnected":true,"ranked":m.get("ranked",true)})
func poll_network()->void:
	while tcp.is_connection_available():
		var stream:=tcp.take_connection()
		if peers.size()>=MAX_PEERS:stream.disconnect_from_host();continue
		var ws:=WebSocketPeer.new();ws.inbound_buffer_size=8192;ws.outbound_buffer_size=131072
		if ws.accept_stream(stream)!=OK:stream.disconnect_from_host();continue
		peers[next_peer]={"ws":ws,"account":"","connected_tick":server_tick,"request_window":server_tick,"request_count":0,"auth_failures":0,"moonbridge":false,"mixed_ranked":false,"thunderforge":false,"forge_ranked":false,"clockwork":false,"clockwork_ranked":false,"queue_status":false,"team_support":false,"team_mixed":false}
		next_peer+=1
	for id in peers.keys():
		var ws:WebSocketPeer=peers[id].ws
		ws.poll()
		match ws.get_ready_state():
			WebSocketPeer.STATE_OPEN:
				if peers[id].account.is_empty() and server_tick-int(peers[id].connected_tick)>300:
					ws.close(1008,"authentication timeout");continue
				if ws.get_available_packet_count()>16:
					ws.close(1008,"too many packets");continue
				while ws.get_available_packet_count()>0:
					var packet:=ws.get_packet()
					if packet.size()>MAX_PACKET or not ws.was_string_packet():
						ws.close(1008,"invalid packet");break
					var raw=JSON.parse_string(packet.get_string_from_utf8())
					if not raw is Dictionary:
						send_error(int(id),"bad_json");continue
					handle(int(id),raw)
			WebSocketPeer.STATE_CLOSED:
				disconnect_peer(int(id))
			WebSocketPeer.STATE_CONNECTING:
				if server_tick-int(peers[id].connected_tick)>150:ws.close(1008,"handshake timeout")
func disconnect_peer(id:int)->void:
	if not peers.has(id):return
	var account:=str(peers[id].account)
	queue.erase(id);mixed_queue.erase(id);forge_queue.erase(id);clockwork_queue.erase(id);team_queue.erase(id);remove_room(account);peers.erase(id)
	if account.is_empty():return
	var team_mid:=team_match_for(account)
	if not team_mid.is_empty():
		var tm:Dictionary=team_matches[team_mid];var team_seat:int=tm.accounts.find(account)
		if not tm.offline.has(team_seat):tm.offline[team_seat]=server_tick+RECONNECT_TICKS
		return
	var mid:=match_for(account)
	if not mid.is_empty():
		var m:Dictionary=matches[mid]
		var seat:int=m.accounts.find(account)
		if m.offline.has(seat):return # unsupported/repeated auth cannot extend grace
		m.offline[seat]=server_tick+RECONNECT_TICKS
		var other:=match_peer(m,1-seat)
		send_to(other,{"event":"opponent_disconnected","grace_ticks":RECONNECT_TICKS})
func authentication_error(id:int,reason:String)->void:
	peers[id].auth_failures=int(peers[id].auth_failures)+1
	send_error(id,reason)
	if int(peers[id].auth_failures)>=3:peers[id].ws.close(1008,"authentication limit")
func handle(id:int,raw:Dictionary)->void:
	var p:Dictionary=peers[id]
	if server_tick-int(p.request_window)>=30:p.request_window=server_tick;p.request_count=0
	p.request_count=int(p.request_count)+1
	if p.request_count>50:p.ws.close(1008,"request rate");return
	var op=raw.get("op")
	if not op is String:send_error(id,"bad_op");return
	var account:=str(peers[id].account)
	if op=="register" or op=="auth":
		if not account.is_empty() or raw.get("ruleset")!=SiegeRankedDuel.RULESET:send_error(id,"auth_denied");return
		if op=="register":
			var expected_size:=3 if invite_hash.is_empty() else 4
			if raw.size()!=expected_size or not raw.get("name") is String or not valid_invite(raw.get("invite")):
				authentication_error(id,"invitation_or_registration_invalid");return
			var credentials:=ladder.register(raw.name)
			if credentials.is_empty():send_error(id,"registration_failed");return
			attach_account(id,credentials.id)
			send_to(id,{"event":"registered","id":credentials.id,"token":credentials.token,"profile":ladder.public_profile(credentials.id),"arena_rulesets":AVAILABLE_ARENAS,"ranked_mixed":true,"ranked_forge":true,"ranked_clockwork":true,"queue_status":true,"team_modes":[2,4] if team_ladder.healthy else [],"team_mixed":team_ladder.healthy})
		else:
			if raw.size()!=4 or not raw.get("id") is String or not raw.get("token") is String or not ladder.authenticate(raw.id,raw.token) or peer_for(raw.id)>=0:
				authentication_error(id,"auth_denied");return
			attach_account(id,raw.id)
			send_to(id,{"event":"authenticated","profile":ladder.public_profile(raw.id),"arena_rulesets":AVAILABLE_ARENAS,"ranked_mixed":true,"ranked_forge":true,"ranked_clockwork":true,"queue_status":true,"team_modes":[2,4] if team_ladder.healthy else [],"team_mixed":team_ladder.healthy})
		return
	if account.is_empty():send_error(id,"auth_required");return
	match op:
		"team_support":
			if (raw.size()!=2 and (raw.size()!=3 or raw.get("mixed")!=true)) or raw.get("protocol")!=TeamMatch.TEAM_PROTOCOL or not team_ladder.healthy:send_error(id,"team_update_required");return
			p["team_support"]=true
			if raw.get("mixed")==true:p["team_mixed"]=true
			send_to(id,{"event":"team_support","protocol":TeamMatch.TEAM_PROTOCOL,"modes":[2,4],"mixed":bool(p.team_mixed),"resumable":team_resumable(account,id)})
			resume_team(id,account)
		"team_queue":
			var size=raw.get("size");var mixed:bool=raw.get("mixed")==true
			if raw.size()!=2+int(mixed) or (mixed and not p.get("team_mixed",false)) or not valid_team_size(size) or not p.get("team_support",false) or not team_ladder.healthy or queue.has(id) or not match_for(account).is_empty() or not team_match_for(account).is_empty() or not room_for(account).is_empty():send_error(id,"team_not_available");return
			if not team_queue.has(id):team_queue[id]={"size":int(size),"since":server_tick,"mixed":mixed}
			send_to(id,{"event":"team_queued","size":team_queue[id]["size"],"mixed":team_queue[id].mixed})
		"team_leave":
			if raw.size()!=1:send_error(id,"bad_fields");return
			team_queue.erase(id);send_to(id,{"event":"team_queue_left"})
		"team_ladder":
			if raw.size()!=2 or not valid_team_size(raw.get("size")) or not p.get("team_support",false):send_error(id,"team_update_required");return
			var size:=int(raw.get("size"))
			send_to(id,{"event":"team_ladder","size":size,"rows":team_ladder.leaderboard(size),"profile":team_ladder.profile(size,account)})
		"team_history":
			if raw.size()!=2 or not valid_team_size(raw.get("size")) or not p.get("team_support",false):send_error(id,"team_update_required");return
			var size:=int(raw.get("size"))
			send_to(id,{"event":"team_history","size":size,"history":team_ladder.personal_history(size,account)})
		"team_action":
			var mid:=team_match_for(account)
			if raw.size()!=2 or mid.is_empty() or not p.get("team_support",false):send_error(id,"no_team_match");return
			var m:Dictionary=team_matches[mid];var seat:int=m.accounts.find(account)
			if team_peer(m,seat)!=id:send_error(id,"team_not_available");return
			var response:Dictionary=m.game.submit(seat,raw.get("command"))
			send_to(id,{"event":"team_action_ack","match_id":mid,"response":response})
		"queue_status_support":
			if raw.size()!=1:send_error(id,"bad_fields");return
			p["queue_status"]=true
			send_to(id,{"event":"queue_status_support"})
			if queue.has(id):send_queue_status(id)
		"arena_support":
			# Optional additive handshake; old clients keep the base ruleset.
			# Nothing here selects a map or accepts a client score.
			if raw.get("ruleset")==SiegeRankedDuel.CLOCKWORK_RULESET:
				# Friend-only clients remain supported. Ranked is separately negotiated.
				if raw.size()!=2 and (raw.size()!=3 or raw.get("ranked_clockwork")!=true):send_error(id,"unsupported_arena");return
				p["clockwork"]=true
				if raw.get("ranked_clockwork")==true:p["clockwork_ranked"]=true
				send_to(id,{"event":"arena_support","ruleset":SiegeRankedDuel.CLOCKWORK_RULESET,"ranked_clockwork":bool(p.clockwork_ranked)})
			elif raw.get("ruleset")==SiegeRankedDuel.THUNDERFORGE_RULESET:
				if raw.size()!=2 and (raw.size()!=3 or raw.get("ranked_forge")!=true):send_error(id,"unsupported_arena");return
				p["thunderforge"]=true
				if raw.get("ranked_forge")==true:p["forge_ranked"]=true
				send_to(id,{"event":"arena_support","ruleset":SiegeRankedDuel.THUNDERFORGE_RULESET,"ranked_forge":bool(p.forge_ranked)})
			else:
				if (raw.size()!=2 and (raw.size()!=3 or raw.get("ranked_mixed")!=true)) or raw.get("ruleset")!=SiegeRankedDuel.MOONBRIDGE_RULESET:send_error(id,"unsupported_arena");return
				p["moonbridge"]=true
				if raw.get("ranked_mixed")==true:p["mixed_ranked"]=true
				send_to(id,{"event":"arena_support","ruleset":SiegeRankedDuel.MOONBRIDGE_RULESET,"ranked_mixed":bool(p.mixed_ranked)})
			resume_account(id,account)
		"queue","queue_mixed":
			var wants_forge:bool=op=="queue_mixed" and raw.get("forge")==true
			var wants_clockwork:bool=wants_forge and raw.get("clockwork")==true
			if raw.size()!=1+int(wants_forge)+int(wants_clockwork) or team_queue.has(id) or not team_match_for(account).is_empty() or not match_for(account).is_empty() or not room_for(account).is_empty():send_error(id,"not_available");return
			if wants_clockwork and not bool(p.get("clockwork_ranked",false)):send_error(id,"arena_update_required");return
			if wants_forge and not bool(p.get("forge_ranked",false)):send_error(id,"arena_update_required");return
			if op=="queue_mixed" and not bool(p.get("mixed_ranked",false)):send_error(id,"arena_update_required");return
			# The first request owns the current search; a player must cancel
			# rather than silently changing their pool while already queued.
			if not queue.has(id):
				queue[id]=server_tick
				if op=="queue_mixed":mixed_queue[id]=true
				if wants_forge:forge_queue[id]=true
				if wants_clockwork:clockwork_queue[id]=true
			send_to(id,{"event":"queued","profile":ladder.public_profile(account),"mixed":mixed_queue.has(id),"forge":forge_queue.has(id),"clockwork":clockwork_queue.has(id)})
			if bool(p.get("queue_status",false)):send_queue_status(id)
		"leave_queue":
			if raw.size()!=1:send_error(id,"bad_fields");return
			queue.erase(id);mixed_queue.erase(id);forge_queue.erase(id);clockwork_queue.erase(id);send_to(id,{"event":"queue_left"})
		"create_room":
			if (raw.size()!=1 and (raw.size()!=2 or not raw.has("ruleset"))) or queue.has(id) or team_queue.has(id) or not team_match_for(account).is_empty() or not match_for(account).is_empty() or not room_for(account).is_empty():send_error(id,"not_available");return
			var ruleset=raw.get("ruleset",SiegeRankedDuel.RULESET)
			if not ruleset is String or not peer_supports_arena(id,ruleset):send_error(id,"arena_update_required");return
			var code:=crypto.generate_random_bytes(6).hex_encode().to_upper()
			if code.length()!=12 or rooms.has(code):send_error(id,"room_unavailable");return
			rooms[code]={"account":account,"expires":server_tick+ROOM_TICKS,"ruleset":ruleset}
			send_to(id,{"event":"room_created","code":code,"expires_ticks":ROOM_TICKS,"ruleset":ruleset})
		"leave_room":
			if raw.size()!=1:send_error(id,"bad_fields");return
			remove_room(account);send_to(id,{"event":"room_left"})
		"join_room":
			if raw.size()!=2 or not raw.get("code") is String or queue.has(id) or team_queue.has(id) or not team_match_for(account).is_empty() or not match_for(account).is_empty() or not room_for(account).is_empty():send_error(id,"not_available");return
			var code:String=raw.code
			if not valid_room_code(code) or not rooms.has(code):send_error(id,"room_unavailable");return
			var owner:String=rooms[code].account
			var other:=peer_for(owner)
			if rooms[code].expires<=server_tick or owner==account or other<0 or not team_match_for(owner).is_empty() or team_queue.has(other) or not match_for(owner).is_empty() or queue.has(other):send_error(id,"room_unavailable");return
			var ruleset:String=rooms[code].get("ruleset",SiegeRankedDuel.RULESET)
			if not peer_supports_arena(id,ruleset) or not peer_supports_arena(other,ruleset):send_error(id,"arena_update_required");return
			if begin_match(other,id,false,ruleset):rooms.erase(code)
			else:send_error(id,"room_unavailable")
		"ladder":
			if raw.size()!=1:send_error(id,"bad_fields");return
			send_to(id,{"event":"ladder","season":SiegeRankedDuel.SEASON,"rows":ladder.leaderboard(),"standing":ladder.personal_standing(account)})
		"history":
			if raw.size()!=1:send_error(id,"bad_fields");return
			send_to(id,{"event":"history","season":SiegeRankedDuel.SEASON,"history":ladder.personal_history(account)})
		"action":
			var mid:=match_for(account)
			if raw.size()!=2 or mid.is_empty():send_error(id,"no_match");return
			var m:Dictionary=matches[mid]
			var seat:int=m.accounts.find(account)
			if match_peer(m,seat)!=id:send_error(id,"arena_update_required");return
			var response:Dictionary=m.duel.submit(seat,raw.get("command"))
			send_to(id,{"event":"action_ack","response":response})
		_:
			send_error(id,"unknown_action")
func room_for(account:String)->String:
	for code in rooms:
		if rooms[code].account==account:return str(code)
	return ""
func remove_room(account:String)->void:
	var code:=room_for(account)
	if not code.is_empty():rooms.erase(code)
func valid_room_code(code:String)->bool:
	if code.length()!=12:return false
	for i in range(code.length()):
		if code[i] not in "0123456789ABCDEF":return false
	return true
func begin_match(a:int,b:int,ranked:bool,ruleset:String=SiegeRankedDuel.RULESET)->bool:
	if not peers.has(a) or not peers.has(b) or a==b:return false
	if ranked and ruleset==SiegeRankedDuel.CLOCKWORK_RULESET and not (clockwork_queue.has(a) and clockwork_queue.has(b) and forge_queue.has(a) and forge_queue.has(b) and bool(peers[a].clockwork_ranked) and bool(peers[b].clockwork_ranked) and bool(peers[a].forge_ranked) and bool(peers[b].forge_ranked)):return false
	if ranked and ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET and not (forge_queue.has(a) and forge_queue.has(b) and bool(peers[a].forge_ranked) and bool(peers[b].forge_ranked)):return false
	if ranked and ruleset!=SiegeRankedDuel.RULESET and not (mixed_queue.has(a) and mixed_queue.has(b)):return false
	if not peer_supports_arena(a,ruleset) or not peer_supports_arena(b,ruleset):return false
	var account_a:=str(peers[a].account);var account_b:=str(peers[b].account)
	if account_a.is_empty() or account_b.is_empty() or account_a==account_b:return false
	if not match_for(account_a).is_empty() or not match_for(account_b).is_empty() or not team_match_for(account_a).is_empty() or not team_match_for(account_b).is_empty() or team_queue.has(a) or team_queue.has(b):return false
	var mid:=crypto.generate_random_bytes(16).hex_encode()
	if mid.length()!=32 or matches.has(mid) or ladder.matches.has(mid):return false
	var duel:=SiegeRankedDuel.new(catalog,ruleset)
	var accounts:Array[String]=[account_a,account_b]
	matches[mid]={"duel":duel,"accounts":accounts,"offline":{},"ranked":ranked}
	queue.erase(a);queue.erase(b);mixed_queue.erase(a);mixed_queue.erase(b);forge_queue.erase(a);forge_queue.erase(b);clockwork_queue.erase(a);clockwork_queue.erase(b)
	send_to(a,{"event":"match_start","match_id":mid,"state":state_for_peer(matches[mid],0),"opponent":ladder.public_profile(account_b),"reconnected":false,"ranked":ranked})
	send_to(b,{"event":"match_start","match_id":mid,"state":state_for_peer(matches[mid],1),"opponent":ladder.public_profile(account_a),"reconnected":false,"ranked":ranked})
	return true
static func search_radius(wait_ticks:int)->int:
	return mini(600,100+50*int(maxi(0,wait_ticks)/(30*10)))
func send_queue_status(id:int)->void:
	if not queue.has(id) or not peers.has(id) or not bool(peers[id].get("queue_status",false)):return
	var elapsed:=maxi(0,server_tick-int(queue[id]))
	send_to(id,{"event":"queue_status","wait_seconds":int(elapsed/30),"own_radius":search_radius(elapsed)})
func match_queue()->void:
	var ids:=queue.keys()
	for i in range(ids.size()):
		var a:=int(ids[i])
		if not queue.has(a) or not peers.has(a):continue
		var account_a:=str(peers[a].account)
		var rating_a:=int(ladder.public_profile(account_a).rating)
		var best:=-1
		var best_gap:=1000000
		for j in range(i+1,ids.size()):
			var b:=int(ids[j])
			if not queue.has(b) or not peers.has(b):continue
			var account_b:=str(peers[b].account)
			if account_a==account_b:continue
			var rating_b:=int(ladder.public_profile(account_b).rating)
			var elapsed:=maxi(server_tick-int(queue[a]),server_tick-int(queue[b]))
			var radius:=search_radius(elapsed)
			var gap:=absi(rating_a-rating_b)
			if gap<=radius and gap<best_gap:best_gap=gap;best=b
		if best<0:continue
		var both_mixed:=mixed_queue.has(a) and mixed_queue.has(best) and peer_supports_arena(a,SiegeRankedDuel.MOONBRIDGE_RULESET) and peer_supports_arena(best,SiegeRankedDuel.MOONBRIDGE_RULESET)
		var both_forge:=both_mixed and forge_queue.has(a) and forge_queue.has(best) and bool(peers[a].forge_ranked) and bool(peers[best].forge_ranked)
		var both_clockwork:=both_forge and clockwork_queue.has(a) and clockwork_queue.has(best) and bool(peers[a].clockwork_ranked) and bool(peers[best].clockwork_ranked)
		var ruleset:String=SiegeRankedDuel.RULESET
		if both_clockwork:ruleset=[SiegeRankedDuel.CLOCKWORK_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.RULESET][clockwork_rotation%4]
		elif both_forge:ruleset=[SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.RULESET][forge_rotation%3]
		elif both_mixed and mixed_rotation%2==0:ruleset=SiegeRankedDuel.MOONBRIDGE_RULESET
		if begin_match(a,best,true,ruleset):
			if both_clockwork:clockwork_rotation+=1
			elif both_forge:forge_rotation+=1
			elif both_mixed:mixed_rotation+=1
func private_metrics()->Dictionary:
	return {"peers":peers.size(),"queued":queue.size(),"rooms":rooms.size(),"matches":matches.size(),"server_ticks":server_tick,"active_ticks":active_tick_count,"slow_ticks":slow_tick_count,"max_tick_us":max_tick_us,"state_messages":state_messages,"state_bytes":state_bytes,"max_state_bytes":max_state_bytes}
func advance_tick()->void:
	var started:=Time.get_ticks_usec()
	server_tick+=1
	for code in rooms.keys():
		if int(rooms[code].expires)<=server_tick:
			send_to(peer_for(rooms[code].account),{"event":"room_expired"});rooms.erase(code)
	match_queue();match_team_queue()
	if server_tick%30==0:
		for peer in queue:send_queue_status(int(peer))
	for mid in matches.keys():
		var m:Dictionary=matches[mid]
		var duel:SiegeRankedDuel=m.duel
		# Both dropped: no ladder changes. Otherwise the server continues
		# real play during one reconnect window and eventually adjudicates.
		var expired:Array[int]=[]
		for seat in m.offline:
			if int(m.offline[seat])<=server_tick:expired.append(int(seat))
		if expired.size()>0:
			if m.offline.size()==2:
				matches.erase(mid);continue
			duel.forfeit(expired[0])
		duel.advance_tick()
		if duel.finished:
			if m.offline.size()==2:
				matches.erase(mid);continue
			var ranked:bool=m.get("ranked",true)
			var result:Dictionary=ladder.record_match(mid,m.accounts[0],m.accounts[1],duel) if ranked else {"match_id":mid,"winner":duel.winner,"delta_a":0,"delta_b":0,"a":ladder.public_profile(m.accounts[0]),"b":ladder.public_profile(m.accounts[1])}
			for seat in range(2):
				var peer:=match_peer(m,seat)
				if result.is_empty():send_error(peer,"result_not_persisted")
				else:
					var ending:Dictionary={"event":"match_end","match_id":mid,"result":result,"score":duel.result,"seat":seat,"ranked":ranked}
					# Score is persisted immediately. Own final active visuals may
					# accompany the result without moving either combat clock.
					var board:=duel.boards[seat]
					var active_shrine:bool=board.attack_fx.any(func(f):return f.kind=="shrine_hit" and int(f.get("loss",0))>0 and float(f.time)>0.0)
					if duel.result.reason!="disconnect_forfeit" and board.phase in ["won","lost"] and (not board.defeat_fx.is_empty() or active_shrine):
						ending["final_state"]=state_for_peer(m,seat)
					send_to(peer,ending)
			matches.erase(mid)
		elif server_tick%SNAPSHOT_EVERY==0:
			for seat in range(2):
				send_to(match_peer(m,seat),{"event":"state","match_id":mid,"state":state_for_peer(m,seat)})
	advance_teams()
	if not matches.is_empty() or not team_matches.is_empty():
		active_tick_count+=1
		var elapsed:=Time.get_ticks_usec()-started
		max_tick_us=maxi(max_tick_us,elapsed)
		if elapsed>1000000/SiegeRankedDuel.TICK_RATE:slow_tick_count+=1

func valid_team_size(value:Variant)->bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and int(value) in [2,4]
func team_match_for(account:String)->String:
	for id in team_matches:
		if account in team_matches[id].accounts:return str(id)
	return ""
func team_peer(m:Dictionary,seat:int)->int:
	if m.offline.has(seat) or m.game.forfeited.has(seat):return -1
	var peer:=peer_for(m.accounts[seat])
	return peer if supports_team_match(peer,m) else -1
func supports_team_match(peer:int,m:Dictionary)->bool:
	return peer>=0 and peers.has(peer) and peers[peer].get("team_support",false) and (m.game.ruleset==SiegeRankedDuel.RULESET or peers[peer].get("team_mixed",false))
func team_state(m:Dictionary,seat:int)->Dictionary:
	var state:Dictionary=m.game.state_for(seat)
	for member in state.members:
		member["offline_ticks"]=maxi(0,int(m.offline.get(int(member.seat),server_tick))-server_tick)
	return state
func send_team_start(mid:String,m:Dictionary,seat:int,reconnected:bool)->void:
	var profiles:Array[Dictionary]=[]
	for account in m.accounts:profiles.append(team_ladder.profile(m.game.team_size,account))
	send_to(team_peer(m,seat),{"event":"team_match_start","match_id":mid,"state":team_state(m,seat),"profiles":profiles,"reconnected":reconnected})
func team_resumable(account:String,peer:int)->bool:
	var mid:=team_match_for(account)
	if mid.is_empty():return false
	var m:Dictionary=team_matches[mid];var seat:int=m.accounts.find(account)
	return supports_team_match(peer,m) and m.offline.has(seat) and int(m.offline[seat])>server_tick and not m.game.forfeited.has(seat)
func resume_team(peer:int,account:String)->void:
	var mid:=team_match_for(account)
	if mid.is_empty():return
	var m:Dictionary=team_matches[mid];var seat:int=m.accounts.find(account)
	if not team_resumable(account,peer):return
	m.offline.erase(seat)
	send_team_start(mid,m,seat,true)
func balanced_seats(ids:Array[int],size:int)->Array[int]:
	# Exhaustively choose the smallest mean rating gap from the 4/8
	# eligible peers. Fix first seat to team A to avoid mirrored duplicates.
	var ratings:Array[int]=[]
	for id in ids:ratings.append(int(team_ladder.profile(size,peers[id].account).rating))
	var total:=0
	for rating in ratings:total+=rating
	var best_mask:=0;var best_gap:=10000000
	for mask in range(1,1<<ids.size(),2):
		var count:=0;var sum_a:=0
		for i in range(ids.size()):
			if mask&(1<<i):count+=1;sum_a+=ratings[i]
		if count!=size:continue
		var gap:=absi(sum_a*2-total)
		if gap<best_gap:best_gap=gap;best_mask=mask
	var a:Array[int]=[];var b:Array[int]=[]
	for i in range(ids.size()):
		if best_mask&(1<<i):a.append(ids[i])
		else:b.append(ids[i])
	return a+b
func match_team_queue()->void:
	for size in [2,4]:
		var pool:Array[int]=[]
		for peer in team_queue:
			if peers.has(peer) and int(team_queue[peer]["size"])==size:pool.append(int(peer))
		if pool.size()<size*2:continue
		var anchor:=pool[0];var rating:=int(team_ladder.profile(size,peers[anchor].account).rating)
		var eligible:Array[int]=[]
		for peer in pool:
			var elapsed:=maxi(server_tick-int(team_queue[anchor].since),server_tick-int(team_queue[peer].since))
			if absi(rating-int(team_ladder.profile(size,peers[peer].account).rating))<=search_radius(elapsed):eligible.append(peer)
			if eligible.size()==size*2:break
		if eligible.size()==size*2:
			# Every participant must explicitly opt into the expanded map pool.
			var mixed:bool=eligible.all(func(peer):return team_queue[peer].mixed and peers[peer].team_mixed)
			var arena:String=SiegeRankedDuel.RULESET
			if mixed:arena=[SiegeRankedDuel.CLOCKWORK_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.RULESET][int(team_rotation[size])%4]
			if begin_team_match(balanced_seats(eligible,size),size,arena) and mixed:team_rotation[size]=int(team_rotation[size])+1
func begin_team_match(ids:Array[int],size:int,arena:String=SiegeRankedDuel.RULESET)->bool:
	if not team_ladder.healthy or not valid_team_size(size) or ids.size()!=size*2 or arena not in AVAILABLE_ARENAS:return false
	var accounts:Array[String]=[]
	for id in ids:
		if not peers.has(id) or not peers[id].get("team_support",false) or not team_queue.has(id) or int(team_queue[id]["size"])!=size or queue.has(id):return false
		if arena!=SiegeRankedDuel.RULESET and (not peers[id].get("team_mixed",false) or not team_queue[id].mixed):return false
		var account:=str(peers[id].account)
		if account.is_empty() or account in accounts or not match_for(account).is_empty() or not team_match_for(account).is_empty() or not room_for(account).is_empty():return false
		accounts.append(account)
	var mid:=crypto.generate_random_bytes(16).hex_encode()
	if mid.length()!=32 or team_matches.has(mid) or team_ladder.matches.has(mid) or matches.has(mid):return false
	team_matches[mid]={"game":TeamMatch.new(catalog,size,arena),"accounts":accounts,"offline":{}}
	for id in ids:team_queue.erase(id)
	for seat in range(ids.size()):send_team_start(mid,team_matches[mid],seat,false)
	return true
func advance_teams()->void:
	for mid in team_matches.keys():
		var m:Dictionary=team_matches[mid];var game:RefCounted=m.game
		# Everyone disconnected: discard only after all grace periods expire.
		var all_expired:bool=m.offline.size()==m.accounts.size()
		for seat in m.offline:
			if int(m.offline[seat])<=server_tick:game.forfeit_seat(int(seat))
			else:all_expired=false
		if all_expired:team_matches.erase(mid);continue
		game.advance_tick()
		if game.finished:
			# A match with no connected players is never used to farm rating.
			var present:=false
			for seat in range(m.accounts.size()):
				if team_peer(m,seat)>=0:present=true;break
			if not present:team_matches.erase(mid);continue
			var result:Dictionary=team_ladder.record_match(mid,m.accounts,game)
			for seat in range(m.accounts.size()):
				var peer:=team_peer(m,seat)
				if result.is_empty():send_error(peer,"team_result_not_persisted")
				else:send_to(peer,{"event":"team_match_end","match_id":mid,"seat":seat,"result":game.result,"delta":result.deltas[seat],"profile":team_ladder.profile(game.team_size,m.accounts[seat])})
			team_matches.erase(mid)
		elif server_tick%SNAPSHOT_EVERY==0:
			for seat in range(m.accounts.size()):send_to(team_peer(m,seat),{"event":"team_state","match_id":mid,"state":team_state(m,seat)})

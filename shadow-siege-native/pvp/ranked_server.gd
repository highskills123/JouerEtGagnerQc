class_name SiegeRankedServer
extends RefCounted
## Loopback development service. Never binds a public interface; production
## authentication, TLS/rate limits and operational deployment are separate.
const TeamMatch=preload("res://pvp/ranked_team_match.gd")
const TeamLadder=preload("res://pvp/ranked_team_ladder.gd")
const TeamParty=preload("res://pvp/ranked_team_party.gd")
const MAX_PEERS:int=16 # Conservative default, including existing dev tests.
const MAX_PRIVATE_LAB_PEERS:int=32
var peer_limit:int=MAX_PEERS
const MAX_PACKET:int=4096
const RECONNECT_TICKS:int=30*15
const SNAPSHOT_EVERY:int=2
const ROOM_TICKS:int=30*300
const TEAM_WATCH_SWITCH_TICKS:int=10
const TEAM_WATCH_PACKET_LIMIT:int=90000
const TEAM_WATCH_FIELDS:Array[String]=["ruleset","tick","seat","team","team_size","phase","wave","gold","lives","kills","build_ticks","pending_lanes","active_lanes","forecast","towers","enemies","ward_links","sounds","hero","projectiles","effects","gate_pulses","ritual_arrivals","defeats","titan_arrivals"]
var tcp:=TCPServer.new()
var peers:Dictionary={}
# One trusted account-to-connection index. A closing connection stays
# reserved until disconnect cleanup has recorded the real match grace.
var account_peer_index:Dictionary={}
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
var party_registry=TeamParty.new()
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
var team_state_messages:int=0
var team_state_bytes:int=0
var max_team_state_bytes:int=0
var team_watch_frames:int=0
var team_watch_bytes:int=0
var active_tick_count:int=0
var slow_tick_count:int=0
var max_tick_us:int=0
func _init(data:Dictionary,store:SiegeRankedLadder)->void:
	catalog=data;ladder=store;team_ladder=TeamLadder.new(store,store.path+".teams")
func require_beta_invite(code:String)->bool:
	if code.length()<32 or code.length()>128:return false
	invite_hash=code.sha256_text();return true
## Only the trusted local host may raise the cap, before listening and
## after an invite is configured. Not a client command or public exposure.
func configure_private_peer_limit(limit:int)->bool:
	if tcp.is_listening() or not peers.is_empty() or limit<MAX_PEERS or limit>MAX_PRIVATE_LAB_PEERS:return false
	if limit>MAX_PEERS and invite_hash.is_empty():return false
	peer_limit=limit
	return true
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
	peers.clear();account_peer_index.clear();queue.clear();mixed_queue.clear();forge_queue.clear();clockwork_queue.clear();matches.clear();team_matches.clear();team_queue.clear();party_registry=TeamParty.new();rooms.clear();tcp.stop()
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
		if payload.event=="team_state":
			team_state_messages+=1;team_state_bytes+=size_bytes;max_team_state_bytes=maxi(max_team_state_bytes,size_bytes)
func send_error(id:int,reason:String)->void:send_to(id,{"event":"error","reason":reason})
func has_account_connection(account:String)->bool:
	if not account_peer_index.has(account):return false
	var id:=int(account_peer_index[account])
	if not peers.has(id) or str(peers[id].account)!=account:
		account_peer_index.erase(account);return false
	return true
func peer_for(account:String)->int:
	if not has_account_connection(account):return -1
	var id:=int(account_peer_index[account])
	return id if peers[id].ws.get_ready_state()==WebSocketPeer.STATE_OPEN else -1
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
	peers[peer].account=account;account_peer_index[account]=peer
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
		if peers.size()>=peer_limit:stream.disconnect_from_host();continue
		var ws:=WebSocketPeer.new();ws.inbound_buffer_size=8192;ws.outbound_buffer_size=131072
		if ws.accept_stream(stream)!=OK:stream.disconnect_from_host();continue
		peers[next_peer]={"ws":ws,"account":"","connected_tick":server_tick,"request_window":server_tick,"request_count":0,"auth_failures":0,"moonbridge":false,"mixed_ranked":false,"thunderforge":false,"forge_ranked":false,"clockwork":false,"clockwork_ranked":false,"queue_status":false,"team_support":false,"team_mixed":false,"team_party":false}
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
	var owns_connection:bool=not account.is_empty() and int(account_peer_index.get(account,-1))==id
	queue.erase(id);mixed_queue.erase(id);forge_queue.erase(id);clockwork_queue.erase(id);team_queue.erase(id)
	if owns_connection:
		account_peer_index.erase(account);remove_room(account)
	peers.erase(id)
	if not owns_connection:return
	var party_code:String=party_registry.code_for(account)
	if not party_code.is_empty():
		party_registry.cancel(account,server_tick,"A squad member disconnected. Search cancelled.");broadcast_party(party_code)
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
			send_to(id,{"event":"registered","id":credentials.id,"token":credentials.token,"profile":ladder.public_profile(credentials.id),"arena_rulesets":AVAILABLE_ARENAS,"ranked_mixed":true,"ranked_forge":true,"ranked_clockwork":true,"queue_status":true,"team_modes":[2,4] if team_ladder.healthy else [],"team_mixed":team_ladder.healthy,"team_party":team_ladder.healthy})
		else:
			if raw.size()!=4 or not raw.get("id") is String or not raw.get("token") is String or not ladder.authenticate(raw.id,raw.token) or has_account_connection(raw.id):
				authentication_error(id,"auth_denied");return
			attach_account(id,raw.id)
			send_to(id,{"event":"authenticated","profile":ladder.public_profile(raw.id),"arena_rulesets":AVAILABLE_ARENAS,"ranked_mixed":true,"ranked_forge":true,"ranked_clockwork":true,"queue_status":true,"team_modes":[2,4] if team_ladder.healthy else [],"team_mixed":team_ladder.healthy,"team_party":team_ladder.healthy})
		return
	if account.is_empty():send_error(id,"auth_required");return
	match op:
		"team_support":
			var mixed:bool=raw.get("mixed")==true;var party:bool=raw.get("party")==true
			if raw.size()!=2+int(mixed)+int(party) or raw.get("protocol")!=TeamMatch.TEAM_PROTOCOL or not team_ladder.healthy:send_error(id,"team_update_required");return
			p["team_support"]=true
			if mixed:p["team_mixed"]=true
			if party:p["team_party"]=true
			send_to(id,{"event":"team_support","protocol":TeamMatch.TEAM_PROTOCOL,"modes":[2,4],"mixed":bool(p.team_mixed),"party":bool(p.team_party),"party_member":not party_registry.code_for(account).is_empty(),"resumable":team_resumable(account,id)})
			resume_team(id,account)
			if p.team_party and not party_registry.code_for(account).is_empty():broadcast_party(party_registry.code_for(account))
		"team_party_create":
			if raw.size()!=2 or not valid_team_size(raw.get("size")) or not can_enter_party(id,account):send_error(id,"party_not_available");return
			var party:Dictionary=party_registry.create(account,int(raw.get("size")),server_tick)
			if party.is_empty():send_error(id,"party_not_available");return
			broadcast_party(party.code)
		"team_party_join":
			if raw.size()!=2 or not raw.get("code") is String or not can_enter_party(id,account):send_error(id,"party_not_available");return
			var party:Dictionary=party_registry.join(account,raw.code,server_tick)
			if party.is_empty():send_error(id,"party_not_available");return
			broadcast_party(party.code)
		"team_party_leave":
			if raw.size()!=1 or not p.get("team_party",false):send_error(id,"party_not_available");return
			if party_registry.party_for(account).get("active",false):send_error(id,"party_match_active");return
			var left:Dictionary=party_registry.leave(account,server_tick)
			send_to(id,{"event":"team_party_left"})
			if not left.is_empty():broadcast_party(left.code)
		"team_party_mixed":
			if raw.size()!=2 or not raw.get("enabled") is bool or not p.get("team_party",false) or not p.get("team_mixed",false) or not party_registry.set_mixed(account,bool(raw.enabled),server_tick):send_error(id,"party_not_available");return
			broadcast_party(party_registry.code_for(account))
		"team_party_queue":
			var mixed:bool=raw.get("mixed")==true
			if raw.size()!=1+int(mixed) or not p.get("team_party",false):send_error(id,"party_not_available");return
			var party:Dictionary=party_registry.party_for(account)
			if party.is_empty() or not full_party_online(party,mixed) or not party_registry.queue(account,mixed,server_tick):send_error(id,"party_not_available");return
			broadcast_party(party.code)
			send_party_queue_status(party)
		"team_party_cancel":
			if raw.size()!=1 or not p.get("team_party",false) or not party_registry.cancel(account,server_tick):send_error(id,"party_not_available");return
			broadcast_party(party_registry.code_for(account))
		"team_queue":
			var size=raw.get("size");var mixed:bool=raw.get("mixed")==true
			if raw.size()!=2+int(mixed) or (mixed and not p.get("team_mixed",false)) or not valid_team_size(size) or not p.get("team_support",false) or not team_ladder.healthy or queue.has(id) or not party_registry.code_for(account).is_empty() or not match_for(account).is_empty() or not team_match_for(account).is_empty() or not room_for(account).is_empty():send_error(id,"team_not_available");return
			if not team_queue.has(id):team_queue[id]={"size":int(size),"since":server_tick,"mixed":mixed}
			send_to(id,{"event":"team_queued","size":team_queue[id]["size"],"mixed":team_queue[id].mixed})
			send_team_queue_status(id)
		"team_leave":
			if raw.size()!=1:send_error(id,"bad_fields");return
			team_queue.erase(id);send_to(id,{"event":"team_queue_left"})
		"team_ladder":
			if raw.size()!=2 or not valid_team_size(raw.get("size")) or not p.get("team_support",false):send_error(id,"team_update_required");return
			var size:=int(raw.get("size"))
			send_to(id,{"event":"team_ladder","size":size,"rows":team_ladder.leaderboard(size),"profile":team_ladder.profile(size,account),"standing":team_ladder.personal_standing(size,account)})
		"team_history":
			if raw.size()!=2 or not valid_team_size(raw.get("size")) or not p.get("team_support",false):send_error(id,"team_update_required");return
			var size:=int(raw.get("size"))
			send_to(id,{"event":"team_history","size":size,"history":team_ladder.personal_history(size,account)})
		"team_watch":
			var mid:=team_match_for(account)
			if raw.size()!=2 or mid.is_empty() or not p.get("team_support",false):send_error(id,"watch_not_available");return
			var m:Dictionary=team_matches[mid];var seat:int=m.accounts.find(account)
			if team_peer(m,seat)!=id:send_error(id,"watch_not_available");return
			var value:Variant=raw.get("target")
			if not (value is int or value is float) or not is_finite(float(value)) or float(value)!=floorf(float(value)) or float(value)<-1 or float(value)>=m.accounts.size():
				send_error(id,"watch_not_available");return
			var target:=int(value)
			# -1 always stops observation. Starting or changing requires
			# an actual ended own defense and a connected, active ally.
			if target<0:
				p.erase("watch_target");p.erase("watch_match")
				send_to(id,{"event":"team_watch_ack","match_id":mid,"target":-1});return
			if target not in team_watchable(m,seat):
				send_error(id,"watch_not_available");return
			if p.get("watch_match","")==mid and int(p.get("watch_target",-1))==target:
				send_to(id,{"event":"team_watch_ack","match_id":mid,"target":target});return
			if server_tick-int(p.get("watch_switch_tick",-TEAM_WATCH_SWITCH_TICKS))<TEAM_WATCH_SWITCH_TICKS:
				send_error(id,"watch_rate");return
			p["watch_target"]=target;p["watch_match"]=mid;p["watch_switch_tick"]=server_tick
			send_to(id,{"event":"team_watch_ack","match_id":mid,"target":target})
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
			if raw.size()!=1+int(wants_forge)+int(wants_clockwork) or team_queue.has(id) or not party_registry.code_for(account).is_empty() or not team_match_for(account).is_empty() or not match_for(account).is_empty() or not room_for(account).is_empty():send_error(id,"not_available");return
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
			if (raw.size()!=1 and (raw.size()!=2 or not raw.has("ruleset"))) or queue.has(id) or team_queue.has(id) or not party_registry.code_for(account).is_empty() or not team_match_for(account).is_empty() or not match_for(account).is_empty() or not room_for(account).is_empty():send_error(id,"not_available");return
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
			if raw.size()!=2 or not raw.get("code") is String or queue.has(id) or team_queue.has(id) or not party_registry.code_for(account).is_empty() or not team_match_for(account).is_empty() or not match_for(account).is_empty() or not room_for(account).is_empty():send_error(id,"not_available");return
			var code:String=raw.code
			if not valid_room_code(code) or not rooms.has(code):send_error(id,"room_unavailable");return
			var owner:String=rooms[code].account
			var other:=peer_for(owner)
			if rooms[code].expires<=server_tick or owner==account or other<0 or not party_registry.code_for(owner).is_empty() or not team_match_for(owner).is_empty() or team_queue.has(other) or not match_for(owner).is_empty() or queue.has(other):send_error(id,"room_unavailable");return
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
## Only this account's elapsed search and its own expanding rating
## window; no other waiting account, name, identity, rating or resources.
func send_team_queue_status(id:int)->void:
	if not team_queue.has(id) or not peers.has(id) or not bool(peers[id].get("queue_status",false)):return
	var elapsed:=maxi(0,server_tick-int(team_queue[id].since))
	send_to(id,{"event":"team_queue_status","size":int(team_queue[id]["size"]),"wait_seconds":int(elapsed/30),"own_radius":search_radius(elapsed)})
## Private squad search progress; only members of this exact queued
## squad see its own server clock and rating search window.
func send_party_queue_status(row:Dictionary)->void:
	if int(row.queued_since)<0 or bool(row.active):return
	var elapsed:=maxi(0,server_tick-int(row.queued_since))
	for account in row.accounts:
		var peer:=peer_for(account)
		if peer>=0 and bool(peers[peer].get("queue_status",false)) and bool(peers[peer].get("team_party",false)):
			send_to(peer,{"event":"team_party_queue_status","code":row.code,"size":int(row.size),"wait_seconds":int(elapsed/30),"own_radius":search_radius(elapsed)})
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
	var queued_2:=0;var queued_4:=0;var matches_2:=0;var matches_4:=0;var party_queued:=0;var party_active:=0
	for entry in team_queue.values():
		if int(entry.size)==2:queued_2+=1
		elif int(entry.size)==4:queued_4+=1
	for entry in team_matches.values():
		if int(entry.game.team_size)==2:matches_2+=1
		elif int(entry.game.team_size)==4:matches_4+=1
	for party in party_registry.parties.values():
		if int(party.queued_since)>=0:party_queued+=1
		if bool(party.active):party_active+=1
	return {"peers":peers.size(),"peer_limit":peer_limit,"queued":queue.size(),"rooms":rooms.size(),"matches":matches.size(),"team_queued_2":queued_2,"team_queued_4":queued_4,"team_matches_2":matches_2,"team_matches_4":matches_4,"parties":party_registry.parties.size(),"party_queued":party_queued,"party_active":party_active,"server_ticks":server_tick,"active_ticks":active_tick_count,"slow_ticks":slow_tick_count,"max_tick_us":max_tick_us,"state_messages":state_messages,"state_bytes":state_bytes,"max_state_bytes":max_state_bytes,"team_state_messages":team_state_messages,"team_state_bytes":team_state_bytes,"max_team_state_bytes":max_team_state_bytes,"team_watch_frames":team_watch_frames,"team_watch_bytes":team_watch_bytes}
func advance_tick()->void:
	var started:=Time.get_ticks_usec()
	server_tick+=1
	for code in rooms.keys():
		if int(rooms[code].expires)<=server_tick:
			send_to(peer_for(rooms[code].account),{"event":"room_expired"});rooms.erase(code)
	expire_parties();match_queue();match_team_queue();match_party_queue()
	if server_tick%30==0:
		for peer in queue:send_queue_status(int(peer))
		for peer in team_queue:send_team_queue_status(int(peer))
		for row in party_registry.parties.values():send_party_queue_status(row)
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
	return peer>=0 and peers.has(peer) and peers[peer].get("team_support",false) and (m.game.ruleset==SiegeRankedDuel.RULESET or peers[peer].get("team_mixed",false)) and (m.get("parties",[]).is_empty() or peers[peer].get("team_party",false))
func add_team_offline_ticks(m:Dictionary,state:Dictionary)->Dictionary:
	for member in state.members:
		member["offline_ticks"]=maxi(0,int(m.offline.get(int(member.seat),server_tick))-server_tick)
	return state
func team_watchable(m:Dictionary,seat:int)->Array[int]:
	var targets:Array[int]=[]
	var game:SiegeRankedTeamMatch=m.game
	if game.finished or not game.valid_seat(seat) or game.forfeited.has(seat) or game.board_for(seat).phase not in ["won","lost"]:return targets
	var side:=game.team_of(seat)
	for ally in range(side*game.team_size,(side+1)*game.team_size):
		if ally!=seat and team_peer(m,ally)>=0 and game.board_for(ally).phase in ["build","wave"]:targets.append(ally)
	return targets
func team_watch_projection(frame:Dictionary)->Dictionary:
	# The watched board is gameplay rendering data only. Never disclose the
	# ally's action sequence, private aid state, credentials, or rival board.
	var watch:Dictionary={}
	for field in TEAM_WATCH_FIELDS:
		if frame.has(field):watch[field]=frame[field]
	return watch
func decorate_team_state(m:Dictionary,seat:int,frame:Dictionary)->Dictionary:
	frame["watch_supported"]=true
	frame["watchable"]=team_watchable(m,seat)
	return add_team_offline_ticks(m,frame)
func team_state(m:Dictionary,seat:int)->Dictionary:
	return decorate_team_state(m,seat,m.game.state_for(seat))
func team_snapshot_packet(mid:String,m:Dictionary,seat:int,peer:int,frames:Dictionary)->Dictionary:
	var own:=decorate_team_state(m,seat,frames[seat])
	var payload:Dictionary={"event":"team_state","match_id":mid,"state":own}
	var session:Dictionary=peers[peer]
	if session.get("watch_match","")!=mid:return payload
	var target:=int(session.get("watch_target",-1))
	if target not in own.watchable or not frames.has(target):
		session.erase("watch_target");session.erase("watch_match");return payload
	payload["watch_state"]=team_watch_projection(frames[target])
	# Only the requesting terminal player gets the optional live ally board.
	# Never exceed the existing bounded WebSocket payload/buffer contract.
	var size:=JSON.stringify(payload).to_utf8_buffer().size()
	if size>TEAM_WATCH_PACKET_LIMIT:payload.erase("watch_state")
	else:team_watch_frames+=1;team_watch_bytes+=size
	return payload

func send_team_start(mid:String,m:Dictionary,seat:int,reconnected:bool)->void:
	var profiles:Array[Dictionary]=[]
	for account in m.accounts:profiles.append(team_ladder.profile(m.game.team_size,account))
	send_to(team_peer(m,seat),{"event":"team_match_start","match_id":mid,"state":team_state(m,seat),"profiles":profiles,"reconnected":reconnected,"party":not m.get("parties",[]).is_empty()})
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
		var ratings:Dictionary={}
		for peer in team_queue:
			if peers.has(peer) and int(team_queue[peer]["size"])==size:
				pool.append(int(peer))
				ratings[peer]=int(team_ladder.profile(size,peers[peer].account).rating)
		if pool.size()<size*2:continue
		# Keep oldest compatible anchor first, but an unmatched outlier
		# must not block otherwise eligible groups behind it. A skipped
		# player keeps the exact queue timestamp and expanding radius.
		pool.sort_custom(func(a:int,b:int):return a<b if team_queue[a].since==team_queue[b].since else int(team_queue[a].since)<int(team_queue[b].since))
		for anchor in pool:
			var eligible:Array[int]=[anchor]
			for peer in pool:
				if peer==anchor:continue
				var elapsed:=maxi(server_tick-int(team_queue[anchor].since),server_tick-int(team_queue[peer].since))
				if absi(int(ratings[anchor])-int(ratings[peer]))<=search_radius(elapsed):eligible.append(peer)
				if eligible.size()==size*2:break
			if eligible.size()!=size*2:continue
			# Every participant must explicitly opt into the expanded map pool.
			var mixed:bool=eligible.all(func(peer):return team_queue[peer].mixed and peers[peer].team_mixed)
			var arena:String=SiegeRankedDuel.RULESET
			if mixed:arena=[SiegeRankedDuel.CLOCKWORK_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.RULESET][int(team_rotation[size])%4]
			if begin_team_match(balanced_seats(eligible,size),size,arena):
				if mixed:team_rotation[size]=int(team_rotation[size])+1
				break # Preserve one new match per team size per server tick.
## Spread the existing 15 Hz team snapshot cadence across the two
## 30 Hz server tick phases. Each match keeps one immutable phase,
## and the lighter phase gets new seats. Simulation/acks/results
## still run every tick; all members of a match see the same frame.
func allocate_team_snapshot_phase()->int:
	# Experimental scheduling only in the raised invite-gated capacity
	# lab; leave the established 16-peer/default wire cadence untouched.
	if peer_limit<=MAX_PEERS:return 0
	var load_by_phase:Array[int]=[matches.size()*2,0] # solo snapshots retain phase zero
	for m in team_matches.values():
		var phase:=int(m.get("snapshot_phase",0))
		load_by_phase[phase]+=int(m.game.team_size)*2
	return 0 if load_by_phase[0]<=load_by_phase[1] else 1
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
	team_matches[mid]={"game":TeamMatch.new(catalog,size,arena),"accounts":accounts,"offline":{},"snapshot_phase":allocate_team_snapshot_phase()}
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
		if all_expired:release_match_parties(m);team_matches.erase(mid);continue
		game.advance_tick()
		if game.finished:
			# A match with no connected players is never used to farm rating.
			var present:=false
			for seat in range(m.accounts.size()):
				if team_peer(m,seat)>=0:present=true;break
			if not present:release_match_parties(m);team_matches.erase(mid);continue
			var result:Dictionary=team_ladder.record_match(mid,m.accounts,game)
			for seat in range(m.accounts.size()):
				var peer:=team_peer(m,seat)
				if result.is_empty():send_error(peer,"team_result_not_persisted")
				else:send_to(peer,{"event":"team_match_end","match_id":mid,"seat":seat,"result":game.result,"delta":result.deltas[seat],"profile":team_ladder.profile(game.team_size,m.accounts[seat])})
			release_match_parties(m);team_matches.erase(mid)
		elif server_tick%SNAPSHOT_EVERY==int(m.get("snapshot_phase",0)):
			var seats:Array[int]=[]
			var active_peers:Dictionary={}
			for seat in range(m.accounts.size()):
				var peer:=team_peer(m,seat)
				if peer>=0:seats.append(seat);active_peers[seat]=peer
			var frames:Dictionary=game.states_for_seats(seats)
			for seat in seats:
				send_to(active_peers[seat],team_snapshot_packet(mid,m,seat,active_peers[seat],frames))

func can_enter_party(peer:int,account:String)->bool:
	return peers.has(peer) and peers[peer].get("team_party",false) and party_registry.code_for(account).is_empty() and not queue.has(peer) and not team_queue.has(peer) and match_for(account).is_empty() and team_match_for(account).is_empty() and room_for(account).is_empty()
func party_view(row:Dictionary,viewer:String)->Dictionary:
	var public_members:Array[Dictionary]=[]
	for account in row.accounts:
		var peer:=peer_for(account)
		public_members.append({"name":ladder.public_profile(account).name,"online":peer>=0 and peers[peer].get("team_party",false),"leader":account==row.leader,"you":account==viewer,"mixed":account in row.mixed_votes})
	return {"code":row.code,"size":row.size,"members":public_members,"leader":viewer==row.leader,"queued":int(row.queued_since)>=0,"mixed":row.mixed,"mixed_ready":party_registry.all_mixed(row),"mixed_count":row.mixed_votes.size(),"my_mixed":viewer in row.mixed_votes,"active":row.active,"notice":str(row.get("notice",""))}
func broadcast_party(code:String)->void:
	if not party_registry.parties.has(code):return
	var row:Dictionary=party_registry.parties[code]
	for account in row.accounts:
		var peer:=peer_for(account)
		if peer>=0 and peers[peer].get("team_party",false):send_to(peer,{"event":"team_party_state","party":party_view(row,account)})
func full_party_online(row:Dictionary,mixed:bool=false)->bool:
	if row.accounts.size()!=int(row.size) or bool(row.active):return false
	for account in row.accounts:
		var peer:=peer_for(account)
		if peer<0 or not peers[peer].get("team_party",false) or (mixed and not peers[peer].get("team_mixed",false)) or queue.has(peer) or team_queue.has(peer) or not match_for(account).is_empty() or not team_match_for(account).is_empty() or not room_for(account).is_empty():return false
	return true
func expire_parties()->void:
	for expired in party_registry.expire(server_tick):
		for account in expired.accounts:send_to(peer_for(account),{"event":"team_party_expired"})
func party_rating(row:Dictionary)->float:
	var total:=0.0
	for account in row.accounts:total+=float(team_ladder.profile(int(row.size),account).rating)
	return total/float(row.size)
func match_party_queue()->void:
	var codes:Array=party_registry.parties.keys()
	for i in range(codes.size()):
		var a:String=codes[i]
		if not party_registry.parties.has(a):continue
		var first:Dictionary=party_registry.parties[a]
		if int(first.queued_since)<0 or not full_party_online(first,bool(first.mixed)):continue
		var best:="";var gap:=1000000.0
		for j in range(i+1,codes.size()):
			var b:String=codes[j]
			if not party_registry.parties.has(b):continue
			var second:Dictionary=party_registry.parties[b]
			if int(second.queued_since)<0 or int(second.size)!=int(first.size) or not full_party_online(second,bool(second.mixed)):continue
			var elapsed:=maxi(server_tick-int(first.queued_since),server_tick-int(second.queued_since))
			var diff:=absf(party_rating(first)-party_rating(second))
			if diff<=search_radius(elapsed) and diff<gap:best=b;gap=diff
		if not best.is_empty():begin_party_match(a,best)
func begin_party_match(a:String,b:String)->bool:
	if a==b or not party_registry.parties.has(a) or not party_registry.parties.has(b):return false
	var first:Dictionary=party_registry.parties[a];var second:Dictionary=party_registry.parties[b]
	var size:=int(first.size)
	if int(second.size)!=size or int(first.queued_since)<0 or int(second.queued_since)<0 or not full_party_online(first,bool(first.mixed)) or not full_party_online(second,bool(second.mixed)):return false
	var mixed:bool=first.mixed and second.mixed
	var arena:String=SiegeRankedDuel.RULESET
	if mixed:arena=[SiegeRankedDuel.CLOCKWORK_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.RULESET][int(team_rotation[size])%4]
	var mid:=crypto.generate_random_bytes(16).hex_encode()
	if mid.length()!=32 or team_matches.has(mid) or team_ladder.matches.has(mid) or matches.has(mid):return false
	var accounts:Array[String]=[]
	accounts.assign(party_registry.start_match(a,server_tick)+party_registry.start_match(b,server_tick))
	if accounts.size()!=size*2:
		party_registry.finish_match(a,server_tick);party_registry.finish_match(b,server_tick);return false
	team_matches[mid]={"game":TeamMatch.new(catalog,size,arena),"accounts":accounts,"offline":{},"parties":[a,b],"snapshot_phase":allocate_team_snapshot_phase()}
	if mixed:team_rotation[size]=int(team_rotation[size])+1
	for seat in range(accounts.size()):send_team_start(mid,team_matches[mid],seat,false)
	broadcast_party(a);broadcast_party(b)
	return true
func release_match_parties(m:Dictionary)->void:
	for code in m.get("parties",[]):
		party_registry.finish_match(str(code),server_tick);broadcast_party(str(code))

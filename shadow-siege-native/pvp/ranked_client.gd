class_name SiegeRankedClient
extends RefCounted
## A real network client, no client-side score calculation or simulation.
## Default development loopback; opt-in certificate-verified private WSS beta.
signal event_received(event:Dictionary)
var ws:WebSocketPeer
var identity:Dictionary={}
var profile:Dictionary={}
var opponent_profile:Dictionary={}
var standing:Dictionary={}
var history:Dictionary={}
var state:Dictionary={}
var match_id:String=""
var match_ranked:bool=true
var final_snapshot_received:bool=false
var room_code:String=""
var room_ruleset:String=SiegeRankedDuel.RULESET
var moonbridge_supported:bool=false
var moonbridge_acknowledged:bool=false
var thunderforge_supported:bool=false
var thunderforge_acknowledged:bool=false
var clockwork_supported:bool=false
var clockwork_acknowledged:bool=false
var ranked_clockwork_available:bool=false
var clockwork_requested:bool=false
var active_ranked_pool:int=0
var ranked_forge_available:bool=false
var forge_requested:bool=false
var ranked_mixed_available:bool=false
var mixed_requested:bool=false
var queue_status_available:bool=false
var queue_status_supported:bool=false
var queue_info:Dictionary={}
var team_advertised:bool=false
var team_opt_in:bool=false
var team_available:bool=false
var team_mixed_advertised:bool=false
var team_mixed_available:bool=false
var team_party_advertised:bool=false
var team_party_available:bool=false
var team_party:Dictionary={}
var team_queued_mixed:bool=false
var team_queued:int=0
var team_queue_info:Dictionary={}
var team_match_id:String=""
var team_state:Dictionary={}
var team_watch_target:int=-1
var team_watch_requested:int=-2 # no pending request
var team_watch_state:Dictionary={}
var team_watch_sound_id:int=0
var team_watch_audio_seat:int=-1
const WATCH_RENDER_FIELDS:Array[String]=["ruleset","tick","seat","team","team_size","phase","wave","gold","lives","kills","build_ticks","pending_lanes","active_lanes","forecast","towers","enemies","ward_links","sounds","hero","projectiles","effects","gate_pulses","ritual_arrivals","defeats","titan_arrivals"]
var team_profiles:Array=[]
var team_result:Dictionary={}
var team_match_party:bool=false
var team_result_party_code:String=""
var team_ladder_rows:Array=[]
var team_history:Dictionary={}
var team_profile:Dictionary={}
var team_standing:Dictionary={}
var team_pending:bool=false
var team_next_seq:int=0
var last_sound_id:int=0
var queued_sounds:Array[String]=[]
var connected:bool=false
var authenticated:bool=false
var pending:bool=false
var next_seq:int=0
var status:String="Disconnected"
var last_tick:int=-1
var identity_path:String
var base_identity_path:String
var endpoint:String=""
var endpoint_secure:bool=false
func _init(path:String="user://pvp-dev-identity-v2.json")->void:
	base_identity_path=path
	load_identity(path)
func load_identity(path:String)->void:
	identity_path=path;identity={}
	if FileAccess.file_exists(path):
		var f:=FileAccess.open(path,FileAccess.READ)
		if f and f.get_length()<4096:
			var data=JSON.parse_string(f.get_as_text())
			if data is Dictionary and data.get("id") is String and data.get("token") is String and data.id.length()==32 and data.token.length()==64:identity=data
static func valid_secure_endpoint(url:String)->bool:
	if url.length()>180 or url.strip_edges()!=url:return false
	# Domain, optional explicit HTTPS port, strictly named endpoint; never
	# permit embedded credentials, query tokens, plain WS, or an IP literal.
	var re:=RegEx.new()
	if re.compile("^wss://(?:[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\\.)+[a-zA-Z]{2,63}(?::443)?/pvp$")!=OK:return false
	return re.search(url)!=null
func identity_path_for(url:String,secure:bool)->String:
	return base_identity_path+"."+url.sha256_text().substr(0,24) if secure else base_identity_path
func connect_local(port:int=9080)->Error:
	if port<1 or port>65535:return ERR_INVALID_PARAMETER
	return connect_endpoint("ws://127.0.0.1:%d" % port,false)
func connect_secure(url:String)->Error:
	if not valid_secure_endpoint(url):status="Use a valid wss://domain/pvp beta endpoint";return ERR_INVALID_PARAMETER
	return connect_endpoint(url,true)
func reconnect()->Error:
	if endpoint.is_empty():return ERR_UNCONFIGURED
	return connect_endpoint(endpoint,endpoint_secure)
func connect_endpoint(url:String,secure:bool)->Error:
	if secure and not valid_secure_endpoint(url):return ERR_INVALID_PARAMETER
	if not secure:
		if not url.begins_with("ws://127.0.0.1:") or not url.trim_prefix("ws://127.0.0.1:").is_valid_int():return ERR_INVALID_PARAMETER
		var port:=int(url.trim_prefix("ws://127.0.0.1:"))
		if port<1 or port>65535:return ERR_INVALID_PARAMETER
	if ws!=null and ws.get_ready_state()!=WebSocketPeer.STATE_CLOSED:return ERR_BUSY
	reset_team_watch()
	if url!=endpoint:
		# Credentials never cross server origins. Private beta profiles persist
		# in a separate per-endpoint namespace, not the local test store.
		load_identity(identity_path_for(url,secure))
		profile={};opponent_profile={};standing={};history={};state={};match_id="";room_code="";last_tick=-1;next_seq=0;active_ranked_pool=0
		team_opt_in=false;team_match_id="";team_state={};team_result={};team_match_party=false;team_result_party_code="";team_profiles=[];team_profile={};team_standing={};team_ladder_rows=[];team_history={};team_party={};team_next_seq=0
	endpoint=url;endpoint_secure=secure
	team_advertised=false;team_available=false;team_mixed_advertised=false;team_mixed_available=false;team_party_advertised=false;team_party_available=false;team_queued_mixed=false;team_queued=0;team_queue_info.clear();team_pending=false
	ws=WebSocketPeer.new()
	connected=false;authenticated=false;pending=false;room_code="";queued_sounds.clear();moonbridge_supported=false;moonbridge_acknowledged=false;thunderforge_supported=false;thunderforge_acknowledged=false;clockwork_supported=false;clockwork_acknowledged=false;ranked_clockwork_available=false;clockwork_requested=false;ranked_forge_available=false;forge_requested=false;ranked_mixed_available=false;mixed_requested=false;queue_status_available=false;queue_status_supported=false;queue_info.clear()
	status="Connecting to private beta" if secure else "Connecting to local test server"
	# Default Godot certificate/hostname verification is mandatory. Never
	# use client_unsafe or self-signed bypasses for a remote server.
	var err:=ws.connect_to_url(url,TLSOptions.client() if secure else null)
	if err!=OK:status="Connection failed"
	return err
func send(payload:Dictionary)->bool:
	return connected and ws.get_ready_state()==WebSocketPeer.STATE_OPEN and ws.send_text(JSON.stringify(payload))==OK
func register_player(name:String,invite:String="")->bool:
	if authenticated:return false
	var payload:Dictionary={"op":"register","name":name,"ruleset":SiegeRankedDuel.RULESET}
	if endpoint_secure:
		if invite.length()<32 or invite.length()>128:status="Private beta invitation required";return false
		payload["invite"]=invite
	return send(payload)
func authenticate_saved()->bool:
	if identity.is_empty():return false
	return send({"op":"auth","ruleset":SiegeRankedDuel.RULESET,"id":identity.id,"token":identity.token})
func negotiate_arenas(value:Dictionary)->void:
	moonbridge_supported=false;moonbridge_acknowledged=false;thunderforge_supported=false;thunderforge_acknowledged=false;clockwork_supported=false;clockwork_acknowledged=false;ranked_clockwork_available=false;clockwork_requested=false;ranked_forge_available=false;forge_requested=false;ranked_mixed_available=false;mixed_requested=false;queue_status_available=false;queue_status_supported=false;queue_info.clear()
	if value.get("queue_status")==true:queue_status_supported=send({"op":"queue_status_support"})
	var advertised=value.get("arena_rulesets",[])
	if advertised is Array and SiegeRankedDuel.MOONBRIDGE_RULESET in advertised:
		var request:Dictionary={"op":"arena_support","ruleset":SiegeRankedDuel.MOONBRIDGE_RULESET}
		if value.get("ranked_mixed")==true:request["ranked_mixed"]=true
		moonbridge_supported=send(request)
	if advertised is Array and SiegeRankedDuel.THUNDERFORGE_RULESET in advertised:
		var forge_request:Dictionary={"op":"arena_support","ruleset":SiegeRankedDuel.THUNDERFORGE_RULESET}
		if value.get("ranked_forge")==true:forge_request["ranked_forge"]=true
		thunderforge_supported=send(forge_request)
	if advertised is Array and SiegeRankedDuel.CLOCKWORK_RULESET in advertised:
		var clock_request:Dictionary={"op":"arena_support","ruleset":SiegeRankedDuel.CLOCKWORK_RULESET}
		if value.get("ranked_clockwork")==true:clock_request["ranked_clockwork"]=true
		clockwork_supported=send(clock_request)
func negotiate_teams(value:Dictionary)->void:
	var modes=value.get("team_modes",[])
	team_advertised=modes is Array and (2 in modes or 2.0 in modes) and (4 in modes or 4.0 in modes)
	team_mixed_advertised=team_advertised and value.get("team_mixed")==true
	team_party_advertised=team_advertised and value.get("team_party")==true
	if team_opt_in and team_advertised:enable_teams()
func enable_teams()->bool:
	if not authenticated or not team_advertised:return false
	team_opt_in=true
	var payload:Dictionary={"op":"team_support","protocol":"team-match-v1"}
	if team_mixed_advertised:payload["mixed"]=true
	if team_party_advertised:payload["party"]=true
	return send(payload)
func request_team_queue(size:int,mixed:bool=false)->bool:
	if not authenticated or not team_available or size not in [2,4] or not team_match_id.is_empty() or not match_id.is_empty() or not room_code.is_empty() or not team_party.is_empty() or (mixed and not team_mixed_available):return false
	var payload:Dictionary={"op":"team_queue","size":size}
	if mixed:payload["mixed"]=true
	return send(payload)
func create_team_party(size:int)->bool:
	return authenticated and team_party_available and size in [2,4] and team_party.is_empty() and send({"op":"team_party_create","size":size})
func join_team_party(code:String)->bool:
	return authenticated and team_party_available and team_party.is_empty() and send({"op":"team_party_join","code":code.strip_edges().to_upper()})
func leave_team_party()->bool:
	return authenticated and team_party_available and not team_party.is_empty() and not team_party.get("active",false) and team_match_id.is_empty() and send({"op":"team_party_leave"})
func set_team_party_mixed(enabled:bool)->bool:
	return authenticated and team_party_available and team_mixed_available and not team_party.is_empty() and team_party.has("mixed_ready") and not team_party.get("queued",false) and not team_party.get("active",false) and send({"op":"team_party_mixed","enabled":enabled})
func queue_team_party(mixed:bool=false)->bool:
	if not authenticated or not team_party_available or team_party.is_empty() or not team_party.get("leader",false) or (mixed and (not team_mixed_available or not team_party.get("mixed_ready",true))):return false
	var payload:Dictionary={"op":"team_party_queue"}
	if mixed:payload["mixed"]=true
	return send(payload)
func cancel_team_party()->bool:
	return authenticated and team_party_available and team_party.get("queued",false) and send({"op":"team_party_cancel"})
func leave_team_queue()->bool:return authenticated and team_available and send({"op":"team_leave"})
func request_team_ladder(size:int)->bool:return authenticated and team_available and size in [2,4] and send({"op":"team_ladder","size":size})
func request_team_history(size:int)->bool:return authenticated and team_available and size in [2,4] and send({"op":"team_history","size":size})
func exact_watch_int(value:Variant,lo:int,hi:int)->bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and float(value)>=lo and float(value)<=hi
func team_watchable()->Array[int]:
	var result:Array[int]=[]
	var own:=team_state
	if not authenticated or not connected or team_match_id.is_empty() or own.get("watch_supported",false)!=true or own.get("finished",false) or own.get("forfeited",false) or own.get("phase") not in ["won","lost"]:return result
	var size:=int(own.get("team_size",0));var side:=int(own.get("team",-1));var seat:=int(own.get("seat",-1))
	var list:Variant=own.get("watchable",[])
	var members:Variant=own.get("members",[])
	if size not in [2,4] or side not in [0,1] or not list is Array or not members is Array or members.size()!=size*2:return result
	for value in list:
		if not exact_watch_int(value,side*size,(side+1)*size-1):continue
		var target:=int(value)
		if target==seat or target in result:continue
		var row:Variant=members[target]
		if row is Dictionary and int(row.get("seat",-1))==target and int(row.get("team",-1))==side and row.get("phase") in ["build","wave"] and int(row.get("offline_ticks",0))==0:result.append(target)
	return result
func clear_watch_audio()->void:
	team_watch_audio_seat=-1;team_watch_sound_id=0;queued_sounds.clear()
func reset_team_watch()->void:
	team_watch_target=-1;team_watch_requested=-2;team_watch_state={};clear_watch_audio()
func request_team_watch(target:int)->bool:
	if not authenticated or not connected or team_match_id.is_empty() or team_watch_requested!=-2 or team_state.get("watch_supported",false)!=true:return false
	if target!=-1 and target not in team_watchable():return false
	if target==-1 and team_watch_target<0:return false
	if not send({"op":"team_watch","target":target}):return false
	team_watch_requested=target;team_watch_state={};clear_watch_audio()
	return true
func valid_watch_projection(raw:Variant)->bool:
	if not raw is Dictionary or team_watch_target not in team_watchable() or team_watch_requested!=-2:return false
	for key in raw:
		if key not in WATCH_RENDER_FIELDS:return false
	var own:=team_state
	if not exact_watch_int(raw.get("seat"),team_watch_target,team_watch_target) or not exact_watch_int(raw.get("tick"),int(own.tick),int(own.tick)) or raw.get("ruleset")!=own.ruleset or raw.get("phase") not in ["build","wave"] or not exact_watch_int(raw.get("team"),int(own.team),int(own.team)) or not exact_watch_int(raw.get("team_size"),int(own.team_size),int(own.team_size)):return false
	for field in ["wave","gold","lives","kills","build_ticks"]:
		if not exact_watch_int(raw.get(field),0,10000000):return false
	for field in ["pending_lanes","active_lanes","forecast","towers","enemies","ward_links","sounds","projectiles","effects"]:
		if not raw.get(field) is Array:return false
	return raw.get("hero") is Dictionary
func accept_team_watch_frame(raw:Variant)->void:
	if team_watch_target>=0 and team_watch_target not in team_watchable():
		team_watch_target=-1;team_watch_state={};clear_watch_audio()
	if not valid_watch_projection(raw):
		team_watch_state={}
		return
	team_watch_state=raw
	var first:=team_watch_audio_seat!=team_watch_target
	if first:clear_watch_audio();team_watch_audio_seat=team_watch_target
	# Board-specific sound IDs may overlap. Discard old events on first
	# view; never rewind or replay them when switching or returning.
	for event in raw.sounds:
		if not event is Dictionary or not event.get("kind") is String or not exact_watch_int(event.get("id"),1,10000000) or not exact_watch_int(event.get("tick"),0,int(raw.tick)):continue
		var id:=int(event.id)
		if id<=team_watch_sound_id:continue
		team_watch_sound_id=id
		if first or int(raw.tick)-int(event.tick)>18:continue
		queued_sounds.append(str(event.kind))
		if queued_sounds.size()>12:queued_sounds.pop_front()
func team_action(op:String,fields:Dictionary={})->bool:
	if not authenticated or team_match_id.is_empty() or team_pending or team_state.get("finished",false) or team_state.get("forfeited",false) or team_state.get("phase") not in ["build","wave"]:return false
	var command:Dictionary={"op":op,"seq":team_next_seq}
	for key in fields:
		if key in ["op","seq"]:return false
		command[key]=fields[key]
	if send({"op":"team_action","command":command}):team_pending=true;return true
	return false
func valid_team_snapshot(incoming:Variant)->bool:
	if not incoming is Dictionary or incoming.get("team_protocol")!="team-match-v1":return false
	var size:=int(incoming.get("team_size",0));var seat:=int(incoming.get("seat",-1))
	var members= incoming.get("members",[])
	return size in [2,4] and seat>=0 and seat<size*2 and incoming.get("team")==float(0 if seat<size else 1) and (incoming.get("ruleset")==SiegeRankedDuel.RULESET or (team_mixed_available and incoming.get("ruleset") in [SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET])) and members is Array and members.size()==size*2
func request_queue()->bool:return authenticated and send({"op":"queue"})
func request_queue_mixed(include_forge:bool=false,include_clockwork:bool=false)->bool:
	if not authenticated or not ranked_mixed_available:return false
	if include_clockwork:
		if not include_forge or not ranked_forge_available or not ranked_clockwork_available:return false
		return send({"op":"queue_mixed","forge":true,"clockwork":true})
	if include_forge:
		if not ranked_forge_available:return false
		return send({"op":"queue_mixed","forge":true})
	return send({"op":"queue_mixed"})
func can_repeat_ranked(pool:int)->bool:
	if not authenticated or not connected or not match_id.is_empty() or not room_code.is_empty() or status=="Searching for opponent":return false
	match pool:
		1:return true
		2:return ranked_mixed_available
		3:return ranked_mixed_available and ranked_forge_available
		4:return ranked_mixed_available and ranked_forge_available and ranked_clockwork_available
	return false
func repeat_ranked(pool:int)->bool:
	if not can_repeat_ranked(pool):return false
	return request_queue() if pool==1 else request_queue_mixed(pool>=3,pool>=4)
func leave_queue()->bool:return authenticated and send({"op":"leave_queue"})
func create_room(ruleset:String=SiegeRankedDuel.RULESET)->bool:
	if not authenticated:return false
	if ruleset==SiegeRankedDuel.RULESET:return send({"op":"create_room"})
	if ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET and thunderforge_acknowledged:return send({"op":"create_room","ruleset":ruleset})
	if ruleset==SiegeRankedDuel.CLOCKWORK_RULESET and clockwork_acknowledged:return send({"op":"create_room","ruleset":ruleset})
	if ruleset!=SiegeRankedDuel.MOONBRIDGE_RULESET or not moonbridge_acknowledged:return false
	return send({"op":"create_room","ruleset":ruleset})
func leave_room()->bool:return authenticated and send({"op":"leave_room"})
func join_room(code:String)->bool:return authenticated and send({"op":"join_room","code":code.strip_edges().to_upper()})
func request_ladder()->bool:return authenticated and send({"op":"ladder"})
func request_history()->bool:return authenticated and send({"op":"history"})
func action(op:String,fields:Dictionary={})->bool:
	if not authenticated or match_id.is_empty() or pending or state.get("finished",false):return false
	var command:Dictionary={"op":op,"seq":next_seq}
	for key in fields:
		if key in ["op","seq"]:return false
		command[key]=fields[key]
	if send({"op":"action","command":command}):pending=true;return true
	return false
func save_identity()->void:
	var f:=FileAccess.open(identity_path+".tmp",FileAccess.WRITE)
	if not f:return
	f.store_string(JSON.stringify(identity));f.flush();var err:=f.get_error();f.close()
	if err==OK:DirAccess.rename_absolute(ProjectSettings.globalize_path(identity_path+".tmp"),ProjectSettings.globalize_path(identity_path))
func poll()->void:
	if ws==null:return
	ws.poll()
	if ws.get_ready_state()==WebSocketPeer.STATE_OPEN:
		if not connected:
			connected=true;status="Connected to private beta" if endpoint_secure else "Connected to local test server"
			event_received.emit({"event":"connected"})
			if not identity.is_empty():authenticate_saved()
		while ws.get_available_packet_count()>0:
			var packet:=ws.get_packet()
			if not ws.was_string_packet() or packet.size()>131072:continue
			var value=JSON.parse_string(packet.get_string_from_utf8())
			if value is Dictionary:receive(value)
	elif connected or (ws.get_ready_state()==WebSocketPeer.STATE_CLOSED and status.begins_with("Connecting")):
		connected=false;authenticated=false;pending=false;room_code="";moonbridge_supported=false;moonbridge_acknowledged=false;thunderforge_supported=false;thunderforge_acknowledged=false;clockwork_supported=false;clockwork_acknowledged=false;ranked_clockwork_available=false;clockwork_requested=false;ranked_forge_available=false;forge_requested=false;ranked_mixed_available=false;mixed_requested=false;queue_status_available=false;queue_status_supported=false;queue_info.clear();status="Disconnected — reconnect to selected server"
		team_advertised=false;team_available=false;team_mixed_advertised=false;team_mixed_available=false;team_party_advertised=false;team_party_available=false;team_queued_mixed=false;team_queued=0;team_queue_info.clear();team_pending=false
		reset_team_watch();event_received.emit({"event":"disconnected"})
func collect_sounds(snapshot:Dictionary,discard:bool=false)->void:
	var tick:=int(snapshot.get("tick",0))
	for sound in snapshot.get("sounds",[]):
		if not sound is Dictionary or not sound.get("kind") is String:continue
		var id:=int(sound.get("id",0))
		if id<=last_sound_id:continue
		last_sound_id=id
		var age:=tick-int(sound.get("tick",0))
		if discard or age<0 or age>18:continue
		queued_sounds.append(str(sound.kind))
		if queued_sounds.size()>12:queued_sounds.pop_front()
func drain_sounds()->Array[String]:
	var result:=queued_sounds.duplicate()
	queued_sounds.clear()
	return result
func receive(value:Dictionary)->void:
	var kind= value.get("event")
	match kind:
		"registered":
			identity={"id":value.id,"token":value.token}
			save_identity()
			authenticated=true;profile=value.profile
			status="Beta profile ready" if endpoint_secure else "Local profile ready"
			negotiate_arenas(value);negotiate_teams(value)
		"authenticated":
			authenticated=true;profile=value.profile;status="Beta profile ready" if endpoint_secure else "Local profile ready"
			negotiate_arenas(value);negotiate_teams(value)
		"team_support":
			if not authenticated or not team_opt_in or value.get("protocol")!="team-match-v1":return
			team_available=true;team_mixed_available=team_mixed_advertised and value.get("mixed")==true;team_party_available=team_party_advertised and value.get("party")==true
			if not value.get("party_member",false):team_party={}
			if not value.get("resumable",false):
				team_match_id="";team_state={};team_pending=false
		"team_party_state":
			if not team_party_available or not value.get("party") is Dictionary:return
			team_party=value.party
			team_queue_info.clear();team_queued=int(team_party.size) if team_party.get("queued",false) else 0
			team_queued_mixed=team_party.get("queued",false) and team_party.get("mixed",false)
		"team_party_left","team_party_expired":
			team_party={};team_queued=0;team_queue_info.clear();team_queued_mixed=false
		"team_queued":
			var size:=int(value.get("size",0))
			if size not in [2,4]:return
			if team_queued!=size:team_queue_info.clear()
			team_queued=size;team_queued_mixed=value.get("mixed")==true
		"team_party_queue_status":
			if not queue_status_available or not team_party_available or team_party.is_empty() or not team_party.get("queued",false) or team_party.get("active",false) or not team_match_id.is_empty() or team_queued not in [2,4] or value.get("size")!=team_queued or value.get("code")!=team_party.get("code"):return
			var elapsed=value.get("wait_seconds");var radius=value.get("own_radius")
			if not (elapsed is int or elapsed is float) or not (radius is int or radius is float):return
			if not is_finite(float(elapsed)) or not is_finite(float(radius)) or float(elapsed)!=floorf(float(elapsed)) or float(radius)!=floorf(float(radius)):return
			if int(elapsed)<int(team_queue_info.get("wait_seconds",0)) or int(elapsed)>86400000 or int(radius)!=mini(600,100+50*int(int(elapsed)/10)):return
			team_queue_info={"wait_seconds":int(elapsed),"own_radius":int(radius)}
		"team_queue_status":
			if not queue_status_available or team_queued not in [2,4] or not team_party.is_empty() or not team_match_id.is_empty() or value.get("size")!=team_queued:return
			var elapsed=value.get("wait_seconds");var radius=value.get("own_radius")
			if not (elapsed is int or elapsed is float) or not (radius is int or radius is float):return
			if not is_finite(float(elapsed)) or not is_finite(float(radius)) or float(elapsed)!=floorf(float(elapsed)) or float(radius)!=floorf(float(radius)):return
			if int(elapsed)<int(team_queue_info.get("wait_seconds",0)) or int(elapsed)>86400000 or int(radius)<100 or int(radius)>600 or (int(radius)-100)%50!=0:return
			team_queue_info={"wait_seconds":int(elapsed),"own_radius":int(radius)}
		"team_queue_left":team_queued=0;team_queue_info.clear();team_queued_mixed=false
		"team_ladder":
			if not team_available or int(value.get("size",0)) not in [2,4]:return
			team_ladder_rows=value.get("rows",[]);team_profile=value.get("profile",{});team_standing=value.get("standing",{})
		"team_history":
			if not team_available or int(value.get("size",0)) not in [2,4] or not value.get("history") is Dictionary:return
			team_history=value.history
		"team_match_start":
			var incoming=value.get("state",{})
			if value.get("party",false) and (not team_party_available or team_party.is_empty()) and not value.get("reconnected",false):return
			if not team_available or not valid_team_snapshot(incoming) or (not value.get("reconnected",false) and (team_queued!=int(incoming.team_size) or (incoming.ruleset!=SiegeRankedDuel.RULESET and not team_queued_mixed))):return
			reset_team_watch();team_match_id=str(value.match_id);team_state=incoming;team_profiles=value.get("profiles",[]);team_queued=0;team_queue_info.clear();team_queued_mixed=false;team_pending=false;team_next_seq=int(incoming.next_seq);team_result={};team_match_party=bool(value.get("party",false));team_result_party_code=""
			last_sound_id=0;queued_sounds.clear();collect_sounds(incoming,true)
		"team_state":
			var incoming=value.get("state",{})
			if value.get("match_id")!=team_match_id or team_match_id.is_empty() or not valid_team_snapshot(incoming) or int(incoming.tick)<int(team_state.get("tick",0)) or int(incoming.seat)!=int(team_state.seat) or incoming.ruleset!=team_state.ruleset:return
			team_state=incoming;team_next_seq=maxi(team_next_seq,int(incoming.next_seq))
			# Keep the local player's own action identity and sequence separate.
			# While watching, advance/discard own sounds rather than mixing.
			collect_sounds(incoming,team_watch_target>=0 or team_watch_requested!=-2)
			accept_team_watch_frame(value.get("watch_state"))
		"team_watch_ack":
			if value.get("match_id")!=team_match_id or team_match_id.is_empty() or team_watch_requested==-2 or not exact_watch_int(value.get("target"),team_watch_requested,team_watch_requested):return
			var target:=int(value.target)
			if target>=0 and target not in team_watchable():
				reset_team_watch();return
			team_watch_target=target;team_watch_requested=-2;team_watch_state={};clear_watch_audio()
		"team_action_ack":
			if value.get("match_id")!=team_match_id or team_match_id.is_empty():return
			team_pending=false;team_next_seq=maxi(team_next_seq,int(value.response.get("seq",team_next_seq)))
		"team_match_end":
			if value.get("match_id")!=team_match_id or team_match_id.is_empty() or int(value.get("seat",-1))!=int(team_state.seat):return
			reset_team_watch();team_result=value;team_result_party_code=str(team_party.get("code","")) if team_match_party else "";team_match_party=false;team_profile=value.get("profile",{});team_standing={};team_match_id="";team_pending=false;team_state["finished"]=true
		"arena_support":
			if authenticated and moonbridge_supported and value.get("ruleset")==SiegeRankedDuel.MOONBRIDGE_RULESET:
				moonbridge_acknowledged=true
				ranked_mixed_available=value.get("ranked_mixed")==true
			elif authenticated and thunderforge_supported and value.get("ruleset")==SiegeRankedDuel.THUNDERFORGE_RULESET:
				thunderforge_acknowledged=true
				ranked_forge_available=value.get("ranked_forge")==true
			elif authenticated and clockwork_supported and value.get("ruleset")==SiegeRankedDuel.CLOCKWORK_RULESET:
				clockwork_acknowledged=true
				ranked_clockwork_available=value.get("ranked_clockwork")==true
		"ladder":standing=value.get("standing",{})
		"history":history=value.get("history",{})
		"queue_status_support":
			if authenticated and queue_status_supported:queue_status_available=true
		"queued":
			if status!="Searching for opponent":queue_info.clear()
			status="Searching for opponent";mixed_requested=value.get("mixed")==true;forge_requested=value.get("forge")==true;clockwork_requested=value.get("clockwork")==true
		"queue_status":
			if not queue_status_available or status!="Searching for opponent":return
			var elapsed=value.get("wait_seconds");var radius=value.get("own_radius")
			if not (elapsed is int or elapsed is float) or not (radius is int or radius is float):return
			if not is_finite(float(elapsed)) or not is_finite(float(radius)) or float(elapsed)!=floorf(float(elapsed)) or float(radius)!=floorf(float(radius)):return
			if int(elapsed)<int(queue_info.get("wait_seconds",0)) or int(radius)<100 or int(radius)>600 or (int(radius)-100)%50!=0:return
			queue_info={"wait_seconds":int(elapsed),"own_radius":int(radius)}
		"queue_left":status="Queue cancelled";mixed_requested=false;forge_requested=false;clockwork_requested=false;queue_info.clear()
		"room_created":room_code=str(value.code);room_ruleset=str(value.get("ruleset",SiegeRankedDuel.RULESET));status="Friend room open"
		"room_left":room_code="";status="Friend room cancelled"
		"room_expired":room_code="";status="Friend room expired"
		"match_start":
			var incoming=value.get("state",{})
			if not incoming is Dictionary or not incoming.get("ruleset") in [SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET]:return
			if incoming.ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET:
				if not moonbridge_acknowledged:return
				if bool(value.get("ranked",true)) and (not ranked_mixed_available or (not mixed_requested and not bool(value.get("reconnected",false)))):return
			if incoming.ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET:
				if not thunderforge_acknowledged:return
				if bool(value.get("ranked",true)) and (not ranked_forge_available or (not forge_requested and not bool(value.get("reconnected",false)))):return
			if incoming.ruleset==SiegeRankedDuel.CLOCKWORK_RULESET:
				if not clockwork_acknowledged:return
				if bool(value.get("ranked",true)) and (not ranked_clockwork_available or (not clockwork_requested and not bool(value.get("reconnected",false)))):return
			# Capture the actually accepted search preference before clearing it.
			# If reconnecting to an unknown completed search, use explicit base
			# pool rather than silently opting into a broader rotation.
			if not bool(value.get("ranked",true)):active_ranked_pool=0
			elif not bool(value.get("reconnected",false)):active_ranked_pool=4 if clockwork_requested else (3 if forge_requested else (2 if mixed_requested else 1))
			elif active_ranked_pool==0:active_ranked_pool=1
			mixed_requested=false;forge_requested=false;clockwork_requested=false;queue_info.clear();final_snapshot_received=false
			room_code="";match_ranked=bool(value.get("ranked",true))
			var rival=value.get("opponent")
			opponent_profile={}
			if rival is Dictionary and rival.get("name") is String and rival.name.length()<=20 and rival.get("tier") is String and rival.tier in ["BRONZE","SILVER","GOLD","PLATINUM","DIAMOND","MASTER"]:
				opponent_profile={"name":rival.name,"rating":int(rival.get("rating",0)),"tier":rival.tier}
			match_id=str(value.match_id);last_tick=-1;pending=false
			last_sound_id=0;queued_sounds.clear();collect_sounds(value.state,true)
			next_seq=int(value.state.next_seq);state=value.state;last_tick=int(state.tick)
			status=("Live private beta duel" if endpoint_secure else "Live ranked test duel") if match_ranked else "Live unranked friend duel"
		"state":
			if value.match_id!=match_id or int(value.state.tick)<last_tick or value.state.get("ruleset")!=state.get("ruleset"):return
			state=value.state;last_tick=int(state.tick);next_seq=maxi(next_seq,int(state.next_seq));collect_sounds(state)
		"action_ack":
			pending=false
			next_seq=maxi(next_seq,int(value.response.get("seq",next_seq)))
		"match_end":
			if value.match_id!=match_id:return
			var side:="a" if int(value.seat)==0 else "b"
			profile=value.result[side]
			final_snapshot_received=false
			var final_state=value.get("final_state",{})
			if final_state is Dictionary and final_state.get("ruleset")==state.get("ruleset") and int(final_state.get("seat",-1))==int(value.seat) and int(final_state.get("tick",-1))>=last_tick and final_state.get("phase") in ["won","lost"] and ((final_state.get("defeats",[]) is Array and not final_state.get("defeats",[]).is_empty()) or (final_state.get("effects",[]) is Array and final_state.get("effects",[]).any(func(f):return f is Dictionary and f.get("kind")=="shrine_hit" and int(f.get("loss",0))>0))):
				state=final_state;last_tick=int(state.tick);final_snapshot_received=true;collect_sounds(state)
			state["finished"]=true
			pending=false;status="Ranked result saved" if bool(value.get("ranked",true)) else "Friend duel complete • no ranking change"
			match_id="";opponent_profile={}
		"opponent_disconnected":
			status="Opponent disconnected — reconnect window"
			state["opponent_offline_ticks"]=int(value.get("grace_ticks",0))
		"opponent_reconnected":
			if value.get("match_id")!=match_id:return
			state["opponent_offline_ticks"]=0
			status="Opponent reconnected"
		"error":
			pending=false;team_pending=false
			if value.get("reason") in ["watch_not_available","watch_rate"]:team_watch_requested=-2
			status="This arena requires an updated client." if value.get("reason")=="arena_update_required" else "Server: "+str(value.get("reason","error"))
	event_received.emit(value)
func close()->void:
	reset_team_watch()
	if ws!=null:ws.close(1000,"left local test")
	team_advertised=false;team_available=false;team_mixed_advertised=false;team_mixed_available=false;team_party_advertised=false;team_party_available=false;team_queued_mixed=false;team_queued=0;team_queue_info.clear();team_pending=false
	connected=false;authenticated=false;pending=false;room_code="";queued_sounds.clear();moonbridge_supported=false;moonbridge_acknowledged=false;thunderforge_supported=false;thunderforge_acknowledged=false;clockwork_supported=false;clockwork_acknowledged=false;ranked_clockwork_available=false;clockwork_requested=false;ranked_forge_available=false;forge_requested=false;ranked_mixed_available=false;mixed_requested=false;queue_status_available=false;queue_status_supported=false;queue_info.clear()

class_name SiegeSharedLabClient
extends SiegeRankedClient
## Opt-in loopback client; remains separate from actual ranked UI and
## never interprets shared lab wins as ranked points.
var shared_advertised:bool=false
var grand_advertised:bool=false
var marathon_advertised:bool=false
var economy_advertised:bool=false
var grand_economy_advertised:bool=false
var grand_queued:bool=false
var private_room_advertised:bool=false
var private_room:Dictionary={}
var private_room_starting:bool=false
var shared_opt_in:bool=false
var shared_enabled:bool=false
var shared_queued:int=0
var shared_match_id:String=""
var shared_geometry:Dictionary={}
var shared_state:Dictionary={}
var shared_result:Dictionary={}
var shared_pending:bool=false
var shared_next_seq:int=0
func connect_endpoint(url:String,secure:bool)->Error:
	if secure:return ERR_UNAVAILABLE
	if url!=endpoint:
		shared_opt_in=false;clear_shared_match();shared_result={}
	shared_enabled=false;shared_advertised=false;shared_pending=false;shared_queued=0;grand_advertised=false;marathon_advertised=false;economy_advertised=false;grand_economy_advertised=false;grand_queued=false;private_room_advertised=false;private_room={};private_room_starting=false
	return super(url,secure)
func clear_shared_match()->void:
	shared_match_id="";shared_geometry={};shared_state={};shared_pending=false;shared_next_seq=0
func enable_shared()->bool:
	if not authenticated or not shared_advertised:return false
	shared_opt_in=true
	var request:Dictionary={"op":"shared_support","protocol":SiegeSharedProjection.PROTOCOL}
	if marathon_advertised:request["marathon"]=true
	return send(request)
func request_shared_queue(size:int)->bool:
	if not shared_enabled or not authenticated or size not in [2,4] or not shared_match_id.is_empty() or shared_queued>0 or not private_room.is_empty():return false
	return send({"op":"shared_queue","size":size})
func request_grand_queue()->bool:
	if not shared_enabled or not authenticated or not grand_advertised or not shared_match_id.is_empty() or shared_queued>0 or not private_room.is_empty():return false
	return send({"op":"shared_grand_queue"})
func room_idle()->bool:return shared_enabled and authenticated and private_room_advertised and shared_match_id.is_empty() and shared_queued==0 and private_room.is_empty()
func create_private_room(size:int,grand:bool=false,marathon:bool=false,economy:bool=false)->bool:
	if not room_idle() or size not in [2,4] or (grand and (size!=4 or not grand_advertised)) or (marathon and (not grand or not marathon_advertised)) or (economy and (grand or marathon or not economy_advertised)):return false
	var request:Dictionary={"op":"shared_room_create","size":size,"grand":grand}
	if marathon:request["marathon"]=true
	if economy:request["economy"]=true
	return send(request)
func create_grand_economy_room()->bool:
	return room_idle() and economy_advertised and grand_economy_advertised and send({"op":"shared_room_create","size":4,"grand":true,"grand_economy":true})
func join_private_room(code:String,side:int=-1)->bool:
	var clean:=code.strip_edges().to_upper()
	return room_idle() and SiegeSharedPrivateRoom.valid_code(clean) and side in [-1,0,1] and send({"op":"shared_room_join","code":clean,"side":side})
func move_private_room(side:int)->bool:
	return shared_enabled and not private_room.is_empty() and not private_room_starting and side in [0,1] and send({"op":"shared_room_move","side":side})
func leave_private_room()->bool:
	return shared_enabled and not private_room.is_empty() and not private_room_starting and send({"op":"shared_room_leave"})
func start_private_room()->bool:
	return shared_enabled and not private_room.is_empty() and not private_room_starting and private_room.can_start and send({"op":"shared_room_start"})
func leave_shared_queue()->bool:
	return shared_enabled and shared_queued>0 and send({"op":"shared_leave"})
func allowed_shared_action(op:String)->bool:return SiegeSharedMatch.ALLOWED.has(op)
func shared_action(op:String,extra:Dictionary={})->bool:
	if not shared_enabled or not authenticated or shared_match_id.is_empty() or shared_pending or not allowed_shared_action(op):return false
	var cmd:=extra.duplicate();cmd["seq"]=shared_next_seq;cmd["op"]=op
	if not send({"op":"shared_action","match_id":shared_match_id,"command":cmd}):return false
	shared_pending=true;return true
func valid_integer(value:Variant,lo:int,hi:int)->bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and value>=lo and value<=hi
func receive(value:Dictionary)->void:
	var kind=value.get("event")
	if kind in ["registered","authenticated"]:
		super(value)
		shared_advertised=value.get("shared_protocol")==SiegeSharedProjection.PROTOCOL
		grand_advertised=shared_advertised and value.get("shared_grand") is bool and bool(value.shared_grand)
		private_room_advertised=shared_advertised and value.get("shared_private_rooms")==true
		marathon_advertised=grand_advertised and value.get("shared_marathon")==true
		economy_advertised=shared_advertised and value.get("shared_economy")==true
		grand_economy_advertised=economy_advertised and value.get("shared_grand_economy")==true
		if shared_opt_in and shared_advertised:enable_shared()
		return
	if kind not in ["shared_support","shared_queued","shared_left","shared_start","shared_state","shared_ack","shared_end","shared_room","shared_room_left","shared_room_starting"]:
		super(value);return
	if not authenticated:return
	match kind:
		"shared_support":
			if not shared_opt_in or not shared_advertised or value.get("protocol")!=SiegeSharedProjection.PROTOCOL or value.get("ranked")!=false:return
			if not value.get("resumable") is bool or not valid_integer(value.get("queued_size"),0,4) or int(value.queued_size) not in [0,2,4]:return
			if value.has("queued_grand") and not value.queued_grand is bool:return
			shared_enabled=true
			if not value.resumable:clear_shared_match()
			shared_queued=int(value.queued_size);grand_queued=bool(value.get("queued_grand",false))
			if grand_queued and (not grand_advertised or shared_queued!=4):shared_queued=0;grand_queued=false
		"shared_queued":
			if not shared_enabled or not shared_match_id.is_empty() or not valid_integer(value.get("size"),2,4) or int(value["size"]) not in [2,4]:return
			if value.has("grand") and not value.grand is bool:return
			var grand:bool=value.get("grand",false)
			if grand and (not grand_advertised or int(value["size"])!=4):return
			shared_queued=int(value["size"]);grand_queued=grand
		"shared_left":shared_queued=0;grand_queued=false
		"shared_room":
			if not shared_enabled or not private_room_advertised or not shared_match_id.is_empty() or shared_queued>0 or not SiegeSharedWire.private_room(value.get("room")):return
			if value.room.grand and not grand_advertised and not value.room.get("grand_economy",false):return
			if value.room.get("grand_economy",false) and not grand_economy_advertised:return
			if value.room.get("marathon",false) and not marathon_advertised:return
			if value.room.get("economy",false) and not economy_advertised:return
			if not private_room.is_empty() and private_room.code!=value.room.code:return
			private_room=value.room;private_room_starting=false
		"shared_room_left":
			private_room={};private_room_starting=false
		"shared_room_starting":
			if not shared_enabled or private_room.is_empty() or not private_room.full or value.get("code")!=private_room.code or not valid_integer(value.get("size"),int(private_room.team_size),int(private_room.team_size)) or not value.get("grand") is bool or value.grand!=private_room.grand or value.get("marathon",false)!=private_room.get("marathon",false) or value.get("economy",false)!=private_room.get("economy",false) or value.get("grand_economy",false)!=private_room.get("grand_economy",false):return
			private_room_starting=true
		"shared_start":
			var incoming=value.get("state")
			if not shared_enabled or value.get("ranked")!=false or not value.get("match_id") is String or str(value.match_id).length()!=32 or not incoming is Dictionary or not valid_integer(incoming.get("team_size"),2,4) or not SiegeSharedWire.geometry(value.get("geometry"),int(incoming.team_size)) or not SiegeSharedWire.frame(incoming,value.geometry):return
			var grand:bool=incoming.get("grand",false)==true
			var grand_economy:bool=incoming.get("tower_wars",{}).get("ruleset")==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET
			if grand_economy and not grand_economy_advertised:return
			if grand and not grand_advertised and not grand_economy:return
			var marathon:bool=incoming.get("marathon",false)==true
			if marathon and not marathon_advertised:return
			var economy:bool=incoming.get("tower_wars",{}).get("ruleset")==SiegeWarEconomyMatch.ECONOMY_RULESET
			if economy and not economy_advertised:return
			if not value.get("reconnected",false):
				if private_room_starting:
					if private_room.is_empty() or int(incoming.team_size)!=int(private_room.team_size) or grand!=private_room.grand or marathon!=private_room.get("marathon",false) or economy!=private_room.get("economy",false) or grand_economy!=private_room.get("grand_economy",false) or not private_room.members.any(func(m):return m.you and int(m.team)==int(incoming.team) and int(m.seat)==int(incoming.seat)):return
				elif marathon or economy or grand_economy or int(incoming.team_size)!=shared_queued or grand!=grand_queued:return
			private_room={};private_room_starting=false
			shared_match_id=str(value.match_id);shared_geometry=value.geometry;shared_state=incoming;shared_next_seq=int(incoming.next_seq);shared_queued=0;grand_queued=false;shared_pending=false;shared_result={}
		"shared_state","shared_end":
			var incoming=value.get("state")
			if shared_match_id.is_empty() or value.get("match_id")!=shared_match_id or not SiegeSharedWire.frame(incoming,shared_geometry) or int(incoming.tick)<int(shared_state.tick) or incoming.seat!=shared_state.seat or incoming.team!=shared_state.team or incoming.team_size!=shared_state.team_size:return
			if kind=="shared_end" and (value.get("ranked")!=false or not SiegeSharedWire.result(value.get("result"),incoming)):return
			shared_state=incoming;shared_next_seq=maxi(shared_next_seq,int(incoming.next_seq))
			if kind=="shared_end":
				shared_result=value.result;shared_match_id="";shared_pending=false
		"shared_ack":
			if value.get("match_id")!=shared_match_id or shared_match_id.is_empty() or not valid_integer(value.get("next_seq"),shared_next_seq,(SiegeGrandEconomyMatch.GRAND_ECONOMY_TICKS if shared_state.get("tower_wars",{}).get("ruleset")==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET else (SiegeSharedMatch.MARATHON_MAX_TICKS if shared_state.get("marathon",false) else (SiegeWarEconomyMatch.ECONOMY_TICKS if shared_state.get("tower_wars",{}).get("ruleset")==SiegeWarEconomyMatch.ECONOMY_RULESET else SiegeSharedMatch.MAX_TICKS)))*SiegeSharedMatch.ACTIONS_PER_TICK) or not value.get("response") is Dictionary:return
			shared_next_seq=int(value.next_seq);shared_pending=false
	event_received.emit(value)
func poll()->void:
	super()
	if not connected:shared_enabled=false;shared_queued=0;grand_queued=false;shared_pending=false;private_room={};private_room_starting=false
func close()->void:
	shared_enabled=false;shared_queued=0;grand_queued=false;shared_pending=false;private_room={};private_room_starting=false;super()

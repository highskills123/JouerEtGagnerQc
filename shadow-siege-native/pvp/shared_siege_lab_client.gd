class_name SiegeSharedLabClient
extends SiegeRankedClient
## Opt-in loopback client; remains separate from actual ranked UI and
## never interprets shared lab wins as ranked points.
var shared_advertised:bool=false
var grand_advertised:bool=false
var grand_queued:bool=false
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
	shared_enabled=false;shared_advertised=false;shared_pending=false;shared_queued=0;grand_advertised=false;grand_queued=false
	return super(url,secure)
func clear_shared_match()->void:
	shared_match_id="";shared_geometry={};shared_state={};shared_pending=false;shared_next_seq=0
func enable_shared()->bool:
	if not authenticated or not shared_advertised:return false
	shared_opt_in=true
	return send({"op":"shared_support","protocol":SiegeSharedProjection.PROTOCOL})
func request_shared_queue(size:int)->bool:
	if not shared_enabled or not authenticated or size not in [2,4] or not shared_match_id.is_empty() or shared_queued>0:return false
	return send({"op":"shared_queue","size":size})
func request_grand_queue()->bool:
	if not shared_enabled or not authenticated or not grand_advertised or not shared_match_id.is_empty() or shared_queued>0:return false
	return send({"op":"shared_grand_queue"})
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
		if shared_opt_in and shared_advertised:enable_shared()
		return
	if kind not in ["shared_support","shared_queued","shared_left","shared_start","shared_state","shared_ack","shared_end"]:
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
		"shared_start":
			var incoming=value.get("state")
			if not shared_enabled or value.get("ranked")!=false or not value.get("match_id") is String or str(value.match_id).length()!=32 or not incoming is Dictionary or not valid_integer(incoming.get("team_size"),2,4) or not SiegeSharedWire.geometry(value.get("geometry"),int(incoming.team_size)) or not SiegeSharedWire.frame(incoming,value.geometry):return
			var grand:bool=incoming.get("grand",false)==true
			if grand and not grand_advertised:return
			if not value.get("reconnected",false) and (int(incoming.team_size)!=shared_queued or grand!=grand_queued):return
			shared_match_id=str(value.match_id);shared_geometry=value.geometry;shared_state=incoming;shared_next_seq=int(incoming.next_seq);shared_queued=0;grand_queued=false;shared_pending=false;shared_result={}
		"shared_state","shared_end":
			var incoming=value.get("state")
			if shared_match_id.is_empty() or value.get("match_id")!=shared_match_id or not SiegeSharedWire.frame(incoming,shared_geometry) or int(incoming.tick)<int(shared_state.tick) or incoming.seat!=shared_state.seat or incoming.team!=shared_state.team or incoming.team_size!=shared_state.team_size:return
			if kind=="shared_end" and (value.get("ranked")!=false or not SiegeSharedWire.result(value.get("result"),incoming)):return
			shared_state=incoming;shared_next_seq=maxi(shared_next_seq,int(incoming.next_seq))
			if kind=="shared_end":
				shared_result=value.result;shared_match_id="";shared_pending=false
		"shared_ack":
			if value.get("match_id")!=shared_match_id or shared_match_id.is_empty() or not valid_integer(value.get("next_seq"),shared_next_seq,SiegeSharedMatch.MAX_TICKS*SiegeSharedMatch.ACTIONS_PER_TICK) or not value.get("response") is Dictionary:return
			shared_next_seq=int(value.next_seq);shared_pending=false
	event_received.emit(value)
func poll()->void:
	super()
	if not connected:shared_enabled=false;shared_queued=0;grand_queued=false;shared_pending=false
func close()->void:
	shared_enabled=false;shared_queued=0;grand_queued=false;shared_pending=false;super()

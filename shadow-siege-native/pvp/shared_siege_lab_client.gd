class_name SiegeSharedLabClient
extends SiegeRankedClient
## Opt-in loopback client; remains separate from actual ranked UI and
## never interprets shared lab wins as ranked points.
var shared_advertised:bool=false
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
	shared_enabled=false;shared_advertised=false;shared_pending=false;shared_queued=0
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
func leave_shared_queue()->bool:
	return shared_enabled and shared_queued>0 and send({"op":"shared_leave"})
func shared_action(op:String,extra:Dictionary={})->bool:
	if not shared_enabled or not authenticated or shared_match_id.is_empty() or shared_pending or not SiegeSharedMatch.ALLOWED.has(op):return false
	var cmd:=extra.duplicate();cmd["seq"]=shared_next_seq;cmd["op"]=op
	if not send({"op":"shared_action","match_id":shared_match_id,"command":cmd}):return false
	shared_pending=true;return true
func valid_integer(value:Variant,lo:int,hi:int)->bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and value>=lo and value<=hi
func valid_geometry(g:Variant,size:int)->bool:
	if not g is Dictionary or g.get("protocol")!=SiegeSharedProjection.PROTOCOL or g.get("team_size")!=size or not g.get("extent") is Array or not g.get("routes") is Array:return false
	var expected:=[17,13] if size==2 else [21,21]
	var shrine=g.get("shrine")
	if g.extent.size()!=2 or not valid_integer(g.extent[0],expected[0],expected[0]) or not valid_integer(g.extent[1],expected[1],expected[1]) or g.routes.size()!=size or not shrine is Array or shrine.size()!=2:return false
	var sx:=int((expected[0]-1)/2);var sy:=int((expected[1]-1)/2)
	if not valid_integer(shrine[0],sx,sx) or not valid_integer(shrine[1],sy,sy):return false
	for route in g.routes:
		if not route is Array or route.size()<2 or route.size()>80 or route[-1]!=g.shrine:return false
		for p in route:
			if not p is Array or p.size()!=2 or not valid_integer(p[0],0,expected[0]-1) or not valid_integer(p[1],0,expected[1]-1):return false
		for i in range(1,route.size()):
			if absf(float(route[i][0])-float(route[i-1][0]))+absf(float(route[i][1])-float(route[i-1][1]))!=1.0:return false
	return true
func valid_frame(s:Variant)->bool:
	if not s is Dictionary or s.get("protocol")!=SiegeSharedProjection.PROTOCOL or not valid_integer(s.get("team_size"),2,4) or int(s.team_size) not in [2,4]:return false
	var size:=int(s.team_size)
	if not valid_integer(s.get("seat"),0,size-1) or not valid_integer(s.get("team"),0,1) or not valid_integer(s.get("tick"),0,SiegeSharedMatch.MAX_TICKS) or not valid_integer(s.get("next_seq"),0,SiegeSharedMatch.MAX_TICKS*SiegeSharedMatch.ACTIONS_PER_TICK):return false
	if not s.get("towers") is Array or s.towers.size()>size*SiegeSharedBoard.PLAYER_TOWER_CAP or not s.get("enemies") is Array or s.enemies.size()>128 or not s.get("members") is Array or s.members.size()!=size:return false
	for key in ["projectiles","effects","defeats","arrivals","gate_pulses","own_score","rival_score"]:
		if not s.get(key) is Array:return false
	return true
func receive(value:Dictionary)->void:
	var kind=value.get("event")
	if kind in ["registered","authenticated"]:
		super(value)
		shared_advertised=value.get("shared_protocol")==SiegeSharedProjection.PROTOCOL
		if shared_opt_in and shared_advertised:enable_shared()
		return
	if kind not in ["shared_support","shared_queued","shared_left","shared_start","shared_state","shared_ack","shared_end"]:
		super(value);return
	if not authenticated:return
	match kind:
		"shared_support":
			if not shared_opt_in or not shared_advertised or value.get("protocol")!=SiegeSharedProjection.PROTOCOL or value.get("ranked")!=false:return
			shared_enabled=true
			if not value.get("resumable",false):clear_shared_match()
			shared_queued=int(value.get("queued_size",0))
		"shared_queued":
			if not shared_enabled or not shared_match_id.is_empty() or not valid_integer(value.get("size"),2,4) or int(value["size"]) not in [2,4]:return
			shared_queued=int(value["size"])
		"shared_left":shared_queued=0
		"shared_start":
			var incoming=value.get("state")
			if not shared_enabled or value.get("ranked")!=false or not value.get("match_id") is String or str(value.match_id).length()!=32 or not valid_frame(incoming) or not valid_geometry(value.get("geometry"),int(incoming.team_size)):return
			if not value.get("reconnected",false) and int(incoming.team_size)!=shared_queued:return
			shared_match_id=str(value.match_id);shared_geometry=value.geometry;shared_state=incoming;shared_next_seq=int(incoming.next_seq);shared_queued=0;shared_pending=false;shared_result={}
		"shared_state","shared_end":
			var incoming=value.get("state")
			if shared_match_id.is_empty() or value.get("match_id")!=shared_match_id or not valid_frame(incoming) or int(incoming.tick)<int(shared_state.tick) or incoming.seat!=shared_state.seat or incoming.team!=shared_state.team or incoming.team_size!=shared_state.team_size:return
			if kind=="shared_end" and (value.get("ranked")!=false or not value.get("result") is Dictionary or not incoming.get("finished",false)):return
			shared_state=incoming;shared_next_seq=maxi(shared_next_seq,int(incoming.next_seq))
			if kind=="shared_end":
				shared_result=value.result;shared_match_id="";shared_pending=false
		"shared_ack":
			if value.get("match_id")!=shared_match_id or shared_match_id.is_empty() or not valid_integer(value.get("next_seq"),shared_next_seq,SiegeSharedMatch.MAX_TICKS*SiegeSharedMatch.ACTIONS_PER_TICK) or not value.get("response") is Dictionary:return
			shared_next_seq=int(value.next_seq);shared_pending=false
	event_received.emit(value)
func poll()->void:
	super()
	if not connected:shared_enabled=false;shared_queued=0;shared_pending=false
func close()->void:
	shared_enabled=false;shared_queued=0;shared_pending=false;super()

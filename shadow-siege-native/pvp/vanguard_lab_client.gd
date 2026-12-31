class_name SiegeVanguardLabClient
extends SiegeRankedClient
var vanguard_advertised:bool=false
var vanguard_portrait_advertised:bool=false
var queued_variant:String="classic"
var requested_variant:String="classic"
var vanguard_opt_in:bool=false
var vanguard_enabled:bool=false
var queued_size:int=0
var queued_team:int=-1
var queued_room:String=""
var vanguard_match_id:String=""
var vanguard_geometry:Dictionary={}
var vanguard_state:Dictionary={}
var vanguard_result:Dictionary={}
var vanguard_pending:bool=false
var vanguard_seq:int=0
func connect_endpoint(url:String,secure:bool)->Error:
	if secure:return ERR_UNAVAILABLE
	if url!=endpoint:vanguard_opt_in=false;clear_vanguard();vanguard_result={}
	vanguard_enabled=false;vanguard_advertised=false;vanguard_portrait_advertised=false;vanguard_pending=false;queued_size=0;queued_variant="classic";requested_variant="classic"
	return super(url,secure)
func clear_vanguard()->void:
	vanguard_match_id="";vanguard_geometry={};vanguard_state={};vanguard_seq=0;vanguard_pending=false
func enable_vanguard()->bool:
	if not authenticated or not vanguard_advertised:return false
	vanguard_opt_in=true;return send({"op":"vanguard_support","protocol":SiegeVanguardProjection.PROTOCOL})
func queue_vanguard(size:int,team:int,code:String,variant:String="classic")->bool:
	if not authenticated or not vanguard_enabled or not vanguard_match_id.is_empty() or size not in [1,2,4] or team not in [0,1] or not SiegeVanguardLabServer.room_valid(code) or not SiegeVanguardLabServer.variant_valid(variant,size):return false
	if variant!="classic" and not vanguard_portrait_advertised:return false
	var packet:Dictionary={"op":"vanguard_queue","size":size,"team":team,"room":code}
	if variant!="classic":packet["arena_variant"]=variant
	if not send(packet):return false
	requested_variant=variant;return true
func leave_vanguard()->bool:return vanguard_enabled and queued_size>0 and send({"op":"vanguard_leave"})
func action_vanguard(op:String,fields:Dictionary={})->bool:
	if not authenticated or not vanguard_enabled or vanguard_match_id.is_empty() or vanguard_pending or op not in ["recruit","forge","release","worker","send","ready","ping"]:return false
	var packet:=fields.duplicate();packet["op"]=op;packet["seq"]=vanguard_seq
	if not send({"op":"vanguard_action","match_id":vanguard_match_id,"command":packet}):return false
	vanguard_pending=true;return true
func receive(value:Dictionary)->void:
	var kind=value.get("event")
	if kind in ["registered","authenticated"]:
		var prior_opt:=vanguard_opt_in;vanguard_advertised=value.get("vanguard_protocol")==SiegeVanguardProjection.PROTOCOL
		vanguard_portrait_advertised=vanguard_advertised and value.get("vanguard_portrait",false)==true
		super(value)
		if prior_opt and vanguard_advertised:enable_vanguard()
		return
	if kind not in ["vanguard_support","vanguard_queued","vanguard_left","vanguard_start","vanguard_state","vanguard_end","vanguard_ack"]:super(value);return
	if not authenticated:return
	match kind:
		"vanguard_support":
			if not vanguard_opt_in or not vanguard_advertised or value.get("protocol")!=SiegeVanguardProjection.PROTOCOL or value.get("ranked")!=false:return
			vanguard_enabled=true
			if not value.get("resumable",false):clear_vanguard()
		"vanguard_queued":
			if not vanguard_enabled or value.get("ranked")!=false or not SiegeVanguardWire.integer(value.get("size"),1,4) or int(value["size"]) not in [1,2,4] or not SiegeVanguardWire.integer(value.get("team"),0,1) or not SiegeVanguardLabServer.room_valid(value.get("room")):return
			var variant:Variant=value.get("arena_variant","classic")
			if not SiegeVanguardLabServer.variant_valid(variant,int(value["size"])) or variant!=requested_variant:return
			queued_size=int(value["size"]);queued_team=int(value.team);queued_room=str(value.room);queued_variant=variant
		"vanguard_left":queued_size=0;queued_team=-1;queued_room="";queued_variant="classic";requested_variant="classic"
		"vanguard_start":
			var g=value.get("geometry");var f=value.get("state")
			if not vanguard_enabled or value.get("ranked")!=false or not value.get("match_id") is String or value.match_id.length()!=32 or not SiegeVanguardLabServer.room_valid(value.get("room")) or not SiegeVanguardWire.geometry(g) or not SiegeVanguardWire.frame(f,g):return
			if not value.get("resumed",false) and (int(f.team_size)!=queued_size or int(f.team)!=queued_team or value.room!=queued_room or g.get("arena_variant","classic")!=queued_variant):return
			if value.get("resumed",false) and not vanguard_match_id.is_empty() and (value.match_id!=vanguard_match_id or f.team!=vanguard_state.team or f.seat!=vanguard_state.seat or int(f.tick)<int(vanguard_state.tick) or g.get("arena_variant","classic")!=vanguard_geometry.get("arena_variant","classic")):return
			vanguard_match_id=value.match_id;vanguard_geometry=g;vanguard_state=f;vanguard_seq=int(f.next_seq);vanguard_pending=false;queued_size=0;queued_team=-1;queued_room="";queued_variant="classic";requested_variant="classic";vanguard_result={}
		"vanguard_state","vanguard_end":
			var f=value.get("state")
			if value.get("ranked")!=false or vanguard_match_id.is_empty() or value.get("match_id")!=vanguard_match_id or not SiegeVanguardWire.frame(f,vanguard_geometry) or f.seat!=vanguard_state.seat or f.team!=vanguard_state.team or int(f.tick)<int(vanguard_state.tick):return
			if kind=="vanguard_end" and not SiegeVanguardWire.result(value.get("result"),f):return
			vanguard_state=f;vanguard_seq=maxi(vanguard_seq,int(f.next_seq))
			if kind=="vanguard_end":vanguard_result=value.result;vanguard_match_id="";vanguard_pending=false
		"vanguard_ack":
			if value.get("match_id")!=vanguard_match_id or not SiegeVanguardWire.integer(value.get("next_seq"),vanguard_seq,SiegeVanguardMatch.VANGUARD_TICKS*SiegeSharedMatch.ACTIONS_PER_TICK) or not value.get("response") is Dictionary:return
			vanguard_seq=int(value.next_seq);vanguard_pending=false
	event_received.emit(value)
func poll()->void:
	super()
	if not connected:vanguard_enabled=false;queued_size=0;vanguard_pending=false
func close()->void:
	vanguard_enabled=false;queued_size=0;vanguard_pending=false;super()

class_name SiegeLegionLabClient
extends SiegeRankedClient
var advertised:bool=false
var duel_advertised:bool=false
var duel_enabled:bool=false
var opt_in:bool=false
var enabled:bool=false
var queued:Dictionary={}
var requested:Dictionary={}
var legion_match_id:String=""
var legion_geometry:Dictionary={}
var legion_state:Dictionary={}
var legion_result:Dictionary={}
var legion_pending:bool=false
var legion_seq:int=0
func connect_endpoint(url:String,secure:bool)->Error:
	if secure:return ERR_UNAVAILABLE
	if url!=endpoint:opt_in=false;clear_legion();legion_result={}
	enabled=false;advertised=false;duel_advertised=false;duel_enabled=false;queued={};requested={};legion_pending=false
	return super(url,false)
func clear_legion()->void:
	legion_match_id="";legion_geometry={};legion_state={};legion_seq=0;legion_pending=false
func enable_legion()->bool:
	if not authenticated or not advertised:return false
	opt_in=true
	var packet:Dictionary={"op":"legion_support","protocol":SiegeLegionProjection.PROTOCOL}
	if duel_advertised:packet["duel"]=true
	return send(packet)
func queue_legion(code:String,side:int,policy:String,rounds:int,size:int=4)->bool:
	if not authenticated or not enabled or not legion_match_id.is_empty() or not SiegeLegionWire.room(code) or side not in [0,1] or not SiegeLegionDraft.valid_policy(policy) or rounds not in [6,30] or size not in [1,4] or (size==1 and not duel_enabled):return false
	var packet:Dictionary={"op":"legion_queue","room":code,"team":side,"policy":policy,"rounds":rounds}
	if size==1:packet["size"]=1
	if not send(packet):return false
	requested=packet.duplicate();requested.erase("op");return true
func leave_legion()->bool:return enabled and not queued.is_empty() and send({"op":"legion_leave"})
func action_legion(op:String,fields:Dictionary={})->bool:
	if not enabled or not authenticated or legion_match_id.is_empty() or legion_pending or op not in ["recruit","forge","release","worker","send","ready","king_upgrade"]:return false
	var command:=fields.duplicate();command.op=op;command.seq=legion_seq
	if not send({"op":"legion_action","match_id":legion_match_id,"command":command}):return false
	legion_pending=true;return true
func receive(v:Dictionary)->void:
	var event=v.get("event")
	if event in ["registered","authenticated"]:
		var prior:=opt_in;advertised=v.get("legion_protocol")==SiegeLegionProjection.PROTOCOL;duel_advertised=v.get("legion_duel",false)==true
		super(v)
		if prior and advertised:enable_legion()
		return
	if event not in ["legion_support","legion_queued","legion_left","legion_start","legion_state","legion_end","legion_ack"]:
		super(v);return
	if not authenticated:return
	match event:
		"legion_support":
			if not opt_in or not advertised or v.get("protocol")!=SiegeLegionProjection.PROTOCOL or v.get("ranked")!=false or not v.get("resumable") is bool:return
			enabled=true;duel_enabled=duel_advertised and v.get("duel",false)==true
			if not v.resumable:clear_legion()
		"legion_queued":
			if not enabled or v.get("ranked")!=false or requested.is_empty():return
			for k in requested:
				if v.get(k)!=requested[k]:return
			queued=requested.duplicate()
		"legion_left":
			if not enabled:return
			queued={};requested={}
		"legion_start":
			var g=v.get("geometry");var f=v.get("state")
			if not enabled or v.get("ranked")!=false or not v.get("match_id") is String or v.match_id.length()!=32 or not SiegeLegionWire.room(v.get("room")) or not v.get("resumed") is bool or not SiegeLegionWire.geometry(g) or not SiegeLegionWire.frame(f,g):return
			if int(g.team_size)==1 and not duel_enabled:return
			if not v.resumed:
				if int(g.team_size)!=int(queued.get("size",4)) or queued.is_empty() or v.room!=queued.room or f.team!=queued.team or f.policy!=queued.policy or f.rounds!=queued.rounds:return
			elif not legion_match_id.is_empty():
				if v.match_id!=legion_match_id or f.team!=legion_state.team or f.seat!=legion_state.seat or int(f.tick)<int(legion_state.tick) or f.policy!=legion_state.policy or g!=legion_geometry:return
			legion_match_id=v.match_id;legion_state=f;legion_geometry=g;legion_seq=int(f.next_seq);legion_pending=false;legion_result={};queued={};requested={}
		"legion_state","legion_end":
			var f=v.get("state")
			if v.get("ranked")!=false or legion_match_id.is_empty() or v.get("match_id")!=legion_match_id or not SiegeLegionWire.frame(f,legion_geometry) or f.team!=legion_state.team or f.seat!=legion_state.seat or f.policy!=legion_state.policy or int(f.tick)<int(legion_state.tick):return
			if event=="legion_end" and not SiegeLegionWire.result(v.get("result"),f):return
			legion_state=f;legion_seq=maxi(legion_seq,int(f.next_seq))
			if event=="legion_end":legion_result=v.result;legion_match_id="";legion_pending=false
		"legion_ack":
			if legion_match_id.is_empty() or v.get("match_id")!=legion_match_id or not SiegeLegionWire.integer(v.get("next_seq"),legion_seq,SiegeLegionWire.MAX_TICKS*SiegeSharedMatch.ACTIONS_PER_TICK) or not v.get("response") is Dictionary or not v.response.get("ok") is bool:return
			legion_seq=int(v.next_seq);legion_pending=false
	event_received.emit(v)
func poll()->void:
	super()
	if not connected:enabled=false;duel_enabled=false;queued={};legion_pending=false
func close()->void:
	enabled=false;duel_enabled=false;queued={};legion_pending=false;super()

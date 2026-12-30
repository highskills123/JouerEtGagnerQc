class_name SiegeRuneDraftLabClient
extends SiegeRankedClient
var draft_advertised:bool=false
var draft_opt_in:bool=false
var draft_enabled:bool=false
var queued:bool=false
var queued_seed:int=0
var queued_heroic:bool=false
var draft_match_id:String=""
var draft_state:Dictionary={}
var draft_result:Dictionary={}
var draft_pending:bool=false
var draft_seq:int=0
func connect_endpoint(url:String,secure:bool)->Error:
	if secure:return ERR_UNAVAILABLE
	if url!=endpoint:draft_opt_in=false;clear_match();draft_result={}
	draft_enabled=false;draft_advertised=false;draft_pending=false;queued=false
	return super(url,secure)
func clear_match()->void:draft_match_id="";draft_state={};draft_seq=0;draft_pending=false
func enable_draft()->bool:
	if not authenticated or not draft_advertised:return false
	draft_opt_in=true
	return send({"op":"draft_support","protocol":SiegeRuneDraftLabServer.DRAFT_PROTOCOL})
func queue_draft(seed_id:int,hard:bool)->bool:
	return draft_enabled and authenticated and draft_match_id.is_empty() and seed_id>=1 and seed_id<=2147483646 and send({"op":"draft_queue","seed":seed_id,"heroic":hard})
func leave_draft()->bool:return draft_enabled and queued and send({"op":"draft_leave"})
func forfeit_draft()->bool:return draft_enabled and not draft_match_id.is_empty() and send({"op":"draft_forfeit","match_id":draft_match_id})
func action_draft(op:String,fields:Dictionary={})->bool:
	if not draft_enabled or not authenticated or draft_match_id.is_empty() or draft_pending or not SiegeRuneDraftMatch.FIELDS.has(op):return false
	var cmd:=fields.duplicate();cmd.op=op;cmd.seq=draft_seq
	if not send({"op":"draft_action","match_id":draft_match_id,"command":cmd}):return false
	draft_pending=true;return true
func receive(value:Dictionary)->void:
	var kind=value.get("event")
	if kind in ["registered","authenticated"]:
		super(value);draft_advertised=value.get("draft_protocol")==SiegeRuneDraftLabServer.DRAFT_PROTOCOL
		if draft_opt_in and draft_advertised:enable_draft()
		return
	if kind not in ["draft_support","draft_queued","draft_left","draft_start","draft_state","draft_end","draft_ack"]:super(value);return
	if not authenticated:return
	match kind:
		"draft_support":
			if not draft_opt_in or not draft_advertised or value.get("protocol")!=SiegeRuneDraftLabServer.DRAFT_PROTOCOL or value.get("ranked")!=false:return
			draft_enabled=true
			if not value.get("resumable",false):clear_match()
		"draft_queued":
			if not draft_enabled or value.get("ranked")!=false or not SiegeSharedWire.integer(value.get("seed"),1,2147483646) or not value.get("heroic") is bool:return
			queued=true;queued_seed=int(value.seed);queued_heroic=value.heroic
		"draft_left":queued=false
		"draft_start":
			var f=value.get("state")
			if not draft_enabled or value.get("ranked")!=false or not value.get("match_id") is String or value.match_id.length()!=32 or not SiegeRuneDraftWire.frame(f):return
			if not value.get("resumed",false) and (not queued or int(f.seed)!=queued_seed or f.heroic!=queued_heroic):return
			draft_match_id=value.match_id;draft_state=f;draft_seq=int(f.seq);draft_pending=false;queued=false;draft_result={}
		"draft_state","draft_end":
			var f=value.get("state")
			if value.get("ranked")!=false or draft_match_id.is_empty() or value.get("match_id")!=draft_match_id or not SiegeRuneDraftWire.frame(f) or f.player_seat!=draft_state.player_seat or f.seed!=draft_state.seed or f.heroic!=draft_state.heroic or f.tick<draft_state.tick:return
			if kind=="draft_end" and not SiegeRuneDraftWire.result(value.get("result"),f):return
			draft_state=f;draft_seq=maxi(draft_seq,int(f.seq))
			if kind=="draft_end":draft_result=value.result;draft_match_id="";draft_pending=false
		"draft_ack":
			if value.get("match_id")!=draft_match_id or not SiegeSharedWire.integer(value.get("next_seq"),draft_seq,SiegeRuneDraftMatch.MAX_TICKS*SiegeRuneDraftMatch.ACTIONS_PER_TICK) or not value.get("response") is Dictionary:return
			draft_seq=int(value.next_seq);draft_pending=false
	event_received.emit(value)
func poll()->void:
	super()
	if not connected:draft_enabled=false;queued=false;draft_pending=false
func close()->void:draft_enabled=false;queued=false;draft_pending=false;super()

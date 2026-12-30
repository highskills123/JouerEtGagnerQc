class_name SiegeCoopHeroLabClient
extends SiegeRankedClient
var coop_advertised:bool=false
var coop_opt_in:bool=false
var coop_enabled:bool=false
var coop_queue_size:int=0
var coop_match_id:String=""
var coop_state:Dictionary={}
var coop_result:Dictionary={}
var coop_pending:bool=false
var coop_seq:int=0
func connect_endpoint(url:String,secure:bool)->Error:
	if secure:return ERR_UNAVAILABLE
	if url!=endpoint:coop_opt_in=false;clear_coop();coop_result={}
	coop_enabled=false;coop_advertised=false;coop_pending=false;coop_queue_size=0
	return super(url,secure)
func clear_coop()->void:
	coop_match_id="";coop_state={};coop_seq=0;coop_pending=false
func enable_coop()->bool:
	if not authenticated or not coop_advertised:return false
	coop_opt_in=true
	return send({"op":"coop_support","protocol":SiegeCoopHeroLabServer.COOP_PROTOCOL})
func queue_coop(size:int,hero:String,hard:bool)->bool:
	return coop_enabled and authenticated and coop_match_id.is_empty() and size in [2,4] and hero in SiegeSharedActors.HERO_IDLE and send({"op":"coop_queue","size":size,"hero":hero,"heroic":hard})
func leave_coop()->bool:return coop_enabled and coop_queue_size>0 and send({"op":"coop_leave"})
func action_coop(op:String,fields:Dictionary={})->bool:
	if not coop_enabled or not authenticated or coop_match_id.is_empty() or coop_pending or not SiegeCoopHeroMatch.FIELDS.has(op):return false
	var cmd:=fields.duplicate();cmd["op"]=op;cmd["seq"]=coop_seq
	if not send({"op":"coop_action","match_id":coop_match_id,"command":cmd}):return false
	coop_pending=true;return true
func int_valid(v:Variant,lo:int,hi:int)->bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and v>=lo and v<=hi
func frame_valid(f:Variant)->bool:
	if not f is Dictionary or not f.get("own") is Dictionary or not f.get("heroes") is Array or f.heroes.size() not in [2,4]:return false
	var n:int=f.heroes.size()
	if not int_valid(f.get("seat"),0,n-1) or not int_valid(f.get("tick"),0,SiegeCoopHeroMatch.MAX_TICKS) or not int_valid(f.get("seq"),0,SiegeCoopHeroMatch.MAX_TICKS*SiegeCoopHeroMatch.ACTIONS_PER_TICK) or not int_valid(f.get("lives"),0,24) or not int_valid(f.get("wave"),0,5) or f.get("phase") not in ["build","wave","won","lost"]:return false
	if not f.get("ready") is Array or f.ready.size()!=n or not f.ready.all(func(v):return v is bool):return false
	if f.own.get("seat")!=f.seat or not int_valid(f.own.get("gold"),0,100000) or not f.own.get("gear") is Dictionary:return false
	for i in range(n):
		var h=f.heroes[i]
		if not h is Dictionary or h.get("owner")!=i or h.get("hero_id") not in SiegeSharedActors.HERO_IDLE or h.get("mode") not in ["idle","attack","relocation"] or not int_valid(h.get("pose"),-1,3) or not h.get("at") is Array or h.at.size()!=2:return false
		if not int_valid(h.at[0],0,13) or not int_valid(h.at[1],0,8) or h.has("gold") or h.has("gear"):return false
	if f.own.get("id")!=f.heroes[int(f.seat)].hero_id:return false
	for key in ["towers","enemies","projectiles","effects","defeats","arrivals","gate_pulses"]:
		if not f.get(key) is Array or f[key].size()>160:return false
	return f.towers.is_empty() and f.get("shrine_guardian") is Dictionary
func receive(value:Dictionary)->void:
	var kind=value.get("event")
	if kind in ["registered","authenticated"]:
		super(value);coop_advertised=value.get("coop_protocol")==SiegeCoopHeroLabServer.COOP_PROTOCOL
		if coop_opt_in and coop_advertised:enable_coop()
		return
	if kind not in ["coop_support","coop_queued","coop_left","coop_start","coop_state","coop_end","coop_ack"]:super(value);return
	if not authenticated:return
	match kind:
		"coop_support":
			if not coop_opt_in or not coop_advertised or value.get("protocol")!=SiegeCoopHeroLabServer.COOP_PROTOCOL or value.get("ranked")!=false:return
			coop_enabled=true
			if not value.get("resumable",false):clear_coop()
		"coop_queued":
			if not coop_enabled or value.get("ranked")!=false or not int_valid(value.get("size"),2,4) or int(value["size"]) not in [2,4]:return
			coop_queue_size=int(value["size"])
		"coop_left":coop_queue_size=0
		"coop_start":
			var f=value.get("state")
			if not coop_enabled or value.get("ranked")!=false or not value.get("match_id") is String or value.match_id.length()!=32 or not frame_valid(f):return
			if not value.get("resumed",false) and f.heroes.size()!=coop_queue_size:return
			coop_match_id=value.match_id;coop_state=f;coop_seq=int(f.seq);coop_pending=false;coop_queue_size=0;coop_result={}
		"coop_state","coop_end":
			var f=value.get("state")
			if value.get("ranked")!=false or coop_match_id.is_empty() or value.get("match_id")!=coop_match_id or not frame_valid(f) or f.seat!=coop_state.seat or f.tick<coop_state.tick:return
			if kind=="coop_end" and (not value.get("result") is Dictionary or value.result.get("size")!=f.heroes.size() or value.result.get("won")!=(f.phase=="won")):return
			coop_state=f;coop_seq=maxi(coop_seq,int(f.seq))
			if kind=="coop_end":coop_result=value.result;coop_match_id="";coop_pending=false
		"coop_ack":
			if value.get("match_id")!=coop_match_id or not int_valid(value.get("next_seq"),coop_seq,SiegeCoopHeroMatch.MAX_TICKS*SiegeCoopHeroMatch.ACTIONS_PER_TICK) or not value.get("response") is Dictionary:return
			coop_seq=int(value.next_seq);coop_pending=false
	event_received.emit(value)
func poll()->void:
	super()
	if not connected:coop_enabled=false;coop_queue_size=0;coop_pending=false
func close()->void:
	coop_enabled=false;coop_queue_size=0;coop_pending=false;super()

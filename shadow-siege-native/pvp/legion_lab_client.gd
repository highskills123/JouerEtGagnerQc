class_name SiegeLegionLabClient
extends SiegeRankedClient
var advertised:bool=false
var duel_advertised:bool=false
var recap_advertised:bool=false
var recap_enabled:bool=false
var duel_enabled:bool=false
var ranked_advertised:bool=false
var ranked_enabled:bool=false
var ranked_match:bool=false
var ranked_receipt:Dictionary={}
var ranked_status:Dictionary={}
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
	enabled=false;advertised=false;recap_advertised=false;recap_enabled=false;duel_advertised=false;duel_enabled=false;ranked_advertised=false;ranked_enabled=false;queued={};requested={};legion_pending=false
	return super(url,false)
func clear_legion()->void:
	legion_match_id="";legion_geometry={};legion_state={};legion_seq=0;legion_pending=false;ranked_match=false;ranked_receipt={}
func enable_legion()->bool:
	if not authenticated or not advertised:return false
	opt_in=true
	var packet:Dictionary={"op":"legion_support","protocol":SiegeLegionProjection.PROTOCOL}
	if duel_advertised:packet["duel"]=true
	if recap_advertised:packet["recap"]=true
	if ranked_advertised:packet["ranked_client"]=true
	return send(packet)
func queue_legion(code:String,side:int,policy:String,rounds:int,size:int=4)->bool:
	if not authenticated or not enabled or not legion_match_id.is_empty() or not SiegeLegionWire.room(code) or side not in [0,1] or not SiegeLegionDraft.valid_policy(policy) or rounds not in [6,30] or size not in [1,4] or (size==1 and not duel_enabled):return false
	var packet:Dictionary={"op":"legion_queue","room":code,"team":side,"policy":policy,"rounds":rounds}
	if size==1:packet["size"]=1
	if not send(packet):return false
	requested=packet.duplicate();requested.erase("op");return true
func queue_ranked_legion(size:int,policy:String)->bool:
	if not authenticated or not ranked_enabled or not legion_match_id.is_empty() or size not in [1,4] or not SiegeLegionDraft.valid_policy(policy) or (size==1 and not duel_enabled):return false
	if not send({"op":"legion_ranked_queue","size":size,"policy":policy}):return false
	requested={"size":size,"policy":policy,"rounds":30,"ranked":true};return true
func request_ranked_status(size:int,policy:String)->bool:
	return ranked_enabled and size in [1,4] and SiegeLegionDraft.valid_policy(policy) and send({"op":"legion_ranked_status","size":size,"policy":policy})
static func valid_rank_profile(p:Variant,size:int,policy:String)->bool:
	if not SiegeLegionWire.fields(p,["rating","wins","losses","draws","streak","best_streak","name","mode","tier"],["position"]) or p.mode!=SiegeLegionLadder.mode_key(size,policy) or not p.name is String or p.name.length()>24:return false
	for k in ["rating","wins","losses","draws","best_streak"]:
		if not SiegeLegionWire.integer(p[k],0,1000000):return false
	return SiegeLegionWire.integer(p.streak,-1000000,1000000) and p.tier in ["BRONZE","SILVER","GOLD","PLATINUM","DIAMOND","MASTER"]
func leave_legion()->bool:return enabled and not queued.is_empty() and send({"op":"legion_leave"})
func action_legion(op:String,fields:Dictionary={})->bool:
	if not enabled or not authenticated or legion_match_id.is_empty() or legion_pending or op not in ["recruit","forge","release","worker","send","ready","king_upgrade"]:return false
	var command:=fields.duplicate();command.op=op;command.seq=legion_seq
	if not send({"op":"legion_action","match_id":legion_match_id,"command":command}):return false
	legion_pending=true;return true
func receive(v:Dictionary)->void:
	var event=v.get("event")
	if event in ["registered","authenticated"]:
		var prior:=opt_in;advertised=v.get("legion_protocol")==SiegeLegionProjection.PROTOCOL;duel_advertised=v.get("legion_duel",false)==true;recap_advertised=v.get("legion_recap",false)==true;ranked_advertised=v.get("legion_ranked",false)==true
		super(v)
		if prior and advertised:enable_legion()
		return
	if event not in ["legion_support","legion_queued","legion_left","legion_start","legion_state","legion_end","legion_ack","legion_ranked_status"]:
		super(v);return
	if not authenticated:return
	match event:
		"legion_support":
			if not opt_in or not advertised or v.get("protocol")!=SiegeLegionProjection.PROTOCOL or v.get("ranked")!=false or not v.get("resumable") is bool:return
			enabled=true;recap_enabled=recap_advertised and v.get("recap",false)==true;duel_enabled=duel_advertised and v.get("duel",false)==true;ranked_enabled=ranked_advertised and v.get("ranked_client",false)==true
			if not v.resumable:clear_legion()
		"legion_queued":
			if not enabled or requested.is_empty() or v.get("ranked")!=bool(requested.get("ranked",false)):return
			for k in requested:
				if v.get(k)!=requested[k]:return
			queued=requested.duplicate()
		"legion_left":
			if not enabled:return
			queued={};requested={}
		"legion_start":
			var g=v.get("geometry");var f=v.get("state")
			if not enabled or not v.get("ranked") is bool or not v.get("match_id") is String or v.match_id.length()!=32 or not v.get("resumed") is bool or not SiegeLegionWire.geometry(g) or not SiegeLegionWire.frame(f,g):return
			if f.has("round_recap")!=recap_enabled:return
			if v.ranked and (not ranked_enabled or int(g.rounds)!=30 or v.has("room")):return
			if not v.ranked and not SiegeLegionWire.room(v.get("room")):return
			if int(g.team_size)==1 and not duel_enabled:return
			if not v.resumed:
				if int(g.team_size)!=int(queued.get("size",4)) or queued.is_empty() or v.ranked!=bool(queued.get("ranked",false)) or f.policy!=queued.policy or f.rounds!=queued.rounds:return
				if not v.ranked and (v.room!=queued.room or f.team!=queued.team):return
			elif not legion_match_id.is_empty():
				if v.ranked!=ranked_match or v.match_id!=legion_match_id or f.team!=legion_state.team or f.seat!=legion_state.seat or int(f.tick)<int(legion_state.tick) or f.policy!=legion_state.policy or g!=legion_geometry:return
			ranked_match=bool(v.ranked);ranked_receipt={};legion_match_id=v.match_id;legion_state=f;legion_geometry=g;legion_seq=int(f.next_seq);legion_pending=false;legion_result={};queued={};requested={}
		"legion_state","legion_end":
			var f=v.get("state")
			if v.get("ranked")!=ranked_match or legion_match_id.is_empty() or v.get("match_id")!=legion_match_id or not SiegeLegionWire.frame(f,legion_geometry) or f.team!=legion_state.team or f.seat!=legion_state.seat or f.policy!=legion_state.policy or int(f.tick)<int(legion_state.tick):return
			if f.has("round_recap")!=recap_enabled:return
			if event=="legion_end":
				if not SiegeLegionWire.result(v.get("result"),f):return
				if ranked_match:
					var receipt=v.get("ranked_receipt")
					if not receipt is Dictionary or not receipt.get("recorded") is bool:return
					if receipt.recorded:
						if not SiegeLegionWire.fields(receipt,["recorded","delta","profile"]) or not SiegeLegionWire.integer(receipt.delta,-32,32) or not valid_rank_profile(receipt.profile,int(legion_geometry.team_size),str(f.policy)):return
					elif receipt.size()!=1:return
					ranked_receipt=receipt
				elif v.has("ranked_receipt"):return
			legion_state=f;legion_seq=maxi(legion_seq,int(f.next_seq))
			if event=="legion_end":legion_result=v.result;legion_match_id="";legion_pending=false
		"legion_ranked_status":
			if not ranked_enabled or not SiegeLegionWire.integer(v.get("size"),1,4) or int(v.size) not in [1,4] or not v.get("policy") is String or not SiegeLegionDraft.valid_policy(v.policy) or not valid_rank_profile(v.get("profile"),int(v.size),v.policy) or not v.get("leaderboard") is Array or v.leaderboard.size()>30 or not v.get("history") is Array or v.history.size()>6:return
			for i in range(v.leaderboard.size()):
				var row=v.leaderboard[i]
				if not valid_rank_profile(row,int(v.size),v.policy) or not SiegeLegionWire.integer(row.get("position"),i+1,i+1):return
			for row in v.history:
				if not SiegeLegionWire.fields(row,["outcome","own_score","rival_score","delta","rating_after","reason"]) or row.outcome not in ["win","loss","draw","abandoned"] or not SiegeLegionWire.score(row.own_score,30,int(v.size)) or not SiegeLegionWire.score(row.rival_score,30,int(v.size)) or not SiegeLegionWire.integer(row.delta,-32,32) or not SiegeLegionWire.integer(row.rating_after,0,1000000) or row.reason not in ["team_forfeit","battle_complete","combat_time","timeout"]:return
			ranked_status=v.duplicate(true)
		"legion_ack":
			if legion_match_id.is_empty() or v.get("match_id")!=legion_match_id or not SiegeLegionWire.integer(v.get("next_seq"),legion_seq,SiegeLegionWire.MAX_TICKS*SiegeSharedMatch.ACTIONS_PER_TICK) or not v.get("response") is Dictionary or not v.response.get("ok") is bool:return
			legion_seq=int(v.next_seq);legion_pending=false
	event_received.emit(v)
func poll()->void:
	super()
	if not connected:enabled=false;recap_enabled=false;duel_enabled=false;ranked_enabled=false;queued={};legion_pending=false
func close()->void:
	enabled=false;recap_enabled=false;duel_enabled=false;ranked_enabled=false;queued={};legion_pending=false;super()

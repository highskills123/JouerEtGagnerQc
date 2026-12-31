class_name SiegeVanguardLabClient
extends SiegeRankedClient
var vanguard_advertised:bool=false
var vanguard_portrait_advertised:bool=false
var vanguard_foundry_advertised:bool=false
var vanguard_foundry_enabled:bool=false
var ranked_lab_advertised:bool=false
var ranked_lab_enabled:bool=false
var queued_ranked:bool=false
var requested_ranked:bool=false
var vanguard_match_ranked:bool=false
var ranking:Dictionary={}
var standings:Dictionary={}
var requested_standings:int=0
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
	ranked_lab_advertised=false;ranked_lab_enabled=false;queued_ranked=false;requested_ranked=false;requested_standings=0
	vanguard_enabled=false;vanguard_advertised=false;vanguard_portrait_advertised=false;vanguard_foundry_advertised=false;vanguard_foundry_enabled=false;vanguard_pending=false;queued_size=0;queued_variant="classic";requested_variant="classic"
	return super(url,secure)
func clear_vanguard()->void:
	vanguard_match_id="";vanguard_geometry={};vanguard_state={};vanguard_seq=0;vanguard_pending=false;vanguard_match_ranked=false;ranking={}
func enable_vanguard()->bool:
	if not authenticated or not vanguard_advertised:return false
	vanguard_opt_in=true
	var packet:Dictionary={"op":"vanguard_support","protocol":SiegeVanguardProjection.PROTOCOL}
	if ranked_lab_advertised:packet["ranked_lab"]=true
	if vanguard_foundry_advertised:packet["foundry"]=true
	return send(packet)
func queue_vanguard(size:int,team:int,code:String,variant:String="classic")->bool:
	if not authenticated or not vanguard_enabled or not vanguard_match_id.is_empty() or size not in [1,2,4] or team not in [0,1] or not SiegeVanguardLabServer.room_valid(code) or not SiegeVanguardLabServer.private_variant_valid(variant,size):return false
	if variant==SiegeVanguardBoard.PORTRAIT_DUEL and not vanguard_portrait_advertised:return false
	if variant==SiegeVanguardBoard.FOUNDRY_DUEL and not vanguard_foundry_enabled:return false
	var packet:Dictionary={"op":"vanguard_queue","size":size,"team":team,"room":code}
	if variant!="classic":packet["arena_variant"]=variant
	if not send(packet):return false
	requested_variant=variant;requested_ranked=false;return true
func queue_ranked_vanguard(size:int,variant:String="classic")->bool:
	if not authenticated or not ranked_lab_enabled or not vanguard_match_id.is_empty() or size not in [1,2,4] or not SiegeVanguardLabServer.variant_valid(variant,size):return false
	if not send({"op":"vanguard_ranked_queue","size":size,"arena_variant":variant}):return false
	requested_variant=variant;requested_ranked=true;return true
func request_vanguard_standings(size:int)->bool:
	if not authenticated or not ranked_lab_enabled or size not in [1,2,4]:return false
	if not send({"op":"vanguard_ranked_standings","size":size}):return false
	requested_standings=size;return true
static func valid_rank_profile(p:Variant,size:int)->bool:
	if not p is Dictionary or not p.get("name") is String or p.name.length()<3 or p.name.length()>20 or not SiegeVanguardWire.integer(p.get("size"),size,size):return false
	for key in ["rating","wins","losses","draws"]:
		if not SiegeVanguardWire.integer(p.get(key),0,1000000):return false
	return p.get("tier") in ["BRONZE","SILVER","GOLD","PLATINUM","DIAMOND","MASTER"]
static func valid_personal_standing(s:Variant,p:Dictionary,rows:Array)->bool:
	if not s is Dictionary or not s.has_all(["position","population","played","streak","best_streak","threshold","next_tier","remaining"]):return false
	var played:=int(p.wins)+int(p.losses)+int(p.draws)
	if not SiegeVanguardWire.integer(s.played,played,played) or not SiegeVanguardWire.integer(s.population,rows.size(),SiegeRankedLadder.MAX_PLAYERS):return false
	if not SiegeVanguardWire.integer(s.position,0,int(s.population)) or (int(s.position)==0)!=(played==0):return false
	if not SiegeVanguardWire.integer(s.streak,-int(p.losses),int(p.wins)) or not SiegeVanguardWire.integer(s.best_streak,maxi(0,int(s.streak)),int(p.wins)):return false
	var target:=SiegeVanguardLadder.promotion_target(int(p.rating))
	if not SiegeVanguardWire.integer(s.threshold,int(target.threshold),int(target.threshold)) or s.next_tier!=target.next_tier or not SiegeVanguardWire.integer(s.remaining,int(target.remaining),int(target.remaining)):return false
	# Whenever the player is in the returned table, the row must agree.
	for row in rows:
		if str(row.name).to_lower()==str(p.name).to_lower():
			return int(row.position)==int(s.position) and int(row.rating)==int(p.rating)
	return int(s.position)==0 or int(s.position)>rows.size()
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
		vanguard_foundry_advertised=vanguard_advertised and value.get("vanguard_foundry",false)==true
		ranked_lab_advertised=vanguard_advertised and value.get("vanguard_ranked_lab",false)==true
		super(value)
		if prior_opt and vanguard_advertised:enable_vanguard()
		return
	if kind not in ["vanguard_support","vanguard_queued","vanguard_left","vanguard_start","vanguard_state","vanguard_end","vanguard_ack","vanguard_ranked_queued","vanguard_ranked_standings"]:super(value);return
	if not authenticated:return
	match kind:
		"vanguard_support":
			if not vanguard_opt_in or not vanguard_advertised or value.get("protocol")!=SiegeVanguardProjection.PROTOCOL or value.get("ranked")!=false:return
			vanguard_enabled=true;ranked_lab_enabled=ranked_lab_advertised and value.get("ranked_lab",false)==true
			vanguard_foundry_enabled=vanguard_foundry_advertised and value.get("foundry",false)==true
			if not value.get("resumable",false):clear_vanguard()
		"vanguard_queued":
			if not vanguard_enabled or requested_ranked or value.get("ranked")!=false or not SiegeVanguardWire.integer(value.get("size"),1,4) or int(value["size"]) not in [1,2,4] or not SiegeVanguardWire.integer(value.get("team"),0,1) or not SiegeVanguardLabServer.room_valid(value.get("room")):return
			var variant:Variant=value.get("arena_variant","classic")
			if not SiegeVanguardLabServer.private_variant_valid(variant,int(value["size"])) or variant!=requested_variant or (variant==SiegeVanguardBoard.FOUNDRY_DUEL and not vanguard_foundry_enabled):return
			queued_size=int(value["size"]);queued_team=int(value.team);queued_room=str(value.room);queued_variant=variant;queued_ranked=false
		"vanguard_ranked_queued":
			if not ranked_lab_enabled or not requested_ranked or value.get("ranked")!=true or not SiegeVanguardWire.integer(value.get("size"),1,4) or int(value["size"]) not in [1,2,4] or value.get("arena_variant")!=requested_variant or not SiegeVanguardLabServer.variant_valid(requested_variant,int(value["size"])):return
			queued_size=int(value["size"]);queued_variant=requested_variant;queued_ranked=true;queued_team=-1;queued_room=""
		"vanguard_ranked_standings":
			if not ranked_lab_enabled or value.get("season")!=SiegeVanguardLadder.SEASON or not SiegeVanguardWire.integer(value.get("size"),requested_standings,requested_standings) or requested_standings not in [1,2,4] or not valid_rank_profile(value.get("profile"),requested_standings) or not value.get("rows") is Array or value.rows.size()>30:return
			for i in range(value.rows.size()):
				if not valid_rank_profile(value.rows[i],requested_standings) or not SiegeVanguardWire.integer(value.rows[i].get("position"),i+1,i+1):return
			if value.has("standing") and not valid_personal_standing(value.standing,value.profile,value.rows):return
			var history=value.get("history",[])
			if not history is Array or history.size()>6:return
			for row in history:
				if not row is Dictionary or row.get("outcome") not in ["win","loss","draw"] or not SiegeVanguardLabServer.variant_valid(row.get("variant"),requested_standings) or row.get("reason") not in ["team_forfeit","timeout","battle_complete","combat_time"]:return
				if not SiegeVanguardWire.score(row.get("own_score"),requested_standings) or not SiegeVanguardWire.score(row.get("rival_score"),requested_standings) or not SiegeVanguardWire.integer(row.get("delta"),-32,32) or not SiegeVanguardWire.integer(row.get("rating_after"),0,1000000):return
			standings=value.duplicate(true)
		"vanguard_left":queued_ranked=false;requested_ranked=false;queued_size=0;queued_team=-1;queued_room="";queued_variant="classic";requested_variant="classic"
		"vanguard_start":
			var g=value.get("geometry");var f=value.get("state")
			if not vanguard_enabled or not value.get("ranked") is bool or not value.get("match_id") is String or value.match_id.length()!=32 or not SiegeVanguardWire.geometry(g) or not SiegeVanguardWire.frame(f,g):return
			var ranked:=bool(value.ranked)
			if g.get("arena_variant","classic")==SiegeVanguardBoard.FOUNDRY_DUEL and (ranked or not vanguard_foundry_enabled):return
			if ranked and (not ranked_lab_enabled or value.has("room")):return
			if not ranked and not SiegeVanguardLabServer.room_valid(value.get("room")):return
			if not value.get("resumed",false):
				if ranked!=queued_ranked or int(f.team_size)!=queued_size or g.get("arena_variant","classic")!=queued_variant:return
				if not ranked and (int(f.team)!=queued_team or value.room!=queued_room):return
			if value.get("resumed",false) and not vanguard_match_id.is_empty() and (ranked!=vanguard_match_ranked or value.match_id!=vanguard_match_id or f.team!=vanguard_state.team or f.seat!=vanguard_state.seat or int(f.tick)<int(vanguard_state.tick) or g.get("arena_variant","classic")!=vanguard_geometry.get("arena_variant","classic")):return
			vanguard_match_ranked=ranked;ranking={};queued_ranked=false;requested_ranked=false;vanguard_match_id=value.match_id;vanguard_geometry=g;vanguard_state=f;vanguard_seq=int(f.next_seq);vanguard_pending=false;queued_size=0;queued_team=-1;queued_room="";queued_variant="classic";requested_variant="classic";vanguard_result={}
		"vanguard_state","vanguard_end":
			var f=value.get("state")
			if value.get("ranked")!=vanguard_match_ranked or vanguard_match_id.is_empty() or value.get("match_id")!=vanguard_match_id or not SiegeVanguardWire.frame(f,vanguard_geometry) or f.seat!=vanguard_state.seat or f.team!=vanguard_state.team or int(f.tick)<int(vanguard_state.tick):return
			if kind=="vanguard_end":
				if not SiegeVanguardWire.result(value.get("result"),f):return
				if vanguard_match_ranked:
					var receipt=value.get("ranking")
					if not receipt is Dictionary or not receipt.get("recorded") is bool:return
					if receipt.recorded and (not SiegeVanguardWire.integer(receipt.get("delta"),-32,32) or not valid_rank_profile(receipt.get("profile"),int(f.team_size))):return
					ranking=receipt.duplicate(true)
				elif value.has("ranking"):return
			vanguard_state=f;vanguard_seq=maxi(vanguard_seq,int(f.next_seq))
			if kind=="vanguard_end":vanguard_result=value.result;vanguard_match_id="";vanguard_pending=false
		"vanguard_ack":
			if value.get("match_id")!=vanguard_match_id or not SiegeVanguardWire.integer(value.get("next_seq"),vanguard_seq,SiegeVanguardMatch.VANGUARD_TICKS*SiegeSharedMatch.ACTIONS_PER_TICK) or not value.get("response") is Dictionary:return
			vanguard_seq=int(value.next_seq);vanguard_pending=false
	event_received.emit(value)
func poll()->void:
	super()
	if not connected:vanguard_enabled=false;vanguard_foundry_enabled=false;ranked_lab_enabled=false;queued_size=0;queued_ranked=false;vanguard_pending=false
func close()->void:
	vanguard_enabled=false;ranked_lab_enabled=false;queued_size=0;queued_ranked=false;vanguard_pending=false;super()

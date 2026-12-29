class_name SiegeRankedTeamLadder
extends RefCounted
## A separate, trusted-server-only team ranking store. Existing 1v1
## identity and rankings are read for identity verification only.
const TeamMatch=preload("res://pvp/ranked_team_match.gd")
const TEAM_SIZES:Array[int]=[2,4]
const INITIAL_RATING:int=1000
const K:int=32
const MAX_FILE_BYTES:int=8*1024*1024
const MAX_MATCHES:int=50000
var identity:SiegeRankedLadder
var path:String
var modes:Dictionary={"2":{},"4":{}}
var matches:Dictionary={}
var healthy:bool=true

func _init(accounts:SiegeRankedLadder,store_path:String="user://pvp-team-ladder-v1.json")->void:
	identity=accounts;path=store_path
	if not FileAccess.file_exists(path):return
	var f:=FileAccess.open(path,FileAccess.READ)
	if f==null or f.get_length()>MAX_FILE_BYTES:healthy=false;return
	var raw=JSON.parse_string(f.get_as_text())
	if not raw is Dictionary or raw.get("schema")!=1 or raw.get("season")!=SiegeRankedDuel.SEASON or not raw.get("modes") is Dictionary or not raw.get("matches") is Dictionary:healthy=false;return
	if raw.modes.size()!=2 or raw.matches.size()>MAX_MATCHES:healthy=false;return
	for key in ["2","4"]:
		var group=raw.modes.get(key)
		if not group is Dictionary or group.size()>SiegeRankedLadder.MAX_PLAYERS:healthy=false;return
		for id in group:
			if not id is String or id.length()!=32 or not group[id] is Dictionary or not identity.valid_stats(group[id]):healthy=false;return
	modes=raw.modes;matches=raw.matches

func valid_mode(size:int)->bool:return size in TEAM_SIZES
func default_stats()->Dictionary:return {"rating":INITIAL_RATING,"wins":0,"losses":0,"draws":0}
func profile(size:int,id:String)->Dictionary:
	if not healthy or not valid_mode(size) or not identity.players.has(id):return {}
	var saved:Dictionary=modes[str(size)].get(id,default_stats())
	var row:Dictionary={"rating":int(saved.rating),"wins":int(saved.wins),"losses":int(saved.losses),"draws":int(saved.draws)}
	row["name"]=identity.public_profile(id).name;row["tier"]=identity.tier(int(row.rating));row["team_size"]=size
	return row
func leaderboard(size:int,limit:int=100)->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	if not healthy or not valid_mode(size):return rows
	for id in modes[str(size)]:
		var p:=profile(size,str(id))
		if not p.is_empty():rows.append(p)
	rows.sort_custom(func(a:Dictionary,b:Dictionary):return a.rating>b.rating if a.rating!=b.rating else a.name.to_lower()<b.name.to_lower())
	rows.resize(mini(rows.size(),clampi(limit,0,100)))
	for i in range(rows.size()):rows[i]["position"]=i+1
	return rows
func personal_standing(size:int,id:String)->Dictionary:
	var p:=profile(size,id)
	if p.is_empty():return {}
	var group:Dictionary=modes[str(size)]
	var rating:=int(p.rating);var position:=0
	if group.has(id):
		position=1
		for other in group:
			var rival:=profile(size,str(other))
			if int(rival.rating)>rating or (int(rival.rating)==rating and str(rival.name).to_lower()<str(p.name).to_lower()):position+=1
	var lower:=INITIAL_RATING;var upper:=1150
	for threshold in [1150,1300,1500,1700,1900]:
		if rating>=threshold:lower=threshold
		else:upper=threshold;break
	if rating>=1900:upper=1900
	return {"team_size":size,"position":position,"population":group.size(),"rating":rating,"tier":p.tier,"lower":lower,"next_threshold":upper,"next_tier":identity.tier(upper),"remaining":maxi(0,upper-rating)}
func personal_history(size:int,id:String)->Dictionary:
	var response:Dictionary={"team_size":size,"rows":[],"legacy_count":0}
	if not healthy or not valid_mode(size) or not identity.players.has(id):return response
	var rows:Array[Dictionary]=[]
	for entry in matches.values():
		if not entry is Dictionary or int(entry.get("team_size",0))!=size:continue
		var accounts=entry.get("accounts",[])
		if not accounts is Array or accounts.size()!=size*2 or id not in accounts:continue
		var ordinal=entry.get("ordinal")
		var ratings=entry.get("ratings_after",[])
		if not (ordinal is int or ordinal is float) or not is_finite(float(ordinal)) or float(ordinal)!=floorf(float(ordinal)) or int(ordinal)<1 or int(ordinal)>MAX_MATCHES or not ratings is Array or ratings.size()!=size*2:
			response.legacy_count+=1;continue
		var result=entry.get("result")
		if not result is Dictionary or int(result.get("winner",-2)) not in [-1,0,1]:continue
		var scores=result.get("team_scores",[])
		if not scores is Array or scores.size()!=2 or not scores[0] is Array or not scores[1] is Array or scores[0].size()!=3 or scores[1].size()!=3:continue
		var seat:int=accounts.find(id);var own:=0 if seat<size else 1
		var outcome:="draw" if int(result.winner)==-1 else ("win" if int(result.winner)==own else "loss")
		var arena:=identity.recorded_arena(result)
		rows.append({"ordinal":int(ordinal),"outcome":outcome,"arena":arena,"delta":int(entry.get("delta",0))*(1 if own==0 else -1),"rating_after":int(ratings[seat]),"own_score":[int(scores[own][0]),int(scores[own][1]),int(scores[own][2])],"rival_score":[int(scores[1-own][0]),int(scores[1-own][1]),int(scores[1-own][2])]})
	rows.sort_custom(func(a:Dictionary,b:Dictionary):return a.ordinal>b.ordinal)
	rows.resize(mini(12,rows.size()))
	for row in rows:row.erase("ordinal")
	response.rows=rows
	return response
func persist(next_modes:Dictionary,next_matches:Dictionary)->bool:
	if not healthy:return false
	var payload:=JSON.stringify({"schema":1,"season":SiegeRankedDuel.SEASON,"modes":next_modes,"matches":next_matches})
	if payload.to_utf8_buffer().size()>MAX_FILE_BYTES:return false
	var tmp:=path+".tmp";var f:=FileAccess.open(tmp,FileAccess.WRITE)
	if f==null:return false
	f.store_string(payload);f.flush();var err:=f.get_error();f.close()
	if err!=OK:return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path))!=OK:return false
	modes=next_modes;matches=next_matches
	return true
func record_match(match_id:String,accounts:Array,game:RefCounted)->Dictionary:
	# Never callable from a score packet. Only the trusted team match service
	# supplies the original simulation and authenticated seat mapping.
	if not healthy or match_id.length()!=32 or matches.has(match_id) or matches.size()>=MAX_MATCHES or game==null or game.get_script()!=TeamMatch or not game.finished:return {}
	var size:int=game.team_size
	if not valid_mode(size) or accounts.size()!=size*2 or game.winner not in [-1,0,1]:return {}
	var seen:Dictionary={}
	for id in accounts:
		if not id is String or not identity.players.has(id) or seen.has(id):return {}
		seen[id]=true
	var next:=modes.duplicate(true);var entries:Dictionary=next[str(size)]
	var totals:Array[float]=[0.0,0.0]
	var min_rating:Array[int]=[1000000,1000000]
	for seat in range(accounts.size()):
		var id:String=accounts[seat]
		if not entries.has(id):entries[id]=default_stats()
		var team:int=0 if seat<size else 1
		totals[team]+=float(entries[id].rating);min_rating[team]=mini(min_rating[team],int(entries[id].rating))
	var expected:=1.0/(1.0+pow(10.0,(totals[1]-totals[0])/float(size)/400.0))
	var actual:=0.5 if game.winner==-1 else (1.0 if game.winner==0 else 0.0)
	# Same per-member delta on each team; equal sizes ensure zero-sum.
	var delta:=clampi(roundi(float(K)*(actual-expected)),-min_rating[0],min_rating[1])
	var per_seat:Array[int]=[]
	for seat in range(accounts.size()):
		var team:int=0 if seat<size else 1
		var row:Dictionary=entries[accounts[seat]]
		var change:=delta if team==0 else -delta
		row.rating=int(row.rating)+change
		if game.winner==-1:row.draws=int(row.draws)+1
		elif game.winner==team:row.wins=int(row.wins)+1
		else:row.losses=int(row.losses)+1
		per_seat.append(change)
	var next_matches:=matches.duplicate(true)
	var ratings_after:Array[int]=[]
	for account in accounts:ratings_after.append(int(entries[account].rating))
	next_matches[match_id]={"team_size":size,"accounts":accounts.duplicate(),"result":game.result.duplicate(true),"delta":delta,"ordinal":matches.size()+1,"ratings_after":ratings_after}
	if not persist(next,next_matches):return {}
	return {"team_size":size,"winner":game.winner,"deltas":per_seat}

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
# Separate derived mode/account lookup; no identity leaks or schema change.
var history_index:Dictionary={"2":{},"4":{}}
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
			if not id is String or id.length()!=32 or not identity.players.has(id) or not group[id] is Dictionary or not identity.valid_stats(group[id]):healthy=false;return
	var ordinals:Dictionary={}
	for match_id in raw.matches:
		var entry=raw.matches[match_id]
		if not valid_saved_match(match_id,entry,raw.modes):healthy=false;return
		if entry.has("ordinal"):
			var ordinal:=int(entry.ordinal)
			if ordinal>raw.matches.size() or ordinals.has(ordinal):healthy=false;return
			ordinals[ordinal]=true
	modes=raw.modes;matches=raw.matches
	rebuild_history_index()

func rebuild_history_index()->void:
	var next:Dictionary={"2":{},"4":{}}
	for key in matches:
		var entry=matches[key]
		if not entry is Dictionary or not bounded_int(entry.get("team_size"),2,4) or int(entry.team_size) not in TEAM_SIZES:continue
		var size:=int(entry.team_size)
		var members=entry.get("accounts")
		if not members is Array or members.size()!=size*2:continue
		var group:Dictionary=next[str(size)]
		var seen:Dictionary={}
		for id in members:
			if not id is String or not identity.players.has(id) or seen.has(id):continue
			seen[id]=true
			if not group.has(id):group[id]=[]
			group[id].append(key)
	history_index=next

func bounded_int(value:Variant,minimum:int,maximum:int)->bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and value>=minimum and value<=maximum
func valid_saved_match(match_id:Variant,entry:Variant,groups:Dictionary)->bool:
	if not match_id is String or match_id.length()!=32 or not entry is Dictionary:return false
	for i in range(32):
		if match_id[i] not in "0123456789abcdef":return false
	if not bounded_int(entry.get("team_size"),2,4) or int(entry.team_size) not in TEAM_SIZES:return false
	var size:=int(entry.team_size)
	var accounts=entry.get("accounts")
	if not accounts is Array or accounts.size()!=size*2:return false
	var seen:Dictionary={}
	for id in accounts:
		if not id is String or not identity.players.has(id) or not groups[str(size)].has(id) or seen.has(id):return false
		seen[id]=true
	if not bounded_int(entry.get("delta"),-K,K):return false
	# V1107–V1118 had no ordinal or ratings_after. Preserve those real
	# legacy records and ranking totals without inventing their order.
	if entry.has("ordinal") and not bounded_int(entry.ordinal,1,MAX_MATCHES):return false
	if entry.has("ratings_after"):
		if not entry.ratings_after is Array or entry.ratings_after.size()!=size*2:return false
		for rating in entry.ratings_after:
			if not bounded_int(rating,0,1000000):return false
	var r=entry.get("result")
	if not r is Dictionary or r.get("team_protocol")!=TeamMatch.TEAM_PROTOCOL or r.get("season")!=SiegeRankedDuel.SEASON or not bounded_int(r.get("team_size"),size,size) or not bounded_int(r.get("winner"),-1,1):return false
	if r.get("ruleset") not in [SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET]:return false
	if not bounded_int(r.get("tick"),1,SiegeRankedDuel.MAX_TICKS):return false
	var scores=r.get("team_scores")
	if not scores is Array or scores.size()!=2:return false
	for score in scores:
		if not score is Array or score.size()!=3 or not bounded_int(score[0],0,3*size) or not bounded_int(score[1],0,10*size) or not bounded_int(score[2],0,1000000):return false
	var times=r.get("team_combat_ticks")
	if not times is Array or times.size()!=2:return false
	for t in times:
		if not bounded_int(t,0,SiegeRankedDuel.MAX_TICKS*size):return false
	var abandoned=r.get("forfeited_seats")
	if not abandoned is Array or abandoned.size()>size*2:return false
	var abandoned_seen:Dictionary={}
	for seat in abandoned:
		if not bounded_int(seat,0,size*2-1) or abandoned_seen.has(int(seat)):return false
		abandoned_seen[int(seat)]=true
	var winner:=int(r.winner)
	if winner==0 and int(entry.delta)<0 or winner==1 and int(entry.delta)>0:return false
	for i in range(3):
		if int(scores[0][i])!=int(scores[1][i]):
			return r.get("reason")=="score" and winner==(0 if int(scores[0][i])>int(scores[1][i]) else 1)
	if r.get("reason")=="draw":return winner==-1
	return r.get("reason")=="combat_time" and abandoned.is_empty() and int(scores[0][0])==3*size and int(times[0])!=int(times[1]) and winner==(0 if int(times[0])<int(times[1]) else 1)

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
	var totals:Dictionary={}
	for id_key in history_index[str(size)].get(id,[]):
		var entry=matches.get(id_key)
		if not valid_saved_match(id_key,entry,modes) or int(entry.team_size)!=size:continue
		var accounts=entry.get("accounts",[])
		if not accounts is Array or accounts.size()!=size*2 or id not in accounts:continue
		var result=entry.get("result")
		if not result is Dictionary or int(result.get("winner",-2)) not in [-1,0,1]:continue
		var scores=result.get("team_scores",[])
		if not scores is Array or scores.size()!=2 or not scores[0] is Array or not scores[1] is Array or scores[0].size()!=3 or scores[1].size()!=3:continue
		var seat:int=accounts.find(id);var own:=0 if seat<size else 1
		var outcome:="draw" if int(result.winner)==-1 else ("win" if int(result.winner)==own else "loss")
		var arena:=identity.recorded_arena(result)
		var delta:=int(entry.get("delta",0))*(1 if own==0 else -1)
		# Legacy matches still have a true outcome/map. Only their chronology
		# is unavailable; retain their lifetime totals, never invent streaks.
		if not arena.is_empty():
			if not totals.has(arena):totals[arena]={"arena":arena,"wins":0,"losses":0,"draws":0,"rp":0}
			var stats:Dictionary=totals[arena]
			stats.rp+=delta
			match outcome:
				"win":stats.wins+=1
				"loss":stats.losses+=1
				"draw":stats.draws+=1
		var ordinal=entry.get("ordinal")
		var ratings=entry.get("ratings_after",[])
		if not (ordinal is int or ordinal is float) or not is_finite(float(ordinal)) or float(ordinal)!=floorf(float(ordinal)) or int(ordinal)<1 or int(ordinal)>MAX_MATCHES or not ratings is Array or ratings.size()!=size*2:
			response.legacy_count+=1;continue
		rows.append({"ordinal":int(ordinal),"outcome":outcome,"arena":arena,"delta":delta,"rating_after":int(ratings[seat]),"own_score":[int(scores[own][0]),int(scores[own][1]),int(scores[own][2])],"rival_score":[int(scores[1-own][0]),int(scores[1-own][1]),int(scores[1-own][2])]})
	rows.sort_custom(func(a:Dictionary,b:Dictionary):return a.ordinal>b.ordinal)
	var current:=0;var best:=0;var run:=0;var leading:=true
	for row in rows:
		if row.outcome=="win":
			run+=1;best=maxi(best,run)
			if leading:current+=1
		else:run=0;leading=false
	if not rows.is_empty():response["win_streak"]={"current":current,"best":best,"dated_matches":rows.size(),"legacy_count":response.legacy_count}
	var records:Array[Dictionary]=[]
	for arena in ["Sakura Crossroads","Moonbridge","Thunderforge","Clockwork Gauntlet"]:
		if totals.has(arena):records.append(totals[arena])
	if not records.is_empty():response["arena_records"]={"rows":records}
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
	rebuild_history_index()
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

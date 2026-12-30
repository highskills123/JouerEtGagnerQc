class_name SiegeRankedLadder
extends RefCounted
## Private dev-server store; never shipped as a client-accessible score API.
## Writes are atomic and idempotent; client identities are authenticated with
## server-issued random bearer tokens, stored only as hashes on the server.
const SEASON:String=SiegeRankedDuel.SEASON
const INITIAL_RATING:int=1000
const K:int=32
const MAX_FILE_BYTES:int=8*1024*1024
const MAX_PLAYERS:int=5000
const MAX_MATCHES:int=50000
const HISTORY_LIMIT:int=12
var path:String
var players:Dictionary={}
var matches:Dictionary={}
# Derived server-only index; never serialized or sent to the client.
var history_index:Dictionary={}
var healthy:bool=true
var crypto:=Crypto.new()

func _init(store_path:String="user://pvp-dev-ladder-v2.json")->void:
	path=store_path
	if FileAccess.file_exists(path):
		var f:=FileAccess.open(path,FileAccess.READ)
		if not f or f.get_length()>MAX_FILE_BYTES:healthy=false;return
		var raw=JSON.parse_string(f.get_as_text())
		if not raw is Dictionary or raw.get("schema")!=1 or raw.get("season")!=SEASON or not raw.get("players") is Dictionary or not raw.get("matches") is Dictionary:healthy=false;return
		if raw.players.size()>MAX_PLAYERS or raw.matches.size()>MAX_MATCHES:healthy=false;return
		for id in raw.players:
			var p=raw.players[id]
			if not id is String or id.length()!=32 or not p is Dictionary or not p.get("name") is String or not p.get("token_hash") is String or p.token_hash.length()!=64 or not valid_name(p.name) or not valid_stats(p):healthy=false;return
		players=raw.players;matches=raw.matches
		rebuild_history_index()

# Keep an exact per-account list of persisted match keys. A new match or
# explicit migration swaps the whole index only after its durable write;
# a failing write leaves both prior history and its lookup untouched.
func rebuild_history_index()->void:
	var next:Dictionary={}
	for key in matches:
		var entry=matches[key]
		if not entry is Dictionary:continue
		var a=entry.get("a")
		var b=entry.get("b")
		for id in [a,b] if a!=b else [a]:
			if not id is String or not players.has(id):continue
			if not next.has(id):next[id]=[]
			next[id].append(key)
	history_index=next

func valid_stats(p:Dictionary)->bool:
	for key in ["rating","wins","losses","draws"]:
		var n=p.get(key)
		if not (n is int or n is float) or not is_finite(float(n)) or float(n)!=floor(float(n)) or n<0 or n>1000000:return false
	return true
func valid_name(name:String)->bool:
	if name.length()<3 or name.length()>20 or name.strip_edges()!=name:return false
	for i in range(name.length()):
		var c:=name.unicode_at(i)
		if not (c>=48 and c<=57 or c>=65 and c<=90 or c>=97 and c<=122 or c in [32,45,95]):return false
	return true
func persist(next_players:Dictionary,next_matches:Dictionary)->bool:
	if not healthy:return false
	var payload:=JSON.stringify({"schema":1,"season":SEASON,"players":next_players,"matches":next_matches})
	if payload.to_utf8_buffer().size()>MAX_FILE_BYTES:return false
	var tmp:=path+".tmp"
	var f:=FileAccess.open(tmp,FileAccess.WRITE)
	if not f:return false
	f.store_string(payload);f.flush()
	var err:=f.get_error();f.close()
	if err!=OK:return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path))!=OK:return false
	players=next_players;matches=next_matches
	rebuild_history_index()
	return true

func register(name:String)->Dictionary:
	if not healthy or not valid_name(name) or players.size()>=MAX_PLAYERS:return {}
	for p in players.values():
		if p.name.to_lower()==name.to_lower():return {}
	var id:=crypto.generate_random_bytes(16).hex_encode()
	var token:=crypto.generate_random_bytes(32).hex_encode()
	if id.length()!=32 or token.length()!=64 or players.has(id):return {}
	var next:=players.duplicate(true)
	next[id]={"name":name,"token_hash":token.sha256_text(),"rating":INITIAL_RATING,"wins":0,"losses":0,"draws":0}
	if not persist(next,matches.duplicate(true)):return {}
	return {"id":id,"token":token}
func authenticate(id:String,token:String)->bool:
	if not healthy or id.length()!=32 or token.length()!=64 or not players.has(id):return false
	var expected:=str(players[id].token_hash)
	var supplied:=token.sha256_text()
	var different:=0
	for i in range(64):different|=expected.unicode_at(i)^supplied.unicode_at(i)
	return different==0

func tier(rating:int)->String:
	if rating>=1900:return "MASTER"
	if rating>=1700:return "DIAMOND"
	if rating>=1500:return "PLATINUM"
	if rating>=1300:return "GOLD"
	if rating>=1150:return "SILVER"
	return "BRONZE"
func public_profile(id:String)->Dictionary:
	if not players.has(id):return {}
	var p:Dictionary=players[id]
	return {"name":p.name,"rating":int(p.rating),"tier":tier(int(p.rating)),"wins":int(p.wins),"losses":int(p.losses),"draws":int(p.draws)}
func leaderboard(limit:int=100)->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	for id in players:rows.append(public_profile(str(id)))
	rows.sort_custom(func(a:Dictionary,b:Dictionary):return a.rating>b.rating if a.rating!=b.rating else a.name.to_lower()<b.name.to_lower())
	rows.resize(mini(clampi(limit,0,100),rows.size()))
	for i in range(rows.size()):rows[i]["position"]=i+1
	return rows
func personal_standing(id:String)->Dictionary:
	if not players.has(id):return {}
	var p:Dictionary=players[id]
	var rating:=int(p.rating)
	var position:=1
	# Exactly the same ordering as the public top 100, even if this player
	# is below the displayed cutoff. No identifier or credential is returned.
	for other in players.values():
		if int(other.rating)>rating or (int(other.rating)==rating and str(other.name).to_lower()<str(p.name).to_lower()):position+=1
	var lower:=INITIAL_RATING
	var upper:=1150
	for threshold in [1150,1300,1500,1700,1900]:
		if rating>=threshold:lower=threshold
		else:upper=threshold;break
	if rating>=1900:upper=1900
	var total:=int(p.wins)+int(p.losses)+int(p.draws)
	return {"position":position,"population":players.size(),"rating":rating,"tier":tier(rating),"lower":lower,"next_threshold":upper,"next_tier":tier(upper),"remaining":maxi(0,upper-rating),"played":total,"wins":int(p.wins),"losses":int(p.losses),"draws":int(p.draws)}
# Existing schema-1 matches have no trustworthy chronology because their
# random keys are serialized in lexicographic order. Keep them for Elo and
# report their count, but never invent dates or a recent order.
func recorded_arena(result:Dictionary)->String:
	# Only map identity written by the authoritative duel is trustworthy.
	# Unknown/missing historical identifiers are not guessed from a score.
	match result.get("ruleset"):
		SiegeRankedDuel.RULESET:return "Sakura Crossroads"
		SiegeRankedDuel.MOONBRIDGE_RULESET:return "Moonbridge"
		SiegeRankedDuel.THUNDERFORGE_RULESET:return "Thunderforge"
		SiegeRankedDuel.CLOCKWORK_RULESET:return "Clockwork Gauntlet"
		_:return ""
# Derived from the player's persisted authoritative results, not the
# recent 12-row window, and not from unranked rooms. Unknown maps stay unknown.
func personal_arena_records(id:String)->Dictionary:
	var totals:Dictionary={}
	var unknown:=0
	if not players.has(id):return {"rows":[],"unknown":0}
	for key in history_index.get(id,[]):
		var entry=matches.get(key)
		if not entry is Dictionary or (entry.get("a")!=id and entry.get("b")!=id):continue
		var result=entry.get("result")
		if not result is Dictionary:continue
		var winner=result.get("winner")
		if not (winner is int or winner is float) or not is_finite(float(winner)) or float(winner)!=floorf(float(winner)) or int(winner) not in [-1,0,1]:continue
		var arena:=recorded_arena(result)
		if arena.is_empty():unknown+=1;continue
		if not totals.has(arena):totals[arena]={"arena":arena,"wins":0,"losses":0,"draws":0,"rp":0,"perfect_wins":0,"best_perfect_ticks":-1}
		var row:Dictionary=totals[arena]
		var own_a:bool=entry.a==id
		var seat:=0 if own_a else 1
		row.rp+=int(entry.get("delta",0))*(1 if own_a else -1)
		if int(winner)==-1:row.draws+=1
		elif int(winner)!=seat:row.losses+=1
		else:
			row.wins+=1
			# A combat-completed perfect defense only, never a disconnect win.
			var score=result.get("score_a" if own_a else "score_b")
			if result.get("reason") in ["score","combat_time"] and score is Array and score.size()==3 and score==[3,10,30]:
				row.perfect_wins+=1
				var duration=result.get("combat_ticks_a" if own_a else "combat_ticks_b")
				if (duration is int or duration is float) and is_finite(float(duration)) and float(duration)==floorf(float(duration)) and int(duration)>0 and int(duration)<=SiegeRankedDuel.MAX_TICKS:
					if row.best_perfect_ticks<0 or int(duration)<int(row.best_perfect_ticks):row.best_perfect_ticks=int(duration)
	var rows:Array[Dictionary]=[]
	for arena in ["Sakura Crossroads","Moonbridge","Thunderforge","Clockwork Gauntlet"]:
		if totals.has(arena):rows.append(totals[arena])
	return {"rows":rows,"unknown":unknown}

func personal_history(id:String)->Dictionary:
	if not players.has(id):return {"rows":[],"legacy_count":0}
	var rows:Array[Dictionary]=[]
	var legacy_count:=0
	for key in history_index.get(id,[]):
		var entry=matches.get(key)
		if not entry is Dictionary or (entry.get("a")!=id and entry.get("b")!=id):continue
		var ordinal=entry.get("ordinal")
		if not (ordinal is int or ordinal is float) or not is_finite(float(ordinal)) or ordinal!=floorf(float(ordinal)) or ordinal<1 or ordinal>MAX_MATCHES:
			legacy_count+=1;continue
		var own_a:bool=entry.a==id
		var other:Dictionary=public_profile(str(entry.get("b") if own_a else entry.get("a")))
		var result=entry.get("result")
		if other.is_empty() or not result is Dictionary:continue
		var own_score=result.get("score_a" if own_a else "score_b")
		var other_score=result.get("score_b" if own_a else "score_a")
		if not own_score is Array or own_score.size()!=3 or not other_score is Array or other_score.size()!=3:continue
		var winner:=int(result.get("winner",-1))
		var outcome:="draw" if winner==-1 else ("win" if winner==(0 if own_a else 1) else "loss")
		var delta:=int(entry.get("delta",0))*(1 if own_a else -1)
		rows.append({"ordinal":int(ordinal),"opponent":other.name,"outcome":outcome,"delta":delta,"rating_after":int(entry.get("rating_a" if own_a else "rating_b",0)),"own_score":[int(own_score[0]),int(own_score[1]),int(own_score[2])],"opponent_score":[int(other_score[0]),int(other_score[1]),int(other_score[2])],"reason":str(result.get("reason","score")),"arena":recorded_arena(result)})
	rows.sort_custom(func(a:Dictionary,b:Dictionary):return a.ordinal>b.ordinal)
	# Compute only across the actual dated history, before the 12-row
	# display limit. Draw/loss ends a winning streak; unknown old results
	# can never be used to award an invented streak.
	var current:=0;var best:=0;var run:=0;var leading:=true
	for row in rows:
		if row.outcome=="win":
			run+=1;best=maxi(best,run)
			if leading:current+=1
		else:run=0;leading=false
	var streak:Dictionary={"current":current,"best":best,"dated_matches":rows.size(),"legacy_count":legacy_count}
	rows.resize(mini(HISTORY_LIMIT,rows.size()))
	# Do not send global sequence values, match IDs, or either account ID.
	for row in rows:row.erase("ordinal")
	var response:Dictionary={"rows":rows,"legacy_count":legacy_count}
	if streak.dated_matches>0:response["win_streak"]=streak
	var records:=personal_arena_records(id)
	if not records.rows.is_empty():response["arena_records"]=records
	return response

func expected(a:int,b:int)->float:return 1.0/(1.0+pow(10.0,float(b-a)/400.0))
# Only the trusted matchmaking service calls this with its own duel object.
# No endpoint accepts a caller-supplied result, seat, match id, or rating.
func record_match(match_id:String,a:String,b:String,duel:SiegeRankedDuel)->Dictionary:
	if not healthy or match_id.length()!=32 or matches.has(match_id) or matches.size()>=MAX_MATCHES or a==b or not players.has(a) or not players.has(b) or duel==null or not duel.finished:return {}
	var next:=players.duplicate(true)
	var results:=matches.duplicate(true)
	var ra:=int(next[a].rating)
	var rb:=int(next[b].rating)
	var actual:=0.5 if duel.winner==-1 else (1.0 if duel.winner==0 else 0.0)
	var delta:=roundi(K*(actual-expected(ra,rb)))
	# Preserve the zero-sum result even at the lower boundary.
	delta=clampi(delta,-ra,rb)
	next[a].rating=ra+delta;next[b].rating=rb-delta
	if duel.winner==-1:
		next[a].draws=int(next[a].draws)+1;next[b].draws=int(next[b].draws)+1
	elif duel.winner==0:
		next[a].wins=int(next[a].wins)+1;next[b].losses=int(next[b].losses)+1
	else:
		next[a].losses=int(next[a].losses)+1;next[b].wins=int(next[b].wins)+1
	results[match_id]={"a":a,"b":b,"result":duel.result.duplicate(true),"delta":delta,"ordinal":matches.size()+1,"rating_a":int(next[a].rating),"rating_b":int(next[b].rating)}
	if not persist(next,results):return {}
	return {"match_id":match_id,"winner":duel.winner,"delta_a":delta,"delta_b":-delta,"previous_tier_a":tier(ra),"previous_tier_b":tier(rb),"a":public_profile(a),"b":public_profile(b)}

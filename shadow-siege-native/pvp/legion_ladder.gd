class_name SiegeLegionLadder
extends RefCounted
## Independent local server-only Legion season. Full 30 waves only,
## separate duel/camps and Random5/Free Pick. No classic RP changes.
const SEASON:String="legion-season-1"
const K:int=32
const MAX_ENTRIES:int=12000
const MAX_BYTES:int=8*1024*1024
const MODES:Array[String]=["1:random","1:free","4:random","4:free"]
var identity:SiegeRankedLadder
var path:String
var healthy:bool=true
var modes:Dictionary={}
var ledger:Array=[]
var match_ids:Dictionary={}
var history:Dictionary={}
func _init(accounts:SiegeRankedLadder,store_path:String)->void:
	identity=accounts;path=store_path;reset()
	if not identity.healthy:healthy=false;return
	if not FileAccess.file_exists(path):return
	var file:=FileAccess.open(path,FileAccess.READ)
	if file==null or file.get_length()>MAX_BYTES:healthy=false;return
	var parser:=JSON.new();var parse_error:=parser.parse(file.get_as_text());file.close()
	if parse_error!=OK:healthy=false;return
	var raw=parser.data
	if not raw is Dictionary or raw.size()!=3 or raw.get("season")!=SEASON or raw.get("schema")!=1 or not raw.get("ledger") is Array or raw.ledger.size()>MAX_ENTRIES:healthy=false;return
	for row in raw.ledger:
		if not valid_entry(row) or match_ids.has(row.id):healthy=false;reset();return
		var changes:=apply_entry(modes,row);append_history(row,changes)
		ledger.append(row);match_ids[row.id]=true
func reset()->void:
	modes.clear();history.clear();ledger.clear();match_ids.clear()
	for key in MODES:modes[key]={};history[key]={}
static func mode_key(size:int,policy:String)->String:return "%d:%s"%[size,policy]
static func integer(v:Variant,lo:int,hi:int)->bool:return SiegeVanguardWire.integer(v,lo,hi)
static func defaults()->Dictionary:return {"rating":1000,"wins":0,"losses":0,"draws":0,"streak":0,"best_streak":0}
func valid_entry(row:Variant)->bool:
	if not SiegeLegionWire.fields(row,["id","size","policy","accounts","ticks","winner","scores","times","forfeited","reason"]) or not row.id is String or row.id.length()!=32:return false
	for ch in row.id:
		if ch not in "0123456789abcdef":return false
	if not integer(row.size,1,4) or not row.policy is String or mode_key(int(row.size),row.policy) not in MODES:return false
	var n:=int(row.size)
	if not row.accounts is Array or row.accounts.size()!=2*n:return false
	var seen:Dictionary={}
	for account in row.accounts:
		if not account is String or not identity.players.has(account) or seen.has(account):return false
		seen[account]=true
	if not integer(row.ticks,1,SiegeLegionWire.MAX_TICKS) or not integer(row.winner,-1,1) or not row.scores is Array or row.scores.size()!=2 or not row.times is Array or row.times.size()!=2:return false
	for side in range(2):
		if not SiegeLegionWire.score(row.scores[side],30,n) or not integer(row.times[side],0,int(row.ticks)):return false
	if not row.forfeited is Array or row.forfeited.size()>2*n:return false
	var left:=[n,n];seen.clear()
	for seat in row.forfeited:
		if not integer(seat,0,n*2-1) or seen.has(int(seat)):return false
		seen[int(seat)]=true;left[0 if int(seat)<n else 1]-=1
	if row.reason=="team_forfeit":return (left[0]==0 or left[1]==0) and int(row.winner)==(-1 if left[0]==left[1] else (1 if left[0]==0 else 0))
	if left[0]==0 or left[1]==0 or row.reason not in ["battle_complete","combat_time","timeout"]:return false
	if row.reason=="timeout" and int(row.ticks)!=SiegeLegionWire.MAX_TICKS:return false
	# Extra purchased monsters must never confer artificial ranking points
	# by increasing the victim's KO count. Actual host rules compare clears,
	# King HP and combat time for a completed full match.
	for index in range(2):
		if int(row.scores[0][index])!=int(row.scores[1][index]):return row.reason!="combat_time" and int(row.winner)==(0 if int(row.scores[0][index])>int(row.scores[1][index]) else 1)
	if int(row.scores[0][0])==30 and int(row.times[0])!=int(row.times[1]):return row.reason=="combat_time" and int(row.winner)==(0 if int(row.times[0])<int(row.times[1]) else 1)
	return row.reason!="combat_time" and int(row.winner)==-1
func apply_entry(groups:Dictionary,row:Dictionary)->Array[int]:
	var n:=int(row.size);var group:Dictionary=groups[mode_key(n,row.policy)]
	var totals:=[0,0];var floor_rating:=[1000000,1000000];var ceiling_rating:=[0,0]
	for seat in range(n*2):
		var account:String=row.accounts[seat];var side:=0 if seat<n else 1
		if not group.has(account):group[account]=defaults()
		var rating:=int(group[account].rating)
		totals[side]+=rating;floor_rating[side]=mini(floor_rating[side],rating);ceiling_rating[side]=maxi(ceiling_rating[side],rating)
	var expected:=1.0/(1.0+pow(10.0,float(totals[1]-totals[0])/float(n)/400.0))
	var actual:=.5 if int(row.winner)==-1 else (1.0 if int(row.winner)==0 else 0.0)
	var delta:=clampi(roundi(K*(actual-expected)),-mini(floor_rating[0],1000000-ceiling_rating[1]),mini(floor_rating[1],1000000-ceiling_rating[0]))
	var changes:Array[int]=[]
	for seat in range(n*2):
		var stat:Dictionary=group[row.accounts[seat]];var side:=0 if seat<n else 1;var change:=delta if side==0 else -delta
		var outcome:="draws" if int(row.winner)==-1 else ("wins" if int(row.winner)==side else "losses")
		# A player who abandons cannot gain rank from teammates winning.
		# The explicit abandon penalty is bounded by their current rating,
		# independently of the ordinary balanced team delta.
		if row.forfeited.any(func(q):return int(q)==seat):
			change=-mini(int(stat.rating),maxi(8,absi(change)));outcome="losses"
		stat.rating+=change;stat[outcome]+=1;changes.append(change)
		if outcome=="wins":stat.streak=maxi(0,int(stat.streak))+1;stat.best_streak=maxi(int(stat.best_streak),int(stat.streak))
		elif outcome=="losses":stat.streak=mini(0,int(stat.streak))-1
		else:stat.streak=0
	return changes
func append_history(row:Dictionary,changes:Array[int])->void:
	var n:=int(row.size);var key:=mode_key(n,row.policy);var group:Dictionary=history[key]
	for seat in range(n*2):
		var account:String=row.accounts[seat];var side:=0 if seat<n else 1
		if not group.has(account):group[account]=[]
		var outcome:="abandoned" if row.forfeited.any(func(q):return int(q)==seat) else ("draw" if int(row.winner)==-1 else ("win" if int(row.winner)==side else "loss"))
		group[account].push_front({"outcome":outcome,"own_score":row.scores[side].duplicate(),"rival_score":row.scores[1-side].duplicate(),"delta":changes[seat],"rating_after":int(modes[key][account].rating),"reason":row.reason})
		if group[account].size()>6:group[account].resize(6)
func profile(size:int,policy:String,account:String)->Dictionary:
	var key:=mode_key(size,policy)
	if not healthy or not identity.healthy or key not in MODES or not identity.players.has(account):return {}
	var stats:Dictionary=modes[key].get(account,defaults()).duplicate()
	stats["name"]=str(identity.public_profile(account).name);stats["mode"]=key
	stats["tier"]=identity.tier(int(stats.rating))
	return stats
func leaderboard(size:int,policy:String,limit:int=30)->Array:
	var key:=mode_key(size,policy);var rows:Array=[]
	if not healthy or not identity.healthy or key not in MODES:return rows
	for account in modes[key]:rows.append(profile(size,policy,account))
	rows.sort_custom(func(a,b):return int(a.rating)>int(b.rating) if int(a.rating)!=int(b.rating) else str(a.name).to_lower()<str(b.name).to_lower())
	rows.resize(mini(rows.size(),clampi(limit,1,100)))
	for i in range(rows.size()):rows[i]["position"]=i+1
	return rows
func personal_history(size:int,policy:String,account:String)->Array:
	var key:=mode_key(size,policy)
	if not healthy or not identity.healthy or key not in MODES:return []
	return history[key].get(account,[]).duplicate(true)
func record_match(match_id:String,accounts:Array,game:SiegeLegionMatch)->Array[int]:
	# Server uses the exact genuine, explicitly authorized model. Nothing
	# supplied by the network's client can opt in or submit a result.
	if not healthy or not identity.healthy or ledger.size()>=MAX_ENTRIES or match_ids.has(match_id) or game==null or not game.finished or not game.ranked_eligible or game.round_count!=30 or game.get_script()!=preload("res://pvp/legion_match.gd"):return []
	var row:Dictionary={"id":match_id,"size":game.team_size,"policy":game.draft_policy,"accounts":accounts.duplicate(),"ticks":game.tick,"winner":game.winner,"scores":[game.score(game.boards[0]),game.score(game.boards[1])],"times":game.combat_ticks.duplicate(),"forfeited":game.forfeited.keys(),"reason":game.result.get("reason")}
	if not valid_entry(row):return []
	var next:=modes.duplicate(true);var changes:=apply_entry(next,row);var next_ledger:=ledger.duplicate();next_ledger.append(row)
	var payload:=JSON.stringify({"schema":1,"season":SEASON,"ledger":next_ledger})
	if payload.to_utf8_buffer().size()>MAX_BYTES:return []
	var temp:=path+".tmp";var file:=FileAccess.open(temp,FileAccess.WRITE)
	if file==null:return []
	file.store_string(payload);file.flush();var error:=file.get_error();file.close()
	if error!=OK or DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))!=OK:return []
	modes=next;ledger=next_ledger;match_ids[match_id]=true;append_history(row,changes)
	return changes

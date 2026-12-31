class_name SiegeCustomRecords
extends RefCounted
## Personal offline custom-game achievements only; separate from the
## campaign, old training/Survival records, ranked accounts and payments.
const BACKUP_KIND:String="shadow-siege-custom-practice-v1"
const MAX_BYTES:int=65536
const KEYS:Array[String]=["shared:2","shared:4","wars:2","wars:4","maze","hero:story:akira","hero:story:yuki","hero:story:ren","hero:story:sora","hero:story:aiko","hero:story:mira","hero:story:hana","hero:heroic:akira","hero:heroic:yuki","hero:heroic:ren","hero:heroic:sora","hero:heroic:aiko","hero:heroic:mira","hero:heroic:hana","coop:2:story","coop:2:heroic","coop:4:story","coop:4:heroic","draft:story","draft:heroic","abyss:story","abyss:heroic","crown:story","crown:heroic","covenant:story","covenant:heroic","draft:daily:story","draft:daily:heroic","shared:grand:4","maze:heroic","shared:marathon:4","wars:economy:2","wars:economy:4","wars:economy:grand:4","fusion:story","fusion:heroic","fusion:spire:story","fusion:spire:heroic","maze:catacombs:story","maze:catacombs:heroic","crossroads:story","crossroads:heroic","vanguard:1","vanguard:2","vanguard:4","vanguard:1:emerald-stair","vanguard:1:veteran","vanguard:2:veteran","vanguard:4:veteran","vanguard:1:emerald-stair:veteran","vanguard:1:obsidian-foundry","vanguard:1:obsidian-foundry:veteran","legion:random:30","legion:free:30","legion:random:6","legion:free:6","legion:duel:random:30","legion:duel:free:30","legion:duel:random:6","legion:duel:free:6"]
const FIELDS:Array[String]=["plays","wins","draws","best_waves","best_lives","best_kills","best_route","best_level","fastest_full_win_ticks","last"]
var file_path:String
var records:Dictionary={}
var warning:String=""
func _init(path:String="user://custom-games-records-v1.json")->void:
	file_path=path
	if not FileAccess.file_exists(path):return
	var f:=FileAccess.open(path,FileAccess.READ)
	if f==null or f.get_length()>MAX_BYTES:
		warning="Custom-game record unreadable; preserved.";return
	var parser:=JSON.new();var err:=parser.parse(f.get_as_text());f.close()
	var data=parser.data
	if err!=OK or not valid(data):warning="Custom-game record unreadable; preserved.";return
	records=normalize(data.records)
static func fields_for(id:String)->Array[String]:
	var fields:=FIELDS.duplicate()
	if id.begins_with("covenant:"):fields.append("best_links")
	if id.begins_with("draft:daily:"):fields.append("daily_seed")
	if id.begins_with("fusion:"):fields.append("best_fusions")
	if id.begins_with("crossroads:"):fields.append("best_switches")
	return fields
static func empty_row(id:String="")->Dictionary:
	var row:Dictionary={"plays":0,"wins":0,"draws":0,"best_waves":0,"best_lives":0,"best_kills":0,"best_route":0,"best_level":0,"fastest_full_win_ticks":0,"last":""}
	if id.begins_with("covenant:"):row["best_links"]=0
	if id.begins_with("draft:daily:"):row["daily_seed"]=0
	if id.begins_with("fusion:"):row["best_fusions"]=0
	if id.begins_with("crossroads:"):row["best_switches"]=0
	return row
static func exact(v:Variant,lo:int,hi:int)->bool:return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and v>=lo and v<=hi
static func valid_daily_seed(seed:Variant)->bool:
	if not exact(seed,20000101,99991231):return false
	var n:=int(seed)
	@warning_ignore("integer_division")
	var year:=n/10000
	@warning_ignore("integer_division")
	var month:=(n/100)%100
	var day:=n%100
	if month<1 or month>12 or day<1:return false
	var months:Array[int]=[31,29 if (year%4==0 and (year%100!=0 or year%400==0)) else 28,31,30,31,30,31,31,30,31,30,31]
	return day<=months[month-1]
static func utc_daily_seed()->int:
	var date:=Time.get_date_dict_from_system(true)
	return int(date.year)*10000+int(date.month)*100+int(date.day)
static func max_waves(id:String)->int:
	if id.begins_with("covenant:"):return 10
	if id.begins_with("crossroads:"):return 8
	if id.begins_with("legion:"):return int(id.get_slice(":",id.count(":")))
	if id.begins_with("vanguard:"):return SiegeVanguardBoard.WAVES
	if id=="wars:economy:grand:4":return SiegeGrandEconomyBoard.GRAND_ECONOMY_WAVES
	if id.begins_with("wars:economy:"):return SiegeWarEconomyBoard.ECONOMY_WAVES
	if id in ["maze:heroic","maze:catacombs:story","maze:catacombs:heroic","shared:marathon:4"]:return 8
	if id.begins_with("crown:"):return 6
	if id.begins_with("abyss:"):return 1000000 # storage bound, not a gameplay limit
	if id.begins_with("shared:") or id.begins_with("wars:"):return 3
	return 8 if id.begins_with("draft:") or id.begins_with("fusion:") else 5
static func max_lives(id:String)->int:
	if id.begins_with("shared:") or id.begins_with("wars:"):return 20 if id.ends_with(":2") else 40
	if id in ["maze","maze:catacombs:story"]:return 15
	if id in ["maze:heroic","maze:catacombs:heroic"]:return 12
	if id.begins_with("covenant:"):return 8 if id.ends_with(":heroic") else 12
	if id.begins_with("crossroads:"):return 12 if id.ends_with(":heroic") else 16
	if id.begins_with("legion:duel:"):return SiegeLegionBoard.SOLO_KING_START_HP+40*SiegeLegionBoard.KING_UPGRADE_CAP
	if id.begins_with("legion:"):return SiegeLegionBoard.KING_START_HP+80*SiegeLegionBoard.KING_UPGRADE_CAP
	if id.begins_with("vanguard:"):return 10*int(id.split(":")[1])
	if id.begins_with("crown:"):return 5 if id.ends_with(":heroic") else 8
	if id.begins_with("abyss:"):return 12 if id.ends_with(":heroic") else 18
	if id.begins_with("draft:") or id.begins_with("fusion:"):return 10 if id.ends_with(":heroic") else 15
	if id.begins_with("coop:"):
		if id.begins_with("coop:2:"):return 12 if id.ends_with(":heroic") else 16
		return 16 if id.ends_with(":heroic") else 24
	return 8 if id.begins_with("hero:heroic:") else 12
static func valid(data:Variant)->bool:
	if not data is Dictionary or data.size()!=2 or data.get("schema")!=1 or not data.get("records") is Dictionary or data.records.size()>KEYS.size():return false
	for id in data.records:
		if id not in KEYS:return false
		var row=data.records[id]
		var fields:=fields_for(str(id))
		if not row is Dictionary or row.size()!=fields.size() or not fields.all(func(k):return row.has(k)):return false
		if str(id).begins_with("covenant:") and not exact(row.best_links,0,1000000):return false
		if str(id).begins_with("fusion:") and not exact(row.best_fusions,0,1000000):return false
		if str(id).begins_with("crossroads:") and not exact(row.best_switches,0,3 if str(id).ends_with(":heroic") else 4):return false
		for k in ["plays","wins","draws","best_kills","fastest_full_win_ticks"]:
			if not exact(row[k],0,1000000):return false
		if str(id).begins_with("draft:daily:") and ((int(row.plays)>0 and not valid_daily_seed(row.daily_seed)) or (int(row.plays)==0 and row.daily_seed!=0)):return false
		if int(row.wins)+int(row.draws)>int(row.plays) or not exact(row.best_waves,0,max_waves(id)) or not exact(row.best_lives,0,max_lives(id)) or not exact(row.best_route,0,1024) or not exact(row.best_level,0,1000):return false
		if str(id).begins_with("crossroads:"):
			if int(row.draws)!=0 or (int(row.wins)>0 and (int(row.best_waves)!=8 or int(row.best_lives)<=0)):return false
			if int(row.best_switches)>mini(3 if str(id).ends_with(":heroic") else 4,1+floori(float(row.best_waves)/(3.0 if str(id).ends_with(":heroic") else 2.0))):return false
		var endless:=str(id).begins_with("abyss:")
		var states:Array=["","active","retired","loss"] if endless else ["","win","draw","loss"]
		if row.last not in states or (int(row.plays)==0)!=(row.last==""):return false
		if endless and (int(row.wins)!=0 or int(row.draws)!=0 or int(row.fastest_full_win_ticks)!=0):return false
		if int(row.fastest_full_win_ticks)>0 and (int(row.wins)==0 or int(row.best_waves)<max_waves(id)):return false
		if id not in ["maze","maze:heroic","maze:catacombs:story","maze:catacombs:heroic"] and int(row.best_route)!=0:return false
		if not (id.begins_with("hero:") or id.begins_with("coop:")) and int(row.best_level)!=0:return false
	return true
static func normalize(source:Dictionary)->Dictionary:
	var result:Dictionary={}
	for id in source:
		var row:Dictionary=source[id];var clean:Dictionary={}
		for key in fields_for(str(id)):clean[key]=str(row[key]) if key=="last" else int(row[key])
		result[id]=clean
	return result
func get_record(id:String)->Dictionary:return records.get(id,empty_row(id)).duplicate(true)
func write_records(next:Dictionary)->bool:
	var payload:Dictionary={"schema":1,"records":next}
	if not warning.is_empty() or not valid(payload):return false
	var f:=FileAccess.open(file_path+".tmp",FileAccess.WRITE)
	if f==null:return false
	f.store_string(JSON.stringify(payload));f.close()
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(file_path+".tmp"),ProjectSettings.globalize_path(file_path))!=OK:return false
	records=normalize(next);return true
func update(id:String,outcome:String,waves:int,lives:int,kills:int,route:int,level:int,active_ticks:int,links:int=0,daily_seed:int=0,fusions:int=0,switches:int=0)->bool:
	if id not in KEYS or id.begins_with("abyss:") or outcome not in ["win","draw","loss"] or not warning.is_empty():return false
	if id.begins_with("crossroads:") and (outcome=="draw" or switches<0 or switches>(3 if id.ends_with(":heroic") else 4) or (outcome=="win" and (waves!=8 or lives<=0))):return false
	var row:=get_record(id)
	if id.begins_with("draft:daily:"):
		if not valid_daily_seed(daily_seed) or int(row.daily_seed)>daily_seed:return false
		if int(row.daily_seed)!=daily_seed:row=empty_row(id);row.daily_seed=daily_seed
	if int(row.plays)>=1000000:return false
	row.plays+=1;row.last=outcome
	if outcome=="win":row.wins+=1
	elif outcome=="draw":row.draws+=1
	# One coherent best result for waves/shrine/KOs, not independently
	# combined values from several incompatible games.
	var better:=waves>int(row.best_waves) or (waves==int(row.best_waves) and (lives>int(row.best_lives) or (lives==int(row.best_lives) and kills>int(row.best_kills))))
	if better:row.best_waves=waves;row.best_lives=lives;row.best_kills=kills
	row.best_route=maxi(int(row.best_route),route);row.best_level=maxi(int(row.best_level),level)
	if id.begins_with("covenant:"):row.best_links=maxi(int(row.best_links),links)
	if id.begins_with("fusion:"):row.best_fusions=maxi(int(row.best_fusions),fusions)
	if id.begins_with("crossroads:"):row.best_switches=maxi(int(row.best_switches),switches)
	if outcome=="win" and waves==max_waves(id) and active_ticks>0:
		var fastest:=int(row.fastest_full_win_ticks);row.fastest_full_win_ticks=active_ticks if fastest==0 else mini(fastest,active_ticks)
	var next:=records.duplicate(true);next[id]=row
	return write_records(next)
func record_team(game:SiegeSharedMatch)->bool:
	# Called exclusively by the offline practice controller at true end.
	if game==null or game is SiegeVanguardMatch or game.custom_recorded or not game.finished or game.winner not in [-1,0,1]:return false
	var id:="wars:economy:grand:4" if game is SiegeGrandEconomyMatch else (("wars:economy:"+str(game.team_size)) if game is SiegeWarEconomyMatch else ("shared:marathon:4" if game.grand_marathon else ("shared:grand:4" if game.grand_shared else (("wars:" if game is SiegeTowerWarsMatch else "shared:")+str(game.team_size)))))
	var score:Array=game.score(game.boards[0])
	var outcome:="win" if game.winner==0 else ("draw" if game.winner==-1 else "loss")
	if not update(id,outcome,int(score[0]),int(score[1]),int(score[2]),0,0,int(game.combat_ticks[0])):return false
	game.custom_recorded=true;return true
func record_vanguard(practice:SiegeVanguardPractice)->bool:
	if practice==null or practice.game==null:return false
	var game:=practice.game
	if game.custom_recorded or not game.finished or game.winner not in [-1,0,1] or game.result.get("reason") not in ["battle_complete","combat_time"]:return false
	var id:="vanguard:%d"%game.team_size;
	if SiegeVanguardBoard.portrait_variant(game.arena_variant):id+=":"+game.arena_variant
	if practice.difficulty=="veteran":id+=":veteran"
	var score:Array=game.score(game.boards[0])
	var outcome:="win" if game.winner==0 else ("draw" if game.winner==-1 else "loss")
	if not update(id,outcome,int(score[0]),int(score[1]),int(score[2]),0,0,int(game.combat_ticks[0])):return false
	game.custom_recorded=true;return true
func record_legion(game:SiegeLegionMatch)->bool:
	if game==null or game.custom_recorded or not game.finished or game.winner not in [-1,0,1] or game.result.get("reason") not in ["battle_complete","combat_time"]:return false
	var id:=("legion:duel:%s:%d" if game.team_size==1 else "legion:%s:%d")%[game.draft_policy,game.round_count]
	var score:Array=game.score(game.boards[0])
	var outcome:="win" if game.winner==0 else ("draw" if game.winner==-1 else "loss")
	if not update(id,outcome,int(score[0]),int(score[1]),int(score[2]),0,0,int(game.combat_ticks[0])):return false
	game.custom_recorded=true;return true
func record_solo(b:SiegeBattle)->bool:
	if b==null or b.phase not in ["won","lost"] or not (b is SiegeMazeBattle or b is SiegeHeroDefenseBattle) or b is SiegeCoopHeroDefenseBattle or b.custom_recorded:return false
	var id:String=(b as SiegeMazeBattle).record_key() if b is SiegeMazeBattle else "hero:"+("heroic" if b.heroic else "story")+":"+b.hero_id
	var waves:=b.wave if b.phase=="won" else maxi(0,b.wave-1)
	var route:=int(b.longest_route) if b is SiegeMazeBattle else 0
	var level:=int(b.hero_level) if b is SiegeHeroDefenseBattle else 0
	if not update(id,"win" if b.phase=="won" else "loss",waves,b.lives,b.kills,route,level,roundi(b.elapsed*30.0)):return false
	b.custom_recorded=true;return true
func record_coop(practice:SiegeCoopHeroPractice)->bool:
	# Only the real offline AI rehearsal, never a private network result.
	if practice==null or practice.match_game==null or not practice.match_game.finished or practice.match_game.result.get("reason")!="battle_complete":return false
	var b:=practice.match_game.game
	if b.custom_recorded or b.phase not in ["won","lost"]:return false
	var key:="coop:%d:%s"%[practice.size,"heroic" if practice.heroic else "story"]
	var r:=practice.match_game.result
	if not update(key,"win" if r.won else "loss",int(r.waves),b.lives,b.kills,0,b.hero_level,roundi(b.elapsed*30.0)):return false
	b.custom_recorded=true;return true
func record_draft(b:SiegeRuneDraftBattle)->bool:
	if b==null or b is SiegeRuneFusionBattle or b.custom_recorded or b.phase not in ["won","lost"]:return false
	var key:="draft:heroic" if b.heroic else "draft:story"
	var cleared:=b.wave if b.phase=="won" else maxi(0,b.wave-1)
	if not update(key,"win" if b.phase=="won" else "loss",cleared,b.lives,b.kills,0,0,roundi(b.elapsed*30.0)):return false
	b.custom_recorded=true;return true
func record_fusion(b:SiegeRuneFusionBattle)->bool:
	if b==null or b.custom_recorded or b.phase not in ["won","lost"]:return false
	if b.phase=="won" and (b.wave!=8 or b.drafted.size()!=8):return false
	var key:=b.record_key()
	var cleared:=b.wave if b.phase=="won" else maxi(0,b.wave-1)
	if not update(key,"win" if b.phase=="won" else "loss",cleared,b.lives,b.kills,0,0,roundi(b.elapsed*30.0),0,0,b.fused_count):return false
	b.custom_recorded=true;return true
func record_draft_daily(b:SiegeRuneDraftBattle,day:int)->bool:
	# A genuine completed offline run on its explicit UTC day seed; no
	# online ladder, purchase, credits, or claim of tamper-proof rewards.
	if b==null or b is SiegeRuneFusionBattle or b.daily_recorded or b.phase not in ["won","lost"] or b.seed_value!=day or not valid_daily_seed(day):return false
	var key:="draft:daily:heroic" if b.heroic else "draft:daily:story"
	var cleared:=b.wave if b.phase=="won" else maxi(0,b.wave-1)
	if not update(key,"win" if b.phase=="won" else "loss",cleared,b.lives,b.kills,0,0,roundi(b.elapsed*30.0),0,day):return false
	b.daily_recorded=true;return true
func record_crossroads(b:SiegeCrossroadsBattle)->bool:
	if b==null or b.custom_recorded or b.phase not in ["won","lost"] or b.launched_routes.size()!=b.wave:return false
	if b.phase=="won" and (b.wave!=8 or b.lives<=0):return false
	var key:=b.record_key();var cleared:=b.wave if b.phase=="won" else maxi(0,b.wave-1)
	if not update(key,"win" if b.phase=="won" else "loss",cleared,b.lives,b.kills,0,0,roundi(b.elapsed*30.0),0,0,0,b.switches_used):return false
	b.custom_recorded=true;return true
func record_crown(b:SiegeCrownbreakerBattle)->bool:
	if b==null or b.custom_recorded or b.phase not in ["won","lost"]:return false
	if b.phase=="won" and (b.cleared!=6 or b.defeated_bosses.size()!=6):return false
	var key:="crown:heroic" if b.heroic else "crown:story"
	if not update(key,"win" if b.phase=="won" else "loss",b.cleared,b.lives,b.kills,0,0,roundi(b.elapsed*30.0)):return false
	b.custom_recorded=true;return true
func record_covenant(b:SiegeElementalCovenantBattle)->bool:
	if b==null or b.custom_recorded or b.phase not in ["won","lost"]:return false
	if b.phase=="won" and (b.wave!=10 or b.schools.size()!=2):return false
	var key:="covenant:heroic" if b.heroic else "covenant:story"
	var cleared:=b.wave if b.phase=="won" else maxi(0,b.wave-1)
	if not update(key,"win" if b.phase=="won" else "loss",cleared,b.lives,b.kills,0,0,roundi(b.elapsed*30.0),b.resonance_count):return false
	b.custom_recorded=true;return true
## Capture only real completed-wave state, never award a fictitious win.
## Persist on each clear, once per run count. A forced app close therefore
## retains the last actual success, separate from original Survival.
func record_abyssal(b:SiegeAbyssalBattle,retired:bool=false)->bool:
	if b==null or b.custom_recorded or b.wave<1 or not warning.is_empty():return false
	if not retired and b.phase not in ["build","lost"]:return false
	if not retired and b.phase=="build" and b.cleared<1:return false
	var key:="abyss:heroic" if b.heroic else "abyss:story"
	var row:=get_record(key)
	if not b.record_started:
		if int(row.plays)>=1000000:return false
		row.plays+=1
	var waves:=b.cleared;var shrine:=b.last_clear_lives;var kills:=b.last_clear_kills
	if waves>int(row.best_waves) or (waves==int(row.best_waves) and (shrine>int(row.best_lives) or (shrine==int(row.best_lives) and kills>int(row.best_kills)))):
		row.best_waves=waves;row.best_lives=shrine;row.best_kills=kills
	row.last="loss" if b.phase=="lost" else ("retired" if retired else "active")
	var next:=records.duplicate(true);next[key]=row
	if not write_records(next):return false
	b.record_started=true
	if retired or b.phase=="lost":b.custom_recorded=true
	return true
func export_backup()->String:
	if not warning.is_empty() or records.is_empty():return ""
	var payload:=JSON.stringify({"schema":1,"records":records})
	return JSON.stringify({"kind":BACKUP_KIND,"payload":payload,"sha256":payload.sha256_text()})
func import_backup(text:String,allow_replace:bool=false)->Dictionary:
	if not warning.is_empty():return {"ok":false,"reason":"local_preserved"}
	if text.is_empty() or text.to_utf8_buffer().size()>MAX_BYTES:return {"ok":false,"reason":"invalid"}
	var parser:=JSON.new()
	if parser.parse(text)!=OK:return {"ok":false,"reason":"invalid"}
	var outer=parser.data
	if not outer is Dictionary or outer.size()!=3 or outer.get("kind")!=BACKUP_KIND or not outer.get("payload") is String or outer.get("sha256")!=outer.payload.sha256_text():return {"ok":false,"reason":"invalid"}
	if parser.parse(outer.payload)!=OK:return {"ok":false,"reason":"invalid"}
	var data=parser.data
	if not valid(data) or data.records.is_empty():return {"ok":false,"reason":"invalid"}
	var incoming:=normalize(data.records)
	if incoming==records:return {"ok":true,"reason":"unchanged"}
	if not records.is_empty() and not allow_replace:return {"ok":false,"reason":"replace_confirmation"}
	return {"ok":write_records(incoming),"reason":"restored" if records==incoming else "write_failed"}

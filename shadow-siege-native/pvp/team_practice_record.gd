extends RefCounted
## Personal offline training achievements only. No account, RP, online
## result submission, campaign or payment data is read or written here.
const Practice=preload("res://pvp/ranked_team_practice.gd")
const MAX_PLAYS:int=1000000
const BACKUP_KIND:String="shadow-siege-ai-team-practice-v1"
const MAX_BACKUP_BYTES:int=32768
var file_path:String
var warning:String=""
var records:Dictionary={}
func _init(path:String="user://team-practice-v1.json")->void:
	file_path=path
	if not FileAccess.file_exists(path):return
	var parser:=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path))!=OK or not valid_payload(parser.data):
		warning="AI practice record unreadable; preserved."
		return
	records=normalize_records(parser.data.records)
static func normalize_records(source:Dictionary)->Dictionary:
	# JSON numbers decode as floating point; normalize validated integral
	# values so live, loaded and transferred records have identical types.
	var normalized:Dictionary={}
	for id in source:
		var row:Dictionary=source[id]
		normalized[id]={"plays":int(row.plays),"wins":int(row.wins),"draws":int(row.draws),"best":[int(row.best[0]),int(row.best[1]),int(row.best[2])]}
	return normalized
static func key(size:int,ruleset:String,level:String)->String:
	if size not in [2,4] or ruleset not in Practice.ARENAS or level not in Practice.BOT_LEVELS:return ""
	return "%d:%s:%s"%[size,ruleset,level]
static func empty_record()->Dictionary:
	return {"plays":0,"wins":0,"draws":0,"best":[0,0,0]}
static func exact_int(value:Variant,low:int,high:int)->bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and value>=low and value<=high
static func valid_score(value:Variant,size:int)->bool:
	return value is Array and value.size()==3 and exact_int(value[0],0,size*3) and exact_int(value[1],0,size*10) and exact_int(value[2],0,size*1000)
static func valid_row(value:Variant,size:int)->bool:
	if not value is Dictionary or value.size()!=4:return false
	return exact_int(value.get("plays"),1,MAX_PLAYS) and exact_int(value.get("wins"),0,int(value.plays)) and exact_int(value.get("draws"),0,int(value.plays)-int(value.wins)) and valid_score(value.get("best"),size)
static func valid_payload(value:Variant)->bool:
	if not value is Dictionary or value.size()!=2 or value.get("schema")!=1 or not value.get("records") is Dictionary:return false
	if value.records.size()>16:return false
	for k in value.records:
		if not k is String:return false
		var pieces:PackedStringArray=k.split(":")
		if pieces.size()!=3 or pieces[0] not in ["2","4"] or key(int(pieces[0]),pieces[1],pieces[2])!=k or not valid_row(value.records[k],int(pieces[0])):return false
	return true
static func better_score(candidate:Array,previous:Array)->bool:
	for i in range(3):
		if int(candidate[i])!=int(previous[i]):return int(candidate[i])>int(previous[i])
	return false
func get_record(size:int,ruleset:String,level:String)->Dictionary:
	return records.get(key(size,ruleset,level),empty_record()).duplicate(true)
func record_completed(practice:RefCounted)->bool:
	if not warning.is_empty() or practice==null or not practice is Practice or practice.recorded or not practice.game.finished:return false
	var result:Dictionary=practice.result()
	if not result.get("offline_practice",false) or result.get("ranked",true):return false
	var game:RefCounted=practice.game
	var id:=key(game.team_size,game.ruleset,practice.bot_level)
	var score:Array=game.team_score(0)
	if id.is_empty() or game.winner not in [-1,0,1] or not valid_score(score,game.team_size):return false
	var row:=get_record(game.team_size,game.ruleset,practice.bot_level)
	if int(row.plays)>=MAX_PLAYS:return false
	row.plays=int(row.plays)+1
	if game.winner==0:row.wins=int(row.wins)+1
	if game.winner==-1:row.draws=int(row.draws)+1
	if better_score(score,row.best):row.best=score.duplicate()
	var next:=records.duplicate(true);next[id]=row
	if not write_records(next):return false
	practice.recorded=true
	return true
func write_records(next:Dictionary)->bool:
	var payload:Dictionary={"schema":1,"records":next}
	if not warning.is_empty() or not valid_payload(payload):return false
	var f:=FileAccess.open(file_path+".tmp",FileAccess.WRITE)
	if f==null:return false
	f.store_string(JSON.stringify(payload));f.close()
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(file_path+".tmp"),ProjectSettings.globalize_path(file_path))!=OK:return false
	records=next.duplicate(true)
	return true
func export_backup()->String:
	if not warning.is_empty() or records.is_empty():return ""
	var payload:=JSON.stringify({"schema":1,"records":records})
	return JSON.stringify({"kind":BACKUP_KIND,"payload":payload,"sha256":payload.sha256_text()})
func import_backup(backup:String,allow_replace:bool=false)->Dictionary:
	if not warning.is_empty():return {"ok":false,"reason":"local_preserved"}
	if backup.is_empty() or backup.to_utf8_buffer().size()>MAX_BACKUP_BYTES:return {"ok":false,"reason":"invalid"}
	var parser:=JSON.new()
	if parser.parse(backup)!=OK:return {"ok":false,"reason":"invalid"}
	var envelope=parser.data
	if not envelope is Dictionary or envelope.size()!=3 or envelope.get("kind")!=BACKUP_KIND or not envelope.get("payload") is String:return {"ok":false,"reason":"invalid"}
	var payload:String=envelope.payload
	if envelope.get("sha256")!=payload.sha256_text():return {"ok":false,"reason":"invalid"}
	if parser.parse(payload)!=OK:return {"ok":false,"reason":"invalid"}
	var data=parser.data
	if not valid_payload(data) or data.records.is_empty():return {"ok":false,"reason":"invalid"}
	var incoming:=normalize_records(data.records)
	if incoming==records:return {"ok":true,"reason":"unchanged"}
	if not records.is_empty() and not allow_replace:return {"ok":false,"reason":"replace_confirmation","entries":incoming.size()}
	if not write_records(incoming):return {"ok":false,"reason":"write_failed"}
	return {"ok":true,"reason":"restored","entries":incoming.size()}

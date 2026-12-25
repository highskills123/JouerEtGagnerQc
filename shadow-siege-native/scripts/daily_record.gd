extends RefCounted
# Local, offline mastery only. No monetary reward, leaderboard or network.
const MAX_DAYS:int=370
var file_path:String
var days:Dictionary={}
var warning:String=""
func _init(path:String="user://daily-challenge-v1.json")->void:
	file_path=path
	if not FileAccess.file_exists(path):return
	var f:=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>65536:
		warning="Daily record unreadable; preserved.";return
	var raw=JSON.parse_string(f.get_as_text())
	if not raw is Dictionary or raw.get("schema",0)!=1 or not raw.get("days") is Dictionary or raw.days.size()>MAX_DAYS:
		warning="Daily record unreadable; preserved.";return
	var checked:Dictionary={}
	for key in raw.days:
		var row=raw.days[key]
		if not key is String or not key.is_valid_int() or int(key)<0 or int(key)>100000 or str(int(key))!=key or not row is Dictionary:
			warning="Daily record unreadable; preserved.";return
		var trial=row.get("trial",-1)
		if not (trial is int or trial is float) or int(trial)!=trial or trial<0 or trial>100 or not row.get("perfect") is bool:
			warning="Daily record unreadable; preserved.";return
		checked[key]={"trial":int(trial),"perfect":bool(row.perfect)}
	days=checked
func completed(day:int)->bool:return days.has(str(day))
func perfect(day:int)->bool:return bool(days.get(str(day),{}).get("perfect",false))
func streak(day:int)->int:
	var cursor:=day if completed(day) else day-1
	var count:=0
	while cursor>=0 and completed(cursor) and count<MAX_DAYS:
		count+=1;cursor-=1
	return count
func record_success(day:int,trial:int,lives:int,maximum:int)->bool:
	if not warning.is_empty() or day<0 or day>100000 or trial<0 or trial>100 or maximum<=0 or lives<=0 or lives>maximum:return false
	var key:=str(day);var result:=days.duplicate(true)
	if result.has(key):
		if int(result[key].trial)!=trial:return false
		if result[key].perfect or lives<maximum:return true
	result[key]={"trial":trial,"perfect":lives==maximum}
	while result.size()>MAX_DAYS:
		var oldest:=100001
		for record in result:oldest=mini(oldest,int(record))
		result.erase(str(oldest))
	var f:=FileAccess.open(file_path+".tmp",FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify({"schema":1,"days":result}));f.close()
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(file_path+".tmp"),ProjectSettings.globalize_path(file_path))!=OK:return false
	days=result
	return true

extends RefCounted
var file_path:String
var best:int=0
var warning:String=""
func _init(path:String="user://survival-v1.json")->void:
	file_path=path
	if not FileAccess.file_exists(path):return
	var parser:=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path))!=OK:
		warning="Survival record unreadable; preserved."
		return
	var data=parser.data
	if not data is Dictionary or data.get("schema",0)!=1:
		warning="Survival record unreadable; preserved."
		return
	var value=data.get("best",-1)
	if not (value is int or value is float) or value!=int(value) or value<0 or value>200:
		warning="Survival record unreadable; preserved."
		return
	best=int(value)
func record_wave(wave:int)->bool:
	if not warning.is_empty() or wave<1 or wave>200:return false
	if wave<=best:return true
	var f:=FileAccess.open(file_path+".tmp",FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify({"schema":1,"best":wave}));f.close()
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(file_path+".tmp"),ProjectSettings.globalize_path(file_path))!=OK:return false
	best=wave
	return true

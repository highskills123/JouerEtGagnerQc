class_name SiegeTraining
extends RefCounted
var file_path:String
var clears:int=0
var perfect:int=0
var warning:String=""
func _init(path:String="user://training-v1.json")->void:
	file_path=path
	if not FileAccess.file_exists(path):return
	var parser:=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path))!=OK:
		warning="Training record unreadable; preserved."
		return
	var data=parser.data
	if not data is Dictionary or data.get("schema",0)!=1:
		warning="Training record unreadable; preserved."
		return
	var c=data.get("clears",-1)
	var p=data.get("perfect",-1)
	if not (c is int or c is float) or not (p is int or p is float) or c!=int(c) or p!=int(p) or c<0 or p<0 or p>c:
		warning="Training record unreadable; preserved."
		return
	clears=int(c)
	perfect=int(p)
func record_success(lives:int,maximum:int)->bool:
	if not warning.is_empty() or lives<=0 or maximum<=0 or lives>maximum:return false
	var c:=clears+1
	var p:=perfect+int(lives==maximum)
	var f:=FileAccess.open(file_path+".tmp",FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify({"schema":1,"clears":c,"perfect":p}))
	f.close()
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(file_path+".tmp"),ProjectSettings.globalize_path(file_path))!=OK:return false
	clears=c
	perfect=p
	return true

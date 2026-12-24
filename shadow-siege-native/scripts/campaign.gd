class_name SiegeCampaign
extends RefCounted
const SCHEMA:int=1
var file_path:String
var realm_count:int
var records:Dictionary={}
var unlocked:int=1
var warning:String=""

func _init(count:int, path:String="user://campaign-v1.json")->void:
	realm_count=count
	file_path=path
	load_progress()

func load_progress()->void:
	for candidate in [file_path,file_path+".bak"]:
		if not FileAccess.file_exists(candidate):
			continue
		var parser:=JSON.new()
		if parser.parse(FileAccess.get_file_as_string(candidate))!=OK:
			continue
		var content=parser.data
		if not (content is Dictionary) or content.get("schema",0)!=SCHEMA or not (content.get("records") is Dictionary):
			continue
		var clean:Dictionary={}
		var valid:=true
		for key in content.records:
			if not str(key).is_valid_int() or int(key)<0 or int(key)>=realm_count:
				valid=false
				break
			var value=content.records[key]
			if not (value is int or value is float) or value!=int(value) or int(value)<1 or int(value)>3:
				valid=false
				break
			clean[str(key)]=int(value)
		if not valid:
			continue
		records=clean
		recalculate()
		if candidate!=file_path:
			warning="Campaign recovered from backup."
		return
	if FileAccess.file_exists(file_path) or FileAccess.file_exists(file_path+".bak"):
		warning="Campaign file unreadable. Existing save preserved."

func recalculate()->void:
	unlocked=1
	while unlocked<realm_count and records.has(str(unlocked-1)):
		unlocked+=1

func stars(realm:int)->int:
	return int(records.get(str(realm),0))

func total_stars()->int:
	var total:=0
	for value in records.values():
		total+=int(value)
	return total

func record_win(realm:int,lives:int,max_lives:int)->bool:
	if realm<0 or realm>=unlocked or lives<=0 or max_lives<=0 or lives>max_lives:
		return false
	var result:=3 if lives==max_lives else (2 if lives*2>=max_lives else 1)
	if result<=stars(realm):
		return true
	var previous:=records.duplicate()
	records[str(realm)]=result
	recalculate()
	if not save_progress():
		records=previous
		recalculate()
		return false
	return true

func save_progress()->bool:
	if warning=="Campaign file unreadable. Existing save preserved.":
		return false
	var f:=FileAccess.open(file_path+".tmp",FileAccess.WRITE)
	if not f:
		warning="Unable to save campaign."
		return false
	f.store_string(JSON.stringify({"schema":SCHEMA,"records":records}))
	f.close()
	var destination:=ProjectSettings.globalize_path(file_path)
	var backup:=ProjectSettings.globalize_path(file_path+".bak")
	var temporary:=ProjectSettings.globalize_path(file_path+".tmp")
	if FileAccess.file_exists(file_path) and warning!="Campaign recovered from backup.":
		var copied:=DirAccess.copy_absolute(destination,backup)
		if copied!=OK:
			warning="Unable to back up campaign."
			return false
	var result:=DirAccess.rename_absolute(temporary,destination)
	if result!=OK:
		warning="Unable to save campaign."
		return false
	warning=""
	return true

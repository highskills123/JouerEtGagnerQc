class_name SiegeCampaign
extends RefCounted
const SCHEMA:int=1
# Earned entirely by normal campaign stars; no premium-only units.
const GUARDIAN_TIERS={
	"blade":0,"frost":0,"spirit":0,"nova":0,"thunder":0,"flame":0,
	"prism":0,"bell":0,"gale":0,"sun":0,"moon":0,"tide":0,"phoenix":0,
	"glacier":3,"exorcist":3,"quill":3,"dial":3,"harp":3,"rift":3,
	"cinderblade":6,"beacon":6,"twilight":6,"gate":6,"obsidian":6,
	"etcher":9,"opalspear":9,"oath":9,"pearl":9,"tidelantern":9,
	"netter":12,"warder":12,"hunter":12,"weaver":12
}
func guardian_unlock_stars(id:String)->int:
	return int(GUARDIAN_TIERS.get(id,0))
func guardian_available(id:String)->bool:
	return total_stars()>=guardian_unlock_stars(id)
func unlocks_between(catalog:Dictionary,before:int,after:int)->Dictionary:
	var newly_earned:Array[String]=[]
	var newly_earned_skins:Array[String]=[]
	if after>before:
		for id in catalog.towers:
			var threshold:=guardian_unlock_stars(id)
			if threshold>before and threshold<=after:newly_earned.append(str(catalog.towers[id].name))
		for id in SKINS:
			var threshold:=int(SKINS[id].stars)
			if threshold>before and threshold<=after:newly_earned_skins.append(str(SKINS[id].name))
	return {"guardians":newly_earned,"skins":newly_earned_skins}
func next_guardian_goal(catalog:Dictionary)->Dictionary:
	var total:=total_stars()
	var target:=999999
	var ids:Array[String]=[]
	for id in catalog.towers:
		var threshold:=guardian_unlock_stars(id)
		if threshold<=total:continue
		if threshold<target:
			target=threshold
			ids.clear()
		if threshold==target:ids.append(id)
	return {} if ids.is_empty() else {"target":target,"remaining":target-total,"ids":ids}
func available_guardians(catalog:Dictionary)->Dictionary:
	var access:Dictionary={}
	for id in catalog.towers:
		if guardian_available(id):access[id]=true
	return access
const SKINS={
	"default":{"name":"Original","stars":0,"color":"#ffffff"},
	"ember":{"name":"Ember Gold","stars":3,"color":"#ffd090"},
	"moon":{"name":"Moonlight","stars":6,"color":"#a5c8ff"},
	"lotus":{"name":"Lotus Jade","stars":9,"color":"#a9f3c6"},
	"royal":{"name":"Royal Eclipse","stars":15,"color":"#d9b0ff"},
	"frostspire":{"name":"Frostspire Crystal","stars":24,"color":"#b5f3ff"},
	"solar":{"name":"Solar Ascendant","stars":36,"color":"#ffe29b"}
}
var hero_skin:String="default"
var guardian_skin:String="default"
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
		var cosmetics=content.get("cosmetics",{})
		if cosmetics is Dictionary:
			for slot in ["hero","guardian"]:
				var skin:String=str(cosmetics.get(slot,"default"))
				if skin_available(skin):
					if slot=="hero":hero_skin=skin
					else:guardian_skin=skin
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

func next_skin_goal()->Dictionary:
	var stars:=total_stars()
	var goal:Dictionary={}
	for id in SKINS:
		var spec:Dictionary=SKINS[id]
		var target:int=spec.stars
		if target>stars and (goal.is_empty() or target<int(goal.target)):
			goal={"id":id,"name":spec.name,"target":target,"remaining":target-stars}
	return goal
func skin_available(skin:String)->bool:
	return SKINS.has(skin) and total_stars()>=int(SKINS[skin].stars)
func skin_color(skin:String)->Color:
	return Color(str(SKINS.get(skin,SKINS.default).color))
func equip_skin(slot:String,skin:String)->bool:
	if slot not in ["hero","guardian"] or not skin_available(skin):return false
	var old:=hero_skin if slot=="hero" else guardian_skin
	if old==skin:return true
	if slot=="hero":hero_skin=skin
	else:guardian_skin=skin
	if not save_progress():
		if slot=="hero":hero_skin=old
		else:guardian_skin=old
		return false
	return true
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

func export_backup()->String:
	return JSON.stringify({"schema":SCHEMA,"records":records,"cosmetics":{"hero":hero_skin,"guardian":guardian_skin}})
func import_backup(value:String)->String:
	if not records.is_empty() or FileAccess.file_exists(file_path) or FileAccess.file_exists(file_path+".bak"):
		return "Existing campaign preserved. Restore only into a fresh installation."
	if value.length()>16384:return "Backup is too large."
	var parser:=JSON.new()
	if parser.parse(value.strip_edges())!=OK:return "Invalid campaign backup."
	var content=parser.data
	if not (content is Dictionary) or content.get("schema",0)!=SCHEMA or not (content.get("records") is Dictionary):
		return "Unsupported campaign backup."
	var clean:Dictionary={}
	for key in content.records:
		var k:=str(key)
		if not k.is_valid_int() or str(int(k))!=k or int(k)<0 or int(k)>=realm_count:
			return "Invalid realm in backup."
		var stars_value=content.records[key]
		if not (stars_value is int or stars_value is float) or stars_value!=int(stars_value) or int(stars_value)<1 or int(stars_value)>3:
			return "Invalid stars in backup."
		clean[k]=int(stars_value)
	if clean.is_empty():return "Backup has no completed realms."
	for i in range(clean.size()):
		if not clean.has(str(i)):return "Invalid campaign sequence."
	var total:=0
	for stars_value in clean.values():total+=int(stars_value)
	var cosmetics=content.get("cosmetics",{})
	if not cosmetics is Dictionary:return "Invalid skin selection."
	var imported_hero:=str(cosmetics.get("hero","default"))
	var imported_guardian:=str(cosmetics.get("guardian","default"))
	for skin in [imported_hero,imported_guardian]:
		if not SKINS.has(skin) or total<int(SKINS[skin].stars):return "Skin not unlocked in backup."
	records=clean
	hero_skin=imported_hero
	guardian_skin=imported_guardian
	recalculate()
	if not save_progress():
		records={}
		hero_skin="default"
		guardian_skin="default"
		recalculate()
		return "Restore could not be saved."
	return ""
func save_progress()->bool:
	if warning=="Campaign file unreadable. Existing save preserved.":
		return false
	var f:=FileAccess.open(file_path+".tmp",FileAccess.WRITE)
	if not f:
		warning="Unable to save campaign."
		return false
	f.store_string(export_backup())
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

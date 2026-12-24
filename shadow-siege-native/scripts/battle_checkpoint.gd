class_name SiegeBattleCheckpoint
extends RefCounted
const BATTLE=preload("res://scripts/battle.gd")
const SCHEMA=1
var file_path:String
var warning:String=""
var last_realm:int=-1
var last_difficulty:String=""
func _init(path:String="user://battle-checkpoint-v1.json")->void:
	file_path=path
func integer(value,min_value:int,max_value:int)->bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)>=min_value and float(value)<=max_value and float(value)==floorf(float(value))
func number(value,min_value:float,max_value:float)->bool:
	return (value is int or value is float) and is_finite(float(value)) and value>=min_value and value<=max_value
func cell(value)->Vector2i:
	if not value is Array or value.size()!=2 or not integer(value[0],0,9) or not integer(value[1],0,7):return Vector2i(-1,-1)
	return Vector2i(int(value[0]),int(value[1]))
func capture(b:SiegeBattle,realm:int,diff:String)->Dictionary:
	if not b or b.phase!="build" or b.survival or not b.enemies.is_empty() or not b.queue.is_empty():return {}
	if realm<0 or realm>=b.data.maps.size() or not b.data.difficulties.has(diff) or not is_same(b.map,b.data.maps[realm]) or not is_same(b.difficulty,b.data.difficulties[diff]):return {}
	var rows:Array=[]
	for t in b.towers:
		rows.append({"id":t.id,"type":t.type,"cell":[t.cell.x,t.cell.y],"level":t.level,"spent":t.spent,"priority":t.priority,"cooldown":t.cooldown,"weave":t.weave,"time_lock":t.time_lock})
	var result:Dictionary={"schema":SCHEMA,"realm":realm,"difficulty":diff,"hero":b.hero_id,"hero_cell":[b.hero_cell.x,b.hero_cell.y],"hero_cd":b.hero_cd,"hero_attack_cd":b.hero_attack_cd,"skill_cd":b.skill_cd,"wave":b.wave,"gold":b.gold,"lives":b.lives,"kills":b.kills,"elapsed":b.elapsed,"next_tower_id":b.next_tower_id,"next_enemy_id":b.next_enemy_id,"selected":b.selected_type,"towers":rows}
	if diff=="siege" and not b.checkpoint_layout_marker.is_empty():
		result["siege_layout"]=b.checkpoint_layout_marker
	return result
func decode(raw,catalog:Dictionary,unlocked:int)->SiegeBattle:
	if not raw is Dictionary or raw.get("schema",0)!=SCHEMA:return null
	if not integer(raw.get("realm",-1),0,mini(unlocked,catalog.maps.size())-1):return null
	var realm:int=int(raw.realm)
	var diff=raw.get("difficulty","")
	var hero=raw.get("hero","")
	if not diff is String or not hero is String or not catalog.difficulties.has(diff) or not catalog.heroes.has(hero):return null
	var marker=raw.get("siege_layout","")
	if not marker is String or marker not in ["","single","dual"]:return null
	if not marker.is_empty() and diff!="siege":return null
	var b:SiegeBattle=BATTLE.new(catalog,realm,diff,hero,marker=="single")
	if marker=="dual" and b.alternate_path.is_empty():return null
	# Earlier Siege exports had no versioned layout. A tower on a later
	# alternate road or blocked pad is evidence that the old single-route
	# stage was in use. Preserve that playable layout instead of erasing
	# or relocating a legitimately saved guardian. Never fall back for
	# a new explicitly dual checkpoint, and still validate all fields.
	if diff=="siege" and marker.is_empty() and realm>=2 and not b.alternate_path.is_empty():
		var old_rows=raw.get("towers",[])
		if old_rows is Array:
			for row in old_rows:
				if not row is Dictionary:continue
				var where:=cell(row.get("cell",[]))
				if where.x>=0 and (b.path_cells.has(where) or b.blocked_cells.has(where)) and Vector2(where) not in b.path:
					b=BATTLE.new(catalog,realm,diff,hero,true)
					marker="single"
					break
	b.checkpoint_layout_marker=marker
	if not integer(raw.get("wave",-1),0,int(b.map.waves)-1) or not integer(raw.get("gold",-1),0,10000000) or not integer(raw.get("lives",0),1,b.max_lives) or not integer(raw.get("kills",-1),0,1000000) or not number(raw.get("elapsed",-1),0.0,10000000.0):return null
	var pos:=cell(raw.get("hero_cell",[]))
	if not b.path_cells.has(pos):return null
	for key in ["hero_cd","hero_attack_cd","skill_cd"]:
		if not number(raw.get(key,-1),0.0,120.0):return null
	if not integer(raw.get("next_enemy_id",0),1,10000000) or not integer(raw.get("next_tower_id",0),1,10000000):return null
	var selected=raw.get("selected","")
	if not selected is String or not catalog.towers.has(selected):return null
	var rows=raw.get("towers",null)
	if not rows is Array or rows.size()>b.guardian_capacity:return null
	var used_ids:Dictionary={}
	var used_cells:Dictionary={}
	for t in rows:
		if not t is Dictionary:return null
		var where:=cell(t.get("cell",[]))
		var kind=t.get("type","")
		var priority=t.get("priority","")
		if where.x<0 or b.path_cells.has(where) or b.blocked_cells.has(where) or used_cells.has(where) or not kind is String or not catalog.towers.has(kind) or not priority is String or priority not in b.PRIORITIES:return null
		if not integer(t.get("id",0),1,int(raw.next_tower_id)-1) or used_ids.has(int(t.id)) or not integer(t.get("level",0),1,5):return null
		var cost:=int(catalog.towers[kind].cost)
		var spent:=cost
		for level in range(1,int(t.level)):spent+=roundi(float(cost)*(0.8+0.35*float(level)))
		if not integer(t.get("spent",0),spent,spent):return null
		for key in ["cooldown","weave","time_lock"]:
			if not number(t.get(key,-1),0.0,120.0):return null
		used_ids[int(t.id)]=true;used_cells[where]=true
		b.towers.append({"id":int(t.id),"type":kind,"cell":where,"level":int(t.level),"spent":spent,"priority":priority,"cooldown":float(t.cooldown),"weave":float(t.weave),"time_lock":float(t.time_lock),"moon_target":-1,"moon_hits":0})
	b.wave=int(raw.wave);b.gold=int(raw.gold);b.lives=int(raw.lives);b.kills=int(raw.kills);b.elapsed=float(raw.elapsed)
	b.hero_cell=Vector2(pos);b.hero_cd=float(raw.hero_cd);b.hero_attack_cd=float(raw.hero_attack_cd);b.skill_cd=float(raw.skill_cd)
	b.next_enemy_id=int(raw.next_enemy_id);b.next_tower_id=int(raw.next_tower_id);b.selected_type=selected
	return b
func restore_checkpoint(catalog:Dictionary,unlocked:int)->SiegeBattle:
	warning="";last_realm=-1;last_difficulty=""
	var found:=false
	for path in [file_path,file_path+".bak"]:
		if not FileAccess.file_exists(path):continue
		found=true
		var f:=FileAccess.open(path,FileAccess.READ)
		if not f or f.get_length()>65536:continue
		var parser:=JSON.new()
		if parser.parse(f.get_as_text())!=OK:continue
		var b:=decode(parser.data,catalog,unlocked)
		if b:
			last_realm=int(parser.data.realm);last_difficulty=parser.data.difficulty
			if path!=file_path:warning="Recovered last battle checkpoint."
			return b
	if found:warning="Battle checkpoint unreadable; preserved."
	return null
func save(b:SiegeBattle,realm:int,diff:String)->bool:
	var snapshot:=capture(b,realm,diff)
	if snapshot.is_empty() or not decode(snapshot,b.data,b.data.maps.size()):return false
	if FileAccess.file_exists(file_path) or FileAccess.file_exists(file_path+".bak"):
		if not restore_checkpoint(b.data,b.data.maps.size()):return false

		if last_realm==realm and last_difficulty==diff and warning.is_empty() and FileAccess.get_file_as_string(file_path)==JSON.stringify(snapshot):return true
	var f:=FileAccess.open(file_path+".tmp",FileAccess.WRITE)
	if not f:warning="Unable to save battle.";return false
	f.store_string(JSON.stringify(snapshot));f.close()
	if FileAccess.file_exists(file_path) and warning!="Recovered last battle checkpoint.":
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(file_path),ProjectSettings.globalize_path(file_path+".bak"))!=OK:
			warning="Unable to back up battle.";return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(file_path+".tmp"),ProjectSettings.globalize_path(file_path))!=OK:
		warning="Unable to save battle.";return false
	warning="";last_realm=realm;last_difficulty=diff
	return true
func exists()->bool:
	return FileAccess.file_exists(file_path) or FileAccess.file_exists(file_path+".bak")
func discard()->bool:
	for suffix in [".bak",".tmp",""]:
		var path:String=file_path+str(suffix)
		if FileAccess.file_exists(path) and DirAccess.remove_absolute(ProjectSettings.globalize_path(path))!=OK:
			warning="Unable to remove battle checkpoint."
			return false
	warning="";last_realm=-1;last_difficulty=""
	return true
func export_checkpoint(catalog:Dictionary,unlocked:int)->String:
	var b:=restore_checkpoint(catalog,unlocked)
	if not b:return ""
	return JSON.stringify(capture(b,last_realm,last_difficulty))
func import_checkpoint(value:String,catalog:Dictionary,unlocked:int)->String:
	if exists():return "Existing battle preparation preserved. Restore only when none is saved."
	if value.length()>65536:return "Battle backup is too large."
	var parser:=JSON.new()
	if parser.parse(value.strip_edges())!=OK:return "Invalid battle preparation backup."
	var b:=decode(parser.data,catalog,unlocked)
	if not b:return "Invalid or locked battle preparation. Restore campaign first."
	if not save(b,int(parser.data.realm),str(parser.data.difficulty)):return "Battle preparation could not be saved."
	return ""

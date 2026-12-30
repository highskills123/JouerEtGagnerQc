class_name SiegeSharedCombatSound
extends RefCounted
## Read only the actual accepted same-team frame transition. An initial or
## identical frame never replays old combat sounds or invents an attack.
const EFFECT_KINDS:Array[String]=["hero","sword_impact","ren_impact","sora_impact","mira_impact","glacier_strike","arrow_impact","frost_impact","ember_impact","ice_impact","quill_cast","seal_cast","aiko_impact","hana_impact","hero_skill","skill","shield_break","mirror_split","mirror_split_prevented","jade_ritual_heal","jade_ritual_break"]
static func effect_key(fx:Dictionary)->String:
	return JSON.stringify([str(fx.kind),fx.origin,fx.target,float(fx.duration),float(fx.radius)])
static func effect_times(frame:Dictionary)->Dictionary:
	var result:Dictionary={}
	for fx in frame.get("effects",[]):
		if str(fx.kind) not in EFFECT_KINDS:continue
		var key:=effect_key(fx);result[key]=maxf(float(result.get(key,0.0)),float(fx.time))
	return result
static func events(previous:Dictionary,current:Dictionary)->Array[String]:
	var result:Array[String]=[]
	if previous.is_empty() or current.is_empty() or previous.get("team")!=current.get("team") or previous.get("seat")!=current.get("seat"):return result
	var old_towers:Dictionary={}
	for t in previous.get("towers",[]):old_towers[int(t.id)]=int(t.level)
	for t in current.get("towers",[]):
		if int(t.owner)!=int(current.seat):continue
		var before:=int(old_towers.get(int(t.id),0))
		if before==0:result.append("guardian_place")
		elif int(t.level)>before:result.append("guardian_upgrade")
	for event in ["arrivals","defeats"]:
		var previous_ids:Dictionary={}
		for fx in previous.get(event,[]):previous_ids[int(fx.id)]=true
		for fx in current.get(event,[]):
			if previous_ids.has(int(fx.id)):continue
			if event=="arrivals":result.append("boss_arrival")
			elif fx.get("boss",false):result.append("boss_defeat")
	var old_effects:=effect_times(previous);var now_effects:=effect_times(current);var heard:Dictionary={}
	for fx in current.get("effects",[]):
		if str(fx.kind) not in EFFECT_KINDS:continue
		var key:=effect_key(fx)
		if heard.has(str(fx.kind)) or float(now_effects.get(key,0.0))<=float(old_effects.get(key,0.0))+.002:continue
		result.append(str(fx.kind));heard[str(fx.kind)]=true
	return result

class_name SiegeVanguardRaidGuide
extends RefCounted
## Read-only intel from the accepted own-seat economy and original enemy
## catalog. A preview is never a purchase or a claim about rival resources.
const KINDS:Array[String]=["scout","armor","hound","healer","shield","warden","scarab"]
const TRAITS:Dictionary={
	"scout":"Fast, cheap raiding body",
	"armor":"38% base armor against non-piercing attacks",
	"hound":"Surges ×1.5 speed below half HP if unslowed",
	"healer":"Heals nearby foes 8% every 2.3s",
	"shield":"Absorbing shield before health",
	"warden":"Nearby eligible allies take 30% less non-bypass damage",
	"scarab":"Recharges its own shield after 2.5s without damage"
}
static func rows(frame:Dictionary,catalog:Dictionary)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if frame.is_empty() or not frame.get("vanguard") is Dictionary or not frame.get("tower_wars") is Dictionary or not catalog.get("enemies") is Dictionary:return result
	var wars:Dictionary=frame.tower_wars
	var ember:=int(frame.vanguard.get("embers",-1));var income:=int(wars.get("income",-1));var cap:=int(wars.get("income_cap",-1));var wave:=int(wars.get("next_wave",0))
	if ember<0 or income<0 or cap<income or wave<1:return result
	for kind in KINDS:
		var spec:Dictionary=catalog.enemies.get(kind,{})
		if spec.is_empty() or not wars.get("prices",{}).has(kind) or not wars.get("unlocks",{}).has(kind) or not wars.get("income_steps",{}).has(kind):return []
		var price:=int(wars.prices[kind]);var unlock:=int(wars.unlocks[kind]);var gain:=mini(int(wars.income_steps[kind]),cap-income)
		var state:="READY"
		if wave<unlock:state="UNLOCK W%d"%unlock
		elif int(wars.get("used",0))>=SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT:state="RAID LIMIT"
		elif not wars.get("available",false):state="NEXT BUILD"
		elif ember<price:state="NEED %d E"%(price-ember)
		result.append({"kind":kind,"name":str(spec.name),"base_hp":int(spec.hp),"base_shield":int(spec.get("shield",0)),"base_speed":float(spec.speed),"leak":int(spec.leak),"price":price,"unlock":unlock,"income_gain":gain,"income_after":income+gain,"ember_after":ember-price if ember>=price else -1,"status":state,"trait":TRAITS[kind]})
	return result
static func text(frame:Dictionary,catalog:Dictionary,gate:int)->String:
	if gate<0 or gate>=int(frame.get("team_size",0)):return ""
	var list:=rows(frame,catalog)
	if list.is_empty():return ""
	var wars:Dictionary=frame.tower_wars
	var lines:Array[String]=["RIVAL GATE %d • NEXT WAVE %d"%[gate+1,int(wars.next_wave)],"%d E available • %dG/clear income • %d/%d sends"%[int(frame.vanguard.embers),int(wars.income),int(wars.used),SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT],"Base enemy stats; actual waves apply scaling. Income is earned on later clears, never immediate gold.",""]
	for row in list:
		lines.append("%s • %dE • W%d • +%dG/clear"%[str(row.name).to_upper(),int(row.price),int(row.unlock),int(row.income_gain)])
		lines.append("%d HP + %d shield • %d shrine leak • %s"%[int(row.base_hp),int(row.base_shield),int(row.leak),str(row.trait)])
		lines.append("READY • %d E left • %dG/clear after"%[int(row.ember_after),int(row.income_after)] if row.status=="READY" else str(row.status))
	return "\n".join(lines)

class_name SiegeLegionIntel
extends RefCounted
## Public regular wave schedule, never secret enemy purchases. Stats are
## computed from the exact same role table and level formula as combat.
static func wave_rows(catalog:Dictionary,number:int,players:int)->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	if players not in [1,4] or number<1 or number>SiegeLegionDraft.FULL_WAVES:return rows
	var counts:Dictionary={}
	for kind in SiegeLegionBoard.base_wave(number):counts[kind]=int(counts.get(kind,0))+1
	for kind in counts:
		if not catalog.enemies.has(kind):continue
		var spec:Dictionary=catalog.enemies[kind];var traits:Array[String]=[]
		if kind in SiegeBattle.BOSS_TYPES:traits.append("BOSS")
		if float(spec.get("armor",0))>0:traits.append("%d%% armor"%roundi(float(spec.armor)*100))
		if float(spec.get("shield",0))>0:traits.append("Shield")
		if spec.get("heal",false):traits.append("Healer")
		if traits.is_empty() and float(spec.get("speed",0))>=1.5:traits.append("Fast")
		if traits.is_empty():traits.append("Regular")
		rows.append({"kind":kind,"name":str(spec.name),"per_lane":int(counts[kind]),"per_camp":int(counts[kind])*players,"traits":traits,"base_hp":int(spec.hp)})
	return rows
static func warrior(kind:String,level:int)->Dictionary:
	if kind not in SiegeLegionDraft.POOL or level<1 or level>SiegeVanguardBoard.MAX_LEVEL:return {}
	var spec:=SiegeVanguardBoard.role_spec(kind);var stats:=SiegeVanguardBoard.role_tier_stats(kind,level)
	var result:Dictionary={"kind":kind,"level":level,"cost":int(spec.cost),"hp":stats.hp,"damage":stats.damage,"interval":stats.interval,"range":stats.range,"block":stats.block,"shield":stats.shield,"speed":stats.speed,"ranged":SiegeVanguardBoard.ranged_role(kind)}
	if kind==SiegeVanguardBoard.SUPPORT_ROLE:
		result["heal"]=SiegeVanguardBoard.heal_ceiling(level);result["heal_interval"]=float(spec.heal_interval)
	return result
## Exact gold invested in these fighters, not an invented strength
## score, derived from public role cost and the authoritative forge cost.
static func army(frame:Dictionary)->Dictionary:
	var result:Dictionary={"value":0,"count":0,"front":0,"ranged":0,"support":0,"refund":0}
	for unit in frame.get("own_fighters",[]):
		var kind:=str(unit.kind);var level:=int(unit.level)
		if kind not in SiegeLegionDraft.POOL or level not in range(1,SiegeVanguardBoard.MAX_LEVEL+1):continue
		var investment:=int(SiegeVanguardBoard.role_spec(kind).cost)
		for tier in range(1,level):investment+=SiegeVanguardBoard.role_upgrade_cost(kind,tier)
		result.value+=investment;result.count+=1;result.refund+=int(unit.get("refund",0))
		if kind in SiegeLegionDraft.FRONTLINE:result.front+=1
		elif kind in SiegeLegionDraft.RANGED:result.ranged+=1
		else:result.support+=1
	return result
static func text(catalog:Dictionary,frame:Dictionary,selected:String,level:int)->String:
	if frame.is_empty():return ""
	var players:=int(frame.camps[0].team_size)
	var next:=mini(int(frame.rounds),maxi(1,int(frame.wave)+(1 if frame.phase=="build" else 0)))
	var lines:Array[String]=[("%s %d / %d"%["NEXT WAVE" if frame.phase=="build" else "WAVE",next,int(frame.rounds)]),"REGULAR HORDE • PER LANE / PER CAMP"]
	var count:=0
	for row in wave_rows(catalog,next,players):
		count+=int(row.per_lane)
		lines.append("%dx / %dx  %s • %s"%[row.per_lane,row.per_camp,row.name,", ".join(row.traits)])
	lines.append("%d regular enemies per lane • %d per camp"%[count,count*players])
	lines.append("Rival-purchased enemies are hidden until they arrive.")
	lines.append("")
	var summary:=army(frame)
	lines.append("YOUR ARMY • %d G INVESTED • %d/%d FIGHTERS"%[summary.value,summary.count,SiegeVanguardBoard.ROSTER_CAP])
	lines.append("%d frontline • %d ranged • %d support"%[summary.front,summary.ranged,summary.support])
	lines.append("Current total sell return: %d G (not the full investment)"%summary.refund)
	if int(frame.worker_cost)>=0:lines.append("Next worker: %d G • +3 lumber/s"%int(frame.worker_cost))
	else:lines.append("All workers hired")
	lines.append("")
	var r:=warrior(selected,level)
	if not r.is_empty():
		lines.append("%s • TIER %d"%[str(r.kind).capitalize(),int(r.level)])
		lines.append("%d HP • %d ATK • %.2fs attack"%[roundi(r.hp),roundi(r.damage),r.interval])
		lines.append("%.1f range • %.2f move • %d block"%[r.range,r.speed,int(r.block)])
		if r.ranged:lines.append("Ranged fighter • %.1f× shield damage"%r.shield)
		else:lines.append("Frontline melee • holds enemies on the road")
		if r.has("heal"):lines.append("Heals eligible allies up to %d HP per %.2fs"%[roundi(r.heal),r.heal_interval])
		lines.append("Base recruitment: %d gold"%r.cost)
	return "\n".join(lines)

## Each option mirrors the public host prices and the *local* wallet.
## Income is capped in the match model, so the displayed gain is capped too.
static func raid_rows(catalog:Dictionary,frame:Dictionary)->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	if frame.is_empty():return rows
	var raid:Dictionary=frame.raid
	for kind in ["scout","armor","hound","shield","warden","healer","scarab"]:
		var spec:Dictionary=catalog.enemies[kind];var cost:=int(raid.prices[kind]);var unlock:=int(raid.unlocks[kind])
		var gain:=mini(SiegeWarEconomyMatch.INCOME_CAP,int(frame.income)+int(SiegeWarEconomyMatch.INCOME_STEP[kind]))-int(frame.income)
		var unlocked:=int(raid.next_wave)>=unlock
		var state:="AVAILABLE" if raid.available and unlocked and int(frame.lumber)>=cost else ("WAVE %d"%unlock if not unlocked else ("WAIT FOR PREP" if not raid.available else "%d L SHORT"%maxi(0,cost-int(frame.lumber))))
		rows.append({"kind":kind,"name":str(spec.name),"cost":cost,"unlock":unlock,"income_gain":gain,"state":state,"base_hp":int(spec.hp),"available":raid.available and unlocked and int(frame.lumber)>=cost})
	return rows
static func raid_text(catalog:Dictionary,frame:Dictionary,target:int)->String:
	if frame.is_empty():return ""
	var n:=int(frame.camps[0].team_size)
	target=clampi(target,0,n-1)
	var lines:Array[String]=["TARGET: RIVAL %d • NEXT WAVE %d"%[target+1,int(frame.raid.next_wave)],"%d lumber • +%d/s • +%d gold per clear"%[int(frame.lumber),int(frame.lumber_rate),int(frame.income)],"%d sends remaining this round"%maxi(0,SiegeTowerWarsMatch.MAX_SENDS_PER_SEAT-int(frame.raid.used)),""]
	for row in raid_rows(catalog,frame):
		lines.append("%s • %d L • +%d G / clear"%[row.name,row.cost,row.income_gain])
		lines.append("%s • Base HP %d"%[row.state,row.base_hp])
	lines.append("")
	lines.append("Paid enemies arrive at the selected rival gate on the next wave. Your gold income caps at %d per clear."%SiegeWarEconomyMatch.INCOME_CAP)
	var last:Dictionary=frame.raid.last
	if not last.is_empty():lines.append("YOUR LAST SEND: %s • rival %d • wave %d • %d L"%[str(last.kind).capitalize(),int(last.gate)+1,int(last.wave),int(last.cost)])
	return "\n".join(lines)

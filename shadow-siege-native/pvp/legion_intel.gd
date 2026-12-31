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

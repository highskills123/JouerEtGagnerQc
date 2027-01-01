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
static func recap_text(frame:Dictionary)->String:
	var r:Dictionary=frame.get("round_recap",{})
	if r.is_empty():return ""
	var line:="WAVE %d CLEARED • +%d G • +%d L"%[int(r.wave),int(r.gold_earned),int(r.lumber_earned)]
	return line+"\n%d escaped your lane • %d camp leaks • %d damage to King\n%d/%d fighters standing • %d camp KOs • %d G income included"%[int(r.lane_leaks),int(r.team_leaks),int(r.king_damage),int(r.fighters_alive),int(r.fighters_total),int(r.team_kills),int(r.income_earned)]
static func text(catalog:Dictionary,frame:Dictionary,selected:String,level:int)->String:
	if frame.is_empty():return ""
	var players:=int(frame.camps[0].team_size)
	var next:=mini(int(frame.rounds),maxi(1,int(frame.wave)+(1 if frame.phase=="build" else 0)))
	# Lead with the actual last clear so a player can see the result
	# immediately on a small screen, without scrolling past the forecast.
	var lines:Array[String]=[]
	var recap:=recap_text(frame)
	if not recap.is_empty():lines.append(recap);lines.append("")
	lines.append_array([("%s %d / %d"%["NEXT WAVE" if frame.phase=="build" else "WAVE",next,int(frame.rounds)]),"REGULAR HORDE • PER LANE / PER CAMP"])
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


## Plain gameplay guide; optional and never blocks a real match.
static func guide(players:int,policy:String)->String:
	var lines:Array[String]=[
		"1  •  CHOOSE YOUR BATTLE",
		("One build square and one King per side." if players==1 else "Four build squares per camp, with one shared King. Each player builds on their own square."),
		("Random 5: five eligible fighters change each wave." if policy=="random" else "Free Pick: all %d original fighters each round."%SiegeLegionDraft.POOL.size()),
		"",
		"2  •  RECRUIT DURING PREP",
		"Tap an empty gold pad in YOUR square, select a warrior and press BUILD. Recruit a sturdy frontline and ranged fighter first. Windrunner is fast but fragile.",
		"The dashed rally preview shows where the fighter will walk into the lane and its starting attack reach.",
		"Spend earned gold each prep. Mix frontline and ranged roles rather than filling every slot with the cheapest fighter. Tap an owned fighter to FORGE or SELL. Selling returns 60% of paid gold.",
		"",
		"3  •  WORKERS AND RAIDS",
		"WORKER spends earned gold for +3 lumber/s. Base production is 2 lumber/s.",
		"Starting with wave 2, spend lumber via SEND ENEMIES during PREP. Tap a monster; QUEUED confirms the actual purchase. It arrives on the next wave; sends also grow gold income.",
		("In 4v4, select which rival lane receives the raid. In 1v1 there is just one rival lane."),
		"KING spends lumber to improve the team's actual King, not your fighter.",
		"",
		"4  •  READY, FIGHT, REPEAT",
		"READY locks your build. Towers rally as moving fighters and attack automatically. Fallen fighters revive for the next wave. Protect your King from escaping enemies.",
		"More cleared waves win, then King health. If both clear the final wave and are still tied, faster actual combat wins. An abandoned team forfeits.",
		"",
		"5  •  MOVE THE CAMERA",
		"The always-visible MINI-MAP shows both camps, living fighters, enemies and Kings; the white rectangle shows your camera; the gold outline shows your construction square. Amber dots are ordinary foes, pink diamonds are paid raids that have already arrived. A King ring warns of enemies approaching or attacking. Tap or drag it to move. MY SQUARE returns to your build area. BOTH CAMPS shows both teams. Tap player or King cards to scout. ZOOM cycles detail; FULL MAP hides build controls. Drag or pinch the main field to explore.",
		"INTEL shows the regular next wave, last clear recap and exact warrior stats. RAID GUIDE shows monster costs and income. Rival purchased monsters stay hidden until arrival.",
		"",
		"Offline uses AI. Local private rooms and ranked tests require an actual local host; there is no public service yet."
	]
	return "\n".join(lines)

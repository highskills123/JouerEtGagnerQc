class_name SiegeVanguardCombatSound
extends RefCounted
## Adapt only actual same-board Vanguard updates to the existing original
## local SFX bus; no fake combat, network or stale reconnect replay.
const KINDS:Dictionary={"vanguard_strike":"sword_impact","vanguard_bash":"ren_impact","vanguard_retaliation":"ren_impact","vanguard_arrow_impact":"arrow_impact","vanguard_arcane_impact":"ice_impact","vanguard_heal":"jade_ritual_heal"}
static func view(frame:Dictionary)->Dictionary:
	var effects:Array=[]
	for fx in frame.get("effects",[]):
		if KINDS.has(fx.kind):
			var row:Dictionary=fx.duplicate();row.kind=KINDS[fx.kind];effects.append(row)
		else:effects.append(fx)
	return {"team":frame.team,"seat":frame.seat,"towers":frame.get("fighters",[]),"effects":effects,"arrivals":frame.get("arrivals",[]),"defeats":frame.get("defeats",[])}
static func events(previous:Dictionary,current:Dictionary)->Array[String]:
	if previous.is_empty() or current.is_empty() or previous.get("protocol")!=SiegeVanguardProjection.PROTOCOL or current.get("protocol")!=SiegeVanguardProjection.PROTOCOL:return []
	if previous.get("team")!=current.get("team") or previous.get("seat")!=current.get("seat"):return []
	var gap:=int(current.tick)-int(previous.tick)
	if gap<0 or gap>15:return []
	return SiegeSharedCombatSound.events(view(previous),view(current))

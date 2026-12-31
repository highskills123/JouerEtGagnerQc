class_name SiegeVanguardSquadGuide
extends RefCounted
## Read-only teammate overview derived solely from the accepted own-side
## frame. The enemy roster and individual wallets are deliberately absent.
static func rows(frame:Dictionary)->Array[Dictionary]:
	var n:=int(frame.get("team_size",0))
	if n not in [2,4] or not frame.get("members") is Array or frame.members.size()!=n:return []
	if not frame.get("active_lanes") is Array or frame.active_lanes.size()!=n or not frame.get("pending_lanes") is Array or frame.pending_lanes.size()!=n:return []
	if not frame.get("fighters") is Array or not frame.get("enemies") is Array:return []
	var out:Array[Dictionary]=[]
	for seat in range(n):
		var member:Dictionary=frame.members[seat]
		out.append({"seat":seat,"own":seat==int(frame.seat),"ready":bool(member.ready),"forfeited":bool(member.forfeited),"total":0,"alive":0,"raiders":0,"active":int(frame.active_lanes[seat]),"queued":int(frame.pending_lanes[seat])})
	for unit in frame.fighters:
		var owner:=int(unit.owner)
		if owner not in range(n):return []
		out[owner].total+=1
		if float(unit.hp)>0:out[owner].alive+=1
	for enemy in frame.enemies:
		var lane:=int(enemy.lane)
		if lane not in range(n):return []
		if enemy.get("sent",false) and float(enemy.hp)>0:out[lane].raiders+=1
	return out
static func text(frame:Dictionary,offline:bool)->String:
	var list:=rows(frame)
	if list.is_empty():return ""
	var phase:=str(frame.phase)
	var lines:Array[String]=["YOUR SHARED SHRINE • %d/%d"%[int(frame.lives),int(frame.max_lives)],"WAVE %d/6 • %s"%[int(frame.wave),phase.to_upper()],"Only your team's accepted formation and incoming enemies. Queued counts are base wave enemies, not unspawned rival sends.",""]
	for row in list:
		var seat:=int(row.seat)
		var identity:="YOU" if row.own else (("AI %d" if offline else "PLAYER %d")%(seat+1))
		var state:="FORFEITED" if row.forfeited else ("FINISHED" if frame.finished else ("FIGHTING" if phase=="wave" else ("READY" if row.ready else "PREPARING")))
		lines.append("GATE %d • %s • %s"%[seat+1,identity,state])
		lines.append("%d/%d warriors alive • %d active enemies"%[int(row.alive),int(row.total),int(row.active)])
		lines.append("%d base queued • %d active raiders"%[int(row.queued),int(row.raiders)])
		lines.append("")
	return "\n".join(lines).strip_edges()

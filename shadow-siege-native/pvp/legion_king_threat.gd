class_name SiegeLegionKingThreat
extends RefCounted
## Pure derived visible alert, no private schedule or invented damage.
static func rows(frame:Dictionary,geometry:Dictionary)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if frame.is_empty() or geometry.is_empty() or frame.get("camps",[]).size()!=2:return result
	for side in range(2):
		var camp:Dictionary=frame.camps[side];var attackers:=0;var approaching:=0
		for e in camp.enemies:
			var lane:=int(e.lane)
			if float(e.hp)<=0 or lane<0 or lane>=geometry.routes.size():continue
			var distance:=float(geometry.routes[lane].size())-float(e.progress)
			# Same threshold used by SiegeLegionBoard.at_king; warning
			# before the King is reached is clearly distinguished.
			if distance<=2.25:attackers+=1
			elif distance<=6.25:approaching+=1
		result.append({"side":side,"hp":int(camp.lives),"max_hp":int(camp.max_lives),"attackers":attackers,"approaching":approaching,"damage_taken":int(camp.king_damage_taken),"attacks":int(camp.king_attacks)})
	return result

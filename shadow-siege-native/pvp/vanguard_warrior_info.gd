class_name SiegeVanguardWarriorInfo
extends RefCounted
## Public combat rules shared with the actual board, plus own accepted price.
## A comparison is not an order and cannot mutate the board.
static func number(value:float)->String:
	return str(roundi(value)) if is_equal_approx(value,roundf(value)) else "%.2f"%value
static func comparison(name:String,current:float,next:float,compare:bool,suffix:String="")->String:
	var result:="%s   %s%s"%[name,number(current),suffix]
	if compare and not is_equal_approx(current,next):result+="  →  %s%s"%[number(next),suffix]
	return result
static func text(kind:String,own:Dictionary,gold:int)->String:
	var spec:=SiegeVanguardBoard.role_spec(kind)
	if spec.is_empty():return "Warrior unavailable."
	var recruited:bool=not own.is_empty() and own.get("kind")==kind
	var level:=int(own.get("level",1)) if recruited else 1
	var price:=int(own.get("forge_cost",-1)) if recruited else -1
	var compare:bool=recruited and level<SiegeVanguardBoard.MAX_LEVEL and price>=0
	var current:=SiegeVanguardBoard.role_tier_stats(kind,level)
	var next:=SiegeVanguardBoard.role_tier_stats(kind,level+1) if compare else current
	var rows:Array[String]=["%s  •  TIER %d%s"%[kind.to_upper(),level,(" → %d"%(level+1)) if compare else ""]]
	if recruited:rows.append("CURRENT HP   %s / %s"%[number(float(own.hp)),number(float(own.max_hp))])
	else:rows.append("RECRUIT PREVIEW  •  %d GOLD"%int(spec.cost))
	rows.append("")
	rows.append(comparison("MAX HP",float(current.hp),float(next.hp),compare))
	rows.append(comparison("ATTACK",float(current.damage),float(next.damage),compare))
	rows.append(comparison("ATTACK EVERY",float(current.interval),float(next.interval),compare,"s"))
	rows.append(comparison("RANGE",float(current.range),float(next.range),compare," tiles"))
	rows.append(comparison("MOVE SPEED",float(current.speed),float(next.speed),compare," tiles/s"))
	rows.append("BLOCKS   %d"%int(current.block))
	if float(current.shield)>1.0:rows.append("SHIELD DAMAGE   ×%s"%number(float(current.shield)))
	if kind==SiegeVanguardBoard.SUPPORT_ROLE:
		rows.append("")
		rows.append(comparison("HEAL UP TO",SiegeVanguardBoard.heal_ceiling(level),SiegeVanguardBoard.heal_ceiling(level+1) if compare else SiegeVanguardBoard.heal_ceiling(level),compare," HP"))
		rows.append("Every %ss, when an eligible ally is wounded. Own lane only; max 12%% ally HP, no revive."%number(float(spec.heal_interval)))
	rows.append("")
	if compare:
		rows.append("NEXT FORGE   %d GOLD"%price)
		rows.append("GOLD AVAILABLE   %d%s"%[gold,"  •  %d MORE NEEDED"%(price-gold) if gold<price else ""])
	elif recruited and level>=SiegeVanguardBoard.MAX_LEVEL:rows.append("MAX TIER REACHED")
	elif not recruited:rows.append("GOLD AVAILABLE   %d%s"%[gold,"  •  %d MORE NEEDED"%(int(spec.cost)-gold) if gold<int(spec.cost) else ""])
	rows.append("Preview only. No gold spent; recruit or forge separately during preparation.")
	return "\n".join(rows)

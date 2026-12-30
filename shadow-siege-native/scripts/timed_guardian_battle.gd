class_name SiegeTimedGuardianBattle
extends SiegeBattle
## Reusable actual timed contact and four-pose state for original custom
## guardian families. Ordinary campaign and ranked battle remain unchanged.
const CAST_WINDUP:float=.22
const CAST_DURATION:float=.55
const TIMED_GUARDIANS:Array[String]=["nova","gale","bell","moon","sun","warder","weaver","dial"]
var draft_casts:Dictionary={}
func _init(catalog:Dictionary,realm:int=0,diff:String="normal",chosen:String="akira")->void:
	super(catalog,realm,diff,chosen)
func step(dt:float)->void:
	var previous:=phase
	super(dt)
	if previous=="wave" and phase!="wave":draft_casts.clear()

func start_custom_guardian_cast(t:Dictionary,e:Dictionary,damage:float)->bool:
	if t.type not in TIMED_GUARDIANS:return false
	if draft_casts.has(int(t.id)):return true
	var windup:=float(data.towers.bell.echoDelay) if t.type=="bell" else CAST_WINDUP
	draft_casts[int(t.id)]={"windup":windup,"duration":windup+.33,"kind":str(t.type),"source":Vector2(t.cell),"target":point(e),"enemy":int(e.id),"elapsed":0.0,"damage":damage,"impact":false,"contact":false}
	return true
func advance_custom_guardian_casts(dt:float)->void:
	for id in draft_casts.keys():
		var cast:Dictionary=draft_casts[id];var t:=tower_at(Vector2i(cast.source))
		if t.is_empty() or int(t.id)!=int(id):draft_casts.erase(id);continue
		cast.elapsed=float(cast.elapsed)+dt
		if not cast.impact and float(cast.elapsed)>=float(cast.windup):
			cast.impact=true
			if t.type=="bell":
				var spec:Dictionary=data.towers.bell
				# Bell is a stationary real echo, not a homing projectile.
				for e in enemies:
					if e.hp<=0 or point(e).distance_to(Vector2(cast.target))>float(spec.echoRadius):continue
					cast.contact=true;tower_hit(t,e,float(cast.damage))
					if e.hp>0:e.slow=maxf(e.slow,float(spec.echoSlow))
				add_fx(Vector2(cast.source),Vector2(cast.target),Color(str(spec.color)),"draft_bell_impact",.44,float(spec.echoRadius))
				continue
			for e in enemies:
				if int(e.id)!=int(cast.enemy) or e.hp<=0:continue
				if point(e).distance_to(Vector2(t.cell))>guardian_range(t)+.35:break
				cast.target=point(e);cast.contact=true
				tower_hit(t,e,float(cast.damage))
				var ink:=Color(str(data.towers[t.type].color))
				if t.type=="nova":
					for neighbor in enemies:
						if not is_same(neighbor,e) and neighbor.hp>0 and point(neighbor).distance_to(Vector2(cast.target))<=1.05:tower_hit(t,neighbor,float(cast.damage))
					add_fx(Vector2(cast.source),Vector2(cast.target),ink,"draft_nova_impact",.42,1.05)
				elif t.type=="gale":add_fx(Vector2(cast.source),Vector2(cast.target),ink,"draft_gale_impact",.42,.48)
				else:add_fx(Vector2(cast.source),Vector2(cast.target),ink,"draft_"+str(t.type)+"_impact",.42,.25)
				break
		if float(cast.elapsed)>=float(cast.duration):draft_casts.erase(id)
func draft_cast_pose(t:Dictionary)->int:
	var c:Dictionary=draft_casts.get(int(t.id),{})
	if c.is_empty():return 0
	if not c.impact:return 1
	return 2 if float(c.elapsed)<float(c.windup)+.15 else 3
func draft_cast_face(t:Dictionary)->int:
	var c:Dictionary=draft_casts.get(int(t.id),{})
	return -1 if not c.is_empty() and float(c.target.x)<float(t.cell.x) else 1

class_name SiegeCoopHeroPractice
extends RefCounted
## Local rehearsal: one human seat and real AI-controlled allied heroes.
## Bots issue the same legal commands with their own gold/cooldowns.
var match_game:SiegeCoopHeroMatch
var size:int=0
var heroic:bool=false
var human_id:String=""
func _init(catalog:Dictionary,chosen:String,party_size:int,hard:bool)->void:
	heroic=hard;human_id=chosen
	if party_size not in [2,4] or not catalog.heroes.has(chosen):return
	var ids:Array[String]=[chosen]
	for id in ["yuki","akira","ren","mira","sora","hana","aiko"]:
		if id!=chosen and ids.size()<party_size:ids.append(id)
	size=party_size;match_game=SiegeCoopHeroMatch.new(catalog,ids,heroic)
func submit(seat:int,op:String,fields:Dictionary={})->bool:
	if match_game==null or not match_game.game.valid_seat(seat):return false
	var c:=fields.duplicate();c["op"]=op;c["seq"]=match_game.next_seq[seat]
	return bool(match_game.submit(seat,c).ok)
func human(op:String,fields:Dictionary={})->bool:
	if op=="ready":return start_wave()
	return submit(0,op,fields)
func start_wave()->bool:
	if match_game==null or match_game.finished or match_game.game.phase!="build":return false
	if not submit(0,"ready"):return false
	for i in range(1,size):
		for kind in ["edge","focus","stride"]:submit(i,"equip",{"kind":kind})
		submit(i,"ready")
	match_game.advance_tick()
	return match_game.game.phase=="wave"
func step()->void:
	if match_game==null or match_game.finished or match_game.game.phase!="wave":return
	var b:=match_game.game
	if match_game.tick%9==0:
		for i in range(1,size):
			var s:=b.seat_state(i)
			# AI allies hold distinct positions along the real road, rather
			# than autowinning by chasing every enemy across the whole map.
			var anchor:=Vector2i(b.path[mini(b.path.size()-3,roundi(float(b.path.size()-1)*float(i)/float(size)))])
			var target:Dictionary={}
			for e in b.enemies:
				if e.hp<=0 or b.point(e).distance_to(Vector2(anchor))>3.0:continue
				if target.is_empty() or e.progress>target.progress:target=e
			if s.move_cd<=0 and s.cell!=[anchor.x,anchor.y]:submit(i,"move",{"x":anchor.x,"y":anchor.y})
			if not target.is_empty() and s.skill_cd<=0:
				var cell:=Vector2i(b.point(target).round())
				submit(i,"cast",{"x":cell.x,"y":cell.y})
	match_game.advance_tick()
func frame()->Dictionary:return match_game.frame(0) if match_game!=null else {}

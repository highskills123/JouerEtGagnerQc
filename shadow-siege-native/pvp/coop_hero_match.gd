class_name SiegeCoopHeroMatch
extends RefCounted
## Server-owned fixed-tick custom match. No client result, gold, XP, owner,
## or clock values are accepted. Seat is supplied by authenticated transport.
const TICK_RATE:int=30
const BUILD_TICKS:int=45*TICK_RATE
const MAX_TICKS:int=600*TICK_RATE
const ACTIONS_PER_TICK:int=4
const FIELDS:Dictionary={"move":["seq","op","x","y"],"cast":["seq","op","x","y"],"equip":["seq","op","kind"],"ready":["seq","op"]}
var game:SiegeCoopHeroDefenseBattle
var next_seq:Array[int]=[]
var last_tick:Array[int]=[]
var count:Array[int]=[]
var ready:Dictionary={}
var tick:int=0
var build_left:int=BUILD_TICKS
var finished:bool=false
var result:Dictionary={}
func _init(catalog:Dictionary,heroes:Array[String],heroic:bool=false)->void:
	game=SiegeCoopHeroDefenseBattle.new(catalog,heroes,heroic)
	for i in range(game.team_size):next_seq.append(0);last_tick.append(-1);count.append(0)
	if game.team_size==0:finish("invalid_roster")
func reject(reason:String)->Dictionary:return {"ok":false,"reason":reason}
func exact_int(v:Variant,lo:int,hi:int)->bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and v>=lo and v<=hi
func submit(seat:int,message:Variant)->Dictionary:
	if finished or not game.valid_seat(seat):return reject("closed")
	if not message is Dictionary or not message.get("op") is String or not FIELDS.has(message.op):return reject("bad_command")
	var fields:Array=FIELDS[message.op]
	if message.size()!=fields.size() or not fields.all(func(key):return message.has(key)):return reject("bad_fields")
	if not exact_int(message.seq,0,MAX_TICKS*ACTIONS_PER_TICK) or int(message.seq)!=next_seq[seat]:return reject("sequence")
	if last_tick[seat]!=tick:last_tick[seat]=tick;count[seat]=0
	if count[seat]>=ACTIONS_PER_TICK:return reject("rate")
	count[seat]+=1;next_seq[seat]+=1
	var ok:=false
	match message.op:
		"ready":
			ok=game.phase=="build" and not ready.has(seat)
			if ok:ready[seat]=true
		"equip":
			ok=not ready.has(seat) and message.kind is String and game.seat_equip(seat,message.kind)
		"move","cast":
			var extent:=game.board_extent()
			if exact_int(message.x,0,extent.x-1) and exact_int(message.y,0,extent.y-1):
				var cell:=Vector2i(int(message.x),int(message.y))
				if message.op=="cast":ok=game.seat_cast(seat,cell)
				elif not ready.has(seat):ok=game.seat_move(seat,cell)
	return {"ok":ok,"seq":next_seq[seat],"reason":"" if ok else "illegal_action"}
func advance_tick()->void:
	if finished:return
	tick+=1
	if tick>=MAX_TICKS:finish("timeout");return
	if game.phase=="build":
		game.tick_fx(1.0/TICK_RATE);game.advance_extra_visuals(1.0/TICK_RATE)
		build_left=maxi(0,build_left-1)
		if build_left==0 or ready.size()==game.team_size:
			ready.clear()
			if not game.begin_wave():finish("invalid_state")
		return
	game.step(1.0/TICK_RATE)
	if game.phase in ["won","lost"]:finish("battle_complete")
	elif game.phase=="build":ready.clear();build_left=BUILD_TICKS
func finish(reason:String)->void:
	if finished:return
	finished=true
	result={"won":game.phase=="won","reason":reason,"size":game.team_size,"heroic":game.heroic,"waves":game.wave if game.phase=="won" else maxi(0,game.wave-1),"lives":game.lives,"max_lives":game.max_lives,"kills":game.kills,"level":game.hero_level,"elapsed":game.elapsed}
func frame(seat:int)->Dictionary:
	if not game.valid_seat(seat):return {}
	var f:=game.projection(seat)
	f["seq"]=next_seq[seat];f["tick"]=tick;f["build_left"]=build_left;f["ready"]=[]
	for i in range(game.team_size):f.ready.append(ready.has(i))
	if finished:f["result"]=result.duplicate(true)
	return f

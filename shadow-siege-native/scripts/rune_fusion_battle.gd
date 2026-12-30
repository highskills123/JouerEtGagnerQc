class_name SiegeRuneFusionBattle
extends SiegeRuneDraftBattle
## Optional offline custom ruleset. Draft ordinary guardians, then merge
## pairs of equal neighboring guardians to forge a higher tier. No real
## money, no ranked, daily, or normal Rune Draft record mutations.
const SPIRE_RANGE_PADS:Array[Vector2i]=[Vector2i(2,4),Vector2i(6,7)]
const SPIRE_SWIFT_PADS:Array[Vector2i]=[Vector2i(3,10),Vector2i(6,12)]
const SPIRE_GUARD:String="spireguard"
var spire_guards_spawned:int=0
var spire_guard_renewals:int=0
var astral_spire:bool=false
var fused_count:int=0
var last_fusion:Dictionary={}
func _init(catalog:Dictionary,seed_id:int=1,hard:bool=false,spire:bool=false)->void:
	super(catalog,seed_id,hard)
	astral_spire=spire
	map.name="Astral Spire" if spire else "Runeforge Fusion"
	gold=650
	guardian_capacity=12 if hard else 16
	# A different real connected route creates narrower merge neighborhoods
	# and more turns than classic Draft, not merely a new background.
	var cells:=spire_route() if spire else fusion_route()
	path.clear();path_cells.clear();map.path=[];alternate_path.clear()
	for p in cells:path.append(Vector2(p));path_cells[p]=true;map.path.append([p.x,p.y])
	hero_cell=path[-1]
	map.scale=(2.42 if hard else 1.36) if spire else (2.18 if hard else 1.15)
	difficulty.speed=(1.36 if hard else 1.04) if spire else (1.32 if hard else 1.0)
	if spire:
		# Real void/battlement perimeter cells are excluded from placement.
		blocked_cells.clear()
		for y in range(16):
			for x in range(10):
				var p:=Vector2i(x,y)
				if (x in [0,9] or y in [0,15]) and not path_cells.has(p):blocked_cells[p]=true
		# Two visibly distinct tactical rune families; actual engine
		# range and interval functions use these exact same values.
		terrain_ranges.clear();terrain_intervals.clear()
		for cell in SPIRE_RANGE_PADS:terrain_ranges[cell]=1.10
		for cell in SPIRE_SWIFT_PADS:terrain_intervals[cell]=0.90
		# Local-only elite, never inserted into the global enemy catalog
		# or ranked queues. Real shield once restored after being wounded.
		data.enemies[SPIRE_GUARD]={"name":"Starbound Sentinel","hp":124,"speed":.94,"bounty":38,"color":"#b8a7ff","symbol":"✦","leak":2,"shield":68,"armor":.12}
		for wave_index in [2,4,6]:
			var planned:Array=map.waveQueues[wave_index]
			var index:=planned.find("shield")
			if index>=0:planned[index]=SPIRE_GUARD
func spawn(kind:String,lane:int=-1)->void:
	super(kind,lane)
	if astral_spire and kind==SPIRE_GUARD:spire_guards_spawned+=1
func step(dt:float)->void:
	super(dt)
	if not astral_spire or phase!="wave":return
	for e in enemies:
		if e.type!=SPIRE_GUARD or e.hp<=0 or e.shield>0 or float(e.hp)>.55*float(e.max_hp) or e.get("spire_recharged",false):continue
		e.spire_recharged=true
		e.shield=float(e.max_shield)*.45
		spire_guard_renewals+=1
		add_fx(point(e),point(e),Color("#c5b5ff"),"spire_guard_recharge",.6,.72)
func spire_pad_kind(cell:Vector2i)->String:
	if not astral_spire:return ""
	if cell in SPIRE_RANGE_PADS:return "range"
	if cell in SPIRE_SWIFT_PADS:return "swift"
	return ""
func spire_pad_caption(cell:Vector2i)->String:
	match spire_pad_kind(cell):
		"range":return "ASTRAL WELL • +10% RANGE"
		"swift":return "SWIFT RUNE • 10% SHORTER ATTACK INTERVAL"
	return ""
func board_extent()->Vector2i:return Vector2i(10,16) if astral_spire else super()
func record_key()->String:return "fusion:"+("spire:" if astral_spire else "")+("heroic" if heroic else "story")
static func spire_route()->Array[Vector2i]:
	var cells:Array[Vector2i]=[]
	for y in range(3):cells.append(Vector2i(4,y))
	for x in range(3,0,-1):cells.append(Vector2i(x,2))
	for y in range(3,6):cells.append(Vector2i(1,y))
	for x in range(2,9):cells.append(Vector2i(x,5))
	for y in range(6,9):cells.append(Vector2i(8,y))
	for x in range(7,1,-1):cells.append(Vector2i(x,8))
	for y in range(9,12):cells.append(Vector2i(2,y))
	for x in range(3,9):cells.append(Vector2i(x,11))
	for y in range(12,15):cells.append(Vector2i(8,y))
	for x in range(7,4,-1):cells.append(Vector2i(x,14))
	cells.append(Vector2i(5,15))
	return cells
static func fusion_route()->Array[Vector2i]:
	var cells:Array[Vector2i]=[]
	for x in range(4):cells.append(Vector2i(x,4))
	for y in range(5,9):cells.append(Vector2i(3,y))
	for x in range(4,8):cells.append(Vector2i(x,8))
	for y in range(7,0,-1):cells.append(Vector2i(7,y))
	for x in range(8,12):cells.append(Vector2i(x,1))
	for y in range(2,8):cells.append(Vector2i(11,y))
	for x in range(12,16):cells.append(Vector2i(x,7))
	return cells
func upgrade_price_for_tower(_t:Dictionary)->int:return -1
func upgrade(_cell:Vector2i)->bool:return false
func can_fuse(anchor:Vector2i,donor:Vector2i)->bool:
	if phase!="build" or anchor==donor or absi(anchor.x-donor.x)+absi(anchor.y-donor.y)!=1:return false
	var a:=tower_at(anchor);var b:=tower_at(donor)
	if a.is_empty() or b.is_empty() or int(a.id)==int(b.id):return false
	return a.type==b.type and int(a.level)==int(b.level) and int(a.level) in range(1,5)
func fusion_neighbors(anchor:Vector2i)->Array[Vector2i]:
	var cells:Array[Vector2i]=[]
	for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		var donor:Vector2i=anchor+offset
		if can_fuse(anchor,donor):cells.append(donor)
	return cells
# Pure tactical comparison of the actual two towers against the
# hypothetical surviving anchor. Cells refer to route samples, not DPS.
func fusion_preview(anchor:Vector2i,donor:Vector2i)->Dictionary:
	if not can_fuse(anchor,donor):return {}
	var a:=tower_at(anchor);var d:=tower_at(donor)
	var upgraded:=a.duplicate(true);upgraded.level=int(a.level)+1;upgraded.weave=0.0
	var before_range:=guardian_range(a);var donor_range:=guardian_range(d);var after_range:=guardian_range(upgraded)
	var old_cells:=0;var new_cells:=0;var gained:Array[Vector2i]=[];var lost:Array[Vector2i]=[]
	for cell in path:
		var prior:=Vector2(anchor).distance_to(cell)<=before_range or Vector2(donor).distance_to(cell)<=donor_range
		var after:=Vector2(anchor).distance_to(cell)<=after_range
		if prior:old_cells+=1
		if after:new_cells+=1
		if prior and not after:lost.append(Vector2i(cell))
		if after and not prior:gained.append(Vector2i(cell))
	return {"tier":int(upgraded.level),"range_before":before_range,"range_after":after_range,"before_cells":old_cells,"after_cells":new_cells,"gained":gained,"lost":lost}
func fuse(anchor:Vector2i,donor:Vector2i)->bool:
	if not can_fuse(anchor,donor):return false
	var a:=tower_at(anchor);var b:=tower_at(donor)
	var consumed_id:=int(b.id)
	# Both paid purchases remain included in the surviving guardian's
	# invested cost. Selling later retains the ordinary 60% refund rate.
	a.level=int(a.level)+1
	a.spent=int(a.spent)+int(b.spent)
	a.cooldown=0.0;a.time_lock=0.0;a.weave=0.0;a.moon_target=-1;a.moon_hits=0
	towers.erase(b);guardian_cues.erase(consumed_id);draft_casts.erase(consumed_id)
	record_guardian_cue(int(a.id),"upgrade");combat_sound.emit("guardian_upgrade")
	fused_count+=1
	last_fusion={"serial":fused_count,"anchor":anchor,"donor":donor,"tier":int(a.level)}
	changed.emit();return true

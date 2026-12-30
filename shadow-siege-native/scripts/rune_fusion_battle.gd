class_name SiegeRuneFusionBattle
extends SiegeRuneDraftBattle
## Optional offline custom ruleset. Draft ordinary guardians, then merge
## pairs of equal neighboring guardians to forge a higher tier. No real
## money, no ranked, daily, or normal Rune Draft record mutations.
var fused_count:int=0
var last_fusion:Dictionary={}
func _init(catalog:Dictionary,seed_id:int=1,hard:bool=false)->void:
	super(catalog,seed_id,hard)
	map.name="Runeforge Fusion"
	gold=650
	guardian_capacity=12 if hard else 16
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

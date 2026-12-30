extends Control
signal tile_chosen(cell: Vector2i)
var battle: SiegeBattle
var atlas_enemy: Texture2D = preload("res://assets/td-enemy-atlas.svg")
const RIFT_DUELIST_IDLE=preload("res://assets/rift-duelist-walk-0.webp")
var RIFT_DUELIST_WALK:Array[Texture2D]:
	get:return enemy_pose_family("riftduelist")
const WISP_FLOAT_IDLE=preload("res://assets/wisp-float-0.webp")
var WISP_FLOAT:Array[Texture2D]:
	get:return enemy_pose_family("swift")
const SCARAB_WALK_IDLE=preload("res://assets/scarab-walk-0.webp")
var SCARAB_WALK:Array[Texture2D]:
	get:return enemy_pose_family("scarab")
const BINDER_FLOAT_IDLE=preload("res://assets/binder-float-0.webp")
var BINDER_FLOAT:Array[Texture2D]:
	get:return enemy_pose_family("binder")
const OPAL_FLOAT_IDLE=preload("res://assets/opal-float-0.webp")
var OPAL_FLOAT:Array[Texture2D]:
	get:return enemy_pose_family("opal")
const SHAMAN_WALK_IDLE=preload("res://assets/shaman-walk-0.webp")
var SHAMAN_WALK:Array[Texture2D]:
	get:return enemy_pose_family("healer")
const SHADOW_WALK_IDLE=preload("res://assets/shadow-walk-0.webp")
var SHADOW_WALK:Array[Texture2D]:
	get:return enemy_pose_family("scout")
const ONI_WALK_IDLE=preload("res://assets/oni-walk-0.webp")
var ONI_WALK:Array[Texture2D]:
	get:return enemy_pose_family("armor")
const SENTINEL_WALK_IDLE=preload("res://assets/sentinel-walk-0.webp")
var SENTINEL_WALK:Array[Texture2D]:
	get:return enemy_pose_family("shield")
const SENTINEL_UNWARDED_WALK_IDLE=preload("res://assets/sentinel-unwarded-0.webp")
var SENTINEL_UNWARDED_WALK:Array[Texture2D]:
	get:return enemy_pose_family("shield_unwarded")
const TITAN_WALK_IDLE=preload("res://assets/obsidian-titan-walk-0.webp")
const WARDEN_FLOAT_IDLE=preload("res://assets/lantern-warden-float-0.webp")
const HOUND_WALK_IDLE=preload("res://assets/eclipse-hound-walk-0.webp")
const PAINTED_ARCHIVIST=preload("res://assets/archivist-hd-0.webp")
const NULL_SCRIBE_IDLE=preload("res://assets/null-scribe-hd-0.webp")
const INK_SHADE_IDLE=preload("res://assets/ink-shade-hd-0.webp")
const RUNE_LEECH_IDLE=preload("res://assets/rune-leech-hd-0.webp")
var rune_leech_poses_reported:Dictionary={}
var rune_leech_link_reported:String=""
var ink_shade_poses_reported:Dictionary={}
var null_scribe_poses_reported:Dictionary={}
const ENEMY_POSE_PREFIX={"leech_action":"rune-leech-hd","ink_veil":"ink-shade-hd","nullscribe_action":"null-scribe-hd","archivist_charge":"archivist-hd","titan":"obsidian-titan-walk","titan_fractured":"obsidian-titan-fractured","warden":"lantern-warden-float","hound":"eclipse-hound-walk","riftduelist":"rift-duelist-walk","swift":"wisp-float","scarab":"scarab-walk","binder":"binder-float","opal":"opal-float","healer":"shaman-walk","scout":"shadow-walk","armor":"oni-walk","shield":"sentinel-walk","shield_unwarded":"sentinel-unwarded","monarch_charge":"monarch-charge","dragon_charge":"rime-charge","sphinx_charge":"sphinx-charge","mirror_charge":"mirror-manifest","husk":"mirror-husk-walk","jade_charge":"jade-sovereign-ritual","tempest_charge":"tempest-king-action","chronarch_charge":"chronarch-ritual","cog":"cog-revenant-walk","hourglass_action":"hourglass-sprite-action"}
const ENEMY_IDLE_TEXTURE={"leech_action":RUNE_LEECH_IDLE,"ink_veil":INK_SHADE_IDLE,"nullscribe_action":NULL_SCRIBE_IDLE,"archivist_charge":PAINTED_ARCHIVIST,"titan":TITAN_WALK_IDLE,"warden":WARDEN_FLOAT_IDLE,"hound":HOUND_WALK_IDLE,"riftduelist":RIFT_DUELIST_IDLE,"swift":WISP_FLOAT_IDLE,"scarab":SCARAB_WALK_IDLE,"binder":BINDER_FLOAT_IDLE,"opal":OPAL_FLOAT_IDLE,"healer":SHAMAN_WALK_IDLE,"scout":SHADOW_WALK_IDLE,"armor":ONI_WALK_IDLE,"shield":SENTINEL_WALK_IDLE,"shield_unwarded":SENTINEL_UNWARDED_WALK_IDLE}
const TEMPEST_KING_ART="res://assets/tempest-king-painted.webp"
var tempest_king_art:Texture2D
var planned_tempest_art:bool=false
var tempest_art_reported:bool=false
var tempest_poses_reported:Dictionary={}
func load_tempest_king_art()->Texture2D:
	if not tempest_king_art:tempest_king_art=load(TEMPEST_KING_ART)
	return tempest_king_art
static func tempest_king_portrait()->Texture2D:return load(TEMPEST_KING_ART)
const CHRONARCH_ART="res://assets/chronarch-painted.webp"
var chronarch_art:Texture2D
var planned_chronarch_art:bool=false
var chronarch_art_reported:bool=false
func load_chronarch_art()->Texture2D:
	if not chronarch_art:chronarch_art=load(CHRONARCH_ART)
	return chronarch_art
static func chronarch_portrait()->Texture2D:return load(CHRONARCH_ART)
const COG_ART="res://assets/cog-revenant-painted.webp"
var cog_art:Texture2D
var planned_cog_art:bool=false
var cog_art_reported:bool=false
func load_cog_art()->Texture2D:
	if not cog_art:cog_art=load(COG_ART)
	return cog_art
static func cog_portrait()->Texture2D:return load(COG_ART)
const HOURGLASS_ART="res://assets/hourglass-sprite-painted.webp"
var hourglass_art:Texture2D
var planned_hourglass_art:bool=false
var hourglass_art_reported:bool=false
func load_hourglass_art()->Texture2D:
	if not hourglass_art:hourglass_art=load(HOURGLASS_ART)
	return hourglass_art
static func hourglass_portrait()->Texture2D:return load(HOURGLASS_ART)


var dragon_breath_art:Texture2D
func load_dragon_breath_art()->Texture2D:
	if not dragon_breath_art:dragon_breath_art=load("res://assets/rime-breath-wave.webp")
	return dragon_breath_art
var monarch_ward_art:Texture2D
func load_monarch_ward_art()->Texture2D:
	if not monarch_ward_art:monarch_ward_art=load("res://assets/monarch-ward-sigil.webp")
	return monarch_ward_art
var enemy_pose_cache:Dictionary={}
var enemy_pose_partial:Dictionary={}
var planned_enemy_families:Array[String]=[]
var planned_enemy_wave:int=-1
var prewarm_elapsed:float=0.0
const ENEMY_PREWARM_INTERVAL:=0.075
func enemy_pose_family(kind:String)->Array[Texture2D]:
	if enemy_pose_cache.has(kind):return enemy_pose_cache[kind]
	var frames:Array[Texture2D]=enemy_pose_partial.get(kind,[] as Array[Texture2D])
	if not ENEMY_POSE_PREFIX.has(kind):return frames
	if frames.is_empty() and ENEMY_IDLE_TEXTURE.has(kind):frames.append(ENEMY_IDLE_TEXTURE[kind])
	while frames.size()<4:
		frames.append(load("res://assets/%s-%d.webp" % [ENEMY_POSE_PREFIX[kind],frames.size()]))
	enemy_pose_partial.erase(kind)
	enemy_pose_cache[kind]=frames
	return frames
func needed_enemy_families(queue:Array)->Array[String]:
	var families:Array[String]=[]
	for kind in queue:
		if ENEMY_POSE_PREFIX.has(kind) and not families.has(kind):families.append(kind)
		if kind=="titan" and not families.has("titan_fractured"):families.append("titan_fractured")
		if kind=="shield" and not families.has("shield_unwarded"):families.append("shield_unwarded")
		if kind=="archivist" and not families.has("archivist_charge"):families.append("archivist_charge")
		if kind=="nullscribe" and not families.has("nullscribe_action"):families.append("nullscribe_action")
		if kind=="ink" and not families.has("ink_veil"):families.append("ink_veil")
		if kind=="leech" and not families.has("leech_action"):families.append("leech_action")
		if kind=="monarch" and not families.has("monarch_charge"):families.append("monarch_charge")
		if kind=="rimedragon" and not families.has("dragon_charge"):families.append("dragon_charge")
		if kind=="sphinx" and not families.has("sphinx_charge"):families.append("sphinx_charge")
		if kind=="sovereign" and not families.has("jade_charge"):families.append("jade_charge")
		if kind=="tempest" and not families.has("tempest_charge"):families.append("tempest_charge")
		if kind=="chronarch" and not families.has("chronarch_charge"):families.append("chronarch_charge")
		if kind=="hourglass" and not families.has("hourglass_action"):families.append("hourglass_action")
		if (kind=="empress" or kind=="reflection") and not families.has("mirror_charge"):families.append("mirror_charge")
	return families
func missing_enemy_frames(queue:Array)->int:
	var missing:=0
	if "tempest" in queue and not tempest_king_art:missing+=1
	if "chronarch" in queue and not chronarch_art:missing+=1
	if "cog" in queue and not cog_art:missing+=1
	if "hourglass" in queue and not hourglass_art:missing+=1
	if "sovereign" in queue and not jade_sovereign_art:missing+=1
	if "sovereign" in queue and not jade_ritual_ring_art:missing+=1
	if "sovereign" in queue and not jade_ritual_break_art:missing+=1
	for kind in needed_mirror_art(queue):
		if not mirror_art_cache.has(kind):missing+=1
	for kind in needed_enemy_families(queue):
		if kind=="monarch_charge" and not monarch_ward_art:missing+=1
		if kind=="dragon_charge" and not dragon_breath_art:missing+=1
		if enemy_pose_cache.has(kind):continue
		var partial:Array=enemy_pose_partial.get(kind,[])
		missing+=4-maxi(1 if ENEMY_IDLE_TEXTURE.has(kind) else 0,partial.size())
	return missing
func prepare_enemy_wave(queue:Array)->void:
	if "tempest" in queue:load_tempest_king_art()
	if "chronarch" in queue:load_chronarch_art()
	if "cog" in queue:load_cog_art()
	if "hourglass" in queue:load_hourglass_art()
	if "sovereign" in queue:
		load_jade_sovereign_art();load_jade_ritual_ring();load_jade_ritual_break()
	for kind in needed_mirror_art(queue):mirror_art(kind)
	for kind in needed_enemy_families(queue):
		enemy_pose_family(kind)
		if kind=="monarch_charge":load_monarch_ward_art()
		if kind=="dragon_charge":load_dragon_breath_art()
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ENEMY_POSE_FAMILIES ",enemy_pose_cache.size())
# Preparation loads at most one additional animation texture per idle
# interval. Keep unfinished families separate from the public full-frame
# cache; an immediate Start Wave safely completes that same partial set.
func prewarm_enemy_step(dt:float)->void:
	if not battle or battle.phase!="build" or battle.wave>=int(battle.map.waves):return
	if planned_enemy_wave!=battle.wave+1:
		planned_enemy_wave=battle.wave+1
		planned_enemy_families=needed_enemy_families(battle.wave_queue(planned_enemy_wave))
		planned_mirror_art=needed_mirror_art(battle.wave_queue(planned_enemy_wave))
		planned_jade_art="sovereign" in battle.wave_queue(planned_enemy_wave)
		planned_tempest_art="tempest" in battle.wave_queue(planned_enemy_wave)
		planned_chronarch_art="chronarch" in battle.wave_queue(planned_enemy_wave)
		planned_cog_art="cog" in battle.wave_queue(planned_enemy_wave)
		planned_hourglass_art="hourglass" in battle.wave_queue(planned_enemy_wave)
		prewarm_elapsed=0.0
	prewarm_elapsed+=dt
	if prewarm_elapsed<ENEMY_PREWARM_INTERVAL:return
	prewarm_elapsed=0.0
	if planned_tempest_art and not tempest_king_art:
		load_tempest_king_art();return
	if planned_chronarch_art and not chronarch_art:
		load_chronarch_art();return
	if planned_cog_art and not cog_art:
		load_cog_art();return
	if planned_hourglass_art and not hourglass_art:
		load_hourglass_art();return
	if planned_jade_art and not jade_sovereign_art:
		load_jade_sovereign_art();return
	if planned_jade_art and not jade_ritual_ring_art:
		load_jade_ritual_ring();return
	if planned_jade_art and not jade_ritual_break_art:
		load_jade_ritual_break();return
	for kind in planned_mirror_art:
		if not mirror_art_cache.has(kind):
			mirror_art(kind);return
	for kind in planned_enemy_families:
		if enemy_pose_cache.has(kind):
			if kind=="monarch_charge" and not monarch_ward_art:
				load_monarch_ward_art();break
			if kind=="dragon_charge" and not dragon_breath_art:
				load_dragon_breath_art();break
			continue
		var frames:Array[Texture2D]=enemy_pose_partial.get(kind,[] as Array[Texture2D])
		if frames.is_empty() and ENEMY_IDLE_TEXTURE.has(kind):frames.append(ENEMY_IDLE_TEXTURE[kind])
		frames.append(load("res://assets/%s-%d.webp" % [ENEMY_POSE_PREFIX[kind],frames.size()]))
		if frames.size()==4:
			enemy_pose_cache[kind]=frames
			enemy_pose_partial.erase(kind)
		else:enemy_pose_partial[kind]=frames
		break

var unwarded_frames_reported:Dictionary={}
const PAINTED_SHADOW=preload("res://assets/shadow-painted.webp")
const PAINTED_MATRIARCH=preload("res://assets/astral-matriarch-painted.webp")
const PAINTED_ORACLE=preload("res://assets/prism-oracle-painted.webp")
const ORACLE_SEAL_ART=preload("res://assets/threefold-seal-sigil.webp")
var oracle_seal_reported:bool=false
func oracle_seal_texture(e:Dictionary)->Texture2D:
	if e.get("type","")!="prismoracle" or float(e.get("oracle_charge",0.0))<=0:return null
	return ORACLE_SEAL_ART
func draw_oracle_seal(pos:Vector2,e:Dictionary,enemy_size:float)->void:
	var art:=oracle_seal_texture(e)
	if not art:return
	var left:=clampf(float(e.oracle_charge)/2.8,0.0,1.0)
	var extent:=enemy_size*(1.7+(1.0-left)*0.55)
	var colors:=[Color("#edc6ff"),Color("#a8eaff"),Color("#ffdc91")]
	var ink:Color=colors[clampi(int(e.boss_phase)-1,0,2)]
	draw_set_transform(pos,(1.0-left)*0.80)
	draw_texture_rect(art,Rect2(-Vector2.ONE*extent*0.5,Vector2.ONE*extent),false,Color(1,1,1,0.58))
	draw_set_transform(Vector2.ZERO)
	draw_arc(pos,extent*0.49,-PI/2,-PI/2+TAU*left,36,ink,5,true)
	if not oracle_seal_reported and OS.is_debug_build() and OS.has_feature("android"):
		oracle_seal_reported=true
		print("SS_NATIVE_PAINTED_ORACLE_SEAL ",art.get_width())
const OPAL_RIDDLE_ART=preload("res://assets/opal-riddle-sigil.webp")
var opal_riddle_reported:bool=false
func opal_riddle_texture(e:Dictionary)->Texture2D:
	if e.get("type","")!="sphinx" or float(e.get("sphinx_charge",0.0))<=0:return null
	return OPAL_RIDDLE_ART
func draw_opal_riddle(pos:Vector2,e:Dictionary,enemy_size:float)->void:
	var art:=opal_riddle_texture(e)
	if not art:return
	var left:=clampf(float(e.sphinx_charge)/2.6,0.0,1.0)
	var extent:=enemy_size*(1.55+(1.0-left)*0.45)
	draw_set_transform(pos,(1.0-left)*0.65)
	draw_texture_rect(art,Rect2(-Vector2.ONE*extent*0.5,Vector2.ONE*extent),false,Color(1,1,1,0.64))
	draw_set_transform(Vector2.ZERO)
	draw_arc(pos,extent*0.49,-PI/2,-PI/2+TAU*left,36,Color("#f3d8ff"),4,true)
	if not opal_riddle_reported and OS.is_debug_build() and OS.has_feature("android"):
		opal_riddle_reported=true
		print("SS_NATIVE_PAINTED_OPAL_RIDDLE ",art.get_width())
var sphinx_resolution_reported:Dictionary={}
func draw_sphinx_resolution(at:Vector2,fx:Dictionary,unit:float,alpha:float)->void:
	var age:=1.0-alpha
	var raised:bool=fx.kind=="sphinx_ward_raise"
	var extent:=unit*(0.65+age*0.85)*2.0
	var tint:=Color("#d3c0ff") if raised else Color("#ffe1a1")
	draw_set_transform(at,age*(0.60 if raised else -0.75))
	draw_texture_rect(OPAL_RIDDLE_ART,Rect2(-Vector2.ONE*extent*0.5,Vector2.ONE*extent),false,Color(tint,alpha*0.70))
	draw_set_transform(Vector2.ZERO)
	draw_arc(at,extent*0.42,0,TAU,28,Color(tint,alpha*.84),2.7,true)
	if not raised:draw_impact_sparks(at,unit*.8,alpha,tint,19,8)
	else:
		var gain:=roundi(float(fx.get("shield_gain",0.0)))
		if gain>0:
			var label:="+%d shield" % gain
			var font:=get_theme_default_font()
			var width:=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
			var pos:=at+Vector2(-width*.5,-unit*(0.55+age*.35))
			pos.x=clampf(pos.x,4.0,maxf(4.0,size.x-width-4.0));pos.y=maxf(17.0,pos.y)
			draw_string_outline(font,pos,label,HORIZONTAL_ALIGNMENT_LEFT,-1,17,4,Color(0.08,0.04,0.13,alpha))
			draw_string(font,pos,label,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#e6d6ff",alpha))
	if not sphinx_resolution_reported.has(fx.kind) and OS.is_debug_build() and OS.has_feature("android"):
		sphinx_resolution_reported[fx.kind]=true
		print("SS_NATIVE_SPHINX_RESOLUTION ",fx.kind," ",fx.get("shield_gain",0.0))
const PAINTED_SPHINX=preload("res://assets/opal-sphinx-painted.webp")
var sphinx_charge_reported:Dictionary={}
func sphinx_charge_pose(e:Dictionary)->int:
	if e.get("type","")!="sphinx" or float(e.get("sphinx_charge",0.0))<=0.0:return -1
	return clampi(floori((1.0-clampf(float(e.sphinx_charge)/2.6,0.0,1.0))*4.0),0,3)
func sphinx_charge_texture(e:Dictionary)->Texture2D:
	var pose:=sphinx_charge_pose(e)
	return PAINTED_SPHINX if pose<0 else enemy_pose_family("sphinx_charge")[pose]
func draw_sphinx_charge(e:Dictionary,pos:Vector2,extent:float,tint:Color)->void:
	var pose:=sphinx_charge_pose(e)
	var art:=sphinx_charge_texture(e)
	var drawn_extent:=extent
	var at:=pos
	if pose>=0:
		var cell:=battle.point(e)
		drawn_extent=extent*(1.05 if cell.x<0.5 or cell.x>8.5 or cell.y<0.5 or cell.y>6.5 else 1.14)
		at=grounded_art_center(pos,extent,drawn_extent)+Vector2(0,drawn_extent*0.042)
		if not sphinx_charge_reported.has(pose) and OS.is_debug_build() and OS.has_feature("android"):
			sphinx_charge_reported[pose]=true
			print("SS_NATIVE_SPHINX_CHARGE_FRAME ",pose," ",art.get_width())
	draw_texture_rect(art,Rect2(at-Vector2.ONE*drawn_extent/2,Vector2.ONE*drawn_extent),false,tint)
const PAINTED_VOID_LORD=preload("res://assets/void-lord-painted.webp")
# Premium mirror art stays off the global preload list. Actual Codex
# rows request it only when the guide is built, and the battle retains just the
# textures needed by its real queue (including genuine summoned foes).
const MIRROR_RUNTIME_ART={"empress":"res://assets/mirror-empress-painted.webp","reflection":"res://assets/crown-reflection-painted.webp","husk":"res://assets/mirror-husk-painted.webp","splinter":"res://assets/mirror-splinter-painted.webp","mirror_split":"res://assets/mirror-split-painted.webp"}
var mirror_art_cache:Dictionary={}
var planned_mirror_art:Array[String]=[]
const JADE_SOVEREIGN_ART="res://assets/jade-sovereign-painted.webp"
var jade_sovereign_art:Texture2D
const JADE_RITUAL_RING_ART="res://assets/jade-ritual-ring-painted.webp"
var jade_ritual_ring_art:Texture2D
const JADE_RITUAL_BREAK_ART="res://assets/jade-ritual-break-painted.webp"
var jade_ritual_break_art:Texture2D
var jade_ritual_break_reported:=false
func load_jade_ritual_break()->Texture2D:
	if not jade_ritual_break_art:jade_ritual_break_art=load(JADE_RITUAL_BREAK_ART)
	return jade_ritual_break_art
func jade_ritual_break_extent(unit:float,alpha:float)->float:
	return unit*(1.6+1.7*(1.0-clampf(alpha,0.0,1.0)))
func draw_jade_ritual_break(at:Vector2,unit:float,alpha:float)->void:
	var diameter:=jade_ritual_break_extent(unit,alpha)
	draw_set_transform(at,-(1.0-alpha)*.35)
	draw_texture_rect(load_jade_ritual_break(),Rect2(-Vector2.ONE*diameter*.5,Vector2.ONE*diameter),false,Color(1,1,.95,alpha))
	draw_set_transform(Vector2.ZERO)
	if not jade_ritual_break_reported and OS.is_debug_build() and OS.has_feature("android"):
		jade_ritual_break_reported=true
		print("SS_NATIVE_PAINTED_JADE_RITUAL_BREAK ",jade_ritual_break_art.get_width()," ",battle.jade_rituals_broken)

var jade_ring_reported:=false
var jade_heal_reported:=false
func load_jade_ritual_ring()->Texture2D:
	if not jade_ritual_ring_art:jade_ritual_ring_art=load(JADE_RITUAL_RING_ART)
	return jade_ritual_ring_art
func jade_ritual_ring_parameters(e:Dictionary,unit:float)->Dictionary:
	var left:=float(e.get("jade_charge",0.0))
	if e.type!="sovereign" or e.hp<=0 or left<=0.0:return {}
	var progress:=1.0-clampf(left/2.6,0.0,1.0)
	return {"position":center(battle.point(e)),"extent":unit*(2.15+.7*progress),"angle":progress*TAU*.45,"alpha":.45+.35*progress}
func draw_jade_ritual_ring(e:Dictionary,unit:float)->void:
	var data:=jade_ritual_ring_parameters(e,unit)
	if data.is_empty():return
	var art:=load_jade_ritual_ring()
	var extent:float=data.extent
	draw_set_transform(data.position,data.angle)
	draw_texture_rect(art,Rect2(-Vector2.ONE*extent*.5,Vector2.ONE*extent),false,Color(1,1,1,data.alpha))
	draw_set_transform(Vector2.ZERO)
	if not jade_ring_reported and OS.is_debug_build() and OS.has_feature("android"):
		jade_ring_reported=true
		print("SS_NATIVE_PAINTED_JADE_RITUAL_RING ",art.get_width()," ",e.id)
func draw_jade_ritual_heal(at:Vector2,unit:float,alpha:float)->void:
	var diameter:=unit*(1.8+(1.0-alpha)*1.55)
	draw_set_transform(at,(1.0-alpha)*.5)
	draw_texture_rect(load_jade_ritual_ring(),Rect2(-Vector2.ONE*diameter*.5,Vector2.ONE*diameter),false,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)
	if not jade_heal_reported and OS.is_debug_build() and OS.has_feature("android"):
		jade_heal_reported=true
		print("SS_NATIVE_PAINTED_JADE_RITUAL_HEAL ",jade_ritual_ring_art.get_width())
var planned_jade_art:=false
var jade_sovereign_reported:=false
var jade_ritual_reported:Dictionary={}
func jade_ritual_pose(e:Dictionary)->int:
	var left:=float(e.get("jade_charge",0.0))
	if e.type!="sovereign" or left<=0.0:return -1
	return clampi(floori((1.0-clampf(left/2.6,0.0,1.0))*4.0),0,3)
func jade_ritual_texture(e:Dictionary)->Texture2D:
	var pose:=jade_ritual_pose(e)
	if pose<0:return load_jade_sovereign_art()
	var frames:=enemy_pose_family("jade_charge")
	return frames[pose]
func draw_jade_ritual(e:Dictionary,pos:Vector2,extent:float,hit_tint:Color)->void:
	var pose:=jade_ritual_pose(e)
	var art:=jade_ritual_texture(e)
	draw_texture_rect(art,Rect2(pos-Vector2.ONE*extent*.5,Vector2.ONE*extent),false,hit_tint)
	if pose>=0 and not jade_ritual_reported.has(pose) and OS.is_debug_build() and OS.has_feature("android"):
		jade_ritual_reported[pose]=true
		print("SS_NATIVE_JADE_RITUAL_FRAME ",pose," ",art.get_width())

static func jade_sovereign_portrait()->Texture2D:
	return load(JADE_SOVEREIGN_ART)
func load_jade_sovereign_art()->Texture2D:
	if not jade_sovereign_art:jade_sovereign_art=jade_sovereign_portrait()
	return jade_sovereign_art
static func mirror_portrait(kind:String)->Texture2D:
	return load(MIRROR_RUNTIME_ART[kind]) if MIRROR_RUNTIME_ART.has(kind) else null
func mirror_art(kind:String)->Texture2D:
	if not mirror_art_cache.has(kind):mirror_art_cache[kind]=mirror_portrait(kind)
	return mirror_art_cache[kind]
func needed_mirror_art(queue:Array)->Array[String]:
	var result:Array[String]=[]
	for kind in queue:
		if MIRROR_RUNTIME_ART.has(kind) and not result.has(kind):result.append(kind)
		if kind=="empress" and not result.has("reflection"):result.append("reflection")
		if kind=="husk":
			if not result.has("splinter"):result.append("splinter")
			if not result.has("mirror_split"):result.append("mirror_split")
	return result

var mirror_empress_reported:bool=false
var mirror_manifest_reported:Dictionary={}
func mirror_manifest_pose(e:Dictionary)->int:
	if e.get("type","")!="empress" or int(e.get("boss_phase",0))!=1:return -1
	var remaining:=float(e.get("mirror_manifest_time",0.0))
	return clampi(floori((1.0-clampf(remaining/SiegeBattle.MIRROR_MANIFEST_TIME,0.0,1.0))*4.0),0,3)
func mirror_manifest_texture(e:Dictionary)->Texture2D:
	var pose:=mirror_manifest_pose(e)
	return mirror_art("empress") if pose<0 else enemy_pose_family("mirror_charge")[pose]
func draw_mirror_manifest(e:Dictionary,pos:Vector2,extent:float,tint:Color)->void:
	var pose:=mirror_manifest_pose(e)
	var art:=mirror_manifest_texture(e)
	if art==null:return
	if pose>=0 and not mirror_manifest_reported.has(pose) and OS.is_debug_build() and OS.has_feature("android"):
		mirror_manifest_reported[pose]=true
		print("SS_NATIVE_MIRROR_MANIFEST_FRAME ",pose," ",art.get_width())
	draw_texture_rect(art,Rect2(pos-Vector2.ONE*extent/2,Vector2.ONE*extent),false,tint)

var crown_reflection_reported:bool=false
var mirror_husk_reported:bool=false
var mirror_husk_walk_reported:Dictionary={}
var mirror_splinter_reported:bool=false
var void_lord_reported:bool=false

const PAINTED_RIME_DRAGON=preload("res://assets/rime-dragon-painted.webp")
var dragon_charge_reported:Dictionary={}
func dragon_charge_pose(e:Dictionary)->int:
	if e.get("type","")!="rimedragon" or float(e.get("dragon_charge",0.0))<=0.0:return -1
	return clampi(floori((1.0-clampf(float(e.dragon_charge)/3.0,0.0,1.0))*4.0),0,3)
func dragon_charge_texture(e:Dictionary)->Texture2D:
	var pose:=dragon_charge_pose(e)
	return PAINTED_RIME_DRAGON if pose<0 else enemy_pose_family("dragon_charge")[pose]
func draw_dragon_charge(e:Dictionary,pos:Vector2,extent:float,tint:Color)->void:
	var pose:=dragon_charge_pose(e)
	var art:=dragon_charge_texture(e)
	var drawn_extent:=extent
	var at:=pos
	if pose>=0:
		var cell:=battle.point(e)
		drawn_extent=extent*(1.08 if cell.x<0.5 or cell.x>8.5 or cell.y<0.5 or cell.y>6.5 else 1.18)
		at=grounded_art_center(pos,extent,drawn_extent)+Vector2(0,drawn_extent*0.042)
		if not dragon_charge_reported.has(pose) and OS.is_debug_build() and OS.has_feature("android"):
			dragon_charge_reported[pose]=true
			print("SS_NATIVE_RIME_CHARGE_FRAME ",pose," ",art.get_width())
	draw_texture_rect(art,Rect2(at-Vector2.ONE*drawn_extent/2,Vector2.ONE*drawn_extent),false,tint)
const PAINTED_MONARCH=preload("res://assets/monarch-painted.webp")
var monarch_ward_reported:bool=false
func monarch_ward_texture(e:Dictionary)->Texture2D:
	if e.get("type","")!="monarch" or float(e.get("crystal_charge",0.0))<=0:return null
	return load_monarch_ward_art()
func draw_monarch_ward(at:Vector2,e:Dictionary,enemy_size:float)->void:
	var art:=monarch_ward_texture(e)
	if not art:return
	var left:=clampf(float(e.crystal_charge)/3.4,0.0,1.0)
	var extent:=enemy_size*(1.85+(1.0-left)*0.40)
	draw_set_transform(at,(1.0-left)*0.85)
	draw_texture_rect(art,Rect2(-Vector2.ONE*extent*0.5,Vector2.ONE*extent),false,Color(1,1,1,0.47 if visual_quality=="balanced" else 0.64))
	draw_set_transform(Vector2.ZERO)
	draw_arc(at,enemy_size*0.78,-PI/2,-PI/2+TAU*left,36,Color("#a9fff1"),5,true)
	if not monarch_ward_reported and OS.is_debug_build() and OS.has_feature("android"):
		monarch_ward_reported=true
		print("SS_NATIVE_MONARCH_WARD_ART ",art.get_width())
var monarch_charge_reported:Dictionary={}
func monarch_charge_pose(e:Dictionary)->int:
	if e.get("type","")!="monarch" or float(e.get("crystal_charge",0.0))<=0.0:return -1
	return clampi(floori((1.0-clampf(float(e.crystal_charge)/3.4,0.0,1.0))*4.0),0,3)
func monarch_charge_texture(e:Dictionary)->Texture2D:
	var pose:=monarch_charge_pose(e)
	return PAINTED_MONARCH if pose<0 else enemy_pose_family("monarch_charge")[pose]
func draw_monarch_charge(e:Dictionary,pos:Vector2,extent:float,tint:Color)->void:
	var pose:=monarch_charge_pose(e)
	var art:=monarch_charge_texture(e)
	var drawn_extent:=extent
	var at:=pos
	if pose>=0:
		var cell:=battle.point(e)
		drawn_extent=extent*(1.15 if cell.x<0.5 or cell.x>8.5 or cell.y<0.5 or cell.y>6.5 else 1.30)
		at=grounded_art_center(pos,extent,drawn_extent)+Vector2(0,drawn_extent*0.042)
		if not monarch_charge_reported.has(pose) and OS.is_debug_build() and OS.has_feature("android"):
			monarch_charge_reported[pose]=true
			print("SS_NATIVE_MONARCH_CHARGE_FRAME ",pose," ",art.get_width())
	draw_texture_rect(art,Rect2(at-Vector2.ONE*drawn_extent/2,Vector2.ONE*drawn_extent),false,tint)
var atlas_guardian: Texture2D = preload("res://assets/td-guardian-atlas.svg")
var BLADE_SWING:Array[Texture2D]:
	get:return guardian_pose_family("blade")
var BLADE_EMBER_SWING:Array[Texture2D]:
	get:return guardian_pose_family("blade_ember")
const PAINTED_BLADE=preload("res://assets/blade-guardian-painted.webp")
const PAINTED_BLADE_EMBER=preload("res://assets/blade-guardian-ember.webp")
const FLAME_BOLT_ART=preload("res://assets/flame-bolt-hd.webp")
const FROST_BOLT_ART=preload("res://assets/frost-bolt-hd.webp")
var FROST_CAST:Array[Texture2D]:
	get:return guardian_pose_family("frost")
var EMBER_CAST:Array[Texture2D]:
	get:return guardian_pose_family("flame")
const PAINTED_FROST=preload("res://assets/frost-mage-painted.webp")
var SPIRIT_DRAW:Array[Texture2D]:
	get:return guardian_pose_family("spirit")
const PAINTED_SPIRIT=preload("res://assets/spirit-archer-painted.webp")
const PAINTED_SPIRIT_MOON=preload("res://assets/spirit-moon-draw-0.webp")
var SPIRIT_MOON_DRAW:Array[Texture2D]:
	get:return guardian_pose_family("spirit_moon")
const PAINTED_EMBER_WITCH=preload("res://assets/ember-witch-painted.webp")
const PAINTED_PRISM=preload("res://assets/prism-scribe-hd.webp")
var PRISM_CAST:Array[Texture2D]:
	get:return guardian_pose_family("prism")
const PAINTED_ETCHER=preload("res://assets/etcher-hd-0.webp")
const PAINTED_QUILL=preload("res://assets/runic-quill-hd-0.webp")
const PAINTED_SEAL_MONK=preload("res://assets/seal-monk-hd-0.webp")
var SEAL_MONK_CAST:Array[Texture2D]:
	get:return guardian_pose_family("exorcist")
var QUILL_CAST:Array[Texture2D]:
	get:return guardian_pose_family("quill")
var ETCHER_CAST:Array[Texture2D]:
	get:return guardian_pose_family("etcher")
const PAINTED_TIDE=preload("res://assets/tide-hd-0.webp")
var TIDE_CAST:Array[Texture2D]:
	get:return guardian_pose_family("tide")
const PAINTED_THUNDER=preload("res://assets/thunder-hd-0.webp")
var THUNDER_CAST:Array[Texture2D]:
	get:return guardian_pose_family("thunder")
const PAINTED_GLACIER=preload("res://assets/glacier-swing-0.webp")
var atlas_hero: Texture2D = preload("res://assets/td-hero-atlas.svg")
var AKIRA_SWING:Array[Texture2D]=[]
var AKIRA_EMBER_SWING:Array[Texture2D]=[]
var AKIRA_MOON_SWING:Array[Texture2D]=[]
var AKIRA_SOLAR_SWING:Array[Texture2D]=[]
const PAINTED_AKIRA=preload("res://assets/akira-painted.webp")
const PAINTED_AKIRA_EMBER=preload("res://assets/akira-ember.webp")
const PAINTED_AKIRA_MOON=preload("res://assets/akira-moonlight.webp")
const PAINTED_AKIRA_SOLAR=preload("res://assets/akira-solar.webp")
var YUKI_CAST:Array[Texture2D]=[]
const PAINTED_YUKI=preload("res://assets/yuki-painted.webp")
const PAINTED_REN=preload("res://assets/ren-hd-0.webp")
var REN_STRIKE:Array[Texture2D]=[]
const PAINTED_SORA=preload("res://assets/sora-hd-0.webp")
var SORA_STRIKE:Array[Texture2D]=[]
const PAINTED_AIKO=preload("res://assets/aiko-hd-0.webp")
var AIKO_CAST:Array[Texture2D]=[]
const PAINTED_MIRA=preload("res://assets/mira-hd-0.webp")
var MIRA_STRIKE:Array[Texture2D]=[]
const PAINTED_HANA=preload("res://assets/hana-hd-0.webp")
var HANA_CAST:Array[Texture2D]=[]
var skin_ornament:Texture2D=preload("res://assets/skin-ornaments.svg")
const ORNAMENT_TILE:int=256
const ORNAMENT_IDS=["ember","moon","lotus","royal","frostspire","solar"]
var realm_index:int=0
var backdrop:Texture2D
var backdrop_path:String
var mirror_court:bool=false
const MIRROR_COURT_PATH="res://assets/mirror-court-painted.webp"
var forbidden_archive:bool=false
const FORBIDDEN_ARCHIVE_PATH="res://assets/forbidden-archive-painted.webp"
var jade_throne:bool=false
const JADE_THRONE_PATH="res://assets/jade-throne-painted.webp"
const MOONBRIDGE_ARENA_PATH="res://assets/ranked-moonbridge-painted.webp"
var moonbridge_arena:bool=false
var thunderforge_arena:bool=false
var clockwork_arena:bool=false
const CLOCKWORK_ARENA_PATH="res://assets/ranked-clockwork-painted.webp"
const THUNDERFORGE_ARENA_PATH="res://assets/ranked-thunderforge-painted.webp"
const OBSTACLE_CARGO=preload("res://assets/obstacle-cargo.webp")
var clockwork_obstacle_art:Texture2D
const OBSTACLE_ROCK=preload("res://assets/obstacle-rock.webp")
const OBSTACLE_ICE=preload("res://assets/obstacle-ice.webp")
const OBSTACLE_STUMP=preload("res://assets/obstacle-stump.webp")
const OBSTACLE_OBELISK=preload("res://assets/obstacle-obelisk.webp")
const PAINTED_REALMS={0:"res://assets/sakura-gate-painted.webp",1:"res://assets/moon-district-painted.webp",2:"res://assets/crimson-shrine-painted.webp",3:"res://assets/frozen-peaks-painted.webp",4:"res://assets/spirit-forest-painted.webp",5:"res://assets/void-citadel-painted.webp",6:"res://assets/neon-harbor-painted.webp",7:"res://assets/ashen-temple-painted.webp",8:"res://assets/jade-labyrinth-painted.webp",9:"res://assets/crystal-abyss-painted.webp",10:"res://assets/scarlet-skyline-painted.webp",11:"res://assets/eclipse-throne-painted.webp",12:"res://assets/aurora-observatory-painted.webp",13:"res://assets/clockwork-bastion-painted.webp",14:"res://assets/celestial-archive-painted.webp",15:"res://assets/frostspire-citadel-painted.webp",16:"res://assets/emberglass-palace-painted.webp",17:"res://assets/prismforge-bastion-painted.webp",18:"res://assets/dawnwatch-keep-painted.webp",19:"res://assets/lunarglass-observatory-painted.webp",20:"res://assets/briar-crown-garden-painted.webp",21:"res://assets/abyssal-harbor-painted.webp",22:"res://assets/coral-sanctum-painted.webp",23:"res://assets/opal-cathedral-painted.webp",24:"res://assets/threefold-citadel-painted.webp"}
var opening_pad:=Vector2i(-1,-1):
	set(value):
		if opening_pad==value:return
		opening_pad=value
		queue_redraw()
var selected_cell:=Vector2i(-1,-1):
	set(value):
		if selected_cell==value:return
		selected_cell=value
		queue_redraw()
var interaction_mode:String="build":
	set(value):
		if interaction_mode==value:return
		interaction_mode=value
		camera_pointer=-1
		set_skill_preview(Vector2i(-1,-1))
		queue_redraw()
var cached_route_size:=Vector2(-1,-1)
var cached_route_width:float=-1
var cached_route_battle:SiegeBattle
var cached_route_points:PackedVector2Array
var cached_route_seams:Array[PackedVector2Array]=[]
var cached_route_blocks:Array[PackedVector2Array]=[]
var route_cache_builds:int=0
var blade_reported:bool=false
var frost_reported:bool=false
var spirit_reported:bool=false
var sword_frames_reported:Dictionary={}
var ember_sword_frames_reported:Dictionary={}
var moon_sword_frames_reported:Dictionary={}
var solar_sword_frames_reported:Dictionary={}
var frost_frames_reported:Dictionary={}
var ember_frames_reported:Dictionary={}
var shadow_frames_reported:Dictionary={}
var oni_frames_reported:Dictionary={}
var sentinel_frames_reported:Dictionary={}
var shaman_frames_reported:Dictionary={}
var wisp_frames_reported:Dictionary={}
var opal_frames_reported:Dictionary={}
var binder_frames_reported:Dictionary={}
var scarab_frames_reported:Dictionary={}
var scarab_recharge_reported:bool=false
var binder_link_reported:bool=false
var obstacle_reported:bool=false
var gate_labels_reported:bool=false
var damage_reported:bool=false
var defeat_reported:bool=false
var boss_defeat_reported:bool=false
var blade_frames_reported:Dictionary={}
var blade_ember_frames_reported:Dictionary={}
var ice_frames_reported:Dictionary={}
var archer_frames_reported:Dictionary={}
var moon_archer_frames_reported:Dictionary={}
var glacier_reported:bool=false
var glacier_frames_reported:Dictionary={}
var ember_witch_reported:bool=false
var prism_reported:bool=false
var crystal_terrain_reported:bool=false
var frozen_terrain_reported:bool=false
var road_terrain_reported:bool=false
var shield_terrain_reported:bool=false
var prism_frames_reported:Dictionary={}
var etcher_frames_reported:Dictionary={}
var quill_frames_reported:Dictionary={}
var mark_badges_reported:Dictionary={}
var seal_monk_frames_reported:Dictionary={}
var tide_frames_reported:Dictionary={}
var thunder_frames_reported:Dictionary={}
var ren_frames_reported:Dictionary={}
var sora_frames_reported:Dictionary={}
var aiko_frames_reported:Dictionary={}
var mira_frames_reported:Dictionary={}
var hana_frames_reported:Dictionary={}
var astral_reported:bool=false
var shadow_reported:bool=false
var sphinx_reported:bool=false
var oracle_reported:bool=false
var archivist_reported:bool=false
var archivist_pose_reported:Dictionary={}
var archivist_ritual_phase_reported:Dictionary={}
var monarch_reported:bool=false
var rime_dragon_reported:bool=false
var loaded_pose_hero:String=""
var loaded_pose_skin:String=""
func load_pose_frames(prefix:String)->Array[Texture2D]:
	var poses:Array[Texture2D]=[]
	for i in range(4):
		var art:Texture2D=load("res://assets/%s-%d.webp" % [prefix,i])
		assert(art!=null)
		poses.append(art)
	return poses
func load_selected_hero_frames()->void:
	if not battle:return
	if loaded_pose_hero==battle.hero_id and loaded_pose_skin==battle.hero_skin_id:return
	AKIRA_SWING.clear();AKIRA_EMBER_SWING.clear();AKIRA_MOON_SWING.clear();AKIRA_SOLAR_SWING.clear();YUKI_CAST.clear();REN_STRIKE.clear()
	SORA_STRIKE.clear();AIKO_CAST.clear();MIRA_STRIKE.clear();HANA_CAST.clear()
	loaded_pose_hero=battle.hero_id;loaded_pose_skin=battle.hero_skin_id
	match loaded_pose_hero:
		"akira":
			if loaded_pose_skin=="ember":AKIRA_EMBER_SWING=load_pose_frames("akira-ember-swing")
			elif loaded_pose_skin=="moon":AKIRA_MOON_SWING=load_pose_frames("akira-moon-swing")
			elif loaded_pose_skin=="solar":AKIRA_SOLAR_SWING=load_pose_frames("akira-solar-swing")
			else:AKIRA_SWING=load_pose_frames("akira-swing")
		"yuki":YUKI_CAST=load_pose_frames("yuki-cast")
		"ren":REN_STRIKE=load_pose_frames("ren-hd")
		"sora":SORA_STRIKE=load_pose_frames("sora-hd")
		"aiko":AIKO_CAST=load_pose_frames("aiko-hd")
		"mira":MIRA_STRIKE=load_pose_frames("mira-hd")
		"hana":HANA_CAST=load_pose_frames("hana-hd")
func active_pose_count()->int:
	return AKIRA_SWING.size()+AKIRA_EMBER_SWING.size()+AKIRA_MOON_SWING.size()+AKIRA_SOLAR_SWING.size()+YUKI_CAST.size()+REN_STRIKE.size()+SORA_STRIKE.size()+AIKO_CAST.size()+MIRA_STRIKE.size()+HANA_CAST.size()
func _ready() -> void:
	load_selected_hero_frames()
	load_selected_spell_art()
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ACTIVE_HERO_SPELL ",loaded_spell_hero," ",active_spell_count())
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_ACTIVE_HERO_POSES ",loaded_pose_hero," ",active_pose_count())
	backdrop_path=MIRROR_COURT_PATH if mirror_court else (JADE_THRONE_PATH if jade_throne else PAINTED_REALMS.get(realm_index,"res://assets/td-realm-%d.svg" % realm_index))
	if forbidden_archive:backdrop_path=FORBIDDEN_ARCHIVE_PATH
	if moonbridge_arena:backdrop_path=MOONBRIDGE_ARENA_PATH
	if thunderforge_arena:backdrop_path=THUNDERFORGE_ARENA_PATH
	if clockwork_arena:backdrop_path=CLOCKWORK_ARENA_PATH
	backdrop=load(backdrop_path)
	if moonbridge_arena and OS.is_debug_build() and OS.has_feature("android") and backdrop:
		print("SS_NATIVE_MOONBRIDGE_ART ",backdrop.get_width()," ",backdrop.get_height())
	if thunderforge_arena and OS.is_debug_build() and OS.has_feature("android") and backdrop:
		print("SS_NATIVE_THUNDERFORGE_ART ",backdrop.get_width()," ",backdrop.get_height())
	if clockwork_arena and OS.is_debug_build() and OS.has_feature("android") and backdrop:
		print("SS_NATIVE_CLOCKWORK_ART ",backdrop.get_width()," ",backdrop.get_height())
	if forbidden_archive and OS.is_debug_build() and OS.has_feature("android") and backdrop:
		print("SS_NATIVE_FORBIDDEN_ARCHIVE_ART ",backdrop.get_width()," ",backdrop.get_height())
	if mirror_court and OS.is_debug_build() and OS.has_feature("android") and backdrop:
		print("SS_NATIVE_MIRROR_COURT ",backdrop.get_width()," ",backdrop.get_height())
	if jade_throne and OS.is_debug_build() and OS.has_feature("android") and backdrop:
		print("SS_NATIVE_JADE_THRONE ",backdrop.get_width()," ",backdrop.get_height())
	load_realm_road_art()
	load_realm_portal_art()
	load_realm_shrine_art()
	if battle and not battle.alternate_path.is_empty() and OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_DUAL_ROUTE ",battle.path.size()," ",battle.alternate_path.size()," ",battle.blocked_cells.size())
	if OS.is_debug_build() and OS.has_feature("android") and PAINTED_REALMS.has(realm_index) and backdrop:
		print("SS_NATIVE_PAINTED_TERRAIN ",realm_index," ",backdrop.get_width()," ",backdrop.get_height())
	if OS.is_debug_build() and OS.has_feature("android") and battle and battle.hero_id in ["akira","yuki","ren","sora","aiko","mira","hana"]:
		var hero_art:=hero_texture()
		print("SS_NATIVE_PAINTED_HERO ",battle.hero_id," ",battle.hero_skin_id," ",hero_art.get_width()," ",hero_art.get_height())
	mouse_filter=Control.MOUSE_FILTER_STOP
	custom_minimum_size=Vector2(0,500)
	if battle:battle.changed.connect(queue_redraw)
	resized.connect(queue_redraw)
var performance_sample:float=0.0
var performance_frame_usec:int=0
var performance_motion_usec:int=0
var performance_intervals:Array[float]=[]
# Debug Android-only CPU submission/work sampling; this does not
# purport to measure GPU rendering duration or physical-phone FPS.
var cpu_profile_enabled:bool=OS.is_debug_build() and OS.has_feature("android")
const CPU_SAMPLE_CAP:int=240
var draw_cpu_samples:Array[float]=[]
var simulation_cpu_samples:Array[float]=[]
const DRAW_STAGES=["terrain","guardians_hero","enemies","effects"]
var stage_cpu_samples:Dictionary={}
func record_draw_stage(stage:String,began:int)->int:
	if began<=0 or not cpu_profile_enabled:return 0
	var now:=Time.get_ticks_usec()
	var duration:=float(now-began)*0.001
	if stage in DRAW_STAGES and duration>=0.0 and duration<=500.0:
		if not stage_cpu_samples.has(stage):stage_cpu_samples[stage]=[]
		var samples:Array=stage_cpu_samples[stage]
		if samples.size()>=CPU_SAMPLE_CAP:samples.pop_front()
		samples.append(duration)
	return now
func stage_stats(stage:String)->Vector2:
	var samples:Array[float]=[]
	samples.assign(stage_cpu_samples.get(stage,[]))
	return frame_interval_stats(samples)
func record_cpu_sample(kind:String,duration_ms:float)->void:
	if not cpu_profile_enabled or duration_ms<0.0 or duration_ms>500.0:return
	var samples:Array[float]=draw_cpu_samples if kind=="draw" else simulation_cpu_samples
	if samples.size()>=CPU_SAMPLE_CAP:samples.pop_front()
	samples.append(duration_ms)
func clear_cpu_samples()->void:
	draw_cpu_samples.clear();simulation_cpu_samples.clear();stage_cpu_samples.clear()
func frame_interval_stats(samples:Array[float])->Vector2:
	if samples.is_empty():return Vector2.ZERO
	var sorted:=samples.duplicate()
	sorted.sort()
	var average:=0.0
	for value in sorted:average+=value
	var p95:float=float(sorted[clampi(ceili(float(sorted.size())*0.95)-1,0,sorted.size()-1)])
	return Vector2(average/float(sorted.size()),p95)
func sample_render_pacing(moved:bool)->void:
	var now:=Time.get_ticks_usec()
	if moved:performance_motion_usec=now
	if not battle or battle.phase!="wave" or performance_motion_usec==0 or now-performance_motion_usec>500000:
		performance_frame_usec=0
		performance_sample=0.0
		performance_intervals.clear()
		clear_cpu_samples()
		return
	if performance_frame_usec>0:
		var dt:=float(now-performance_frame_usec)*0.000001
		if dt>0.0 and dt<=0.5:
			performance_sample+=dt
			performance_intervals.append(dt*1000.0)
		else:
			performance_sample=0.0
			performance_intervals.clear()
			clear_cpu_samples()
	performance_frame_usec=now
	if performance_sample>=3.0:
		var stats:=frame_interval_stats(performance_intervals)
		print("SS_NATIVE_RENDER_FPS ",Engine.get_frames_per_second()," MEMORY_STATIC ",int(Performance.get_monitor(Performance.MEMORY_STATIC)))
		print("SS_NATIVE_RENDER_FRAME_MS ",snappedf(stats.x,0.01)," ",snappedf(stats.y,0.01)," ",performance_intervals.size())
		if cpu_profile_enabled:
			var draw_stats:=frame_interval_stats(draw_cpu_samples)
			var sim_stats:=frame_interval_stats(simulation_cpu_samples)
			print("SS_NATIVE_RENDER_CPU_MS ",snappedf(draw_stats.x,0.001)," ",snappedf(draw_stats.y,0.001)," ",draw_cpu_samples.size())
			print("SS_NATIVE_SIM_CPU_MS ",snappedf(sim_stats.x,0.001)," ",snappedf(sim_stats.y,0.001)," ",simulation_cpu_samples.size())
			for stage in DRAW_STAGES:
				var stage_stat:=stage_stats(stage)
				print("SS_NATIVE_DRAW_STAGE_MS ",stage," ",snappedf(stage_stat.x,0.001)," ",snappedf(stage_stat.y,0.001)," ",stage_cpu_samples.get(stage,[]).size())
		clear_cpu_samples()
		performance_sample=0.0
		performance_intervals.clear()

var previous_visual_state:Array=[]
var visual_dynamic_repaints:int=0
func fx_clock(events:Array)->float:
	return float(events[0].get("time",0.0)) if not events.is_empty() else -1.0
func guardian_cue_clock()->float:
	var remaining:=0.0
	for cue in battle.guardian_cues.values():remaining=maxf(remaining,float(cue.time))
	return remaining
func visual_state_key()->Array:
	if not battle:return []
	return [battle.elapsed,battle.phase,battle.attack_fx.size(),fx_clock(battle.attack_fx),battle.damage_popups.size(),fx_clock(battle.damage_popups),battle.defeat_fx.size(),fx_clock(battle.defeat_fx),battle.gate_spawn_pulses.get(0,0.0),battle.gate_spawn_pulses.get(1,0.0),battle.boss_arrivals.size(),fx_clock(battle.boss_arrivals),battle.hero_relocation_fx.get("time",0.0),battle.guardian_cues.size(),guardian_cue_clock(),battle.skill_ready_pulse]
func visual_state_changed()->bool:
	var fresh:=visual_state_key()
	if fresh==previous_visual_state:return false
	previous_visual_state=fresh
	return true
func _process(_dt:float) -> void:
	prewarm_enemy_step(_dt)
	ensure_static_cache()
	var moved:=visual_state_changed()
	if moved:
		visual_dynamic_repaints+=1
		queue_redraw()
	if OS.is_debug_build() and OS.has_feature("android"):
		sample_render_pacing(moved)
# Camera view changes only the presentation geometry, never grid coordinates.
# Render the larger field at its true pixel size rather than stretching the cache.
var camera_zoom:float=1.0
var camera_base_size:=Vector2.ZERO
var camera_view_size:=Vector2.ZERO
var camera_pointer:int=-1
var camera_press:Vector2
var camera_origin:Vector2
var camera_last:Vector2
var camera_dragged:bool=false
var camera_last_touch:int=-1000
func camera_bounds()->Vector2:
	return (get_parent() as Control).size
func clamp_camera(offset:Vector2)->Vector2:
	return offset.clamp((camera_bounds()-size).min(Vector2.ZERO),Vector2.ZERO)
func set_camera_zoom(enabled:bool,focus:Vector2=Vector2(-1,-1))->void:
	camera_pointer=-1
	camera_dragged=false
	set_skill_preview(Vector2i(-1,-1))
	var limits:=camera_bounds()
	if limits.x<=0.0 or limits.y<=0.0:return
	var anchor:=focus if focus.x>=0.0 else Vector2(0.5,0.5)
	if not enabled or camera_zoom==1.0 or camera_base_size.x<=0.0:camera_base_size=limits
	camera_zoom=1.35 if enabled else 1.0
	camera_view_size=limits
	# In focus mode the viewport grows vertically. Keep the 35% artwork
	# scale proportional to the original overview, not the added height.
	if enabled:
		var scaled:=camera_base_size*(limits.x/camera_base_size.x)*camera_zoom
		size=scaled.max(limits)
	else:size=limits
	position=clamp_camera(limits*0.5-size*anchor)
	queue_redraw()
func resize_camera()->void:
	var limits:=camera_bounds()
	var previous_view:=camera_view_size if camera_view_size.x>0.0 else limits
	var anchor:=((previous_view*0.5-position)/size).clamp(Vector2.ZERO,Vector2.ONE) if size.x>0.0 and size.y>0.0 else Vector2(0.5,0.5)
	set_camera_zoom(camera_zoom>1.0,anchor)
func camera_pan(delta:Vector2)->void:
	position=clamp_camera(position+delta)
func choose_cell(pos:Vector2)->void:
	if not Rect2(Vector2.ZERO,size).has_point(pos):return
	var cell:=Vector2i(floori(pos.x/(size.x/10)),floori(pos.y/(size.y/8)))
	tile_chosen.emit(cell)
var skill_preview_cell:=Vector2i(-1,-1)
func set_skill_preview(cell:Vector2i)->void:
	if skill_preview_cell==cell:return
	skill_preview_cell=cell
	if cell.x>=0 and OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_SKILL_PREVIEW ",cell.x," ",cell.y," ",skill_preview_count())
	queue_redraw()
func local_cell(pos:Vector2)->Vector2i:
	if not Rect2(Vector2.ZERO,size).has_point(pos):return Vector2i(-1,-1)
	return Vector2i(floori(pos.x/(size.x/10)),floori(pos.y/(size.y/8)))
func skill_preview_count()->int:
	if skill_preview_cell.x<0 or interaction_mode!="skill":return 0
	return battle.skill_targets(skill_preview_cell).size()
func camera_input(event:InputEvent)->void:
	var pointer:int=-1
	var local:Vector2
	var pressing:bool=false
	var releasing:bool=false
	var moving:bool=false
	if event is InputEventScreenTouch:
		camera_last_touch=Time.get_ticks_msec()
		pointer=event.index;local=event.position
		pressing=event.pressed;releasing=not event.pressed
		# Some Android input backends deliver the emulated mouse-down first.
		# An actual touch owns the gesture and supersedes that synthetic press.
		if pressing and camera_pointer==-2:camera_pointer=-1
		if event.canceled:
			if pointer==camera_pointer:
				camera_pointer=-1
				set_skill_preview(Vector2i(-1,-1))
			accept_event()
			return
	elif event is InputEventScreenDrag:
		camera_last_touch=Time.get_ticks_msec()
		pointer=event.index;local=event.position;moving=true
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if Time.get_ticks_msec()-camera_last_touch<350:return
		pointer=-2;local=event.position;pressing=event.pressed;releasing=not event.pressed
	elif event is InputEventMouseMotion:
		pointer=-2;local=event.position;moving=true
	else:return
	var screen_pos:=local+position
	if pressing and camera_pointer==-1:
		camera_pointer=pointer;camera_press=screen_pos;camera_last=screen_pos;camera_origin=position;camera_dragged=false
		if interaction_mode=="skill":set_skill_preview(local_cell(local))
	elif pointer==camera_pointer:
		if moving:
			if screen_pos.distance_to(camera_press)>12.0:camera_dragged=true
			if camera_dragged:
				set_skill_preview(Vector2i(-1,-1))
				if camera_zoom>1.0:camera_pan(screen_pos-camera_last)
			elif interaction_mode=="skill":set_skill_preview(local_cell(local))
			camera_last=screen_pos
		elif releasing:
			camera_pointer=-1
			set_skill_preview(Vector2i(-1,-1))
			if not camera_dragged and screen_pos.distance_to(camera_press)<=12.0:choose_cell(local)
			elif camera_dragged and position!=camera_origin and OS.is_debug_build() and OS.has_feature("android"):
				print("SS_NATIVE_CAMERA_PAN ",camera_origin," ",position)
	accept_event()
func _gui_input(event:InputEvent) -> void:
	if not battle:return
	if camera_zoom>1.0 or interaction_mode=="skill":
		camera_input(event)
		return
	if event is InputEventScreenTouch and event.pressed:
		choose_cell(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		choose_cell(event.position)
	else:return
	accept_event()
func center(cell:Vector2)->Vector2:
	return Vector2((cell.x+0.5)*size.x/10,(cell.y+0.5)*size.y/8)
# Expand illustrated units on interior tiles, while preserving the
# original foot anchor and keeping edge sprites from clipping.
func combat_art_extent(cell:Vector2,r:float,hero:bool=false)->float:
	var base:=r*(1.30 if hero else 1.08)
	var desired:=r*(1.85 if hero else 1.40)
	if cell.x<0.5 or cell.x>8.5 or cell.y<0.5 or cell.y>6.5:return base
	return desired
func grounded_art_center(pos:Vector2,old_extent:float,new_extent:float)->Vector2:
	return pos-Vector2(0,(new_extent-old_extent)*0.5)
func sprite(atlas:Texture2D,row:int,frame:int,pos:Vector2,extent:float,tint:Color=Color.WHITE) -> void:
	if row<0:return
	draw_texture_rect_region(atlas,Rect2(pos-Vector2(extent,extent)/2,Vector2(extent,extent)),Rect2(frame*64,row*64,64,64),tint)
# Combat wears a compact emblem in the lower-left pedestal, rather than
# full-size floating preview ornaments repeated over every placed guardian.
# The full layered costume art stays in Collection.
const COMBAT_CRESTS=[
	Rect2(0,21,22,28), Rect2(0,10,24,28), Rect2(18,43,28,21),
	Rect2(14,0,36,19), Rect2(0,19,23,40), Rect2(20,0,24,22)
]
func combat_crest_source(id:String)->Rect2:
	var row:int=ORNAMENT_IDS.find(id)
	if row<0:return Rect2()
	var shape:Rect2=COMBAT_CRESTS[row]
	var ratio:=float(ORNAMENT_TILE)/64.0
	return Rect2(shape.position*ratio+Vector2(0,row*ORNAMENT_TILE),shape.size*ratio)
func combat_crest_rect(id:String,base:Vector2,unit:float)->Rect2:
	var source:=combat_crest_source(id)
	if not source.has_area():return Rect2()
	var dimensions:=source.size/maxf(source.size.x,source.size.y)*unit*0.34
	var anchor:=base+Vector2(-unit*0.27,unit*0.33)
	return Rect2(anchor-dimensions*0.5,dimensions)
func ornament_sprite(id:String,base:Vector2,unit:float)->void:
	var source:=combat_crest_source(id)
	if not source.has_area():return
	var destination:=combat_crest_rect(id,base,unit)
	draw_texture_rect_region(skin_ornament,destination,source,Color(1,1,1,0.94))
func enemy_display_tint(e:Dictionary)->Color:
	if float(e.flash)>0:return Color(1,0.6,0.6)
	if e.type=="shield" and float(e.shield)<=0:return Color(0.64,0.70,0.72)
	return Color.WHITE
func enemy_texture(kind:String)->Texture2D:
	if kind=="tempest":return load_tempest_king_art()
	if kind=="chronarch":return load_chronarch_art()
	if kind=="cog":return load_cog_art()
	if kind=="hourglass":return load_hourglass_art()
	if kind=="titan":return TITAN_WALK_IDLE
	if kind=="warden":return WARDEN_FLOAT_IDLE
	if kind=="hound":return HOUND_WALK_IDLE
	if kind=="sovereign":return load_jade_sovereign_art()
	if kind=="empress":return mirror_art("empress")
	if kind=="reflection":return mirror_art("reflection")
	if kind=="husk":return mirror_art("husk")
	if kind=="splinter":return mirror_art("splinter")
	if kind=="riftduelist":return RIFT_DUELIST_IDLE
	if kind=="prismoracle":return PAINTED_ORACLE
	if kind=="sphinx":return PAINTED_SPHINX
	if kind=="swift":return WISP_FLOAT_IDLE
	if kind=="opal":return OPAL_FLOAT_IDLE
	if kind=="binder":return BINDER_FLOAT_IDLE
	if kind=="scarab":return SCARAB_WALK_IDLE
	if kind=="healer":return SHAMAN_WALK_IDLE
	if kind=="armor":return ONI_WALK_IDLE
	if kind=="shield":return SENTINEL_WALK_IDLE
	if kind=="matriarch":return PAINTED_MATRIARCH
	if kind=="boss":return PAINTED_VOID_LORD
	if kind=="archivist":return PAINTED_ARCHIVIST
	if kind=="nullscribe":return NULL_SCRIBE_IDLE
	if kind=="ink":return INK_SHADE_IDLE
	if kind=="leech":return RUNE_LEECH_IDLE
	if kind=="monarch":return PAINTED_MONARCH
	if kind=="rimedragon":return PAINTED_RIME_DRAGON
	return PAINTED_SHADOW if kind=="scout" else atlas_enemy
func enemy_walk_frame(e:Dictionary)->int:
	return posmod(floori(float(e.progress)*(4.0 if e.type in ["husk","cog"] else 8.0)),4)
func tempest_action_texture(e:Dictionary)->Texture2D:
	var pose:=SiegeBattle.tempest_action_pose(e)
	return load_tempest_king_art() if pose<0 else enemy_pose_family("tempest_charge")[pose]
func archivist_action_texture(e:Dictionary)->Texture2D:
	var pose:=int(SiegeArchivistFX.visual(e).pose)
	return PAINTED_ARCHIVIST if pose==0 else enemy_pose_family("archivist_charge")[pose]
func draw_archivist_action(e:Dictionary,pos:Vector2,extent:float,tint:Color)->void:
	var pose:=int(SiegeArchivistFX.visual(e).pose)
	var art:=archivist_action_texture(e)
	var cell:=battle.point(e)
	var drawn_extent:=extent*(1.05 if cell.x<0.5 or cell.x>8.5 or cell.y<0.5 or cell.y>6.5 else 1.10)
	var at:=grounded_art_center(pos,extent,drawn_extent)
	draw_texture_rect(art,Rect2(at-Vector2.ONE*drawn_extent/2,Vector2.ONE*drawn_extent),false,tint)
	if OS.is_debug_build() and OS.has_feature("android") and not archivist_pose_reported.has(pose):
		archivist_pose_reported[pose]=true
		print("SS_NATIVE_ARCHIVIST_HD_POSE ",pose," ",art.get_width())
func null_scribe_action_texture(e:Dictionary)->Texture2D:
	var pose:=int(SiegeNullScribeFX.visual(e).pose)
	return NULL_SCRIBE_IDLE if pose==0 else enemy_pose_family("nullscribe_action")[pose]
func draw_null_scribe_action(e:Dictionary,pos:Vector2,extent:float,tint:Color)->void:
	var state:=SiegeNullScribeFX.visual(e)
	var pose:=int(state.pose)
	var art:=null_scribe_action_texture(e)
	var tile:=battle.point(e)
	var drawn_extent:=extent*(1.04 if tile.x<.5 or tile.x>8.5 or tile.y<.5 or tile.y>6.5 else 1.10)
	var anchored:=grounded_art_center(pos,extent,drawn_extent)
	draw_set_transform(anchored,0,Vector2(enemy_walk_facing(e),1))
	draw_texture_rect(art,Rect2(-Vector2.ONE*drawn_extent/2,Vector2.ONE*drawn_extent),false,tint)
	draw_set_transform(Vector2.ZERO)
	if OS.is_debug_build() and OS.has_feature("android") and not null_scribe_poses_reported.has(pose):
		null_scribe_poses_reported[pose]=true
		print("SS_NATIVE_NULL_SCRIBE_HD_POSE ",pose," ",art.get_width()," ",int(state.count))
func ink_shade_action_texture(e:Dictionary)->Texture2D:
	var pose:=int(SiegeInkFX.visual(e).pose)
	return INK_SHADE_IDLE if pose==0 else enemy_pose_family("ink_veil")[pose]
func draw_ink_shade_action(e:Dictionary,pos:Vector2,extent:float,tint:Color)->void:
	var state:=SiegeInkFX.visual(e)
	var pose:=int(state.pose)
	var art:=ink_shade_action_texture(e)
	draw_set_transform(pos,0,Vector2(enemy_walk_facing(e),1))
	draw_texture_rect(art,Rect2(-Vector2.ONE*extent/2,Vector2.ONE*extent),false,tint)
	draw_set_transform(Vector2.ZERO)
	if OS.is_debug_build() and OS.has_feature("android") and not ink_shade_poses_reported.has(pose):
		ink_shade_poses_reported[pose]=true
		print("SS_NATIVE_INK_SHADE_HD_POSE ",pose," ",art.get_width()," ",int(state.remaining_hits))
func rune_leech_action_texture(e:Dictionary,view:Dictionary,at_time:float)->Texture2D:
	var pose:=SiegeRuneLeechFX.pose_for(e,view,at_time)
	return RUNE_LEECH_IDLE if pose==0 else enemy_pose_family("leech_action")[pose]
func draw_rune_leech_action(e:Dictionary,pos:Vector2,extent:float,tint:Color,view:Dictionary)->void:
	var pose:=SiegeRuneLeechFX.pose_for(e,view,battle.elapsed)
	var art:=rune_leech_action_texture(e,view,battle.elapsed)
	draw_set_transform(pos,0,Vector2(enemy_walk_facing(e),1))
	draw_texture_rect(art,Rect2(-Vector2.ONE*extent/2,Vector2.ONE*extent),false,tint)
	draw_set_transform(Vector2.ZERO)
	if OS.is_debug_build() and OS.has_feature("android") and not rune_leech_poses_reported.has(pose):
		rune_leech_poses_reported[pose]=true
		print("SS_NATIVE_RUNE_LEECH_HD_POSE ",pose," ",art.get_width()," ",int(view.get("source_id",-1))==int(e.id))
func chronarch_action_texture(e:Dictionary)->Texture2D:
	var pose:=SiegeBattle.chronarch_action_pose(e)
	return load_chronarch_art() if pose<0 else enemy_pose_family("chronarch_charge")[pose]
func hourglass_action_texture(e:Dictionary,model:SiegeBattle=null)->Texture2D:
	var source:=model if model!=null else battle
	if not source:return load_hourglass_art()
	var phase:=str(source.hourglass_visual_state(e).get("phase","idle"))
	return enemy_pose_family("hourglass_action")[SiegeHourglassFX.pose_for_phase(phase)]
func enemy_walk_texture(e:Dictionary)->Texture2D:
	if e.type=="tempest":return tempest_action_texture(e)
	if e.type=="chronarch":return chronarch_action_texture(e)
	if e.type=="nullscribe":return null_scribe_action_texture(e)
	if e.type=="ink":return ink_shade_action_texture(e)
	if e.type=="leech":return rune_leech_action_texture(e,SiegeRuneLeechFX.link_state(battle) if battle else {},battle.elapsed if battle else 0.0)
	if e.type=="cog":return enemy_pose_family("cog")[enemy_walk_frame(e)]
	if e.type=="hourglass":return hourglass_action_texture(e)
	if e.type=="titan":return enemy_pose_family("titan_fractured" if float(e.get("shield",0.0))<=0.0 else "titan")[enemy_walk_frame(e)]
	if e.type=="warden":return enemy_pose_family("warden")[enemy_walk_frame(e)]
	if e.type=="hound":return enemy_pose_family("hound")[enemy_walk_frame(e)]
	if e.type=="husk":return enemy_pose_family("husk")[enemy_walk_frame(e)]
	if e.type=="riftduelist":return RIFT_DUELIST_WALK[enemy_walk_frame(e)]
	if e.type=="swift":return WISP_FLOAT[enemy_walk_frame(e)]
	if e.type=="opal":return OPAL_FLOAT[enemy_walk_frame(e)]
	if e.type=="binder":return BINDER_FLOAT[enemy_walk_frame(e)]
	if e.type=="scarab":return SCARAB_WALK[enemy_walk_frame(e)]
	if e.type=="healer":return SHAMAN_WALK[enemy_walk_frame(e)]
	if e.type=="scout":return SHADOW_WALK[enemy_walk_frame(e)]
	if e.type=="armor":return ONI_WALK[enemy_walk_frame(e)]
	if e.type=="shield":return (SENTINEL_WALK if e.shield>0.0 else SENTINEL_UNWARDED_WALK)[enemy_walk_frame(e)]
	return enemy_texture(e.type)
# Route geometry is immutable during an actual battle. Build a facing
# lookup once per route rather than scanning backwards through many
# corners for every animated creature on every rendered frame.
var facing_cache_battle:SiegeBattle
var facing_main:=PackedFloat32Array()
var facing_alternate:=PackedFloat32Array()
var facing_cache_builds:int=0
func route_facing_table(route:Array[Vector2])->PackedFloat32Array:
	var count:=maxi(0,route.size()-1)
	var table:=PackedFloat32Array()
	table.resize(count)
	var facing:=1.0
	for i in range(count):
		var delta:=route[i+1].x-route[i].x
		if not is_zero_approx(delta):
			facing=signf(delta)
			break
	for i in range(count):
		var delta:=route[i+1].x-route[i].x
		if not is_zero_approx(delta):facing=signf(delta)
		table[i]=facing
	return table
func ensure_facing_cache()->void:
	if is_same(facing_cache_battle,battle) and facing_main.size()==maxi(0,battle.path.size()-1) and facing_alternate.size()==maxi(0,battle.alternate_path.size()-1):return
	facing_cache_battle=battle
	facing_main=route_facing_table(battle.path)
	facing_alternate=route_facing_table(battle.alternate_path)
	facing_cache_builds+=1
func enemy_walk_facing(e:Dictionary)->float:
	ensure_facing_cache()
	var table:=facing_alternate if not facing_alternate.is_empty() and int(e.get("lane",0))==1 else facing_main
	if table.is_empty():return 1.0
	return table[clampi(floori(float(e.progress)),0,table.size()-1)]
func enemy_visual_offset(e:Dictionary)->Vector2:
	if e.type=="titan":return Vector2(0,sin(float(e.progress)*TAU*1.8)*1.3)
	if e.type=="splinter":return Vector2(0,-3.5+sin(float(e.progress)*TAU*1.6)*4.0)
	return Vector2(0,sin(float(e.progress)*TAU*1.8)*(4.0 if e.type in ["matriarch","archivist","monarch","rimedragon","boss","empress","reflection","husk","sphinx","prismoracle","nullscribe","ink","leech"] else 2.2))
func guardian_texture(kind:String)->Texture2D:
	if kind=="blade":return PAINTED_BLADE_EMBER if battle and battle.guardian_skin_id=="ember" else PAINTED_BLADE
	if kind=="frost":return PAINTED_FROST
	if kind=="spirit":return PAINTED_SPIRIT_MOON if battle and battle.guardian_skin_id=="moon" else PAINTED_SPIRIT
	if kind=="glacier":return PAINTED_GLACIER
	if kind=="flame":return PAINTED_EMBER_WITCH
	if kind=="prism":return PAINTED_PRISM
	if kind=="etcher":return PAINTED_ETCHER
	if kind=="quill":return PAINTED_QUILL
	if kind=="exorcist":return PAINTED_SEAL_MONK
	if kind=="tide":return PAINTED_TIDE
	if kind=="thunder":return PAINTED_THUNDER
	return atlas_guardian
const GUARDIAN_POSE_PREFIX={"exorcist":"seal-monk-hd","quill":"runic-quill-hd","spirit_moon":"spirit-moon-draw","blade_ember":"blade-ember-swing","blade":"blade-swing","frost":"frost-cast","flame":"ember-cast","spirit":"spirit-draw","prism":"prism-cast-hd","etcher":"etcher-hd","tide":"tide-hd","thunder":"thunder-hd","glacier":"glacier-swing"}
const GUARDIAN_POSE_IDLE={"exorcist":PAINTED_SEAL_MONK,"quill":PAINTED_QUILL,"spirit_moon":PAINTED_SPIRIT_MOON,"prism":PAINTED_PRISM,"etcher":PAINTED_ETCHER,"tide":PAINTED_TIDE,"thunder":PAINTED_THUNDER,"glacier":PAINTED_GLACIER}
var guardian_pose_cache:Dictionary={}
# These large painted impact textures belong to actual placed guardians,
# just like their animation frames. Do not load every effect at startup.
const GUARDIAN_IMPACT_PATHS={
	"tide":"res://assets/tide-pulse-painted.webp",
	"etcher":"res://assets/moon-etch-sigil.webp",
	"glacier":"res://assets/glacier-slash-vfx.webp"
}
var guardian_impact_cache:Dictionary={}
func guardian_impact_art(kind:String)->Texture2D:
	if not GUARDIAN_IMPACT_PATHS.has(kind):return null
	if not guardian_impact_cache.has(kind):
		var art:Texture2D=load(GUARDIAN_IMPACT_PATHS[kind])
		assert(art!=null)
		guardian_impact_cache[kind]=art
		if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_GUARDIAN_IMPACT_LOADED ",kind," ",guardian_impact_cache.size())
	return guardian_impact_cache[kind]
func guardian_pose_family(kind:String)->Array[Texture2D]:
	if guardian_pose_cache.has(kind):return guardian_pose_cache[kind]
	var frames:Array[Texture2D]=[]
	if not GUARDIAN_POSE_PREFIX.has(kind):return frames
	for i in range(4):
		if i==0 and GUARDIAN_POSE_IDLE.has(kind):frames.append(GUARDIAN_POSE_IDLE[kind])
		else:frames.append(load("res://assets/%s-%d.webp" % [GUARDIAN_POSE_PREFIX[kind],i]))
	guardian_pose_cache[kind]=frames
	return frames
func prepare_guardian_art(t:Dictionary)->void:
	var kind:String=t.type
	if kind=="blade" and battle.guardian_skin_id=="ember":kind="blade_ember"
	if kind=="spirit" and battle.guardian_skin_id=="moon":kind="spirit_moon"
	if GUARDIAN_POSE_PREFIX.has(kind):guardian_pose_family(kind)
	if GUARDIAN_IMPACT_PATHS.has(t.type):guardian_impact_art(t.type)
func guardian_attack_texture(t:Dictionary)->Texture2D:
	prepare_guardian_art(t)
	if t.type=="glacier":return guardian_pose_family("glacier")[battle.glacier_pose(t)]
	if t.type=="prism":return PRISM_CAST[battle.prism_pose(t)]
	if t.type=="etcher":return ETCHER_CAST[battle.etcher_pose(t)]
	if t.type=="quill":return QUILL_CAST[battle.quill_pose(t)]
	if t.type=="exorcist":return SEAL_MONK_CAST[battle.seal_pose(t)]
	if t.type=="tide":return TIDE_CAST[battle.tide_pose(t)]
	if t.type=="thunder":return THUNDER_CAST[battle.thunder_pose(t)]
	var frame:int=battle.archer_frame(t.id)
	if t.type=="spirit" and frame>=0:return SPIRIT_MOON_DRAW[frame] if battle.guardian_skin_id=="moon" else SPIRIT_DRAW[frame]
	if t.type=="frost" and frame>=0:return FROST_CAST[frame]
	if t.type=="flame" and frame>=0:return EMBER_CAST[frame]
	var strike_frame:int=battle.blade_frame(t.id)
	if t.type=="blade" and strike_frame>=0:return BLADE_EMBER_SWING[strike_frame] if battle.guardian_skin_id=="ember" else BLADE_SWING[strike_frame]
	return guardian_texture(t.type)
func archer_facing(t:Dictionary)->float:
	if not battle.archer_draws.has(t.id):return 1.0
	return -1.0 if float(battle.archer_draws[t.id].target.x)<float(t.cell.x) else 1.0
func blade_facing(t:Dictionary)->float:
	if not battle.blade_strikes.has(t.id):return 1.0
	return -1.0 if float(battle.blade_strikes[t.id].target.x)<float(t.cell.x) else 1.0
# Placed guardians have fixed ground anchors. Retain their two shared
# meshes until the visible formation or field geometry actually changes.
const GUARDIAN_BASE_RING=preload("res://assets/fx/guardian-base-ring.svg")
var guardian_base_shadow_mesh:MultiMesh
var guardian_base_ring_mesh:MultiMesh
var guardian_base_capacity:int=0
var guardian_base_previous:Array[Dictionary]=[]
var guardian_base_updates:int=0
var guardian_base_reported:bool=false
func guardian_base_entries(unit:float)->Array[Dictionary]:
	var entries:Array[Dictionary]=[]
	if not battle:return entries
	for t in battle.towers:
		var pos:=center(Vector2(t.cell))
		if not unit_art_visible(pos,unit):continue
		var anchor:=pos+Vector2(0,unit*0.24)
		var rect:=contact_shadow_rect(anchor,unit*0.38,1.0)
		entries.append({"rect":rect,"color":Color(str(battle.data.towers[t.type].color),0.82)})
	return entries
func make_guardian_base_mesh(capacity:int,quad:QuadMesh)->MultiMesh:
	var mesh:=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_2D
	mesh.use_colors=true
	mesh.mesh=quad
	mesh.instance_count=capacity
	return mesh
func update_guardian_base_meshes(entries:Array[Dictionary])->void:
	if entries==guardian_base_previous:return
	guardian_base_previous=entries
	guardian_base_updates+=1
	if entries.is_empty():
		if guardian_base_shadow_mesh:guardian_base_shadow_mesh.visible_instance_count=0
		if guardian_base_ring_mesh:guardian_base_ring_mesh.visible_instance_count=0
		return
	if not guardian_base_shadow_mesh or entries.size()>guardian_base_capacity:
		var quad:=QuadMesh.new();quad.size=Vector2.ONE
		guardian_base_capacity=maxi(16,entries.size()*2)
		guardian_base_shadow_mesh=make_guardian_base_mesh(guardian_base_capacity,quad)
		guardian_base_ring_mesh=make_guardian_base_mesh(guardian_base_capacity,quad)
	guardian_base_shadow_mesh.visible_instance_count=entries.size()
	guardian_base_ring_mesh.visible_instance_count=entries.size()
	for i in range(entries.size()):
		var rect:Rect2=entries[i].rect
		var transform:=Transform2D(0.0,rect.size,0.0,rect.get_center())
		guardian_base_shadow_mesh.set_instance_transform_2d(i,transform)
		guardian_base_shadow_mesh.set_instance_color(i,Color(0.035,0.03,0.08,0.92))
		guardian_base_ring_mesh.set_instance_transform_2d(i,transform)
		guardian_base_ring_mesh.set_instance_color(i,entries[i].color)
func draw_guardian_base_batch(unit:float)->void:
	var entries:=guardian_base_entries(unit)
	update_guardian_base_meshes(entries)
	if entries.is_empty():return
	draw_multimesh(guardian_base_shadow_mesh,GROUND_SHADOW)
	draw_multimesh(guardian_base_ring_mesh,GUARDIAN_BASE_RING)
	if not guardian_base_reported and OS.is_debug_build() and OS.has_feature("android"):
		guardian_base_reported=true
		print("SS_NATIVE_GUARDIAN_BASE_BATCH ",entries.size())
var guardian_cue_reported:Dictionary={}
var guardian_tier_reported:Dictionary={}
func draw_guardian_cue(base:Vector2,unit:float,t:Dictionary)->void:
	var cue:Dictionary=battle.guardian_cues.get(t.id,{})
	if cue.is_empty():return
	var alpha:=clampf(float(cue.time)/battle.GUARDIAN_CUE_TIME,0.0,1.0)
	var age:=1.0-alpha
	var ink:=Color("#ffe09b") if cue.kind=="upgrade" else Color(str(battle.data.towers[t.type].color)).lightened(0.44)
	var radius:=unit*(0.25+age*0.50)
	draw_arc(base,radius,0,TAU,28,Color(ink,alpha*0.9),3,true)
	draw_arc(base,radius*0.65,0,TAU,24,Color(ink,alpha*0.42),unit*0.065,true)
	if cue.kind=="upgrade":
		for i in range(3):
			var at:=base+Vector2((i-1)*unit*0.17,-unit*(0.28+age*0.50))
			draw_line(at+Vector2(-unit*0.08,unit*0.08),at,Color(ink,alpha),2.3,true)
			draw_line(at,at+Vector2(unit*0.08,unit*0.08),Color(ink,alpha),2.3,true)
	if not guardian_cue_reported.has(cue.kind) and OS.is_debug_build() and OS.has_feature("android"):
		guardian_cue_reported[cue.kind]=true
		print("SS_NATIVE_GUARDIAN_CUE ",cue.kind," ",t.type," ",t.level)
func guardian_visual_offset(t:Dictionary)->Vector2:
	for fx in battle.attack_fx:
		if fx.kind in ["shot","glacier_strike"] and fx.origin==Vector2(t.cell):
			var direction:Vector2=(center(fx.target)-center(fx.origin)).normalized()
			return direction*sin(PI*clampf(float(fx.time)/float(fx.duration),0.0,1.0))*4.0
	return Vector2.ZERO
var hero_relocation_reported:bool=false
var hero_relocation_frames:Array[Texture2D]=[]
var hero_relocation_skin:String=""
var hero_relocation_poses_reported:Dictionary={}
func hero_relocation_family()->String:
	if not battle:return ""
	if battle.hero_id in ["yuki","ren","sora","aiko","mira","hana"]:return battle.hero_id
	if battle.hero_id=="akira" and battle.hero_skin_id in ["default","moon","ember","solar"]:return battle.hero_skin_id
	return ""
func hero_relocation_pose()->int:
	if not battle or hero_relocation_family().is_empty() or battle.hero_relocation_fx.is_empty() or battle.swing_frame()>=0:return -1
	if battle.hero_id=="ren" and battle.ren_pose()>0:return -1
	if battle.hero_id=="sora" and battle.sora_pose()>0:return -1
	if battle.hero_id=="aiko" and battle.aiko_pose()>0:return -1
	if battle.hero_id=="mira" and battle.mira_pose()>0:return -1
	if battle.hero_id=="hana" and battle.hana_pose()>0:return -1
	var age:=1.0-clampf(float(battle.hero_relocation_fx.time)/battle.HERO_RELOCATION_FX_TIME,0.0,1.0)
	return clampi(floori(age*4.0),0,3)
func hero_relocation_texture()->Texture2D:
	var pose:=hero_relocation_pose()
	if pose<0:return null
	var family:=hero_relocation_family()
	if hero_relocation_frames.is_empty() or hero_relocation_skin!=family:
		hero_relocation_skin=family
		var prefix:="%s-relocate" % family if family in ["yuki","ren","sora","aiko","mira","hana"] else ("akira-relocate" if family=="default" else "akira-%s-relocate" % family)
		hero_relocation_frames=load_pose_frames(prefix)
	return hero_relocation_frames[pose]
func hero_relocation_facing()->float:
	if not battle or battle.hero_relocation_fx.is_empty():return 1.0
	return -1.0 if battle.hero_relocation_fx.target.x<battle.hero_relocation_fx.origin.x else 1.0
func draw_hero_relocation(unit:float)->void:
	if battle.hero_relocation_fx.is_empty():return
	var fx:Dictionary=battle.hero_relocation_fx
	var alpha:=clampf(float(fx.time)/battle.HERO_RELOCATION_FX_TIME,0.0,1.0)
	var age:=1.0-alpha
	var origin:=center(fx.origin)
	var target:=center(fx.target)
	var tint:=Color(str(battle.hero.color)).lightened(0.32)
	# Both rings mark genuine endpoints. A brief afterimage follows only
	# the original road edges; it is not a second hero or damage source.
	draw_arc(origin,unit*(0.18+age*0.33),0,TAU,30,Color(tint,alpha*0.50),2.0,true)
	draw_arc(target,unit*(0.23+age*0.36),0,TAU,30,Color(tint,alpha*0.95),3.0,true)
	var route:Array=fx.get("route",[])
	if route.size()>=2:
		var span:=float(route.size()-1)
		var progress:=clampf(age*span,0.0,span)
		var segment:=mini(floori(progress),route.size()-2)
		var from:=center(Vector2(route[segment]))
		var to:=center(Vector2(route[segment+1]))
		var echo:=from.lerp(to,progress-float(segment))
		# Restrict the ribbon to its latest two legitimate route edges.
		# No diagonal through an adjacent wall, and no long bright line
		# that would obscure the battle on a distant move.
		var trace:=PackedVector2Array()
		for i in range(maxi(0,segment-1),segment+1):trace.append(center(Vector2(route[i])))
		trace.append(echo)
		if trace.size()>=2:
			draw_polyline(trace,Color(tint,alpha*0.20),unit*.14,true)
			draw_polyline(trace,Color(tint,alpha*.70),2.6,true)
		var art:=hero_relocation_texture()
		if art:
			var extent:=unit*1.65
			var direction:=-1.0 if to.x<from.x else 1.0
			draw_set_transform(grounded_art_center(echo,unit*1.30,extent),0,Vector2(direction,1))
			draw_texture_rect(art,Rect2(-Vector2.ONE*extent*.5,Vector2.ONE*extent),false,Color(1,1,1,alpha*.28))
			draw_set_transform(Vector2.ZERO)
	if not hero_relocation_reported and OS.is_debug_build() and OS.has_feature("android"):
		hero_relocation_reported=true
		print("SS_NATIVE_HERO_RELOCATION_FX ",battle.hero_id," ",fx.origin," ",fx.target)
		print("SS_NATIVE_HERO_ROUTE_ECHO ",route.size())
var skill_ready_reported:bool=false
func draw_skill_ready_pulse(at:Vector2,unit:float)->void:
	if battle.skill_ready_pulse<=0.0 or battle.skill_cd>0.0:return
	var alpha:=clampf(battle.skill_ready_pulse/battle.SKILL_READY_PULSE_TIME,0.0,1.0)
	var age:=1.0-alpha
	var radius:=unit*(0.43+age*0.37)
	draw_arc(at,radius,0,TAU,32,Color("#ffe5a2",alpha*0.90),3.0,true)
	draw_arc(at,radius*0.76,0,TAU,24,Color(str(battle.hero.color),alpha*0.55),2.2,true)
	if not skill_ready_reported and OS.is_debug_build() and OS.has_feature("android"):
		skill_ready_reported=true
		print("SS_NATIVE_SKILL_READY_PULSE ",battle.hero_id)
func hero_texture()->Texture2D:
	if battle and battle.hero_id=="akira":
		if battle.hero_skin_id=="solar":return PAINTED_AKIRA_SOLAR
		if battle.hero_skin_id=="ember":return PAINTED_AKIRA_EMBER
		return PAINTED_AKIRA_MOON if battle.hero_skin_id=="moon" else PAINTED_AKIRA
	if battle and battle.hero_id=="yuki":return PAINTED_YUKI
	if battle and battle.hero_id=="ren":return PAINTED_REN
	if battle and battle.hero_id=="sora":return PAINTED_SORA
	if battle and battle.hero_id=="aiko":return PAINTED_AIKO
	if battle and battle.hero_id=="mira":return PAINTED_MIRA
	if battle and battle.hero_id=="hana":return PAINTED_HANA
	return atlas_hero
func hero_attack_texture()->Texture2D:
	load_selected_hero_frames()
	if battle.hero_id=="ren":return REN_STRIKE[battle.ren_pose()]
	if battle.hero_id=="sora":return SORA_STRIKE[battle.sora_pose()]
	if battle.hero_id=="aiko":return AIKO_CAST[battle.aiko_pose()]
	if battle.hero_id=="mira":return MIRA_STRIKE[battle.mira_pose()]
	if battle.hero_id=="hana":return HANA_CAST[battle.hana_pose()]
	var frame:int=battle.swing_frame()
	if battle.hero_id=="akira" and frame>=0:
		if battle.hero_skin_id=="ember":return AKIRA_EMBER_SWING[frame]
		if battle.hero_skin_id=="moon":return AKIRA_MOON_SWING[frame]
		if battle.hero_skin_id=="solar":return AKIRA_SOLAR_SWING[frame]
		return AKIRA_SWING[frame]
	if battle.hero_id=="yuki" and frame>=0:return YUKI_CAST[frame]
	return hero_texture()
func hero_swing_facing()->float:
	if battle.hero_swing.is_empty():return 1.0
	return -1.0 if float(battle.hero_swing.target.x)<float(battle.hero_swing.origin.x) else 1.0
func hero_visual_offset()->Vector2:
	if not battle:return Vector2.ZERO
	var offset:=Vector2(0,sin(battle.elapsed*5.0)*1.8)
	for fx in battle.attack_fx:
		if fx.kind in ["hero","sora_impact"] and fx.origin==battle.hero_cell:
			var direction:Vector2=(center(fx.target)-center(fx.origin)).normalized()
			offset+=direction*sin(PI*clampf(float(fx.time)/float(fx.duration),0.0,1.0))*7.0
			break
	return offset
const GUARDIAN_RANGE_RING=preload("res://assets/guardian-range-ring.svg")
# The original ellipse radius maps to the vector circle's exact
# 250-pixel centerline. Its transparent padding avoids clipped strokes.
func selected_range_texture_rect(cell:Vector2i,radius:float)->Rect2:
	var extent:=Vector2(size.x/10.0,size.y/8.0)*radius*(512.0/250.0)
	return Rect2(center(Vector2(cell))-extent*.5,extent)
func selected_range()->float:
	if not battle or selected_cell.x<0 or selected_cell.x>=10 or selected_cell.y<0 or selected_cell.y>=8:return 0.0
	var t:=battle.tower_at(selected_cell)
	return battle.guardian_range(t) if not t.is_empty() else 0.0
func route_geometry()->PackedVector2Array:
	var points:=PackedVector2Array()
	if battle:
		for cell in battle.path:points.append(center(cell))
	return points
func route_stone_seams(width:float)->Array[PackedVector2Array]:
	var seams:Array[PackedVector2Array]=[]
	var points:=route_geometry()
	for i in range(points.size()-1):
		var forward:Vector2=(points[i+1]-points[i]).normalized()
		var side:=Vector2(-forward.y,forward.x)
		# Two cut-stone joints per tile segment, leaving rounded corners intact.
		for fraction in [0.28,0.72]:
			var p:Vector2=points[i].lerp(points[i+1],fraction)
			seams.append(PackedVector2Array([p-side*width*0.42,p+side*width*0.42]))
	return seams
func route_stone_blocks(width:float)->Array[PackedVector2Array]:
	var blocks:Array[PackedVector2Array]=[]
	var points:=route_geometry()
	for i in range(points.size()-1):
		var forward:Vector2=(points[i+1]-points[i]).normalized()
		var side:=Vector2(-forward.y,forward.x)
		for j in range(3):
			var a:Vector2=points[i].lerp(points[i+1],[0.06,0.30,0.74][j])
			var z:Vector2=points[i].lerp(points[i+1],[0.26,0.70,0.94][j])
			var edge:=width*0.37
			blocks.append(PackedVector2Array([a-side*edge,z-side*edge,z+side*edge,a+side*edge]))
	return blocks
func prepare_route_cache(width:float)->void:
	if cached_route_size==size and is_equal_approx(cached_route_width,width) and is_same(cached_route_battle,battle):return
	cached_route_size=size;cached_route_width=width;cached_route_battle=battle
	cached_route_points=route_geometry()
	cached_route_seams=route_stone_seams(width)
	cached_route_blocks=route_stone_blocks(width)
	route_cache_builds+=1
# Original painted road surface sampled in field-space, so bends share
# continuous texture coordinates and never paint outside road geometry.
const ROAD_STONE_HD=preload("res://assets/road-stone-hd.webp")
var realm_road_art:Texture2D=ROAD_STONE_HD
var realm_road_key:String="default"
func load_realm_road_art()->void:
	realm_road_key="sakura" if realm_index==0 else ("jade" if realm_index==8 else ("tide" if realm_index in [21,22] else ("frost" if realm_index in [3,15] else ("ember" if realm_index in [7,16] else "default"))))
	realm_road_art=ROAD_STONE_HD if realm_road_key=="default" else load("res://assets/%s-road-stone-hd.webp" % realm_road_key)
	assert(realm_road_art!=null)
func route_edge_color(alternate:bool)->Color:
	if forbidden_archive:return Color("#be9660") if alternate else Color("#9e88d2")
	if realm_road_key=="tide":return Color("#438fb6") if alternate else Color("#49a39f")
	if realm_road_key=="frost":return Color("#6385c6") if alternate else Color("#7fbbcf")
	if realm_road_key=="ember":return Color("#ad7497") if alternate else Color("#d18d5d")
	if realm_road_key=="sakura":return Color("#85aeb9") if alternate else Color("#c79b91")
	if realm_road_key=="jade":return Color("#76bdc6") if alternate else Color("#c0c99d")
	if alternate:return Color("#718ca5")
	var road:=Color(str(battle.map.road))
	return road.lerp(Color(str(battle.map.ground)),0.20) if PAINTED_REALMS.has(realm_index) else road
func route_surface_tint(road:Color,alternate:bool)->Color:
	if forbidden_archive:return Color("#ffe1b0") if alternate else Color("#ded0ff")
	if realm_road_key=="tide":return Color("#c7e8ff") if alternate else Color("#e4fff5")
	if realm_road_key=="frost":return Color("#adc7f9") if alternate else Color("#d7f4ff")
	if realm_road_key=="ember":return Color("#d5b1da") if alternate else Color("#ffe4cf")
	if realm_road_key=="sakura":return Color("#c9e7f0") if alternate else Color("#f8e2d6")
	if realm_road_key=="jade":return Color("#92bbd0") if alternate else Color("#9fbea4")
	return road.lerp(Color.WHITE,0.35 if alternate else 0.62)
var road_hd_reported:bool=false
func road_uv(poly:PackedVector2Array)->PackedVector2Array:
	var uv:=PackedVector2Array()
	for p in poly:uv.append(Vector2(p.x/maxf(size.x,1.0),p.y/maxf(size.y,1.0)))
	return uv
func draw_road_surface(points:PackedVector2Array,width:float,tint:Color,canvas:CanvasItem)->void:
	if points.size()<2:return
	for i in range(points.size()-1):
		var side:Vector2=(points[i+1]-points[i]).normalized().orthogonal()*width*0.5
		var poly:=PackedVector2Array([points[i]-side,points[i+1]-side,points[i+1]+side,points[i]+side])
		canvas.draw_polygon(poly,PackedColorArray([tint]),road_uv(poly),realm_road_art)
	for pos in points:
		var contour:=PackedVector2Array()
		for j in range(24):contour.append(pos+Vector2.from_angle(TAU*j/24.0)*width*0.5)
		canvas.draw_polygon(contour,PackedColorArray([tint]),road_uv(contour),realm_road_art)
	if not road_hd_reported and OS.is_debug_build() and OS.has_feature("android"):
		road_hd_reported=true
		print("SS_NATIVE_ROAD_HD ",realm_road_art.get_width()," ",realm_road_art.get_height())
		print("SS_NATIVE_REALM_ROAD ",realm_index," ",realm_road_key)
func draw_route(dx:float,dy:float,canvas:CanvasItem)->void:
	var width:=minf(dx,dy)*0.72
	prepare_route_cache(width)
	var points:=cached_route_points
	if points.size()<2:return
	var road:=route_edge_color(false)
	var accent:=Color(str(battle.map.color))
	# Continuous rounded road, not a chain of flat opaque rectangles.
	for i in range(points.size()-1):
		canvas.draw_line(points[i],points[i+1],road.darkened(0.64),width+8,true)
	for pos in points:canvas.draw_circle(pos,(width+8)/2,road.darkened(0.64))
	# Warm edge highlights and real painted texture, no opaque flat blocks.
	for i in range(points.size()-1):
		canvas.draw_line(points[i],points[i+1],road.lightened(0.18),width+1,true)
	for pos in points:canvas.draw_circle(pos,width*0.5,road.lightened(0.18))
	draw_road_surface(points,width*0.94,route_surface_tint(road,false),canvas)
	for i in range(1,points.size()-1,2):
		var forward:Vector2=(points[i+1]-points[i]).normalized()
		var side:=Vector2(-forward.y,forward.x)
		var p:Vector2=(points[i]+points[i+1])*0.5
		var arrow:=PackedVector2Array([p-forward*7+side*7,p+forward*5,p-forward*7-side*7])
		canvas.draw_polyline(arrow,accent.darkened(0.58),2.5,true)
func draw_alternate_route(dx:float,dy:float,canvas:CanvasItem)->void:
	if battle.alternate_path.is_empty():return
	var width:=minf(dx,dy)*0.72
	var road:=route_edge_color(true)
	var points:=PackedVector2Array()
	for cell in battle.alternate_path:points.append(center(cell))
	for i in range(points.size()-1):
		canvas.draw_line(points[i],points[i+1],road.darkened(0.64),width+8,true)
	for pos in points:canvas.draw_circle(pos,(width+8)/2,road.darkened(0.64))
	for i in range(points.size()-1):
		canvas.draw_line(points[i],points[i+1],road.lightened(0.27),width,true)
	for pos in points:canvas.draw_circle(pos,width*0.5,road.lightened(0.27))
	draw_road_surface(points,width*0.92,route_surface_tint(road,true),canvas)
	for i in range(points.size()-1):
		var forward:Vector2=(points[i+1]-points[i]).normalized()
		var side:=forward.orthogonal()
		var mid:=points[i].lerp(points[i+1],0.5)
		canvas.draw_polyline(PackedVector2Array([mid-forward*6+side*5,mid+forward*5,mid-forward*6-side*5]),Color("#b8e0f5"),2,true)
func shrine_health_ratio()->float:
	if not battle or battle.max_lives<=0:return 0.0
	return clampf(float(battle.lives)/float(battle.max_lives),0.0,1.0)
func shrine_glow()->Color:
	return Color("#9de9e8") if shrine_health_ratio()>0.35 else Color("#ff846e")
# Original alpha-painted scene props with true shrine state kept on
# independent health ring. Both gate badges remain above their entrances.
const PORTAL_LANDMARK_HD=preload("res://assets/portal-landmark-hd.webp")
const SHRINE_LANDMARK_HD=preload("res://assets/shrine-landmark-hd.webp")
# Keep the default portal resident; only snowy battlefields load the
# appropriate painted texture, never the entire realm-art collection.
var realm_portal_art:Texture2D=PORTAL_LANDMARK_HD
var realm_portal_key:String="default"
func load_realm_portal_art()->void:
	realm_portal_key="mirror" if mirror_court else ("jade" if jade_throne else ("sakura" if realm_index==0 else ("frost" if realm_index in [3,15] else ("ember" if realm_index in [7,16] else ("tide" if realm_index in [21,22] else "default")))))
	if clockwork_arena or realm_index==13:realm_portal_key="clockwork"
	if forbidden_archive:realm_portal_key="forbidden"
	realm_portal_art=PORTAL_LANDMARK_HD if realm_portal_key=="default" else load("res://assets/%s-portal-landmark-hd.webp" % realm_portal_key)
	assert(realm_portal_art!=null)
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_REALM_PORTAL ",realm_index," ",realm_portal_key," ",realm_portal_art.get_width())
var realm_shrine_art:Texture2D=SHRINE_LANDMARK_HD
var realm_shrine_key:String="default"
func load_realm_shrine_art()->void:
	realm_shrine_key="mirror" if mirror_court else ("jade" if jade_throne else ("sakura" if realm_index==0 else ("frost" if realm_index in [3,15] else ("ember" if realm_index in [7,16] else ("tide" if realm_index in [21,22] else "default")))))
	if clockwork_arena or realm_index==13:realm_shrine_key="clockwork"
	if forbidden_archive:realm_shrine_key="forbidden"
	realm_shrine_art=SHRINE_LANDMARK_HD if realm_shrine_key=="default" else load("res://assets/%s-shrine-landmark-hd.webp" % realm_shrine_key)
	assert(realm_shrine_art!=null)
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_REALM_SHRINE ",realm_index," ",realm_shrine_key," ",realm_shrine_art.get_width())
var landmark_hd_reported:bool=false
func landmark_rect(center_point:Vector2,unit:float)->Rect2:
	var extent:=unit*1.02
	return Rect2(center_point-Vector2.ONE*extent*0.5,Vector2.ONE*extent)
# One small reusable contact-shadow texture replaces solid flattened
# circle meshes and their transform changes beneath moving battlefield art.
const GROUND_SHADOW=preload("res://assets/fx/ground-shadow.svg")
var contact_shadow_reported:bool=false
func contact_shadow_rect(at:Vector2,radius:float,flatten:float)->Rect2:
	var half:=Vector2(radius,radius*flatten)
	return Rect2(at-half,half*2.0)
func draw_contact_shadow(at:Vector2,radius:float,flatten:float,tint:Color)->void:
	draw_texture_rect(GROUND_SHADOW,contact_shadow_rect(at,radius,flatten),false,tint)
	if not contact_shadow_reported and OS.is_debug_build() and OS.has_feature("android"):
		contact_shadow_reported=true
		print("SS_NATIVE_CONTACT_SHADOW ",GROUND_SHADOW.get_width()," ",GROUND_SHADOW.get_height())
var gate_pulse_reported:Dictionary={}
const GATE_SPAWN_PULSE_ART=preload("res://assets/fx/gate-spawn-pulse.svg")
func gate_pulse_rect(inlet:Vector2,unit:float,alpha:float)->Rect2:
	var radius:=unit*(0.20+(1.0-alpha)*0.48)
	return Rect2(inlet-Vector2.ONE*radius,Vector2.ONE*radius*2.0)
func gate_pulse_color()->Color:
	if realm_portal_key=="sakura":return Color("#ffd0ef")
	if realm_portal_key=="mirror":return Color("#c4aeff")
	if realm_portal_key=="jade":return Color("#b7f6c0")
	if realm_portal_key=="clockwork":return Color("#8ffbf0")
	if realm_portal_key=="forbidden":return Color("#eac4ff")
	return Color("#b6efff") if realm_portal_key=="frost" else (Color("#ffbf6b") if realm_portal_key=="ember" else (Color("#8dfdec") if realm_portal_key=="tide" else Color("#d5afff")))
func draw_gate_spawn_pulse(inlet:Vector2,unit:float,lane:int)->void:
	var remaining:float=float(battle.gate_spawn_pulses.get(lane,0.0))
	if remaining<=0:return
	var alpha:=clampf(remaining/battle.GATE_SPAWN_PULSE_TIME,0.0,1.0)
	var tint:=gate_pulse_color()
	# A real gate spawn may fire every few simulation ticks on busy
	# waves. Replace repeated spark geometry with one original,
	# alpha-painted motif; preserve exact event radius, timing and tint.
	draw_texture_rect(GATE_SPAWN_PULSE_ART,gate_pulse_rect(inlet,unit,alpha),false,Color(tint,alpha*(0.78 if visual_quality=="balanced" else 1.0)))
	if not gate_pulse_reported.has(lane) and OS.is_debug_build() and OS.has_feature("android"):
		gate_pulse_reported[lane]=true
		print("SS_NATIVE_GATE_SPAWN_PULSE ",lane," ",realm_portal_key)
# The painted gate and matching ground shadow never change during a
# battle. Include them in both one-shot terrain surfaces instead of
# redrawing the same textures on every wave frame. Rotation and actual
# spawn pulses stay in the live layer at exactly the same entrances.
var static_gate_art_reported:bool=false
func static_gate_landmark_entries(unit:float)->Array[Dictionary]:
	var entries:Array[Dictionary]=[]
	if not battle or battle.path.is_empty():return entries
	var gates:Array[Vector2]=[battle.path[0]]
	if not battle.alternate_path.is_empty():gates.append(battle.alternate_path[0])
	for cell in gates:
		var inlet:=center(cell)
		var r:=unit*0.43
		entries.append({"gate":landmark_rect(inlet,unit),"shadow":contact_shadow_rect(inlet+Vector2(0,r*0.34),r,0.38)})
	return entries
func draw_static_gate_landmarks(canvas:CanvasItem,unit:float)->void:
	var entries:=static_gate_landmark_entries(unit)
	for entry in entries:
		canvas.draw_texture_rect(GROUND_SHADOW,entry.shadow,false,Color(0.02,0.02,0.05,0.76))
		canvas.draw_texture_rect(realm_portal_art,entry.gate,false)
	if not static_gate_art_reported and not entries.is_empty() and OS.is_debug_build() and OS.has_feature("android"):
		static_gate_art_reported=true
		print("SS_NATIVE_STATIC_GATE_ART ",realm_portal_key," ",entries.size())
func draw_portal_landmark(inlet:Vector2,unit:float,lane:int=0)->void:
	var accent:=Color(str(battle.map.color))
	var r:=unit*0.43
	var phase:=battle.elapsed*1.1
	draw_arc(inlet,r*0.88,phase,phase+PI*0.72,20,Color(accent.lightened(0.6),0.52),2,true)
	draw_gate_spawn_pulse(inlet,unit,lane)
# The shrine shadow, actual image and dark outline only change when
# the shrine enters/leaves its low-health tint band. Bake them beside
# the painted entrance; keep the exact live HP arc above this surface.
func shrine_low_health_band()->bool:return shrine_health_ratio()<=0.35
func static_shrine_entry(unit:float)->Dictionary:
	var at:=center(battle.path[-1])
	var r:=unit*.46
	return {"at":at,"radius":r,"shadow":contact_shadow_rect(at+Vector2(0,r*.34),r,.38),"image":landmark_rect(at,unit),"tint":Color("#ffc1c1") if shrine_low_health_band() else Color.WHITE}
func draw_static_shrine_base(canvas:CanvasItem,unit:float)->void:
	var entry:=static_shrine_entry(unit)
	canvas.draw_texture_rect(GROUND_SHADOW,entry.shadow,false,Color(0.01,0.04,0.08,0.76))
	canvas.draw_texture_rect(realm_shrine_art,entry.image,false,entry.tint)
	canvas.draw_arc(entry.at,entry.radius,0,TAU,36,Color("#192833"),4,true)
func draw_shrine_landmark(shrine:Vector2,unit:float)->void:
	var glow:=shrine_glow()
	var r:=unit*0.46
	draw_arc(shrine,r,-PI*0.5,-PI*0.5+TAU*shrine_health_ratio(),36,glow,3,true)
	if not landmark_hd_reported and OS.is_debug_build() and OS.has_feature("android"):
		landmark_hd_reported=true
		print("SS_NATIVE_LANDMARK_HD ",PORTAL_LANDMARK_HD.get_width()," ",SHRINE_LANDMARK_HD.get_width())
func gate_badges()->Array[Dictionary]:
	var badges:Array[Dictionary]=[]
	if not battle or battle.alternate_path.is_empty():return badges
	badges.append({"label":"A","cell":battle.path[0],"color":Color("#f4c780")})
	badges.append({"label":"B","cell":battle.alternate_path[0],"color":Color("#9edcff")})
	return badges
# Gate identity is a fixed, original vector stamp; only actual queue
# pressure is dynamic. Preserve the previous center, hit-independent
# outline radius, colors and layering, but replace repeated text and
# circle submission with one texture quad for each visible gate.
const GATE_BADGE_ART={"A":preload("res://assets/gate-badge-a.svg"),"B":preload("res://assets/gate-badge-b.svg")}
func gate_badge_position(cell:Vector2,unit:float)->Vector2:
	return center(cell)+Vector2(unit*0.24,unit*0.28)
func gate_badge_rect(cell:Vector2,unit:float)->Rect2:
	var extent:=unit*.20+2.0
	return Rect2(gate_badge_position(cell,unit)-Vector2.ONE*extent,Vector2.ONE*extent*2.0)
func draw_gate_badges(unit:float)->void:
	var upcoming:Array[int]=battle.upcoming_lane_counts()
	var badges:=gate_badges()
	if not gate_labels_reported and not badges.is_empty() and OS.is_debug_build() and OS.has_feature("android"):
		gate_labels_reported=true
		print("SS_NATIVE_GATE_BADGES A B")
		print("SS_NATIVE_GATE_BADGE_STAMPS ",badges.size())
	for badge in badges:
		var position:=gate_badge_position(badge.cell,unit)
		var radius:=unit*0.20
		if upcoming[0]!=upcoming[1] and (badge.label=="A" if upcoming[0]>upcoming[1] else badge.label=="B"):
			draw_arc(position,radius+4.0,0,TAU,24,Color("#ffe8a4"),3,true)
		draw_texture_rect(GATE_BADGE_ART[badge.label],gate_badge_rect(badge.cell,unit),false)
func highlighted_cells()->Array[Vector2i]:
	var targets:Array[Vector2i]=[]
	if not battle or battle.phase not in ["build","wave"]:return targets
	if interaction_mode=="move" and battle.hero_cd<=0:
		for cell in battle.path_cells:targets.append(Vector2i(cell))
	elif interaction_mode=="skill":
		for cell in battle.skill_target_counts():targets.append(cell)
	return targets
func blocked_texture()->Texture2D:
	if realm_index==13 or clockwork_arena:
		if clockwork_obstacle_art==null:clockwork_obstacle_art=load("res://assets/obstacle-clockwork.webp")
		return clockwork_obstacle_art
	match realm_index:
		3,9,12,15,17,19,22:return OBSTACLE_ICE
		4,20:return OBSTACLE_STUMP
		5,11,14,16:return OBSTACLE_OBELISK
		6,10,21:return OBSTACLE_CARGO
	return OBSTACLE_ROCK
func draw_blocked_pad(cell:Vector2i,dx:float,dy:float,canvas:CanvasItem)->void:
	var p:=center(Vector2(cell))
	var unit:=minf(dx,dy)
	var pad:=Rect2(p-Vector2(dx,dy)*0.39,Vector2(dx,dy)*0.78)
	canvas.draw_rect(pad,Color(0.07,0.09,0.14,0.32))
	canvas.draw_rect(pad,Color("#8c7789"),false,1.5,true)
	canvas.draw_set_transform(p+Vector2(0,unit*0.23),0,Vector2(1,0.4))
	canvas.draw_circle(Vector2.ZERO,unit*0.32,Color(0.03,0.02,0.08,0.6))
	canvas.draw_set_transform(Vector2.ZERO)
	canvas.draw_texture_rect(blocked_texture(),Rect2(p-Vector2.ONE*unit*0.46,Vector2.ONE*unit*0.92),false)
	if not obstacle_reported and OS.is_debug_build() and OS.has_feature("android"):
		obstacle_reported=true
		print("SS_NATIVE_OBSTACLE_DRAW ",blocked_texture().resource_path)
	var badge:=p+Vector2(dx*0.28,dy*0.28)
	var radius:=unit*0.105
	canvas.draw_circle(badge,radius+1.5,Color("#241d30"))
	canvas.draw_circle(badge,radius,Color("#d89c9c"))
	canvas.draw_line(badge-Vector2.ONE*radius*0.48,badge+Vector2.ONE*radius*0.48,Color("#39222d"),2,true)
	canvas.draw_line(badge+Vector2(-1,1)*radius*0.48,badge+Vector2(1,-1)*radius*0.48,Color("#39222d"),2,true)
# Bounded cinematic particles are sampled from actual synchronized impact
# events. Deterministic trajectories avoid per-frame RNG and state growth.
const CINEMATIC_FX_BUDGET:int=16
var visual_quality:String="cinematic"
func effect_budget()->int:
	return 7 if visual_quality=="balanced" else CINEMATIC_FX_BUDGET
var cinematic_reported:Dictionary={}
func fx_particle_samples(count:int,seed:int=0)->Array[Vector2]:
	var samples:Array[Vector2]=[]
	for i in range(clampi(count,0,12)):
		var angle:=TAU*float(i)/maxi(count,1)+float(seed%31)*0.071
		var length:=0.60+float((i*37+seed*13)%17)/17.0*0.65
		samples.append(Vector2.from_angle(angle)*length)
	return samples
var spark_batch_reported:bool=false
# Impact samples are deterministic for a count and seed. Cache their
# immutable vectors and unit directions, not live origins or alpha,
# so each real effect can reuse them throughout its short lifetime.
const SPARK_SAMPLE_CACHE_CAP:int=32
var spark_sample_cache:Dictionary={}
var spark_sample_builds:int=0
func cached_impact_sample_pairs(count:int,seed:int)->Array[Dictionary]:
	var key:=Vector2i(count,seed)
	if spark_sample_cache.has(key):return spark_sample_cache[key]
	var pairs:Array[Dictionary]=[]
	for sample in fx_particle_samples(count,seed):
		pairs.append({"sample":sample,"direction":sample.normalized()})
	if spark_sample_cache.size()>=SPARK_SAMPLE_CACHE_CAP:spark_sample_cache.erase(spark_sample_cache.keys()[0])
	spark_sample_cache[key]=pairs
	spark_sample_builds+=1
	return pairs
func impact_spark_segments(at:Vector2,extent:float,alpha:float,seed:int,count:int)->PackedVector2Array:
	var travel:=1.0-alpha
	var points:=PackedVector2Array()
	for pair in cached_impact_sample_pairs(count,seed):
		var sample:Vector2=pair.sample
		var direction:Vector2=pair.direction
		var point:=at+sample*extent*(0.15+travel*0.91)
		var tail:=point-direction*extent*(0.12+alpha*0.18)
		points.append(tail);points.append(point)
	return points
const IMPACT_DOT_ART=preload("res://assets/fx/impact-dot.svg")
var impact_dot_positions:PackedVector2Array=PackedVector2Array()
var impact_dot_radii:PackedFloat32Array=PackedFloat32Array()
var impact_dot_alphas:PackedFloat32Array=PackedFloat32Array()
var impact_dot_mesh:MultiMesh
var impact_dot_capacity:int=0
var impact_dot_reported:bool=false
func reset_impact_dot_batch()->void:
	impact_dot_positions.clear();impact_dot_radii.clear();impact_dot_alphas.clear()
func collect_impact_dots(points:PackedVector2Array,extent:float,alpha:float)->void:
	# Retain exactly the former circle centers, radius and opacity.
	var radius:=maxf(1.0,extent*0.034*alpha)
	for i in range(1,points.size(),2):
		impact_dot_positions.append(points[i]);impact_dot_radii.append(radius);impact_dot_alphas.append(alpha)
func update_impact_dot_mesh()->void:
	var count:=impact_dot_positions.size()
	if count==0:
		if impact_dot_mesh:impact_dot_mesh.visible_instance_count=0
		return
	if not impact_dot_mesh or count>impact_dot_capacity:
		var quad:=QuadMesh.new();quad.size=Vector2.ONE
		impact_dot_mesh=MultiMesh.new();impact_dot_mesh.transform_format=MultiMesh.TRANSFORM_2D
		impact_dot_mesh.use_colors=true;impact_dot_mesh.mesh=quad
		impact_dot_capacity=maxi(16,count*2);impact_dot_mesh.instance_count=impact_dot_capacity
	impact_dot_mesh.visible_instance_count=count
	for i in range(count):
		var diameter:=impact_dot_radii[i]*2.0
		impact_dot_mesh.set_instance_transform_2d(i,Transform2D(0.0,Vector2.ONE*diameter,0.0,impact_dot_positions[i]))
		impact_dot_mesh.set_instance_color(i,Color(1,1,1,impact_dot_alphas[i]))
func draw_impact_dot_batch()->void:
	update_impact_dot_mesh()
	if impact_dot_positions.is_empty():return
	draw_multimesh(impact_dot_mesh,IMPACT_DOT_ART)
	if not impact_dot_reported and OS.is_debug_build() and OS.has_feature("android"):
		impact_dot_reported=true
		print("SS_NATIVE_IMPACT_DOT_BATCH ",impact_dot_positions.size())
func draw_impact_sparks(at:Vector2,extent:float,alpha:float,tint:Color,seed:int,count:int=10)->void:
	var travel:=1.0-alpha
	var particle_count:=maxi(3,ceili(count*0.5)) if visual_quality=="balanced" else count
	var points:=impact_spark_segments(at,extent,alpha,seed,particle_count)
	if not points.is_empty():
		# The exact same individual spark lines, in two common-color
		# batches rather than repeating two CanvasItem calls per spark.
		draw_multiline(points,Color(tint,alpha*0.35),extent*0.075,true)
		draw_multiline(points,Color(tint.lightened(0.54),alpha),maxf(1.3,extent*0.024),true)
		if not spark_batch_reported and OS.is_debug_build() and OS.has_feature("android"):
			spark_batch_reported=true
			print("SS_NATIVE_SPARK_BATCH ",points.size()/2," 2")
		collect_impact_dots(points,extent,alpha)
	draw_arc(at,extent*(0.18+travel*0.52),0,TAU,32,Color(tint,alpha*0.60),maxf(1.5,extent*0.045),true)
const HEALING_SIGIL_ART=preload("res://assets/healing-sigil-hd.webp")
var healing_sigil_drawn:=false
func heal_art_texture(fx:Dictionary)->Texture2D:
	if fx.get("kind","")!="heal" or float(fx.get("radius",0.0))<=0.0:return null
	return HEALING_SIGIL_ART
var dragon_breath_reported:bool=false
func dragon_breath_texture(fx:Dictionary)->Texture2D:
	return load_dragon_breath_art() if fx.get("kind","")=="dragon_breath" else null
func draw_dragon_breath(at:Vector2,fx:Dictionary,alpha:float,unit:float)->void:
	var art:=dragon_breath_texture(fx)
	if not art:return
	var age:=1.0-alpha
	var extent:=float(fx.radius)*unit*2.0*(0.52+age*0.48)
	draw_set_transform(at,age*.65)
	draw_texture_rect(art,Rect2(-Vector2.ONE*extent*0.5,Vector2.ONE*extent),false,Color(1,1,1,alpha*0.72))
	draw_set_transform(Vector2.ZERO)
	var points:PackedVector2Array=fx.get("affected_points",PackedVector2Array())
	for i in range(mini(points.size(),2 if visual_quality=="balanced" else 4)):
		var target:=center(points[i])
		draw_arc(target,unit*(0.18+age*.32),0,TAU,22,Color("#c4ebff",alpha*.85),2.5,true)
	if not dragon_breath_reported and OS.is_debug_build() and OS.has_feature("android"):
		dragon_breath_reported=true
		print("SS_NATIVE_RIME_BREATH_ART ",art.get_width()," ",fx.affected_total)
var etcher_art_reported:bool=false
func etcher_mark_texture(fx:Dictionary)->Texture2D:
	return guardian_impact_art("etcher") if fx.get("kind","")=="etcher_mark" else null
func etcher_mark_rect(z:Vector2,unit:float,alpha:float)->Rect2:
	var extent:=unit*(0.50+0.36*(1.0-clampf(alpha,0.0,1.0)))*1.32
	return Rect2(z-Vector2.ONE*extent*0.5,Vector2.ONE*extent)
func draw_painted_etcher_mark(a:Vector2,z:Vector2,fx:Dictionary,alpha:float,unit:float)->void:
	var art:=etcher_mark_texture(fx)
	if not art:return
	var direction:Vector2=(z-a).normalized()
	var start:=a+direction*unit*0.40
	draw_line(start,z,Color(0.74,0.53,1.0,alpha*0.34),unit*0.24,true)
	draw_line(start,z,Color(0.99,0.86,1.0,alpha),2.3,true)
	draw_texture_rect(art,etcher_mark_rect(z,unit,alpha),false,Color(1,1,1,alpha*0.84))
	if not etcher_art_reported and OS.is_debug_build() and OS.has_feature("android"):
		etcher_art_reported=true
		print("SS_NATIVE_PAINTED_ETCHER_MARK ",art.get_width())
var tide_pulse_art_reported:bool=false
func tide_pulse_art_texture(fx:Dictionary)->Texture2D:
	return guardian_impact_art("tide") if fx.get("kind","")=="tide_pulse" and float(fx.get("radius",0.0))>0 else null
func tide_pulse_extent(fx:Dictionary,alpha:float,dx:float,dy:float)->Vector2:
	return Vector2(dx,dy)*float(fx.radius)*2.0*(0.20+0.80*(1.0-clampf(alpha,0.0,1.0)))
func draw_painted_tide_pulse(a:Vector2,z:Vector2,fx:Dictionary,alpha:float,dx:float,dy:float,unit:float)->void:
	var art:=tide_pulse_art_texture(fx)
	if not art:return
	var direction:Vector2=(z-a).normalized()
	var start:=a+direction*unit*0.40
	draw_line(start,z,Color(0.29,0.75,0.97,alpha*0.28),unit*0.20,true)
	draw_line(start,z,Color(0.69,0.96,1.0,alpha),2.3,true)
	var extent:=tide_pulse_extent(fx,alpha,dx,dy)
	draw_texture_rect(art,Rect2(z-extent*0.5,extent),false,Color(1,1,1,alpha*0.76))
	var outline:=PackedVector2Array()
	for i in range(37):
		var angle:=TAU*float(i)/36.0
		outline.append(z+Vector2(cos(angle)*dx,sin(angle)*dy)*float(fx.radius))
	draw_polyline(outline,Color(0.49,0.88,1.0,alpha*0.32),2.0,true)
	if not tide_pulse_art_reported and OS.is_debug_build() and OS.has_feature("android"):
		tide_pulse_art_reported=true
		print("SS_NATIVE_PAINTED_TIDE_PULSE ",art.get_width()," ",fx.radius)
var shrine_impact_reported:bool=false
func draw_shrine_impact(at:Vector2,fx:Dictionary,unit:float,alpha:float)->void:
	var age:=1.0-alpha
	var radius:=unit*(0.34+age*0.78)
	var tint:=Color("#ff846e")
	draw_circle(at,radius,Color(tint,alpha*0.15))
	draw_arc(at,radius,0,TAU,28,Color(tint,alpha*0.9),3.0,true)
	draw_impact_sparks(at,unit*0.58,alpha,tint,17,6)
	# Show the actual combined shrine loss, never enemy HP or decorative damage.
	var label:="−%d shrine" % int(fx.loss)
	var font:=get_theme_default_font()
	var font_size:=17
	var width:=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	var pos:=at+Vector2(-width/2,-unit*(0.5+age*0.45))
	pos.x=clampf(pos.x,4.0,maxf(4.0,size.x-width-4.0))
	pos.y=maxf(float(font_size),pos.y)
	draw_string_outline(font,pos,label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,4,Color(0.10,0.03,0.05,alpha))
	draw_string(font,pos,label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("#ffd2bf",alpha))
	if not shrine_impact_reported and OS.is_debug_build() and OS.has_feature("android"):
		shrine_impact_reported=true
		print("SS_NATIVE_SHRINE_IMPACT ",fx.loss)
func draw_healing_sigil(at:Vector2,fx:Dictionary,alpha:float,dx:float,dy:float)->void:
	var art:=heal_art_texture(fx)
	if not art:return
	var radius:=float(fx.radius)*(0.65+0.35*(1.0-alpha))
	var extent:=Vector2(dx,dy)*radius*2.0
	draw_texture_rect(art,Rect2(at-extent*0.5,extent),false,Color(1,1,1,minf(0.72,alpha*0.85)))
	if not healing_sigil_drawn and OS.is_debug_build() and OS.has_feature("android"):
		healing_sigil_drawn=true
		print("SS_NATIVE_PAINTED_HEALING_SIGIL ",art.get_width())
var glacier_slash_reported:bool=false
func glacier_slash_texture(fx:Dictionary)->Texture2D:
	return guardian_impact_art("glacier") if fx.get("kind","")=="glacier_strike" else null
func glacier_slash_geometry(a:Vector2,z:Vector2,unit:float,alpha:float)->Dictionary:
	var direction:Vector2=(z-a).normalized()
	if direction==Vector2.ZERO:direction=Vector2.RIGHT
	var extent:=maxf(unit*1.25,minf(a.distance_to(z)*1.5,unit*2.8))*(1.0+(1.0-alpha)*0.15)
	return {"anchor":z-direction*extent*0.20,"extent":extent,"angle":direction.angle()+PI*0.75,"impact":z}
func draw_glacier_slash(a:Vector2,z:Vector2,fx:Dictionary,unit:float,alpha:float)->void:
	var art:=glacier_slash_texture(fx)
	if not art:return
	var g:=glacier_slash_geometry(a,z,unit,alpha)
	draw_set_transform(g.anchor,g.angle)
	draw_texture_rect(art,Rect2(-Vector2.ONE*g.extent*0.5,Vector2.ONE*g.extent),false,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)
	draw_circle(g.impact,unit*(0.06+0.08*(1.0-alpha)),Color("#bcefff",alpha*0.56))
	if not glacier_slash_reported and OS.is_debug_build() and OS.has_feature("android"):
		glacier_slash_reported=true
		print("SS_NATIVE_PAINTED_GLACIER_SLASH ",art.get_width())
const SWORD_SLASH_ART=preload("res://assets/sword-slash-hd.webp")
var painted_slash_drawn:=false
func draw_sword_ribbon(a:Vector2,z:Vector2,unit:float,alpha:float,tint:Color)->void:
	var direction:Vector2=(z-a).normalized()
	if direction==Vector2.ZERO:direction=Vector2.RIGHT
	var extent:=maxf(unit*1.6,a.distance_to(z)*1.7)*(1.0+(1.0-alpha)*0.23)
	var anchor:=z-direction*extent*0.20
	# Sprite crescent faces northwest in source, then rotates toward the actual hit.
	draw_set_transform(anchor,direction.angle()+PI*0.75)
	draw_texture_rect(SWORD_SLASH_ART,Rect2(-Vector2.ONE*extent*0.5,Vector2.ONE*extent),false,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)
	draw_impact_sparks(z,unit*0.65,alpha,tint,7,5)
	if not painted_slash_drawn and OS.is_debug_build() and OS.has_feature("android"):
		painted_slash_drawn=true
		print("SS_NATIVE_PAINTED_SWORD_SLASH ",SWORD_SLASH_ART.get_width())
var DRAGON_SPIRIT_VFX:Texture2D
var FROST_MANDALA_VFX:Texture2D
var STORM_SIGIL_VFX:Texture2D
var HANA_LOTUS_VFX:Texture2D
var MIRA_TIDE_VFX:Texture2D
var AIKO_BEACON_VFX:Texture2D
var SORA_GALE_VFX:Texture2D
var painted_spell_reported:Dictionary={}
var loaded_spell_hero:String=""
var spell_ring_textures:Dictionary={}
func load_selected_spell_ring_art()->void:
	spell_ring_textures.clear()
	var prefix:="dragon" if loaded_spell_hero=="akira" else loaded_spell_hero
	for quality in ["balanced","cinematic"]:
		spell_ring_textures[quality]=load("res://assets/fx/%s-ring-%s.svg" % [prefix,quality])
func load_selected_spell_art()->void:
	if not battle or loaded_spell_hero==battle.hero_id:return
	DRAGON_SPIRIT_VFX=null;FROST_MANDALA_VFX=null;STORM_SIGIL_VFX=null
	HANA_LOTUS_VFX=null;MIRA_TIDE_VFX=null;AIKO_BEACON_VFX=null;SORA_GALE_VFX=null
	loaded_spell_hero=battle.hero_id
	match loaded_spell_hero:
		"akira":DRAGON_SPIRIT_VFX=load("res://assets/dragon-spirit-vfx.webp")
		"yuki":FROST_MANDALA_VFX=load("res://assets/frost-mandala-vfx.webp")
		"ren":STORM_SIGIL_VFX=load("res://assets/storm-sigil-vfx.webp")
		"hana":HANA_LOTUS_VFX=load("res://assets/hana-lotus-vfx.webp")
		"mira":MIRA_TIDE_VFX=load("res://assets/mira-tide-vfx.webp")
		"aiko":AIKO_BEACON_VFX=load("res://assets/aiko-beacon-vfx.webp")
		"sora":SORA_GALE_VFX=load("res://assets/sora-gale-vfx.webp")
	load_selected_spell_ring_art()
func active_spell_ring_count()->int:
	return spell_ring_textures.size()
func active_spell_count()->int:
	var count:=0
	for art in [DRAGON_SPIRIT_VFX,FROST_MANDALA_VFX,STORM_SIGIL_VFX,HANA_LOTUS_VFX,MIRA_TIDE_VFX,AIKO_BEACON_VFX,SORA_GALE_VFX]:
		if art!=null:count+=1
	return count
func spell_art_texture(fx:Dictionary)->Texture2D:
	if fx.get("kind","")!="skill" or not battle or fx.get("hero_spell","")!=battle.hero_id:return null
	load_selected_spell_art()
	match fx.hero_spell:
		"akira":return DRAGON_SPIRIT_VFX
		"yuki":return FROST_MANDALA_VFX
		"ren":return STORM_SIGIL_VFX
		"hana":return HANA_LOTUS_VFX
		"mira":return MIRA_TIDE_VFX
		"aiko":return AIKO_BEACON_VFX
		"sora":return SORA_GALE_VFX
	return null
func draw_painted_spell(at:Vector2,fx:Dictionary,radius:float,alpha:float)->void:
	var art:=spell_art_texture(fx)
	if not art:return
	var travel:=clampf(1.0-alpha,0.0,1.0)
	var extent:=radius*(1.20+0.88*travel)
	var opacity:=minf(1.0,alpha*1.25)
	draw_set_transform(at,travel*(-0.65 if fx.hero_spell=="yuki" else 1.7 if fx.hero_spell=="ren" else 1.1))
	draw_texture_rect(art,Rect2(-Vector2.ONE*extent*0.5,Vector2.ONE*extent),false,Color(1,1,1,opacity))
	draw_set_transform(Vector2.ZERO)
	var id:String=fx.hero_spell
	if not painted_spell_reported.has(id) and OS.is_debug_build() and OS.has_feature("android"):
		painted_spell_reported[id]=true
		print("SS_NATIVE_PAINTED_SPELL ",id," ",art.get_width())
		print("SS_NATIVE_SPELL_SIM_TIME ",id," ",battle.elapsed)
func draw_spell_contacts(at:Vector2,fx:Dictionary,unit:float,alpha:float,tint:Color)->void:
	if alpha<=0.3:return
	var points:PackedVector2Array=fx.get("hit_points",PackedVector2Array())
	var count:=mini(points.size(),3 if visual_quality=="balanced" else 6)
	if count==0:return
	var flare:=clampf((alpha-0.3)/0.7,0.0,1.0)
	var rays:=PackedVector2Array()
	for i in range(count):
		var impact:=center(points[i])
		var direction:=(impact-at).normalized()
		if direction!=Vector2.ZERO:
			rays.append(at+direction*unit*0.12)
			rays.append(impact)
		var radius:=unit*(0.11+(1.0-alpha)*0.26)
		draw_circle(impact,radius,Color(tint,0.29*flare))
		draw_arc(impact,radius,0,TAU,17,Color(tint.lightened(0.60),flare),2.3,true)
	if rays.size()>0:draw_multiline(rays,Color(tint.lightened(0.3),flare*0.36),2.1,true)
var hero_ring_reported:Dictionary={}
func hero_spell_ring_texture(fx:Dictionary)->Texture2D:
	if not battle or fx.get("kind","")!="skill" or fx.get("hero_spell","")!=battle.hero_id:return null
	load_selected_spell_art()
	return spell_ring_textures.get("balanced" if visual_quality=="balanced" else "cinematic")
func dragon_spell_ring_texture(fx:Dictionary)->Texture2D:
	return hero_spell_ring_texture(fx) if fx.get("hero_spell","")=="akira" else null
func draw_hero_spell_ring(at:Vector2,fx:Dictionary,radius:float,alpha:float,travel:float)->void:
	var art:=hero_spell_ring_texture(fx)
	if not art:return
	var extent:=radius*2.0*1.28
	draw_set_transform(at,travel*1.1)
	draw_texture_rect(art,Rect2(-Vector2.ONE*extent*0.5,Vector2.ONE*extent),false,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)
	if not hero_ring_reported.has(fx.hero_spell) and OS.is_debug_build() and OS.has_feature("android"):
		hero_ring_reported[fx.hero_spell]=true
		print("SS_NATIVE_HERO_RING_TEXTURE ",fx.hero_spell," ",art.get_width()," ",visual_quality)
		if fx.hero_spell=="akira":print("SS_NATIVE_DRAGON_RING_TEXTURE ",art.get_width()," ",visual_quality)
func draw_hero_spell(at:Vector2,fx:Dictionary,alpha:float,dx:float,dy:float,unit:float)->void:
	var style:String=fx.get("hero_spell","")
	var tint:Color=fx.color
	var travel:=1.0-alpha
	var radius:=float(fx.radius)*minf(dx,dy)
	var wave:=radius*(0.28+0.72*travel)
	# Ring at the exact affected radius and a moving energy front inside it.
	draw_circle(at,radius,Color(tint,alpha*0.095))
	draw_painted_spell(at,fx,radius,alpha)
	draw_arc(at,radius,0,TAU,64,Color(tint,alpha*0.36),2.0,true)
	# The selected painted spell, actual radius and real hit contacts
	# remain. The moving style-specific motif ring is one texture draw.
	draw_hero_spell_ring(at,fx,wave,alpha,travel)
	draw_impact_sparks(at,radius*0.70,alpha,tint,11,10)
	draw_spell_contacts(at,fx,unit,alpha,tint)
	if not cinematic_reported.has(style) and OS.is_debug_build() and OS.has_feature("android"):
		cinematic_reported[style]=true
		print("SS_NATIVE_CINEMATIC_SPELL ",style)
# Bake the stable field to a one-shot SubViewport texture on graphical
# clients. It is invalidated only by field size, deployment phase, or
# battle geometry replacement. The live units, selection and VFX stay
# in the normal field drawing pipeline with the original coordinates.
var static_view:SubViewport
var static_canvas:Node2D
var static_signature:String=""
var static_ready:bool=false
var static_ready_at:int=0
var static_generation:int=0
var static_draw_count:int=0
# While the user is preparing, build the exact non-deployment terrain
# once as well. The first live wave can exchange its ready cache instead
# of drawing the full board during the transition. At most two surfaces.
var reserve_view:SubViewport
var reserve_canvas:Node2D
var reserve_signature:String=""
var reserve_ready:bool=false
var reserve_generation:int=0
var reserve_requested_at:int=0
# Canvas-items stretch renders units/UI at device pixel density. The
# cached terrain should not remain a lower-resolution bitmap on a denser
# screen in Cinematic mode. Keep Balanced at the established 1x budget.
const TERRAIN_CACHE_PIXEL_BUDGET:float=2000000.0
func terrain_cache_pixels_for(logical:Vector2,screen_scale:float,quality:String)->Vector2i:
	if logical.x<1.0 or logical.y<1.0:return Vector2i(1,1)
	var factor:=1.0
	if quality=="cinematic":
		var area_cap:=sqrt(TERRAIN_CACHE_PIXEL_BUDGET/(logical.x*logical.y))
		factor=clampf(minf(screen_scale,area_cap),1.0,1.5)
	return Vector2i(ceili(logical.x*factor),ceili(logical.y*factor))
# On Android, get_screen_transform() can describe the logical canvas
# rather than the physical fullscreen surface (observed on the actual
# 1080x1920 V890 emulator). Compare the actual device dimensions with
# the root's logical viewport; never enlarge simulation or touch geometry.
var android_density_ratio:float=1.0
var android_density_measured_at:int=-100000
func physical_viewport_density(logical:Vector2,window_pixels:Vector2,screen_pixels:Vector2,transform_scale:float)->float:
	var ratio:=maxf(1.0,transform_scale)
	if logical.x<1.0 or logical.y<1.0:return ratio
	for pixels:Vector2 in [window_pixels,screen_pixels]:
		if pixels.x>0.0 and pixels.y>0.0:
			ratio=maxf(ratio,minf(pixels.x/logical.x,pixels.y/logical.y))
	return ratio
var terrain_transform_probes:int=0
func current_screen_scale()->float:
	terrain_transform_probes+=1
	var transform:=get_screen_transform().get_scale()
	return maxf(absf(transform.x),absf(transform.y))
func terrain_cache_pixels()->Vector2i:
	# Balanced always uses logical 1×; its output never depended on a screen
	# transform query. Android cinematic already trusts its measured ratio
	# for 500ms, so don't query the unused transform on every canvas redraw.
	if visual_quality!="cinematic":return terrain_cache_pixels_for(size,1.0,visual_quality)
	if OS.has_feature("android"):
		var now:=Time.get_ticks_msec()
		if now-android_density_measured_at>=500:
			android_density_measured_at=now
			var device_scale:=current_screen_scale()
			var logical:=get_viewport().get_visible_rect().size
			var window_pixels:=Vector2(DisplayServer.window_get_size())
			var screen_pixels:=Vector2(DisplayServer.screen_get_size())
			var old_ratio:=android_density_ratio
			android_density_ratio=physical_viewport_density(logical,window_pixels,screen_pixels,device_scale)
			if OS.is_debug_build() and (android_density_measured_at==now and (not is_equal_approx(old_ratio,android_density_ratio) or not has_meta("reported_android_density"))):
				set_meta("reported_android_density",true)
				print("SS_NATIVE_DEVICE_PIXEL_METRICS ",logical," ",window_pixels," ",screen_pixels," ",device_scale," ",android_density_ratio)
		return terrain_cache_pixels_for(size,android_density_ratio,visual_quality)
	return terrain_cache_pixels_for(size,current_screen_scale(),visual_quality)
func configure_terrain_surface(view:SubViewport,canvas:Node2D,build_mode:bool)->void:
	view.size=terrain_cache_pixels()
	# draw_static_layer uses the unchanged logical field coordinates;
	# the viewport canvas maps the same geometry onto actual pixels.
	canvas.scale=Vector2(view.size)/size
	canvas.set_meta("build_mode",build_mode)
	canvas.queue_redraw()
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
func report_terrain_cache_density()->void:
	if OS.is_debug_build() and OS.has_feature("android") and is_instance_valid(static_view):
		print("SS_NATIVE_TERRAIN_CACHE_RESOLUTION ",roundi(size.x)," ",roundi(size.y)," ",static_view.size.x," ",static_view.size.y," ",visual_quality)
var signature_inputs:Array=[]
var signature_strings:Dictionary={}
var signature_builds:int=0
func static_cache_signature(build_override:int=-1)->String:
	if not battle:return ""
	var build_mode:bool=(battle.phase=="build") if build_override<0 else build_override==1
	# Both cache maintenance and every draw ask for the identical key.
	# Compare exact typed inputs first; only format again on real geometry,
	# density, or shrine-band changes. Keep distinct build/wave strings.
	var inputs:Array=[battle.get_instance_id(),size,terrain_cache_pixels(),realm_index,battle.path.size(),battle.alternate_path.size(),battle.blocked_cells.size(),battle.path_speed_cells.size(),shrine_low_health_band()]
	if inputs!=signature_inputs:
		signature_inputs=inputs;signature_strings.clear()
	if not signature_strings.has(build_mode):
		signature_strings[build_mode]="%s|%s|%s|%s|%s|%s|%s|%s|%s|%s" % [inputs[0],inputs[1],inputs[2],inputs[3],build_mode,inputs[4],inputs[5],inputs[6],inputs[7],inputs[8]]
		signature_builds+=1
	return str(signature_strings[build_mode])
func make_terrain_surface()->Array:
	var view:=SubViewport.new()
	view.disable_3d=true
	view.transparent_bg=false
	view.gui_disable_input=true
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(view)
	var canvas:=Node2D.new()
	view.add_child(canvas)
	canvas.draw.connect(func():draw_static_layer(canvas,bool(canvas.get_meta("build_mode",false))))
	return [view,canvas]
func can_swap_static_cache(key:String)->bool:
	return reserve_ready and key==reserve_signature and is_instance_valid(reserve_view) and is_instance_valid(reserve_canvas)
# A prewarm already scheduled for the exact wave must not make a
# second SubViewport render that same terrain in the launch frame.
# A bounded timeout protects against a missed rendering callback.
func reserve_waiting_for_key(key:String,now:int)->bool:
	return not reserve_ready and key==reserve_signature and is_instance_valid(reserve_view) and is_instance_valid(reserve_canvas) and reserve_requested_at>0 and now-reserve_requested_at<500
func cancel_expired_reserve(key:String,now:int)->bool:
	if reserve_ready or key!=reserve_signature or reserve_requested_at<=0 or now-reserve_requested_at<500:return false
	if is_instance_valid(reserve_view):reserve_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	reserve_generation+=1
	reserve_signature="";reserve_requested_at=0
	return true
func swap_static_cache(key:String)->bool:
	if not can_swap_static_cache(key):return false
	var old_view:=static_view
	var old_canvas:=static_canvas
	var old_key:=static_signature
	var old_ready:=static_ready
	static_view=reserve_view;static_canvas=reserve_canvas
	static_signature=key;static_ready=true;static_ready_at=Time.get_ticks_msec();static_generation+=1
	reserve_view=old_view;reserve_canvas=old_canvas
	reserve_signature=old_key;reserve_ready=old_ready;reserve_generation+=1;reserve_requested_at=0
	queue_redraw()
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_STATIC_LAYER_CACHED ",static_view.size.x," ",static_view.size.y," ",static_generation)
		report_terrain_cache_density()
		print("SS_NATIVE_STATIC_LAYER_SWAP ",battle.phase)
	return true
func prepare_wave_terrain_cache()->void:
	var key:=static_cache_signature(0)
	if key==reserve_signature and is_instance_valid(reserve_view):return
	if not is_instance_valid(reserve_view):
		var surface:=make_terrain_surface()
		reserve_view=surface[0];reserve_canvas=surface[1]
	reserve_signature=key;reserve_ready=false;reserve_generation+=1;reserve_requested_at=Time.get_ticks_msec()
	configure_terrain_surface(reserve_view,reserve_canvas,false)
	finish_reserve_cache(reserve_generation)
func finish_reserve_cache(generation:int)->void:
	await RenderingServer.frame_post_draw
	if not is_inside_tree() or generation!=reserve_generation or not is_instance_valid(reserve_view):return
	reserve_ready=true;reserve_requested_at=0
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_STATIC_WAVE_PREPARED ",reserve_view.size.x," ",reserve_view.size.y)
func ensure_static_cache()->void:
	if DisplayServer.get_name()=="headless" or not battle or size.x<2 or size.y<2:return
	var key:=static_cache_signature()
	if static_ready and key==static_signature:
		# Do not compete with the initial battle UI settling or an
		# immediate Start tap. A player who pauses to plan prewarms it.
		if battle.phase=="build" and Time.get_ticks_msec()-static_ready_at>=180:prepare_wave_terrain_cache()
		return
	if swap_static_cache(key):return
	var now:=Time.get_ticks_msec()
	if reserve_waiting_for_key(key,now):return
	cancel_expired_reserve(key,now)
	if key==static_signature and is_instance_valid(static_view):return
	if not is_instance_valid(static_view):
		var surface:=make_terrain_surface()
		static_view=surface[0];static_canvas=surface[1]
	static_signature=key
	static_ready=false
	static_generation+=1
	configure_terrain_surface(static_view,static_canvas,battle.phase=="build")
	finish_static_cache(static_generation)
func finish_static_cache(generation:int)->void:
	await RenderingServer.frame_post_draw
	if not is_inside_tree() or generation!=static_generation or not is_instance_valid(static_view):return
	static_ready=true
	static_ready_at=Time.get_ticks_msec()
	queue_redraw()
	if OS.is_debug_build() and OS.has_feature("android"):
		print("SS_NATIVE_STATIC_LAYER_CACHED ",static_view.size.x," ",static_view.size.y," ",static_generation)
		report_terrain_cache_density()
func draw_static_layer(canvas:CanvasItem,build_mode:bool)->void:
	if not battle or not backdrop:return
	static_draw_count+=1
	var dx:=size.x/10
	var dy:=size.y/8
	canvas.draw_texture_rect(backdrop,Rect2(Vector2.ZERO,size),false,Color.WHITE if PAINTED_REALMS.has(realm_index) else Color(0.78,0.73,0.86,1))
	# Subtle deployment pads only on free ground; the artwork remains visible.
	canvas.draw_rect(Rect2(Vector2.ZERO,size),Color(str(battle.map.ground),0.08 if PAINTED_REALMS.has(realm_index) else 0.22))
	for y in range(8):
		for x in range(10):
			var cell:=Vector2i(x,y)
			if battle.blocked_cells.has(cell):draw_blocked_pad(cell,dx,dy,canvas)
			elif not battle.path_cells.has(cell):
				var p:=center(Vector2(cell))
				if build_mode:
					var pad:=Rect2(p-Vector2(dx,dy)*0.39,Vector2(dx,dy)*0.78)
					canvas.draw_rect(pad,Color(0.08,0.09,0.14,0.16 if PAINTED_REALMS.has(realm_index) else 0.24))
					canvas.draw_rect(pad,Color(0.78,0.77,0.85,0.24 if PAINTED_REALMS.has(realm_index) else 0.18),false,1.5)
	# The crystal field modifies real range, not cosmetic stats.
	if not battle.terrain_ranges.is_empty() and not crystal_terrain_reported and OS.is_debug_build() and OS.has_feature("android"):
		crystal_terrain_reported=true
		print("SS_NATIVE_CRYSTAL_TERRAIN_DRAW ",battle.terrain_ranges.size())
	for cell in battle.terrain_ranges:
		var factor:float=battle.terrain_range_multiplier(cell)
		var p:=center(Vector2(cell))
		var tint:=Color("#9be8df") if factor>1.0 else Color("#eba0a0")
		var pad:=Rect2(p-Vector2(dx,dy)*0.40,Vector2(dx,dy)*0.80)
		canvas.draw_rect(pad,Color(tint,0.16))
		canvas.draw_rect(pad,Color(tint,0.9),false,2.5,true)
		var label:="+15%" if factor>1.0 else "-20%"
		var fs:=maxi(10,roundi(minf(dx,dy)*0.19))
		var font:=ThemeDB.fallback_font
		var width:=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
		canvas.draw_string(font,p+Vector2(-width*0.5,dy*0.35),label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,tint)
	if not battle.terrain_intervals.is_empty() and not frozen_terrain_reported and OS.is_debug_build() and OS.has_feature("android"):
		frozen_terrain_reported=true
		print("SS_NATIVE_FROST_TERRAIN_DRAW ",battle.terrain_intervals.size())
	for cell in battle.terrain_intervals:
		var factor:float=battle.terrain_interval_multiplier(cell)
		var p:=center(Vector2(cell))
		var tint:=Color("#f5be78") if factor<1.0 else Color("#87c6ff")
		var pad:=Rect2(p-Vector2(dx,dy)*0.4,Vector2(dx,dy)*0.8)
		canvas.draw_rect(pad,Color(tint,0.17))
		canvas.draw_rect(pad,Color(tint,0.9),false,2.5,true)
		var label:="-10% CD" if factor<1.0 else "+25% CD"
		var fs:=maxi(10,roundi(minf(dx,dy)*0.16))
		var font:=ThemeDB.fallback_font
		var width:=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
		canvas.draw_string(font,p+Vector2(-width*0.5,dy*0.35),label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,tint)
	if not battle.terrain_shield.is_empty() and not shield_terrain_reported and OS.is_debug_build() and OS.has_feature("android"):
		shield_terrain_reported=true
		print("SS_NATIVE_SHIELD_TERRAIN_DRAW ",battle.terrain_shield.size())
	for cell in battle.terrain_shield:
		var factor:float=battle.terrain_shield_multiplier(cell)
		var p:=center(Vector2(cell))
		var tint:=Color("#b7ffd2") if factor>1.0 else Color("#efacf9")
		var pad:=Rect2(p-Vector2(dx,dy)*.40,Vector2(dx,dy)*.80)
		canvas.draw_rect(pad,Color(tint,.17))
		canvas.draw_rect(pad,Color(tint,.9),false,2.5,true)
		var label:="+20% SH" if factor>1.0 else "-20% SH"
		var fs:=maxi(9,roundi(minf(dx,dy)*.16))
		var font:=ThemeDB.fallback_font
		var width:=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
		canvas.draw_string(font,p+Vector2(-width*.5,dy*.35),label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,tint)
	draw_alternate_route(dx,dy,canvas)
	draw_route(dx,dy,canvas)
	if not battle.path_speed_cells.is_empty() and not road_terrain_reported and OS.is_debug_build() and OS.has_feature("android"):
		road_terrain_reported=true
		print("SS_NATIVE_ROAD_TERRAIN_DRAW ",battle.path_speed_cells.size())
	for cell in battle.path_speed_cells:
		var factor:float=battle.path_speed_cells[cell]
		var p:=center(Vector2(cell))
		var tint:=Color("#ffad72") if factor>1.0 else Color("#94dcff")
		var pad:=Rect2(p-Vector2(dx,dy)*.42,Vector2(dx,dy)*.84)
		canvas.draw_rect(pad,Color(tint,.22))
		canvas.draw_rect(pad,Color(tint,.8),false,2.5,true)
		var label:="%+d%% SPD" % roundi((factor-1.0)*100.0)
		var fs:=maxi(9,roundi(minf(dx,dy)*.16))
		var font:=ThemeDB.fallback_font
		var width:=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
		canvas.draw_string(font,p+Vector2(-width*.5,dy*.32),label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,tint)

	draw_static_gate_landmarks(canvas,minf(dx,dy))
	draw_static_shrine_base(canvas,minf(dx,dy))

# The artwork travels on the existing projectile, not an independent cosmetic timer.
var frost_bolt_drawn:=false
const ARROW_PROJECTILE_ART=preload("res://assets/arrow-projectile-hd.webp")
const MOON_ARROW_ART=preload("res://assets/moon-arrow-projectile.webp")
var moon_arrow_drawn:bool=false
var painted_arrow_drawn:=false
# The painted arrow/bolt points along its actual latest movement,
# not the hypothetical straight line to a foe that just changed position.
func projectile_flight_direction(projectile:Dictionary)->Vector2:
	var current:=center(projectile.position)
	var previous:=center(projectile.get("previous",projectile.origin))
	var motion:=current-previous
	if motion.length_squared()>.0001:return motion.normalized()
	var fallback:=center(projectile.target)-center(projectile.origin)
	return fallback.normalized() if fallback.length_squared()>.0001 else Vector2.RIGHT
func arrow_projectile_texture(source:Dictionary)->Texture2D:
	return MOON_ARROW_ART if battle and source.get("type","")=="spirit" and battle.guardian_skin_id=="moon" else ARROW_PROJECTILE_ART
# Cinematic projectile ribbon follows bounded actual simulation samples,
# never predicts a future path or creates independent damage.
func projectile_wake_points(arrow:Dictionary)->PackedVector2Array:
	var points:=PackedVector2Array()
	if visual_quality=="balanced":return points
	for point in arrow.get("trace",PackedVector2Array()):points.append(center(point))
	return points
func projectile_wake_color(source:Dictionary)->Color:
	if source.type=="frost":return Color("#9de9ff")
	if source.type=="flame":return Color("#ffaf59")
	return Color("#b6dfff") if battle.guardian_skin_id=="moon" and source.type=="spirit" else Color("#f9d6a3")
func draw_projectile_wake(arrow:Dictionary,unit:float,hero_kind:String="")->void:
	var points:=projectile_wake_points(arrow)
	if points.size()<2:return
	var colors:=PackedColorArray()
	var ink:=Color("#d3f5ff") if hero_kind=="yuki" else projectile_wake_color(arrow.source)
	for i in range(points.size()):colors.append(Color(ink,lerpf(.04,.58,float(i)/float(points.size()-1))))
	draw_polyline_colors(points,colors,maxf(2.0,unit*.075),true)
	var kind:String=hero_kind if not hero_kind.is_empty() else str(arrow.source.type)
	var marker:="projectile_wake_"+kind
	if not cinematic_reported.has(marker) and OS.is_debug_build() and OS.has_feature("android"):
		cinematic_reported[marker]=true
		print("SS_NATIVE_PROJECTILE_WAKE ",kind," ",points.size())
func draw_painted_arrow(tip:Vector2,direction:Vector2,length:float,art:Texture2D=ARROW_PROJECTILE_ART)->void:
	var heading:=direction if direction!=Vector2.ZERO else Vector2.RIGHT
	var height:=length*float(art.get_height())/float(art.get_width())
	draw_set_transform(tip,heading.angle())
	draw_texture_rect(art,Rect2(Vector2(-length*0.94,-height*0.5),Vector2(length,height)),false)
	draw_set_transform(Vector2.ZERO)
	if art==MOON_ARROW_ART and not moon_arrow_drawn and OS.is_debug_build() and OS.has_feature("android"):
		moon_arrow_drawn=true
		print("SS_NATIVE_MOON_ARROW_PROJECTILE ",art.get_width()," ",art.get_height())
	if not painted_arrow_drawn and OS.is_debug_build() and OS.has_feature("android"):
		painted_arrow_drawn=true
		print("SS_NATIVE_PAINTED_ARROW_PROJECTILE ",ARROW_PROJECTILE_ART.get_width()," ",ARROW_PROJECTILE_ART.get_height())
func draw_frost_bolt(tip:Vector2,direction:Vector2,length:float)->void:
	if not frost_bolt_drawn and OS.is_debug_build() and OS.has_feature("android"):
		frost_bolt_drawn=true
		print("SS_NATIVE_PAINTED_FROST_BOLT ",FROST_BOLT_ART.get_width()," ",FROST_BOLT_ART.get_height())
	var heading:=direction if direction!=Vector2.ZERO else Vector2.RIGHT
	var height:=length*float(FROST_BOLT_ART.get_height())/float(FROST_BOLT_ART.get_width())
	draw_set_transform(tip,heading.angle())
	draw_texture_rect(FROST_BOLT_ART,Rect2(Vector2(-length*0.89,-height*0.5),Vector2(length,height)),false)
	draw_set_transform(Vector2.ZERO)

var flame_bolt_drawn:=false
func draw_flame_bolt(tip:Vector2,direction:Vector2,length:float)->void:
	if not flame_bolt_drawn and OS.is_debug_build() and OS.has_feature("android"):
		flame_bolt_drawn=true
		print("SS_NATIVE_PAINTED_FLAME_BOLT ",FLAME_BOLT_ART.get_width()," ",FLAME_BOLT_ART.get_height())
	var heading:=direction if direction!=Vector2.ZERO else Vector2.RIGHT
	var height:=length*float(FLAME_BOLT_ART.get_height())/float(FLAME_BOLT_ART.get_width())
	draw_set_transform(tip,heading.angle())
	draw_texture_rect(FLAME_BOLT_ART,Rect2(Vector2(-length*0.89,-height*0.5),Vector2(length,height)),false)
	draw_set_transform(Vector2.ZERO)

# The visual chain is emitted only for the real active cooldown penalty.
# Freeze, burning, silence and a nearby Warder break the link immediately.
func draw_binder_chain(source:Vector2,target:Vector2,unit:float)->void:
	var ray:=target-source
	if ray.length()<1.0:return
	var normal:=ray.normalized().orthogonal()
	var points:=PackedVector2Array()
	for i in range(13):
		var u:=float(i)/12.0
		var wave:=sin(u*TAU*1.5-battle.elapsed*5.0)*sin(u*PI)
		points.append(source+ray*u+normal*wave*unit*0.075)
	draw_polyline(points,Color(0.45,0.16,0.85,0.32),maxf(4.0,unit*0.13),true)
	draw_polyline(points,Color("#d0b0ff"),maxf(1.8,unit*0.045),true)
	for i in range(2,12,3):
		var point:=points[i]
		draw_arc(point,unit*0.048,0,TAU,12,Color("#f1d9ff"),1.8,true)
	draw_arc(target,unit*0.31,0,TAU,24,Color(0.74,0.42,1.0,0.82),2.6,true)
	if not binder_link_reported and OS.is_debug_build() and OS.has_feature("android"):
		binder_link_reported=true
		print("SS_NATIVE_BINDER_CHAIN ",source," ",target)
# Atmosphere is drawn below tactical overlays and units, from battle time.
# Pausing the simulation freezes it; balanced mode reduces the draw budget.
const AMBIENT_THEMES=[
	["petal","#ffc1d7"],["mote","#d6baff"],["petal","#f7aaa0"],["snow","#d9f4ff"],["petal","#c6e9b3"],
	["mote","#bd9cff"],["mote","#81e7ff"],["ember","#ffab65"],["petal","#a9edbb"],["snow","#bcf4ff"],
	["ember","#ff8c95"],["mote","#e4b0ff"],["snow","#b4fcff"],["ember","#ffc88c"],["mote","#ecd9ff"],
	["snow","#c3e8ff"],["ember","#ffb45f"],["mote","#f8d58a"],["petal","#f3e0bd"],["mote","#d8c9ff"],
	["petal","#e7bdf9"],["bubble","#a2cfff"],["bubble","#83f9e9"],["mote","#c4dfff"],["mote","#ebc3ff"]
]
func ambient_budget()->int:return 4 if visual_quality=="balanced" else 12
func ambient_mote(index:int,t:float)->Dictionary:
	var theme:Array=AMBIENT_THEMES[clampi(realm_index,0,24)]
	var seed:=float(index+1)
	var phase:=fposmod(seed*0.417+t*(0.025+fposmod(seed,4.0)*0.008),1.0)
	var drift:=fposmod(seed*0.618+t*(0.012+fposmod(seed,3.0)*0.007)+sin(t*0.7+seed)*0.017,1.0)
	if theme[0] in ["ember","bubble"]:phase=1.0-phase
	var fade:=sin(phase*PI)*sin(drift*PI)
	return {"kind":theme[0],"position":Vector2(drift,phase)*size,"angle":seed+t*(0.40+fposmod(seed,3.0)*0.10),"color":Color(theme[1],0.22*fade),"scale":0.65+fposmod(seed*0.33,0.7)}
func scarab_recharge_fraction(e:Dictionary)->float:
	if e.type!="scarab" or e.hp<=0 or e.shell_delay>0 or e.repair_block>0 or e.burn>0 or e.max_shield<=0 or e.shield>=e.max_shield:return -1.0
	return clampf(float(e.shield)/float(e.max_shield),0,1)
func draw_scarab_recharge(e:Dictionary,at:Vector2,unit:float)->void:
	var fill:=scarab_recharge_fraction(e)
	if fill<0:return
	var ring:=unit*0.66
	for i in range(6):
		var a:=-PI/2+TAU*i/6.0
		var part:=clampf(fill*6.0-i,0.0,1.0)
		draw_arc(at,ring,a+0.07,a+TAU/6.0-0.07,10,Color(0.19,0.64,0.47,0.30),maxf(2.0,unit*0.05),true)
		if part>0:draw_arc(at,ring,a+0.07,a+0.07+(TAU/6.0-0.14)*part,10,Color("#a4f8ce"),maxf(2.0,unit*0.05),true)
	var swirl:=Vector2.from_angle(battle.elapsed*4.0)*ring
	draw_circle(at+swirl,maxf(2.0,unit*0.055),Color("#d4ffe4"))
	if not scarab_recharge_reported and OS.is_debug_build() and OS.has_feature("android"):
		scarab_recharge_reported=true
		print("SS_NATIVE_SCARAB_RECHARGE ",fill)
func defeat_opacity(ghost:Dictionary)->float:
	return clampf(float(ghost.time)/float(ghost.get("duration",battle.DEFEAT_FX_TIME)),0.0,1.0)
const BOSS_DEFEAT_SHOCKWAVE=preload("res://assets/boss-defeat-shockwave.webp")
func boss_defeat_shockwave_rect(at:Vector2,unit:float,alpha:float,delayed:bool=false)->Rect2:
	var age:=1.0-clampf(alpha,0.0,1.0)
	var radius:=unit*(0.35+age*1.58)
	if delayed:radius=unit*(0.2+maxf(0.0,age-0.20)*1.35)
	# The painted shock front sits inside the transparent texture;
	# match the original expanding ring with room for crystal shards.
	var extent:=radius*2.62
	return Rect2(at-Vector2.ONE*extent*0.5,Vector2.ONE*extent)
func boss_defeat_burst(at:Vector2,unit:float,ghost:Dictionary,alpha:float)->void:
	var ink:=Color(str(battle.data.enemies[ghost.type].color))
	var age:=1.0-alpha
	# The original neutral hand-painted shockwave is tinted by the
	# actual defeated boss, expanding about its genuine final position.
	# One quad on balanced settings; cinematic adds a delayed echo.
	draw_texture_rect(BOSS_DEFEAT_SHOCKWAVE,boss_defeat_shockwave_rect(at,unit,alpha),false,Color(ink.lightened(0.64),alpha))
	if visual_quality!="balanced" and age>0.20:
		draw_texture_rect(BOSS_DEFEAT_SHOCKWAVE,boss_defeat_shockwave_rect(at,unit,alpha,true),false,Color(ink,alpha*0.36))
	if not boss_defeat_reported and OS.is_debug_build() and OS.has_feature("android"):
		boss_defeat_reported=true
		print("SS_NATIVE_BOSS_DEFEAT_BURST ",ghost.type," ",ghost.id)
		print("SS_NATIVE_PAINTED_BOSS_DEFEAT ",ghost.type," ",BOSS_DEFEAT_SHOCKWAVE.get_width()," ",visual_quality)

var atmosphere_reported:bool=false
var ambient_batch_reported:bool=false
const AMBIENT_STAMPS={
	"petal":preload("res://assets/ambient/petal.svg"),
	"bubble":preload("res://assets/ambient/bubble.svg"),
	"ember":preload("res://assets/ambient/ember.svg"),
	"mote":preload("res://assets/ambient/mote.svg"),
	"snow":preload("res://assets/ambient/snow.svg")
}
var ambient_mesh:MultiMesh
var ambient_update_key:Array=[]
var ambient_update_count:int=0
var ambient_phase_params:Array[PackedFloat64Array]=[]
var ambient_angle_params:Array[PackedFloat64Array]=[]
func ensure_ambient_params()->void:
	if not ambient_phase_params.is_empty():return
	for i in range(12):
		var seed:=float(i+1)
		ambient_phase_params.append(PackedFloat64Array([seed*0.417,0.025+fposmod(seed,4.0)*0.008,seed*0.618,0.012+fposmod(seed,3.0)*0.007]))
		ambient_angle_params.append(PackedFloat64Array([0.40+fposmod(seed,3.0)*0.10,0.65+fposmod(seed*0.33,0.7)]))
func ambient_components(i:int,t:float,reverse:bool)->Vector4:
	var p:=ambient_phase_params[i]
	var seed:=float(i+1)
	var phase:=fposmod(p[0]+t*p[1],1.0)
	var drift:=fposmod(p[2]+t*p[3]+sin(t*0.7+seed)*0.017,1.0)
	if reverse:phase=1.0-phase
	var fade:=sin(phase*PI)*sin(drift*PI)
	return Vector4(drift,phase,seed+t*ambient_angle_params[i][0],0.22*fade)
func ensure_ambient_mesh()->void:
	if ambient_mesh:return
	var quad:=QuadMesh.new()
	quad.size=Vector2.ONE
	ambient_mesh=MultiMesh.new()
	ambient_mesh.transform_format=MultiMesh.TRANSFORM_2D
	ambient_mesh.use_colors=true
	ambient_mesh.mesh=quad
	ambient_mesh.instance_count=12
func ambient_stamp_kind()->String:
	return str(AMBIENT_THEMES[clampi(realm_index,0,24)][0])
func update_ambient_mesh(t:float)->void:
	var budget:=ambient_budget()
	var key:=[t,size,realm_index,budget]
	if ambient_mesh and key==ambient_update_key:return
	ensure_ambient_mesh()
	ambient_update_key=key;ambient_update_count+=1
	ambient_mesh.visible_instance_count=budget
	var unit:=minf(size.x/10,size.y/8)
	ensure_ambient_params()
	var theme:Array=AMBIENT_THEMES[clampi(realm_index,0,24)]
	var reverse:bool=theme[0] in ["ember","bubble"]
	var rotating:bool=theme[0]=="petal"
	var tint:=Color(theme[1])
	for i in range(budget):
		var sample:=ambient_components(i,t,reverse)
		var diameter:float=unit*0.126*ambient_angle_params[i][1]
		var angle:float=sample.z if rotating else 0.0
		ambient_mesh.set_instance_transform_2d(i,Transform2D(angle,Vector2.ONE*diameter,0.0,Vector2(sample.x,sample.y)*size))
		ambient_mesh.set_instance_color(i,Color(tint,sample.w))
func draw_map_atmosphere()->void:
	if battle.phase!="wave":return
	if not atmosphere_reported and OS.is_debug_build() and OS.has_feature("android"):
		atmosphere_reported=true
		print("SS_NATIVE_MAP_ATMOSPHERE ",realm_index," ",ambient_stamp_kind()," ",ambient_budget())
	update_ambient_mesh(battle.elapsed)
	# Each realm has one motif texture. One mesh draw places all instances,
	# preserving the deterministic positions, rotation and alpha budget.
	draw_multimesh(ambient_mesh,AMBIENT_STAMPS[ambient_stamp_kind()])
	if not ambient_batch_reported and OS.is_debug_build() and OS.has_feature("android"):
		ambient_batch_reported=true
		print("SS_NATIVE_AMBIENT_BATCH ",ambient_mesh.visible_instance_count," ",ambient_stamp_kind())
func combat_visible_region()->Rect2:
	return Rect2(-position,camera_bounds()) if camera_zoom>1.0 else Rect2(Vector2.ZERO,size)
func unit_art_visible(local:Vector2,unit:float,large:bool=false)->bool:
	if camera_zoom<=1.0:return true
	return combat_visible_region().grow(unit*(2.65 if large else 1.45)).has_point(local)
# All illustrated enemy contact shadows share one retained mesh under
# the actual sprites. This preserves their position, alpha and ellipse,
# with one draw command instead of one textured quad per visible foe.
const SHADOWED_ENEMIES=["leech","ink","nullscribe","titan","warden","hound","riftduelist","scout","armor","shield","healer","swift","opal","binder","scarab","matriarch","archivist","monarch","rimedragon","boss","empress","reflection","husk","splinter","sphinx","prismoracle","sovereign","tempest","chronarch","cog","hourglass"]
var enemy_shadow_mesh:MultiMesh
var enemy_shadow_capacity:int=0
var enemy_shadow_reported:bool=false
func enemy_shadow_entries(unit:float)->Array[Rect2]:
	var entries:Array[Rect2]=[]
	if not battle:return entries
	for e in battle.enemies:
		if not e.type in SHADOWED_ENEMIES:continue
		var pos:=center(battle.point(e))
		if not unit_art_visible(pos,unit,e.type in battle.BOSS_TYPES):continue
		entries.append(contact_shadow_rect(pos+Vector2(0,unit*0.32),unit*0.31,0.35))
	return entries
func update_enemy_shadow_mesh(entries:Array[Rect2])->void:
	if entries.is_empty():
		if enemy_shadow_mesh:enemy_shadow_mesh.visible_instance_count=0
		return
	if not enemy_shadow_mesh or entries.size()>enemy_shadow_capacity:
		var quad:=QuadMesh.new()
		quad.size=Vector2.ONE
		enemy_shadow_mesh=MultiMesh.new()
		enemy_shadow_mesh.transform_format=MultiMesh.TRANSFORM_2D
		enemy_shadow_mesh.use_colors=true
		enemy_shadow_mesh.mesh=quad
		enemy_shadow_capacity=maxi(16,entries.size()*2)
		enemy_shadow_mesh.instance_count=enemy_shadow_capacity
	enemy_shadow_mesh.visible_instance_count=entries.size()
	for i in range(entries.size()):
		var rect:=entries[i]
		enemy_shadow_mesh.set_instance_transform_2d(i,Transform2D(0.0,rect.size,0.0,rect.get_center()))
		enemy_shadow_mesh.set_instance_color(i,Color(0.02,0.02,0.05,0.82))
var boss_arrival_drawn:Dictionary={}
func draw_boss_arrivals(unit:float)->void:
	for arrival in battle.boss_arrivals:
		var at:=center(Vector2(arrival.position))
		var alpha:=clampf(float(arrival.time)/battle.BOSS_ARRIVAL_TIME,0.0,1.0)
		var age:=1.0-alpha
		var radius:=unit*(.55+age*.80)
		# A brief authentic gate burst, drawn under the actual enemy so
		# it never hides its portrait, health, or the player's controls.
		draw_circle(at,radius,Color(.28,.08,.44,alpha*.22))
		draw_arc(at,radius,0,TAU,36,Color(1.0,.69,.32,alpha*.90),3.0,true)
		if visual_quality!="balanced":
			draw_arc(at,radius*.78,age*TAU,age*TAU+PI*1.6,32,Color(.75,.48,1.0,alpha*.85),2.2,true)
			for i in range(8):
				var angle:=TAU*float(i)/8.0+age*.6
				var d:=Vector2.from_angle(angle)
				var tip:=at+d*radius*(1.12+age*.14)
				draw_line(tip-d*unit*.16,tip,Color(1.0,.86,.54,alpha*.75),2.5,true)
		if OS.is_debug_build() and OS.has_feature("android") and not boss_arrival_drawn.has(arrival.id):
			boss_arrival_drawn[arrival.id]=true
			print("SS_NATIVE_BOSS_GATE_BURST ",arrival.type," ",arrival.lane," ",arrival.id)
func draw_enemy_shadow_batch(unit:float)->void:
	var entries:=enemy_shadow_entries(unit)
	update_enemy_shadow_mesh(entries)
	if entries.is_empty():return
	draw_multimesh(enemy_shadow_mesh,GROUND_SHADOW)
	if not enemy_shadow_reported and OS.is_debug_build() and OS.has_feature("android"):
		enemy_shadow_reported=true
		print("SS_NATIVE_ENEMY_SHADOW_BATCH ",entries.size())
# Retain exact per-enemy HP geometry but submit its solid quads in
# one mesh after the sprites. This keeps overlapping enemies' bars
# readable rather than letting a later sprite cover an earlier bar.
const HEALTH_BAR_PIXEL=preload("res://assets/fx/health-bar-pixel.svg")
var enemy_health_mesh:MultiMesh
var enemy_health_capacity:int=0
var enemy_health_reported:bool=false
func enemy_health_entries(pos:Vector2,unit:float,e:Dictionary)->Array[Dictionary]:
	var start:=pos+Vector2(-unit*0.38,-unit*0.5)
	var width:=unit*0.76
	var ratio:=clampf(float(e.hp)/maxf(0.001,float(e.max_hp)),0.0,1.0)
	var entries:Array[Dictionary]=[{"rect":Rect2(start,Vector2(width,4)),"color":Color("#271e35")}]
	if ratio>0.0:entries.append({"rect":Rect2(start,Vector2(width*ratio,4)),"color":Color("#79ebb0")})
	return entries
func update_enemy_health_mesh(entries:Array[Dictionary])->void:
	if entries.is_empty():
		if enemy_health_mesh:enemy_health_mesh.visible_instance_count=0
		return
	if not enemy_health_mesh or entries.size()>enemy_health_capacity:
		var quad:=QuadMesh.new();quad.size=Vector2.ONE
		enemy_health_mesh=MultiMesh.new()
		enemy_health_mesh.transform_format=MultiMesh.TRANSFORM_2D
		enemy_health_mesh.use_colors=true
		enemy_health_mesh.mesh=quad
		enemy_health_capacity=maxi(32,entries.size()*2)
		enemy_health_mesh.instance_count=enemy_health_capacity
	enemy_health_mesh.visible_instance_count=entries.size()
	for i in range(entries.size()):
		var rect:Rect2=entries[i].rect
		enemy_health_mesh.set_instance_transform_2d(i,Transform2D(0.0,rect.size,0.0,rect.get_center()))
		enemy_health_mesh.set_instance_color(i,entries[i].color)
func draw_enemy_health_batch(entries:Array[Dictionary])->void:
	update_enemy_health_mesh(entries)
	if entries.is_empty():return
	draw_multimesh(enemy_health_mesh,HEALTH_BAR_PIXEL)
	if not enemy_health_reported and OS.is_debug_build() and OS.has_feature("android"):
		enemy_health_reported=true
		print("SS_NATIVE_ENEMY_HEALTH_BATCH ",entries.size())
var culled_art_reported:bool=false
# One render-local snapshot of actual combat support relationships.
# Avoid walking every foe for every ordinary foe when no warden is
# present, and reuse mirror/lattice queries for both links and rings.
const MIRROR_WARD_PRISM=preload("res://assets/mirror-ward-prism.svg")
func mirror_ward_visual(e:Dictionary,guards:Array,unit:float)->Dictionary:
	if e.type!="empress" or e.hp<=0 or guards.is_empty():return {}
	var extent:=unit*2.45
	var at:=center(battle.point(e))
	return {"position":at,"extent":extent,"alpha":.65 if guards.size()>=2 else .39,"angle":battle.elapsed*.42,"count":guards.size()}
func draw_mirror_ward(e:Dictionary,guards:Array,unit:float)->void:
	var art:=mirror_ward_visual(e,guards,unit)
	if art.is_empty():return
	var tint:=Color(1,1,1,float(art.alpha))
	if visual_quality=="balanced":tint.a*=.7
	draw_set_transform(art.position,float(art.angle))
	draw_texture_rect(MIRROR_WARD_PRISM,Rect2(-Vector2.ONE*float(art.extent)*.5,Vector2.ONE*float(art.extent)),false,tint)
	draw_set_transform(Vector2.ZERO)
	var key:="mirror_ward_%d" % int(art.count)
	if not cinematic_reported.has(key) and OS.is_debug_build() and OS.has_feature("android"):
		cinematic_reported[key]=true;print("SS_NATIVE_MIRROR_WARD_PRISM ",e.id," ",art.count," ",MIRROR_WARD_PRISM.get_width())
const MIRROR_WARD_SHATTER=preload("res://assets/mirror-ward-shatter.svg")
var mirror_split_art:Texture2D
func load_mirror_split_art()->Texture2D:
	if not mirror_split_art:mirror_split_art=mirror_art("mirror_split")
	return mirror_split_art
func mirror_split_extent(unit:float,alpha:float)->float:
	return unit*(1.15+(1.0-clampf(alpha,0.0,1.0))*1.75)
func mirror_husk_counter_active(e:Dictionary)->bool:
	return e.get("type","")=="husk" and e.hp>0 and (e.burn>0 or bool(e.get("charred",false)))
func draw_mirror_husk_counter(at:Vector2,unit:float)->void:
	var radius:=unit*.13
	var base:=at+Vector2(unit*.42,-unit*.34)
	draw_circle(base,radius,Color("#381e21"))
	draw_arc(base,radius,0,TAU,18,Color("#ffb45d"),2,true)
	var points:=PackedVector2Array([base+Vector2(-radius*.36,radius*.28),base+Vector2(0,-radius*.57),base+Vector2(radius*.36,radius*.28)])
	draw_colored_polygon(points,Color("#ffcf80"))
func draw_mirror_split_prevented(at:Vector2,unit:float,alpha:float)->void:
	var diameter:=unit*(1.4-.55*(1.0-alpha))
	draw_texture_rect(MIRROR_WARD_SHATTER,Rect2(at-Vector2.ONE*diameter*.5,Vector2.ONE*diameter),false,Color(1,.46,.14,alpha))
	if not cinematic_reported.has("mirror_split_prevented") and OS.is_debug_build() and OS.has_feature("android"):
		cinematic_reported["mirror_split_prevented"]=true
		print("SS_NATIVE_MIRROR_SPLIT_PREVENTED ",battle.husk_splits_prevented)
func draw_mirror_split(at:Vector2,unit:float,alpha:float)->void:
	var art:=load_mirror_split_art()
	if not art:return
	var diameter:=mirror_split_extent(unit,alpha)
	var opacity:=alpha*(.9 if visual_quality=="balanced" else 1.0)
	draw_set_transform(at,(1.0-alpha)*.22)
	draw_texture_rect(art,Rect2(-Vector2.ONE*diameter*.5,Vector2.ONE*diameter),false,Color(1,1,1,opacity))
	draw_set_transform(Vector2.ZERO)
	if not cinematic_reported.has("mirror_split") and OS.is_debug_build() and OS.has_feature("android"):
		cinematic_reported["mirror_split"]=true
		print("SS_NATIVE_PAINTED_MIRROR_SPLIT ",art.get_width()," ",visual_quality)

func mirror_ward_break_extent(unit:float,alpha:float)->float:
	return unit*(1.5+(1.0-clampf(alpha,0.0,1.0))*2.1)
func draw_mirror_ward_break(at:Vector2,unit:float,alpha:float)->void:
	var diameter:=mirror_ward_break_extent(unit,alpha)
	draw_set_transform(at,(1.0-alpha)*.42)
	draw_texture_rect(MIRROR_WARD_SHATTER,Rect2(-Vector2.ONE*diameter*.5,Vector2.ONE*diameter),false,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)
	if not cinematic_reported.has("mirror_ward_break") and OS.is_debug_build() and OS.has_feature("android"):
		cinematic_reported["mirror_ward_break"]=true;print("SS_NATIVE_MIRROR_WARD_SHATTER ",MIRROR_WARD_SHATTER.get_width())
func visual_support_links()->Dictionary:
	var links:Dictionary={"lantern":{},"mirror":{},"lattice":{}}
	if not battle:return links
	var has_warden:=false
	for e in battle.enemies:
		if e.type=="warden":has_warden=true;break
	for e in battle.enemies:
		if has_warden:
			var source:=battle.lantern_source(e)
			if not source.is_empty():links.lantern[e.id]=source
		if e.type=="empress":
			var guards:=battle.mirror_guards(e)
			if not guards.is_empty():links.mirror[e.id]=guards
		if e.type=="lattice":
			var source:=battle.lattice_source(e)
			if not source.is_empty():links.lattice[e.id]=source
	return links
# The two aim rings are in local battlefield coordinates. Reuse their
# immutable geometry while the same tile, scale and radius remain active.
# Camera panning needs no rebuild; zoom resize or selection change does.
var aim_ring_cache:Dictionary={}
var aim_ring_builds:int=0
func aim_ring_points(slot:String,cell:Vector2i,radius:float,segments:int)->PackedVector2Array:
	var key:=[cell,size,radius,segments]
	var entry:Dictionary=aim_ring_cache.get(slot,{})
	if entry.get("key",[])==key:return entry.points
	var at:=center(Vector2(cell))
	var scale:=Vector2(size.x/10,size.y/8)*radius
	var points:=PackedVector2Array()
	for i in range(segments+1):
		var angle:=TAU*float(i)/float(segments)
		points.append(at+Vector2(cos(angle)*scale.x,sin(angle)*scale.y))
	aim_ring_cache[slot]={"key":key,"points":points}
	aim_ring_builds+=1
	return points
# Damage amounts and font geometry do not change while one popup
# rises unless actual coalesced damage updates the amount. Cache only
# immutable label/width/color, never the position or live fade.
const DAMAGE_LABEL_CACHE_CAP:int=96
var damage_label_cache:Dictionary={}
var damage_label_font_id:int=-1
var damage_label_builds:int=0
func damage_popup_presentation(popup:Dictionary,font:Font)->Dictionary:
	var font_id:=font.get_instance_id()
	if font_id!=damage_label_font_id:
		damage_label_cache.clear()
		damage_label_font_id=font_id
	var hp:=roundi(popup.hp) if popup.hp>=.5 else -1
	var shield:=roundi(popup.shield) if popup.shield>=.5 else -1
	var key:=Vector2i(hp,shield)
	if damage_label_cache.has(key):return damage_label_cache[key]
	var label:=""
	if hp>=0:label="−%d" % hp
	if shield>=0:
		if not label.is_empty():label+="  "
		label+="◇%d" % shield
	var data:Dictionary={"label":label,"width":font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x,"color":Color("#fbe3af") if hp>=0 else Color("#9ee9ff")}
	if damage_label_cache.size()>=DAMAGE_LABEL_CACHE_CAP:damage_label_cache.erase(damage_label_cache.keys()[0])
	damage_label_cache[key]=data
	damage_label_builds+=1
	return data
func _draw()->void:
	if not battle:return
	reset_impact_dot_batch()
	var draw_started:int=Time.get_ticks_usec() if cpu_profile_enabled and battle.phase=="wave" else 0
	var stage_started:=draw_started
	var dx:=size.x/10
	var dy:=size.y/8
	# The V840 retained TextureRect experiment did not improve recorded
	# frame submission. Return to the proven single cached quad, retaining
	# the one-shot source cache and fallback while avoiding an extra layer.
	if static_ready and is_instance_valid(static_view) and static_signature==static_cache_signature():
		draw_texture_rect(static_view.get_texture(),Rect2(Vector2.ZERO,size),false)
	else:draw_static_layer(self,battle.phase=="build")
	draw_map_atmosphere()
	if opening_pad.x>=0 and interaction_mode=="build":
		var pad_center:=center(Vector2(opening_pad))
		var half:=Vector2(dx,dy)*0.43
		var gold:=Color("#ffe5a2")
		draw_rect(Rect2(pad_center-half,half*2.0),Color(0.99,0.79,0.28,0.18))
		for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
			var p:Vector2=pad_center+half*corner
			draw_line(p,p-Vector2(corner.x*half.x*0.45,0),gold,4.0,true)
			draw_line(p,p-Vector2(0,corner.y*half.y*0.45),gold,4.0,true)
		var arrow:=pad_center-Vector2(0,dy*0.38)
		draw_colored_polygon(PackedVector2Array([arrow,arrow-Vector2(dx*0.13,dy*0.14),arrow-Vector2(-dx*0.13,dy*0.14)]),gold)
	if battle.phase!="build" and selected_cell.x>=0 and not battle.path_cells.has(selected_cell) and not battle.blocked_cells.has(selected_cell):
		var p:=center(Vector2(selected_cell))
		var pad:=Rect2(p-Vector2(dx,dy)*0.39,Vector2(dx,dy)*0.78)
		draw_rect(pad,Color(0.78,0.77,0.85,0.24),false,1.5)

	var counts:Dictionary={}
	if interaction_mode!="build":
		counts=battle.skill_target_counts() if interaction_mode=="skill" else {}
		var best:int=0
		for n in counts.values():best=maxi(best,int(n))
		var tiles:Array=counts.keys() if interaction_mode=="skill" else highlighted_cells()
		for cell in tiles:
			var glow:=Color("#79eacb") if interaction_mode=="move" else Color("#e8bdff")
			var strong:bool=best>1 and int(counts.get(cell,0))==best
			if strong:glow=Color("#ffe29a")
			var rect:=Rect2(center(Vector2(cell))-Vector2(dx,dy)*0.4,Vector2(dx,dy)*0.8)
			draw_rect(rect,Color(glow,0.30 if strong else 0.18))
			draw_rect(rect,Color(glow,0.95 if strong else 0.86),false,4.0 if strong else 3.0)
	if interaction_mode=="skill" and skill_preview_cell.x>=0:
		var at:=center(Vector2(skill_preview_cell))
		var ring:=aim_ring_points("skill",skill_preview_cell,battle.SKILL_RADIUS,40)
		# Both the heatmap and held reticle use one exact fresh set of
		# target counts from this same draw, never an earlier frame.
		var count:int=int(counts.get(skill_preview_cell,0))
		var ink:=Color("#ffe29a") if count>0 else Color("#e8bdff")
		draw_colored_polygon(ring.slice(0,40),Color(ink,0.10))
		draw_polyline(ring,Color(ink,0.95),3.0,true)
		draw_arc(at,minf(dx,dy)*0.16,0,TAU,24,ink,2,true)
		var title:="%d target%s" % [count,"" if count==1 else "s"]
		var font:=get_theme_default_font()
		var width:=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
		var label_pos:=at+Vector2(-width*0.5,-minf(dx,dy)*0.30)
		draw_string_outline(font,label_pos,title,HORIZONTAL_ALIGNMENT_LEFT,-1,18,4,Color("#171323"))
		draw_string(font,label_pos,title,HORIZONTAL_ALIGNMENT_LEFT,-1,18,ink)
	var inlet:=center(battle.path[0])
	var shrine:=center(battle.path[-1])
	draw_portal_landmark(inlet,minf(dx,dy))
	if not battle.alternate_path.is_empty():
		draw_portal_landmark(center(battle.alternate_path[0]),minf(dx,dy),1)
	draw_shrine_landmark(shrine,minf(dx,dy))
	if not battle.alternate_path.is_empty():draw_gate_badges(minf(dx,dy))
	var radius:=selected_range()
	if radius>0.0:
		draw_texture_rect(GUARDIAN_RANGE_RING,selected_range_texture_rect(selected_cell,radius),false)
	stage_started=record_draw_stage("terrain",stage_started)
	var r:=minf(dx,dy)*0.9
	var clipped:=camera_zoom>1.0
	var visible_region:=combat_visible_region()
	var normal_bounds:=visible_region.grow(r*1.45)
	var large_bounds:=visible_region.grow(r*2.65)
	var culled_units:int=0
	for t in battle.towers:
		if battle.phase=="build":prepare_guardian_art(t)
		var bind:=battle.binder_source(t)
		if not bind.is_empty():draw_binder_chain(center(battle.point(bind)),center(Vector2(t.cell)),r)
		var source:=battle.sun_source(t)
		if not source.is_empty():
			draw_line(center(Vector2(source.cell)),center(Vector2(t.cell)),Color(1.0,0.78,0.35,0.47),3,true)
	draw_guardian_base_batch(r)
	for t in battle.towers:
		var row:int=battle.data.guardianRows.find(t.type)
		var frame:=1 if float(t.cooldown)>0.0 and float(t.cooldown)<0.20 else 0
		var base:=center(Vector2(t.cell))
		if clipped and not normal_bounds.has_point(base):
			culled_units+=1
			continue
		draw_guardian_cue(base,r,t)
		if t.type in ["blade","frost","spirit","glacier","flame","prism","etcher","tide","thunder","quill","exorcist"]:
			var extent:=combat_art_extent(Vector2(t.cell),r)*(1.12 if t.type=="prism" else 1.0)
			var paint_pos:Vector2=grounded_art_center(base+guardian_visual_offset(t),r*1.08,extent)
			var guardian_art:=guardian_attack_texture(t)
			var arch_frame:int=battle.archer_frame(t.id)
			if t.type=="flame" and arch_frame>=0 and OS.is_debug_build() and OS.has_feature("android") and not ember_frames_reported.has(arch_frame):
				ember_frames_reported[arch_frame]=true
				print("SS_NATIVE_EMBER_DRAW_FRAME ",arch_frame)
			if t.type=="frost" and arch_frame>=0 and OS.is_debug_build() and OS.has_feature("android") and not frost_frames_reported.has(arch_frame):
				frost_frames_reported[arch_frame]=true
				print("SS_NATIVE_FROST_DRAW_FRAME ",arch_frame)
			if t.type=="spirit" and arch_frame>=0 and OS.is_debug_build() and OS.has_feature("android") and not archer_frames_reported.has(arch_frame):
				archer_frames_reported[arch_frame]=true
				print("SS_NATIVE_ARCHER_DRAW_FRAME ",arch_frame)
			if t.type=="spirit" and arch_frame>=0 and battle.guardian_skin_id=="moon" and OS.is_debug_build() and OS.has_feature("android") and not moon_archer_frames_reported.has(arch_frame):
				moon_archer_frames_reported[arch_frame]=true
				print("SS_NATIVE_SPIRIT_MOON_DRAW_FRAME ",arch_frame)
			var blade_frame:int=battle.blade_frame(t.id)
			if t.type=="blade" and blade_frame>=0:
				var ember:bool=battle.guardian_skin_id=="ember"
				var reported:Dictionary=blade_ember_frames_reported if ember else blade_frames_reported
				if OS.is_debug_build() and OS.has_feature("android") and not reported.has(blade_frame):
					reported[blade_frame]=true
					print("SS_NATIVE_BLADE_EMBER_DRAW_FRAME " if ember else "SS_NATIVE_BLADE_DRAW_FRAME ",blade_frame)
				draw_set_transform(paint_pos,0,Vector2(blade_facing(t),1))
				draw_texture_rect(guardian_art,Rect2(-Vector2(extent,extent)/2,Vector2(extent,extent)),false,Color.WHITE if ember else battle.guardian_tint)
				draw_set_transform(Vector2.ZERO)
			elif t.type in ["spirit","frost","flame"] and battle.archer_frame(t.id)>=0:
				draw_set_transform(paint_pos,0,Vector2(archer_facing(t),1))
				draw_texture_rect(guardian_art,Rect2(-Vector2(extent,extent)/2,Vector2(extent,extent)),false,Color.WHITE if t.type=="spirit" and battle.guardian_skin_id=="moon" else battle.guardian_tint)
				draw_set_transform(Vector2.ZERO)
			elif t.type=="glacier":
				var pose:int=battle.glacier_pose(t)
				if OS.is_debug_build() and OS.has_feature("android") and not glacier_frames_reported.has(pose):
					glacier_frames_reported[pose]=true
					print("SS_NATIVE_GLACIER_DRAW_FRAME ",pose)
				draw_set_transform(paint_pos,0,Vector2(battle.glacier_direction(t) if pose>0 else 1.0,1))
				draw_texture_rect(guardian_art,Rect2(-Vector2(extent,extent)/2,Vector2(extent,extent)),false,battle.guardian_tint)
				draw_set_transform(Vector2.ZERO)
			elif t.type=="prism":
				var pose:int=battle.prism_pose(t)
				if OS.is_debug_build() and OS.has_feature("android") and not prism_frames_reported.has(pose):
					prism_frames_reported[pose]=true
					print("SS_NATIVE_PRISM_DRAW_FRAME ",pose)
				draw_set_transform(paint_pos,0,Vector2(battle.prism_direction(t) if pose>0 else 1.0,1))
				draw_texture_rect(guardian_art,Rect2(-Vector2(extent,extent)/2,Vector2(extent,extent)),false,battle.guardian_tint)
				draw_set_transform(Vector2.ZERO)
			elif t.type=="exorcist":
				var pose:int=battle.seal_pose(t)
				if OS.is_debug_build() and OS.has_feature("android") and not seal_monk_frames_reported.has(pose):
					seal_monk_frames_reported[pose]=true
					print("SS_NATIVE_SEAL_MONK_HD_POSE ",pose," ",guardian_art.get_width())
				draw_set_transform(paint_pos,0,Vector2(battle.seal_direction(t) if pose>0 else 1.0,1))
				draw_texture_rect(guardian_art,Rect2(-Vector2(extent,extent)/2,Vector2(extent,extent)),false,battle.guardian_tint)
				draw_set_transform(Vector2.ZERO)
			elif t.type=="quill":
				var pose:int=battle.quill_pose(t)
				if OS.is_debug_build() and OS.has_feature("android") and not quill_frames_reported.has(pose):
					quill_frames_reported[pose]=true
					print("SS_NATIVE_QUILL_HD_POSE ",pose," ",guardian_art.get_width())
				draw_set_transform(paint_pos,0,Vector2(battle.quill_direction(t) if pose>0 else 1.0,1))
				draw_texture_rect(guardian_art,Rect2(-Vector2(extent,extent)/2,Vector2(extent,extent)),false,battle.guardian_tint)
				draw_set_transform(Vector2.ZERO)
			elif t.type=="etcher":
				var pose:int=battle.etcher_pose(t)
				if OS.is_debug_build() and OS.has_feature("android") and not etcher_frames_reported.has(pose):
					etcher_frames_reported[pose]=true
					print("SS_NATIVE_ETCHER_DRAW_FRAME ",pose)
				draw_set_transform(paint_pos,0,Vector2(battle.etcher_direction(t) if pose>0 else 1.0,1))
				draw_texture_rect(guardian_art,Rect2(-Vector2(extent,extent)/2,Vector2(extent,extent)),false,battle.guardian_tint)
				draw_set_transform(Vector2.ZERO)
			elif t.type=="tide":
				var pose:int=battle.tide_pose(t)
				if OS.is_debug_build() and OS.has_feature("android") and not tide_frames_reported.has(pose):
					tide_frames_reported[pose]=true
					print("SS_NATIVE_TIDE_DRAW_FRAME ",pose)
				draw_set_transform(paint_pos,0,Vector2(battle.tide_direction(t) if pose>0 else 1.0,1))
				draw_texture_rect(guardian_art,Rect2(-Vector2(extent,extent)/2,Vector2(extent,extent)),false,battle.guardian_tint)
				draw_set_transform(Vector2.ZERO)
			elif t.type=="thunder":
				var pose:int=battle.thunder_pose(t)
				if OS.is_debug_build() and OS.has_feature("android") and not thunder_frames_reported.has(pose):
					thunder_frames_reported[pose]=true
					print("SS_NATIVE_THUNDER_DRAW_FRAME ",pose)
				draw_set_transform(paint_pos,0,Vector2(battle.thunder_direction(t) if pose>0 else 1.0,1))
				draw_texture_rect(guardian_art,Rect2(-Vector2(extent,extent)/2,Vector2(extent,extent)),false,battle.guardian_tint)
				draw_set_transform(Vector2.ZERO)
			else:draw_texture_rect(guardian_art,Rect2(paint_pos-Vector2(extent,extent)/2,Vector2(extent,extent)),false,Color.WHITE if (t.type=="blade" and battle.guardian_skin_id=="ember") or (t.type=="spirit" and battle.guardian_skin_id=="moon") else battle.guardian_tint)
			if t.type=="blade" and not blade_reported and OS.is_debug_build() and OS.has_feature("android"):
				blade_reported=true
				print("SS_NATIVE_PAINTED_BLADE ",PAINTED_BLADE.get_width()," ",PAINTED_BLADE.get_height())
				if battle.guardian_skin_id=="ember":print("SS_NATIVE_PAINTED_BLADE_EMBER ",PAINTED_BLADE_EMBER.get_width()," ",PAINTED_BLADE_EMBER.get_height())
			if t.type=="frost" and not frost_reported and OS.is_debug_build() and OS.has_feature("android"):
				frost_reported=true
				print("SS_NATIVE_PAINTED_FROST ",PAINTED_FROST.get_width()," ",PAINTED_FROST.get_height())
			if t.type=="spirit" and not spirit_reported and OS.is_debug_build() and OS.has_feature("android"):
				spirit_reported=true
				print("SS_NATIVE_PAINTED_SPIRIT ",PAINTED_SPIRIT.get_width()," ",PAINTED_SPIRIT.get_height())
			if t.type=="glacier" and not glacier_reported and OS.is_debug_build() and OS.has_feature("android"):
				glacier_reported=true
				print("SS_NATIVE_PAINTED_GLACIER ",PAINTED_GLACIER.get_width()," ",PAINTED_GLACIER.get_height())
			if t.type=="flame" and not ember_witch_reported and OS.is_debug_build() and OS.has_feature("android"):
				ember_witch_reported=true
				print("SS_NATIVE_PAINTED_EMBER_WITCH ",PAINTED_EMBER_WITCH.get_width()," ",PAINTED_EMBER_WITCH.get_height())
			if t.type=="prism" and not prism_reported and OS.is_debug_build() and OS.has_feature("android"):
				prism_reported=true
				print("SS_NATIVE_PAINTED_PRISM ",PAINTED_PRISM.get_width()," ",PAINTED_PRISM.get_height())
			ornament_sprite(battle.guardian_skin_id,base,r)
		else:
			sprite(atlas_guardian,row,frame,base,r,battle.guardian_tint)
			ornament_sprite(battle.guardian_skin_id,base,r)
		if t.time_lock>0:draw_arc(base,r*0.60,-PI/2,-PI/2+TAU*t.time_lock/2.2,28,Color("#ffd191"),5,true)
		if t.weave>0:draw_arc(center(Vector2(t.cell)),r*0.5,0,TAU,28,Color("#efbec6"),3,true)
		SiegeGuardianTierFX.draw_seal(self,center(Vector2(t.cell)),r,t.level)
		if OS.is_debug_build() and OS.has_feature("android") and SiegeGuardianTierFX.valid_level(t.level) and guardian_tier_reported.get(int(t.id),0)!=int(t.level):
			guardian_tier_reported[int(t.id)]=int(t.level)
			print("SS_NATIVE_GUARDIAN_TIER_SEAL ",int(t.cell.x)," ",int(t.cell.y)," ",int(t.level))
	var weaver:=battle.hero_weaver_source()
	if not weaver.is_empty():
		draw_line(center(Vector2(weaver.cell)),center(battle.hero_cell),Color("#e2bdff"),3,true)
		draw_arc(center(battle.hero_cell),r*0.56,0,TAU,28,Color("#e2bdff"),3,true)
	var leech_view:=SiegeRuneLeechFX.link_state(battle)
	if bool(leech_view.active):
		SiegeRuneLeechFX.draw(self,center(battle.hero_cell),center(leech_view.source_point),r,battle.elapsed,bool(leech_view.recovering),visual_quality!="balanced")
		if OS.is_debug_build() and OS.has_feature("android"):
			var key:="%d:%s"%[int(leech_view.source_id),str(leech_view.recovering)]
			if key!=rune_leech_link_reported:
				rune_leech_link_reported=key;print("SS_NATIVE_RUNE_LEECH_TETHER ",int(leech_view.source_id)," ",bool(leech_view.recovering)," ",float(leech_view.recovery))
	else:rune_leech_link_reported=""
	if battle.hero_seal_time>0:draw_arc(center(battle.hero_cell),r*0.73,-PI/2,-PI/2+TAU*battle.hero_seal_time/4.0,32,Color("#cfd4ff"),5,true)
	draw_hero_relocation(r)
	var hero_pos:=center(battle.hero_cell)
	draw_skill_ready_pulse(hero_pos,r)
	if battle.hero_id in ["akira","yuki","ren","sora","aiko","mira","hana"]:
		var unit_size:=combat_art_extent(battle.hero_cell,r,true)
		hero_pos+=hero_visual_offset()
		draw_contact_shadow(hero_pos+Vector2(0,r*0.32),r*0.43,0.38,Color(0.025,0.02,0.04,0.88))
		draw_set_transform(hero_pos+Vector2(0,r*0.32),0,Vector2(1,0.38))
		# A grounded, restrained gold halo identifies the player hero without
		# covering the sword, enemy lane or deployment selection.
		draw_arc(Vector2.ZERO,r*0.49,0,TAU,28,Color("#f4d890",0.72),3,true)
		draw_set_transform(Vector2.ZERO)
		var draw_pos:=grounded_art_center(hero_pos,r*1.30,unit_size)
		var swing_texture:=hero_attack_texture()
		var swing_frame:int=battle.swing_frame()
		if battle.hero_id=="akira" and battle.hero_skin_id=="ember" and swing_frame>=0 and OS.is_debug_build() and OS.has_feature("android") and not ember_sword_frames_reported.has(swing_frame):
			ember_sword_frames_reported[swing_frame]=true
			print("SS_NATIVE_EMBER_SWORD_DRAW_FRAME ",swing_frame)
		if battle.hero_id=="akira" and battle.hero_skin_id in ["moon","solar"] and swing_frame>=0 and OS.is_debug_build() and OS.has_feature("android"):
			var moon:bool=battle.hero_skin_id=="moon"
			var seen:Dictionary=moon_sword_frames_reported if moon else solar_sword_frames_reported
			if not seen.has(swing_frame):
				seen[swing_frame]=true
				print("SS_NATIVE_MOON_SWORD_DRAW_FRAME " if moon else "SS_NATIVE_SOLAR_SWORD_DRAW_FRAME ",swing_frame)
		if battle.hero_id=="akira" and battle.hero_skin_id=="default" and swing_frame>=0 and OS.is_debug_build() and OS.has_feature("android") and not sword_frames_reported.has(swing_frame):
			sword_frames_reported[swing_frame]=true
			print("SS_NATIVE_SWORD_DRAW_FRAME ",swing_frame)
		if battle.hero_id=="yuki" and swing_frame>=0 and OS.is_debug_build() and OS.has_feature("android") and not ice_frames_reported.has(swing_frame):
			ice_frames_reported[swing_frame]=true
			print("SS_NATIVE_ICE_DRAW_FRAME ",swing_frame)
		if battle.hero_id=="ren" and hero_relocation_pose()<0:
			var pose:int=battle.ren_pose()
			if OS.is_debug_build() and OS.has_feature("android") and not ren_frames_reported.has(pose):
				ren_frames_reported[pose]=true
				print("SS_NATIVE_REN_DRAW_FRAME ",pose)
			draw_set_transform(draw_pos,0,Vector2(battle.ren_facing(),1))
			draw_texture_rect(swing_texture,Rect2(-Vector2(unit_size,unit_size)/2,Vector2(unit_size,unit_size)),false,battle.hero_tint)
			draw_set_transform(Vector2.ZERO)
		elif battle.hero_id=="sora" and hero_relocation_pose()<0:
			var pose:int=battle.sora_pose()
			if OS.is_debug_build() and OS.has_feature("android") and not sora_frames_reported.has(pose):
				sora_frames_reported[pose]=true
				print("SS_NATIVE_SORA_DRAW_FRAME ",pose)
			draw_set_transform(draw_pos,0,Vector2(battle.sora_facing(),1))
			draw_texture_rect(swing_texture,Rect2(-Vector2(unit_size,unit_size)/2,Vector2(unit_size,unit_size)),false,battle.hero_tint)
			draw_set_transform(Vector2.ZERO)
		elif battle.hero_id=="aiko" and hero_relocation_pose()<0:
			var pose:int=battle.aiko_pose()
			if OS.is_debug_build() and OS.has_feature("android") and not aiko_frames_reported.has(pose):
				aiko_frames_reported[pose]=true
				print("SS_NATIVE_AIKO_DRAW_FRAME ",pose)
			draw_set_transform(draw_pos,0,Vector2(battle.aiko_facing(),1))
			draw_texture_rect(swing_texture,Rect2(-Vector2(unit_size,unit_size)/2,Vector2(unit_size,unit_size)),false,battle.hero_tint)
			draw_set_transform(Vector2.ZERO)
		elif battle.hero_id=="mira" and hero_relocation_pose()<0:
			var pose:int=battle.mira_pose()
			if OS.is_debug_build() and OS.has_feature("android") and not mira_frames_reported.has(pose):
				mira_frames_reported[pose]=true
				print("SS_NATIVE_MIRA_DRAW_FRAME ",pose)
			draw_set_transform(draw_pos,0,Vector2(battle.mira_facing(),1))
			draw_texture_rect(swing_texture,Rect2(-Vector2(unit_size,unit_size)/2,Vector2(unit_size,unit_size)),false,battle.hero_tint)
			draw_set_transform(Vector2.ZERO)
		elif battle.hero_id=="hana" and hero_relocation_pose()<0:
			var pose:int=battle.hana_pose()
			if OS.is_debug_build() and OS.has_feature("android") and not hana_frames_reported.has(pose):
				hana_frames_reported[pose]=true
				print("SS_NATIVE_HANA_DRAW_FRAME ",pose)
			draw_set_transform(draw_pos,0,Vector2(battle.hana_facing(),1))
			draw_texture_rect(swing_texture,Rect2(-Vector2(unit_size,unit_size)/2,Vector2(unit_size,unit_size)),false,battle.hero_tint)
			draw_set_transform(Vector2.ZERO)
		elif battle.swing_frame()>=0 and battle.hero_id in ["akira","yuki"]:
			draw_set_transform(draw_pos,0,Vector2(hero_swing_facing(),1))
			draw_texture_rect(swing_texture,Rect2(-Vector2(unit_size,unit_size)/2,Vector2(unit_size,unit_size)),false,Color.WHITE if battle.hero_id=="akira" and battle.hero_skin_id in ["ember","moon","solar"] else battle.hero_tint)
			draw_set_transform(Vector2.ZERO)
		elif hero_relocation_pose()>=0:
			var pose:=hero_relocation_pose()
			var art:=hero_relocation_texture()
			draw_set_transform(draw_pos,0,Vector2(hero_relocation_facing(),1))
			draw_texture_rect(art,Rect2(-Vector2(unit_size,unit_size)/2,Vector2(unit_size,unit_size)),false,Color.WHITE if battle.hero_id=="akira" and battle.hero_skin_id in ["moon","ember","solar"] else battle.hero_tint)
			draw_set_transform(Vector2.ZERO)
			var pose_key:="%s:%d" % [hero_relocation_family(),pose]
			if OS.is_debug_build() and OS.has_feature("android") and not hero_relocation_poses_reported.has(pose_key):
				hero_relocation_poses_reported[pose_key]=true
				var marker:="SS_NATIVE_%s_RELOCATION_FRAME " % battle.hero_id.to_upper() if battle.hero_id in ["yuki","ren","sora","aiko","mira","hana"] else ("SS_NATIVE_AKIRA_RELOCATION_FRAME " if battle.hero_skin_id=="default" else "SS_NATIVE_AKIRA_%s_RELOCATION_FRAME " % battle.hero_skin_id.to_upper())
				print(marker,pose," ",art.get_width())
		else:draw_texture_rect(swing_texture,Rect2(draw_pos-Vector2(unit_size,unit_size)/2,Vector2(unit_size,unit_size)),false,Color.WHITE if battle.hero_id=="akira" and battle.hero_skin_id in ["ember","moon","solar"] else battle.hero_tint)
		if battle.hero_id!="akira" or battle.hero_skin_id!="ember":ornament_sprite(battle.hero_skin_id,hero_pos,r)
	else:
		sprite(atlas_hero,battle.data.heroRows.find(battle.hero_id),int(battle.elapsed*3)%2,hero_pos,r,battle.hero_tint)
		ornament_sprite(battle.hero_skin_id,hero_pos,r)
	stage_started=record_draw_stage("guardians_hero",stage_started)
	var support:=visual_support_links()
	for e in battle.enemies:
		if e.type=="sovereign" and e.jade_charge>0.0:draw_jade_ritual_ring(e,r)
		if support.lantern.has(e.id):draw_line(center(battle.point(support.lantern[e.id])),center(battle.point(e)),Color(1.0,0.78,0.45,0.68),3,true)
		var mirror_guardians:Array=support.mirror.get(e.id,[])
		for reflection in mirror_guardians:
			draw_line(center(battle.point(reflection)),center(battle.point(e)),Color("#c9ffff"),3,true)
		if not mirror_guardians.is_empty():draw_mirror_ward(e,mirror_guardians,r)
		if support.lattice.has(e.id):draw_line(center(battle.point(e)),center(battle.point(support.lattice[e.id])),Color("#98e4c7"),2,true)
	draw_boss_arrivals(r)
	draw_enemy_shadow_batch(r)
	var health_entries:Array[Dictionary]=[]
	for e in battle.enemies:
		var pos:=center(battle.point(e))
		var row:int=battle.data.enemyRows.find(e.type)
		var big:bool=e.type in battle.BOSS_TYPES
		var enemy_size:=r*1.35 if big else r
		if clipped and not (large_bounds if big else normal_bounds).has_point(pos):
			culled_units+=1
			continue
		var hit_tint:=enemy_display_tint(e)
		if battle.phase_veiled(e):hit_tint.a=0.58
		if e.type in SHADOWED_ENEMIES:
			var unit_pos:Vector2=pos+enemy_visual_offset(e)
			var extent:=enemy_size*(1.16 if e.type in ["matriarch","archivist","monarch","rimedragon","armor","shield"] else 1.10)
			if e.type=="hound":extent=enemy_size*1.28
			if e.type=="cog":extent=enemy_size*1.22
			if e.type=="hourglass":extent=enemy_size*1.32
			if e.type=="titan":extent=enemy_size*1.40
			if e.type=="tempest":
				var tile:=battle.point(e)
				extent=enemy_size*(1.25 if tile.x<0.5 or tile.x>8.5 or tile.y<0.5 or tile.y>6.5 else 1.44)
				if not tempest_art_reported and OS.is_debug_build() and OS.has_feature("android"):
					tempest_art_reported=true;print("SS_NATIVE_PAINTED_TEMPEST ",load_tempest_king_art().get_width()," ",load_tempest_king_art().get_height())
			if e.type=="chronarch":
				var tile:=battle.point(e)
				extent=enemy_size*(1.25 if tile.x<0.5 or tile.x>8.5 or tile.y<0.5 or tile.y>6.5 else 1.46)
				if not chronarch_art_reported and OS.is_debug_build() and OS.has_feature("android"):
					chronarch_art_reported=true;print("SS_NATIVE_PAINTED_CHRONARCH ",load_chronarch_art().get_width()," ",load_chronarch_art().get_height())
			if e.type=="prismoracle":
				var tile:=battle.point(e)
				extent=enemy_size*(1.22 if tile.x<0.5 or tile.x>8.5 or tile.y<0.5 or tile.y>6.5 else 1.46)
				if not oracle_reported and OS.is_debug_build() and OS.has_feature("android"):
					oracle_reported=true
					print("SS_NATIVE_PAINTED_ORACLE ",PAINTED_ORACLE.get_width()," ",PAINTED_ORACLE.get_height())
			if e.type=="sphinx":
				var tile:=battle.point(e)
				extent=enemy_size*(1.18 if tile.x<0.5 or tile.x>8.5 or tile.y<0.5 or tile.y>6.5 else 1.40)
				if not sphinx_reported and OS.is_debug_build() and OS.has_feature("android"):
					sphinx_reported=true
					print("SS_NATIVE_PAINTED_SPHINX ",PAINTED_SPHINX.get_width()," ",PAINTED_SPHINX.get_height())
			if e.type=="sovereign":
				var tile:=battle.point(e)
				extent=enemy_size*(1.22 if tile.x<0.5 or tile.x>8.5 or tile.y<0.5 or tile.y>6.5 else 1.42)
				if not jade_sovereign_reported and OS.is_debug_build() and OS.has_feature("android"):
					jade_sovereign_reported=true
					print("SS_NATIVE_PAINTED_JADE_SOVEREIGN ",load_jade_sovereign_art().get_width()," ",load_jade_sovereign_art().get_height())
			if e.type=="empress":
				var tile:=battle.point(e)
				extent=enemy_size*(1.22 if tile.x<0.5 or tile.x>8.5 or tile.y<0.5 or tile.y>6.5 else 1.42)
				if not mirror_empress_reported and OS.is_debug_build() and OS.has_feature("android"):
					mirror_empress_reported=true
					print("SS_NATIVE_PAINTED_EMPRESS ",mirror_art("empress").get_width()," ",mirror_art("empress").get_height())
			if e.type=="husk":
				extent=enemy_size*1.20
				if not mirror_husk_reported and OS.is_debug_build() and OS.has_feature("android"):
					mirror_husk_reported=true
					print("SS_NATIVE_PAINTED_MIRROR_HUSK ",mirror_art("husk").get_width()," ",mirror_art("husk").get_height())
			if e.type=="reflection":
				extent=enemy_size*1.10
				if not crown_reflection_reported and OS.is_debug_build() and OS.has_feature("android"):
					crown_reflection_reported=true
					print("SS_NATIVE_PAINTED_REFLECTION ",mirror_art("reflection").get_width()," ",mirror_art("reflection").get_height())
			if e.type=="boss":
				var tile:=battle.point(e)
				extent=enemy_size*(1.25 if tile.x<0.5 or tile.x>8.5 or tile.y<0.5 or tile.y>6.5 else 1.42)
				if not void_lord_reported and OS.is_debug_build() and OS.has_feature("android"):
					void_lord_reported=true
					print("SS_NATIVE_PAINTED_VOID_LORD ",PAINTED_VOID_LORD.get_width()," ",PAINTED_VOID_LORD.get_height())
			if e.type in ["titan","warden","hound","riftduelist","scout","armor","shield","healer","swift","opal","binder","scarab","husk"]:
				var gait_frame:=enemy_walk_frame(e)
				if e.type=="husk" and not mirror_husk_walk_reported.has(gait_frame) and OS.is_debug_build() and OS.has_feature("android"):
					mirror_husk_walk_reported[gait_frame]=true
					print("SS_NATIVE_MIRROR_HUSK_WALK_FRAME ",gait_frame," ",enemy_walk_texture(e).get_width())
				if e.type=="riftduelist" and OS.is_debug_build() and OS.has_feature("android") and not cinematic_reported.has("rift_gait_%d" % gait_frame):
					cinematic_reported["rift_gait_%d" % gait_frame]=true
					print("SS_NATIVE_RIFT_DUELIST_FRAME ",gait_frame," ",RIFT_DUELIST_WALK[0].get_width())
				if e.type=="swift" and OS.is_debug_build() and OS.has_feature("android") and not wisp_frames_reported.has(gait_frame):
					wisp_frames_reported[gait_frame]=true
					print("SS_NATIVE_WISP_FLOAT_FRAME ",gait_frame," ",WISP_FLOAT[0].get_width())
				if e.type=="healer" and OS.is_debug_build() and OS.has_feature("android") and not shaman_frames_reported.has(gait_frame):
					shaman_frames_reported[gait_frame]=true
					print("SS_NATIVE_SHAMAN_WALK_FRAME ",gait_frame," ",SHAMAN_WALK[0].get_width())
				if e.type=="shield" and OS.is_debug_build() and OS.has_feature("android") and not sentinel_frames_reported.has(gait_frame):
					sentinel_frames_reported[gait_frame]=true
					print("SS_NATIVE_SENTINEL_WALK_FRAME ",gait_frame)
				if e.type=="shield" and e.shield<=0.0 and OS.is_debug_build() and OS.has_feature("android") and not unwarded_frames_reported.has(gait_frame):
					unwarded_frames_reported[gait_frame]=true
					print("SS_NATIVE_SENTINEL_UNWARDED_FRAME ",gait_frame)
				if e.type=="armor" and OS.is_debug_build() and OS.has_feature("android") and not oni_frames_reported.has(gait_frame):
					oni_frames_reported[gait_frame]=true
					print("SS_NATIVE_ONI_WALK_FRAME ",gait_frame)
				if e.type=="scout" and OS.is_debug_build() and OS.has_feature("android") and not shadow_frames_reported.has(gait_frame):
					shadow_frames_reported[gait_frame]=true
					print("SS_NATIVE_SHADOW_WALK_FRAME ",gait_frame)
				if e.type=="scarab" and OS.is_debug_build() and OS.has_feature("android") and not scarab_frames_reported.has(gait_frame):
					scarab_frames_reported[gait_frame]=true
					print("SS_NATIVE_SCARAB_WALK_FRAME ",gait_frame," ",SCARAB_WALK[0].get_width())
				if e.type=="binder" and OS.is_debug_build() and OS.has_feature("android") and not binder_frames_reported.has(gait_frame):
					binder_frames_reported[gait_frame]=true
					print("SS_NATIVE_BINDER_FLOAT_FRAME ",gait_frame," ",BINDER_FLOAT[0].get_width())
				if e.type=="opal" and OS.is_debug_build() and OS.has_feature("android") and not opal_frames_reported.has(gait_frame):
					opal_frames_reported[gait_frame]=true
					print("SS_NATIVE_OPAL_FLOAT_FRAME ",gait_frame," ",OPAL_FLOAT[0].get_width())
				draw_set_transform(unit_pos,0,Vector2(enemy_walk_facing(e),1))
				draw_texture_rect(enemy_walk_texture(e),Rect2(-Vector2(extent,extent)/2,Vector2(extent,extent)),false,hit_tint)
				draw_set_transform(Vector2.ZERO)
			elif e.type=="splinter":
				if not mirror_splinter_reported and OS.is_debug_build() and OS.has_feature("android"):
					mirror_splinter_reported=true
					print("SS_NATIVE_PAINTED_MIRROR_SPLINTER ",mirror_art("splinter").get_width()," ",mirror_art("splinter").get_height())
				var shard_extent:=enemy_size*.94
				draw_set_transform(unit_pos,0,Vector2(enemy_walk_facing(e),1))
				draw_texture_rect(mirror_art("splinter"),Rect2(-Vector2.ONE*shard_extent/2,Vector2.ONE*shard_extent),false,hit_tint)
				draw_set_transform(Vector2.ZERO)
			elif e.type=="archivist":draw_archivist_action(e,unit_pos,extent,hit_tint)
			elif e.type=="nullscribe":draw_null_scribe_action(e,unit_pos,extent,hit_tint)
			elif e.type=="ink":draw_ink_shade_action(e,unit_pos,extent,hit_tint)
			elif e.type=="leech":draw_rune_leech_action(e,unit_pos,extent,hit_tint,leech_view)
			elif e.type=="monarch":draw_monarch_charge(e,unit_pos,extent,hit_tint)
			elif e.type=="rimedragon":draw_dragon_charge(e,unit_pos,extent,hit_tint)
			elif e.type=="tempest":
				var pose:=SiegeBattle.tempest_action_pose(e)
				draw_texture_rect(tempest_action_texture(e),Rect2(unit_pos-Vector2(extent,extent)/2,Vector2(extent,extent)),false,hit_tint)
				if pose>=0 and OS.is_debug_build() and OS.has_feature("android") and not tempest_poses_reported.has(pose):
					tempest_poses_reported[pose]=true;print("SS_NATIVE_TEMPEST_ACTION_POSE ",pose)
			elif e.type=="chronarch":
				draw_texture_rect(chronarch_action_texture(e),Rect2(unit_pos-Vector2(extent,extent)/2,Vector2(extent,extent)),false,hit_tint)
			elif e.type=="cog":
				draw_set_transform(unit_pos,0,Vector2(enemy_walk_facing(e),1))
				draw_texture_rect(enemy_walk_texture(e),Rect2(-Vector2.ONE*extent/2,Vector2.ONE*extent),false,hit_tint)
				draw_set_transform(Vector2.ZERO)
				if not cog_art_reported and OS.is_debug_build() and OS.has_feature("android"):
					cog_art_reported=true;print("SS_NATIVE_PAINTED_COG ",load_cog_art().get_width()," ",load_cog_art().get_height())
			elif e.type=="hourglass":
				draw_set_transform(unit_pos,0,Vector2(enemy_walk_facing(e),1))
				draw_texture_rect(hourglass_action_texture(e),Rect2(-Vector2.ONE*extent/2,Vector2.ONE*extent),false,hit_tint)
				draw_set_transform(Vector2.ZERO)
				if not hourglass_art_reported and OS.is_debug_build() and OS.has_feature("android"):
					hourglass_art_reported=true;print("SS_NATIVE_PAINTED_HOURGLASS ",load_hourglass_art().get_width()," ",load_hourglass_art().get_height())
			elif e.type=="sphinx":draw_sphinx_charge(e,unit_pos,extent,hit_tint)
			elif e.type=="empress":draw_mirror_manifest(e,unit_pos,extent,hit_tint)
			elif e.type=="sovereign":draw_jade_ritual(e,unit_pos,extent,hit_tint)
			else:draw_texture_rect(enemy_texture(e.type),Rect2(unit_pos-Vector2(extent,extent)/2,Vector2(extent,extent)),false,hit_tint)
			if e.type=="scout" and not shadow_reported and OS.is_debug_build() and OS.has_feature("android"):
				shadow_reported=true
				print("SS_NATIVE_PAINTED_SHADOW ",PAINTED_SHADOW.get_width()," ",PAINTED_SHADOW.get_height())
			if e.type=="archivist" and not archivist_reported and OS.is_debug_build() and OS.has_feature("android"):
				archivist_reported=true
				print("SS_NATIVE_PAINTED_ARCHIVIST ",PAINTED_ARCHIVIST.get_width()," ",PAINTED_ARCHIVIST.get_height())
			if e.type=="monarch" and not monarch_reported and OS.is_debug_build() and OS.has_feature("android"):
				monarch_reported=true
				print("SS_NATIVE_PAINTED_MONARCH ",PAINTED_MONARCH.get_width()," ",PAINTED_MONARCH.get_height())
			if e.type=="rimedragon" and not rime_dragon_reported and OS.is_debug_build() and OS.has_feature("android"):
				rime_dragon_reported=true
				print("SS_NATIVE_PAINTED_RIME_DRAGON ",PAINTED_RIME_DRAGON.get_width()," ",PAINTED_RIME_DRAGON.get_height())
		else:sprite(atlas_enemy,row,int(battle.elapsed*7)%6,pos,enemy_size,hit_tint)
		if battle.phase_veiled(e):draw_arc(pos,enemy_size*0.68,-PI/2,-PI/2+TAU*e.phase_veil/1.4,28,Color("#c6adff"),4,true)
		if e.type=="matriarch" and not astral_reported and OS.is_debug_build() and OS.has_feature("android"):
			astral_reported=true
			print("SS_NATIVE_ASTRAL_VISIBLE")
			print("SS_NATIVE_PAINTED_MATRIARCH ",PAINTED_MATRIARCH.get_width()," ",PAINTED_MATRIARCH.get_height())
		if support.lattice.has(e.id):
			draw_arc(pos,enemy_size*0.68,0,TAU,26,Color("#98e4c7"),4,true)
		if battle.dragon_frosted(e):draw_arc(pos,enemy_size*0.79,0,TAU,32,Color("#88c8ff"),3,true)
		if battle.rime_guarded(e):
			for i in range(6):
				var a:=TAU*float(i)/6.0
				draw_arc(pos,enemy_size*0.74,a,a+0.53,5,Color("#b7f0ff"),4,true)
		if battle.rift_veiled(e):
			for i in range(4):
				var angle:=TAU*float(i)/4.0
				draw_arc(pos,enemy_size*.74,angle,angle+.85,8,Color("#69e6d9"),3.5,true)
		if battle.cog_guarded(e):
			for i in range(6):
				var angle:=TAU*float(i)/6.0
				draw_arc(pos,enemy_size*0.66,angle,angle+0.57,5,Color("#f2c58c"),4,true)
		if e.type=="ink":SiegeInkFX.draw(self,pos,enemy_size,e,visual_quality!="balanced")
		if battle.opal_warded(e):
			draw_arc(pos,enemy_size*0.69,0,TAU,32,Color("#b7d7f7"),4,true)
			draw_circle(pos,enemy_size*0.60,Color(0.56,0.84,1.0,0.10))
			draw_arc(pos,enemy_size*0.78,-PI*0.15,PI*0.65,24,Color(0.85,0.96,1.0,0.75),2,true)
		if battle.moth_veiled(e):
			draw_arc(pos,enemy_size*0.68,-PI*0.85,PI*0.15,20,Color("#d7c3ff"),4,true)
			draw_arc(pos,enemy_size*0.68,PI*0.22,PI*1.08,20,Color("#f5e2ff"),4,true)
		if e.type=="nullscribe":SiegeNullScribeFX.draw(self,pos,enemy_size,e,visual_quality!="balanced")
		if SiegeSealFX.is_silenced(e):SiegeSealFX.draw_silence(self,pos,enemy_size,e)
		if e.etcher_time>0 or e.quill_time>0 or e.harp_time>0:
			SiegeMarkFX.draw_badges(self,pos,enemy_size,e)
			if OS.is_debug_build() and OS.has_feature("android"):
				for mark in SiegeMarkFX.active_marks(e):
					if not mark_badges_reported.has(mark.kind):
						mark_badges_reported[mark.kind]=true
						print("SS_NATIVE_MARK_BADGE ",mark.kind," ",e.id)
		if e.courier_haste>0:draw_arc(pos,enemy_size*0.57,0,TAU,25,Color("#8cf1e7"),3,true)
		if battle.hound_surging(e):draw_arc(pos,enemy_size*0.59,0,PI,18,Color("#ff9d6b"),4,true)
		if e.type=="hourglass":
			var status:=battle.hourglass_visual_state(e)
			var heading:=SiegeTempestFX.route_direction(battle.enemy_route(e),float(e.progress),Vector2(dx,dy))
			SiegeHourglassFX.draw(self,pos,enemy_size,heading,str(status.get("phase","idle")),float(status.get("remaining",0.0)))
		if support.mirror.has(e.id):draw_arc(pos,enemy_size*0.67,0,TAU,30,Color("#aaf5ff"),5,true)
		if e.dragon_charge>0:
			draw_arc(pos,enemy_size*0.78,-PI/2,-PI/2+TAU*e.dragon_charge/3.0,36,Color("#b9deff"),5,true)
			var breath_ring:=PackedVector2Array()
			for i in range(49):
				var a:=TAU*float(i)/48.0
				breath_ring.append(pos+2.2*Vector2(cos(a)*dx,sin(a)*dy))
			draw_polyline(breath_ring,Color(0.60,0.83,1.0,0.68),3,true)
		if e.crystal_charge>0:draw_monarch_ward(pos,e,enemy_size)
		if e.type=="archivist":
			SiegeArchivistFX.draw_ritual(self,pos,enemy_size,e,visual_quality!="balanced")
			if OS.is_debug_build() and OS.has_feature("android"):
				var state:=SiegeArchivistFX.visual(e)
				var key:="%s %d"%[state.phase,int(state.get("hits",0))]
				if archivist_ritual_phase_reported.get(int(e.id),"")!=key:
					archivist_ritual_phase_reported[int(e.id)]=key
					if state.phase!="idle":print("SS_NATIVE_ARCHIVIST_RITUAL_DRAW ",key)
		if e.oracle_charge>0:draw_oracle_seal(pos,e,enemy_size)
		elif e.oracle_surge>0:draw_arc(pos,enemy_size*0.83,0,TAU,32,Color("#ffce85"),4,true)
		if e.sphinx_charge>0:draw_opal_riddle(pos,e,enemy_size)
		if e.type=="chronarch":SiegeChronarchFX.draw(self,pos,Vector2(dx,dy),enemy_size,e.chrono_charge,e.chrono_sources.size(),float(e.get("chrono_break_fx",0.0)),float(e.get("chrono_lock_fx",0.0)))
		if e.astral_charge>0:
			draw_arc(pos,enemy_size*0.72,-PI/2,-PI/2+TAU*e.astral_charge/2.6,36,Color("#f1d8ff"),5,true)
			var astral_ring:=PackedVector2Array()
			for i in range(49):
				var a:=TAU*float(i)/48.0
				astral_ring.append(pos+2.4*Vector2(cos(a)*dx,sin(a)*dy))
			draw_polyline(astral_ring,Color(0.85,0.72,1.0,0.76),3,true)
		if e.mist_charge>0:
			draw_arc(pos,enemy_size*0.70,-PI/2,-PI/2+TAU*e.mist_charge/2.0,34,Color("#b9e1ed"),5,true)
			var mist_ring:=PackedVector2Array()
			for i in range(49):
				var a:=TAU*float(i)/48.0
				mist_ring.append(pos+2.25*Vector2(cos(a)*dx,sin(a)*dy))
			draw_polyline(mist_ring,Color(0.73,0.88,0.93,0.58),2,true)
		if e.jade_charge>0:draw_arc(pos,enemy_size*0.66,-PI/2,-PI/2+TAU*e.jade_charge/2.6,36,Color("#d7ed9d"),5,true)
		if e.type=="tempest":
			var heading:=SiegeTempestFX.route_direction(battle.enemy_route(e),float(e.progress),Vector2(dx,dy))
			SiegeTempestFX.draw(self,pos,enemy_size,heading,float(e.tempest_charge),float(e.tempest_dash),float(e.get("tempest_ground_fx",0.0)))
		if e.tempest_dash>0:draw_arc(pos,enemy_size*0.66,0,TAU,24,Color("#92f6d1"),5,true)
		if e.eclipse_charge>0:draw_arc(pos,enemy_size*0.66,-PI/2,-PI/2+TAU*e.eclipse_charge/3.0,36,Color("#e9befd"),5,true)
		if e.shield>0:
			draw_arc(pos,r*0.53,0,TAU,24,Color("#8bbaf0"),2,true)
		if e.repair_block>0:draw_arc(pos,r*0.60,0,TAU,24,Color("#e7a3d9"),3,true)
		if e.type=="scarab":draw_scarab_recharge(e,pos,r)
		if e.freeze>0:draw_arc(pos,r*0.48,0,TAU,24,Color("#a4e9ff"),3,true)
		if e.storm_mark>0:draw_arc(pos,r*0.56,0,TAU,24,Color("#ffdd72"),3,true)
		if e.burn>0:draw_arc(pos,r*0.62,0,PI,16,Color("#fb895f"),3,true)
		if mirror_husk_counter_active(e):draw_mirror_husk_counter(pos,r)
		health_entries.append_array(enemy_health_entries(pos,r,e))
	draw_enemy_health_batch(health_entries)
	stage_started=record_draw_stage("enemies",stage_started)
	var wakes_drawn:=0
	for arrow in battle.arrows:
		# Arrowhead, shaft and fletching move together along the actual shot.
		if visual_quality=="cinematic" and wakes_drawn<12:
			draw_projectile_wake(arrow,r);wakes_drawn+=1
		var tip:=center(arrow.position)
		var direction:=projectile_flight_direction(arrow)
		if arrow.source.type=="flame":
			draw_flame_bolt(tip,direction,r*0.98)
			continue
		if arrow.source.type=="frost":
			draw_frost_bolt(tip,direction,r*0.92)
			continue
		draw_painted_arrow(tip,direction,r*0.85,arrow_projectile_texture(arrow.source))
	for shard in battle.ice_shards:
		if visual_quality=="cinematic" and wakes_drawn<12:
			draw_projectile_wake(shard,r*1.15,"yuki");wakes_drawn+=1
		var tip:=center(shard.position)
		var direction:=projectile_flight_direction(shard)
		draw_frost_bolt(tip,direction,r*1.1)
	for echo in battle.bell_echoes:
		var origin:=center(echo.target)
		var outline:=PackedVector2Array()
		for i in range(49):
			var a:=TAU*float(i)/48.0
			outline.append(origin+echo.radius*Vector2(cos(a)*dx,sin(a)*dy))
		draw_colored_polygon(outline,Color(0.86,0.73,1.0,0.12))
		draw_polyline(outline,Color("#dcbaff"),3,true)
		var countdown:=clampf(float(echo.time)/float(echo.duration),0.0,1.0)
		draw_arc(origin,r*0.28,-PI/2,-PI/2+TAU*countdown,24,Color("#ffe3f9"),4,true)
	var cinematic_used:=0
	for fx in battle.attack_fx:
		var alpha:=clampf(float(fx.time)/float(fx.duration),0.0,1.0)
		var ink:Color=fx.color
		ink.a=alpha
		var halo:=ink
		halo.a=alpha*0.22
		var a:=center(fx.origin)
		var z:=center(fx.target)
		var premium:=fx.has("hero_spell") or cinematic_used<effect_budget()-1
		if fx.kind=="shrine_hit":
			draw_shrine_impact(z,fx,r,alpha)
		elif fx.kind=="mirror_ward_break":
			draw_mirror_ward_break(z,r,alpha)
		elif fx.kind=="mirror_split":
			draw_mirror_split(z,r,alpha)
		elif fx.kind=="mirror_split_prevented":
			draw_mirror_split_prevented(z,r,alpha)
		elif fx.kind=="jade_ritual_heal":
			draw_jade_ritual_heal(z,r,alpha)
		elif fx.kind=="jade_ritual_break":
			draw_jade_ritual_break(z,r,alpha)
		elif fx.kind=="dragon_breath":
			draw_dragon_breath(z,fx,alpha,minf(dx,dy))
		elif fx.kind in ["sphinx_ward_raise","sphinx_riddle_break"]:
			draw_sphinx_resolution(z,fx,r,alpha)
		elif premium and fx.has("hero_spell"):
			cinematic_used+=1
			draw_hero_spell(z,fx,alpha,dx,dy,r)
		elif premium and fx.kind=="heal":
			cinematic_used+=1
			draw_healing_sigil(z,fx,alpha,dx,dy)
		elif premium and fx.kind=="sword_impact":
			cinematic_used+=1
			draw_sword_ribbon(a,z,r,alpha,Color("#ff9354"))
			if not cinematic_reported.has("sword") and OS.is_debug_build() and OS.has_feature("android"):
				cinematic_reported["sword"]=true
				print("SS_NATIVE_CINEMATIC_IMPACT sword")
		elif premium and fx.kind in ["arrow_impact","ember_impact","frost_impact","ice_impact"]:
			cinematic_used+=1
			draw_impact_sparks(z,r*0.72,alpha,ink,roundi(z.x+z.y),8)
			if fx.kind=="arrow_impact" and fx.color==Color("#b6dfff"):
				var sweep:=r*(0.26+(1.0-alpha)*0.48)
				draw_arc(z,sweep,-PI*0.85,PI*0.68,24,Color("#d9f5ff",alpha),3,true)
				if not cinematic_reported.has("moon_arrow") and OS.is_debug_build() and OS.has_feature("android"):
					cinematic_reported["moon_arrow"]=true
					print("SS_NATIVE_MOON_ARROW_IMPACT")
			if not cinematic_reported.has(fx.kind) and OS.is_debug_build() and OS.has_feature("android"):
				cinematic_reported[fx.kind]=true
				print("SS_NATIVE_CINEMATIC_IMPACT ",fx.kind)
		elif fx.kind=="shield_break":
			var progress:=1.0-alpha
			var inner:=r*(0.42+progress*0.62)
			for i in range(6):
				var angle:=TAU*float(i)/6.0
				var direction:=Vector2.from_angle(angle)
				var side:=direction.orthogonal()
				var at:=z+direction*inner
				draw_colored_polygon(PackedVector2Array([at+direction*r*.13,at+side*r*.10,at-direction*r*.08,at-side*r*.10]),Color(0.64,1.0,0.90,alpha))
				draw_line(at-direction*r*.12,at,Color(0.30,0.85,1.0,alpha*.6),2,true)
			draw_arc(z,inner,0,TAU,36,Color(0.64,1.0,0.9,alpha*.45),3,true)
		elif fx.kind=="aiko_impact":
			var direction:Vector2=(z-a).normalized()
			var start:=a+direction*r*0.40
			draw_line(start,z,Color(0.99,0.73,0.34,alpha*0.25),r*0.27,true)
			draw_line(start,z,Color(1.0,0.90,0.65,alpha),3.0,true)
			draw_arc(z,r*(0.2+0.46*(1-alpha)),0,TAU,32,Color(1.0,0.84,0.51,alpha),2.4,true)
			for i in range(4):
				var v:=Vector2.from_angle(PI*.5*i+alpha)*r*(0.18+0.38*(1-alpha))
				draw_circle(z+v,2.5,Color(1.0,0.95,0.72,alpha))
		elif fx.kind=="mira_impact":
			var travel:Vector2=(z-a).normalized()
			var side:=travel.orthogonal()
			for i in [-1,0,1]:
				var start:Vector2=a+travel*r*0.38+side*r*0.10*float(i)
				var end:Vector2=z+side*r*0.10*float(i)
				draw_line(start,end,Color(0.22,0.72,1.0,alpha*0.30),r*0.12,true)
				draw_line(start,end,Color(0.76,0.96,1.0,alpha),2.3,true)
			draw_arc(z,r*(0.18+0.45*(1-alpha)),0,TAU,30,Color(0.56,0.94,1.0,alpha),2.4,true)
		elif fx.kind=="hana_impact":
			var direction:Vector2=(z-a).normalized()
			var start:Vector2=a+direction*r*0.38
			draw_line(start,z,Color(0.48,0.93,0.45,alpha*0.27),r*0.18,true)
			draw_line(start,z,Color(0.92,1.0,0.69,alpha),2.2,true)
			for i in range(5):
				var unit:=Vector2.from_angle(TAU*float(i)/5.0)
				var petal:Vector2=z+unit*r*(0.18+0.35*(1-alpha))
				draw_circle(petal,r*0.075,Color(0.73,1.0,0.65,alpha))
			draw_arc(z,r*(0.20+0.38*(1-alpha)),0,TAU,30,Color(0.71,1.0,0.62,alpha),2,true)
		elif fx.kind=="sora_impact":
			var dir:Vector2=(z-a).normalized()
			var angle:=dir.angle()
			var arc_radius:=maxf(r*0.50,a.distance_to(z)*0.80)
			for offset in [-0.13,0.13]:
				draw_arc(a,arc_radius+r*offset,angle-0.86,angle+0.86,26,Color(0.30,0.94,0.70,alpha*0.36),r*0.18,true)
				draw_arc(a,arc_radius+r*offset,angle-0.86,angle+0.86,26,Color(0.83,1.0,0.91,alpha),2.8,true)
			draw_circle(z,4+6*(1-alpha),ink)
		elif fx.kind=="ren_impact":
			var dir:Vector2=(z-a).normalized()
			var angle:=dir.angle()
			var arc_radius:=maxf(r*0.55,a.distance_to(z)*0.80)
			draw_arc(a,arc_radius,angle-0.95,angle+0.95,26,Color(0.60,0.29,1.0,alpha*0.45),11,true)
			draw_arc(a,arc_radius,angle-0.95,angle+0.95,26,Color(0.91,0.80,1.0,alpha),3.5,true)
			draw_circle(z,5+7*(1-alpha),ink)
		elif fx.kind=="sword_impact":
			var dir:Vector2=(z-a).normalized()
			var angle:=dir.angle()
			var arc_radius:=maxf(r*0.55,a.distance_to(z)*0.72)
			draw_arc(a,arc_radius,angle-0.85,angle+0.85,24,Color(1.0,0.63,0.25,alpha*0.45),12,true)
			draw_arc(a,arc_radius,angle-0.85,angle+0.85,24,Color(1.0,0.92,0.69,alpha),4,true)
			draw_circle(z,5+7*(1-alpha),ink)
		elif fx.kind in ["thunder_cast","thunder_jump"]:
			var vector:Vector2=z-a
			var side:Vector2=vector.normalized().orthogonal()
			var strength:=r*(0.11+0.08*alpha)
			var bolt:=PackedVector2Array([a,a+vector*0.23+side*strength,a+vector*0.42-side*strength,a+vector*0.66+side*strength*0.72,a+vector*0.82-side*strength*0.50,z])
			draw_polyline(bolt,Color(1.0,0.65,0.17,alpha*0.35),r*0.22,true)
			draw_polyline(bolt,Color(1.0,0.87,0.34,alpha),4.0,true)
			draw_polyline(bolt,Color(1.0,0.99,0.82,alpha),1.7,true)
			draw_circle(z,r*0.06+2.0*alpha,Color(1.0,0.95,0.54,alpha))
		elif fx.kind=="tide_pulse":
			draw_painted_tide_pulse(a,z,fx,alpha,dx,dy,r)
		elif fx.kind=="seal_cast":
			SiegeSealFX.draw_cast(self,a,z,r,alpha,float(fx.radius)>0.0,visual_quality!="balanced")
		elif fx.kind=="quill_cast":
			SiegeQuillFX.draw(self,a,z,r,alpha,float(fx.radius)>0.0,visual_quality!="balanced")
		elif fx.kind=="etcher_mark":
			draw_painted_etcher_mark(a,z,fx,alpha,r)
		elif fx.kind=="prism_beam":
			var direction:Vector2=(z-a).normalized()
			var start:=a+direction*r*0.40
			draw_line(start,z,Color(0.25,0.88,0.78,alpha*0.33),r*0.32,true)
			draw_line(start,z,Color("#8af6dc",alpha),maxf(4,r*0.11),true)
			draw_line(start,z,Color(1,1,1,alpha),2.5,true)
			draw_circle(z,r*(0.12+0.22*(1-alpha)),Color("#d5ffed",alpha*0.7))
		elif fx.kind=="glacier_strike":
			draw_glacier_slash(a,z,fx,r,alpha)
		elif fx.kind in ["shot","hero"]:
			draw_line(a,z,halo,13,true)
			draw_line(a,z,ink,4,true)
			draw_circle(z,5+6*(1-alpha),ink)
		else:
			var ring:=float(fx.radius)*minf(dx,dy)*(0.35+0.65*(1-alpha))
			draw_circle(z,ring,halo)
			draw_arc(z,ring,0,TAU,36,ink,4,true)
	draw_impact_dot_batch()
	# A defeated unit leaves a short shrinking, dissolving silhouette and
	# color-matched motes at its real last position. This is never a live foe.
	if culled_units>0 and not culled_art_reported and OS.is_debug_build() and OS.has_feature("android"):
		culled_art_reported=true
		print("SS_NATIVE_CAMERA_CULLED_ART ",culled_units)
	for ghost in battle.defeat_fx:
		if not defeat_reported and OS.is_debug_build() and OS.has_feature("android"):
			defeat_reported=true
			print("SS_NATIVE_DEFEAT_DRAW ",ghost.type)
		var alpha:=defeat_opacity(ghost)
		var base:=center(ghost.position)
		var rise:=1.0-alpha
		if ghost.boss:boss_defeat_burst(base,r,ghost,alpha)
		var extent:=r*(1.4 if ghost.boss else 1.03)*(0.55+0.45*alpha)
		var pos:=base+Vector2(0,-r*rise*0.45)
		var ink:=Color(str(battle.data.enemies[ghost.type].color))
		var fade:=Color.WHITE.lerp(ink,0.40)
		fade.a=alpha*0.78
		if ghost.type in ["titan","warden","hound","riftduelist","scout","armor","shield","healer","swift","opal","binder","scarab"]:
			draw_set_transform(pos,0,Vector2(enemy_walk_facing(ghost),1))
			draw_texture_rect(enemy_walk_texture(ghost),Rect2(-Vector2(extent,extent)/2,Vector2(extent,extent)),false,fade)
			draw_set_transform(Vector2.ZERO)
		elif ghost.type=="ink":
			draw_texture_rect(ink_shade_action_texture(ghost),Rect2(pos-Vector2.ONE*extent/2,Vector2.ONE*extent),false,fade)
		elif ghost.type in ["matriarch","archivist","monarch","rimedragon","boss","empress","reflection","husk","sphinx","prismoracle","chronarch","nullscribe","leech"]:
			draw_texture_rect(enemy_texture(ghost.type),Rect2(pos-Vector2(extent,extent)/2,Vector2(extent,extent)),false,fade)
		else:sprite(atlas_enemy,battle.data.enemyRows.find(ghost.type),0,pos,extent,fade)
		ink.a=alpha*0.85
		for i in range(6):
			var angle:=TAU*float(i)/6.0+float(int(ghost.id)%5)*0.31
			var mote:=base+Vector2(cos(angle),sin(angle))*r*(0.16+rise*0.50)+Vector2(0,-r*rise*0.33)
			draw_circle(mote,maxf(1.0,r*0.052*alpha),ink)
	# Actual post-armor health loss and shield absorption, with a small,
	# bounded, rising readout instead of decorative fake numbers.
	var popup_font:=get_theme_default_font()
	for popup in battle.damage_popups:
		if not damage_reported and OS.is_debug_build() and OS.has_feature("android"):
			damage_reported=true
			print("SS_NATIVE_DAMAGE_DRAW ",popup.hp," ",popup.shield)
		var alpha:=clampf(float(popup.time)/battle.DAMAGE_POPUP_TIME,0.0,1.0)
		var presentation:=damage_popup_presentation(popup,popup_font)
		var label:String=presentation.label
		var font_size:=18
		var width:float=presentation.width
		var position:Vector2=center(popup.position)+Vector2(-width/2.0,-r*0.57-(1.0-alpha)*r*0.55)
		position.x=clampf(position.x,4.0,maxf(4.0,size.x-width-4.0))
		position.y=maxf(float(font_size),position.y)
		var tint:Color=presentation.color
		tint.a=minf(1.0,alpha*2.3)
		draw_string_outline(popup_font,position,label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,3,Color(0.07,0.05,0.10,tint.a))
		draw_string(popup_font,position,label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,tint)
	if selected_cell.x>=0:
		draw_rect(Rect2(Vector2(selected_cell.x*dx,selected_cell.y*dy),Vector2(dx,dy)).grow(-2),Color("#ed849c") if battle.path_cells.has(selected_cell) or battle.blocked_cells.has(selected_cell) else Color("#ffdda4"),false,3)
	record_draw_stage("effects",stage_started)
	if draw_started>0:record_cpu_sample("draw",float(Time.get_ticks_usec()-draw_started)*0.001)

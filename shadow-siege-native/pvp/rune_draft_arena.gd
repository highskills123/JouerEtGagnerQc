class_name SiegeRuneDraftArena
extends SiegeSharedArena
var battle:SiegeRuneDraftBattle
var fusion_anchor:=Vector2i(-1,-1)
const FUSION_FLASH_TIME:float=.86
var fusion_event:Dictionary={}
var fusion_age:float=0.0
var fusion_rendered:bool=false
var fusion_reported:int=-1
var fusion_drawn:Dictionary={}
var fusion_preview_reported:String=""

func setup_battle(b:SiegeRuneDraftBattle)->void:
	battle=b;fusion_event={};fusion_age=0;fusion_rendered=false;fusion_reported=-1;fusion_drawn.clear();fusion_preview_reported="";extent=b.board_extent();shrine=Vector2i(b.path[-1]);focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;selected=Vector2i(-1,-1)
	geometry={"team_size":1,"extent":[extent.x,extent.y],"shrine":[shrine.x,shrine.y],"routes":[[]]}
	road.clear()
	for p in b.path:road[Vector2i(p)]=true;geometry.routes[0].append([int(p.x),int(p.y)])
	if terrain==null:
		terrain=SiegeRuneDraftTerrain.new();terrain.show_behind_parent=true;add_child(terrain)
	(terrain as SiegeRuneDraftTerrain).setup_draft(b)
	if actors==null:
		actors=SiegeRuneDraftActors.new();actors.show_behind_parent=true;add_child(actors)
	actors.setup(geometry);refresh_battle();update_camera()
func refresh_battle()->void:
	if battle==null:return
	if battle is SiegeRuneFusionBattle:
		var last:Dictionary=(battle as SiegeRuneFusionBattle).last_fusion
		if not last.is_empty() and int(last.serial)!=fusion_reported:
			fusion_event=last.duplicate(true);fusion_age=0;fusion_rendered=false;fusion_reported=int(last.serial);fusion_drawn.clear()
	state=SiegeLocalCombatProjection.snapshot(battle);actors.set_frame(state);queue_redraw();snapshot_changed.emit()
# Actual camera geometry for the mobile portrait variant. Never infer
# board fill from the source illustration or the device's declared size.
func spire_view_evidence()->Dictionary:
	if not battle is SiegeRuneFusionBattle or not battle.astral_spire or zoom_index!=0 or extent!=Vector2i(10,16) or not is_instance_valid(terrain):return {}
	if terrain.art==null or terrain.art.resource_path!=SiegeRuneDraftTerrain.SPIRE_ART or tile<=0:return {}
	if not Rect2(Vector2.ZERO,size).grow(.1).encloses(board_rect) or board_rect.size.y<size.y*.90:return {}
	return {"board_w":roundi(board_rect.size.x),"board_h":roundi(board_rect.size.y),"view_w":roundi(size.x),"view_h":roundi(size.y),"route":battle.path.size()}
func build_hint(cell:Vector2i)->bool:
	return battle!=null and battle.phase=="build" and Rect2i(Vector2i.ZERO,extent).has_point(cell) and not road.has(cell) and not battle.blocked_cells.has(cell) and battle.tower_at(cell).is_empty()
func current_fusion_fx()->Dictionary:
	if fusion_event.is_empty() or fusion_age>=FUSION_FLASH_TIME:return {}
	return {"anchor":fusion_event.anchor,"donor":fusion_event.donor,"tier":int(fusion_event.tier),"serial":int(fusion_event.serial),"age":clampf(fusion_age/FUSION_FLASH_TIME,0,1)}
func advance_fusion_fx(dt:float)->void:
	if fusion_event.is_empty() or not fusion_rendered:return
	fusion_age+=minf(maxf(dt,0),.18);fusion_rendered=false
	if fusion_age>=FUSION_FLASH_TIME:fusion_event.clear()
	queue_redraw()
func _process(dt:float)->void:advance_fusion_fx(dt)
func draw_fusion_fx()->void:
	var fx:=current_fusion_fx()
	if fx.is_empty() or tile<=0:return
	var source:=point(Vector2(fx.donor));var target:=point(Vector2(fx.anchor))
	if not visible_cell(fx.anchor) and not visible_cell(fx.donor):return
	var age:=float(fx.age);var opacity:=1.0-age
	var contact:=source.lerp(target,minf(1.0,age*2.5))
	var ink:=Color(1,.72,.24,opacity);var pale:=Color(1,.94,.72,opacity)
	if age<.62:
		draw_line(source,contact,Color(1,.57,.18,opacity*.28),maxf(5.0,tile*.26),true)
		draw_line(source,contact,ink,maxf(2.0,tile*.07),true)
		draw_circle(contact,maxf(4.0,tile*.12),pale)
	else:contact=target
	var radius:=tile*(.16+age*.74)
	draw_arc(target,radius,0,TAU,36,Color(ink,opacity*.85),maxf(2.0,tile*.05),true)
	for i in range(9):
		var direction:=Vector2.from_angle(float(i)*TAU/9.0+age*1.5)
		var p:=target+direction*radius
		draw_line(p,p+direction*tile*.12*opacity,pale,maxf(1.0,tile*.04),true)
	# The true resulting tier seal is drawn after contact, not a bonus stat.
	if age>=.40:
		var badge:=SiegeGuardianTierFX.badge_icon(fx.tier)
		if badge:
			var width:=clampf(tile*.66,24.0,54.0);var rect:=Rect2(target+Vector2(-width*.5,-tile*.72-age*tile*.22),Vector2(width,width*.5))
			draw_texture_rect(badge,rect,false,Color(1,1,1,maxf(.15,opacity)))
	fusion_rendered=true
	var phase:=0 if age<.40 else (1 if age<.62 else 2)
	if OS.is_debug_build() and OS.has_feature("android") and not fusion_drawn.has(phase):
		fusion_drawn[phase]=true
		print("SS_NATIVE_FUSION_FLASH_DRAW ",int(fx.serial)," ",phase," ",int(fx.tier))
func fusion_aim_preview()->Dictionary:
	if not battle is SiegeRuneFusionBattle or fusion_anchor.x<0:return {}
	var b:=battle as SiegeRuneFusionBattle
	var donors:=b.fusion_neighbors(fusion_anchor)
	if donors.is_empty():return {}
	# The resulting anchor range is identical for every legal donor;
	# show pair-specific coverage change only when there is one donor.
	var result:=b.fusion_preview(fusion_anchor,donors[0])
	result["donor_count"]=donors.size()
	if donors.size()!=1:
		result.erase("lost");result.erase("gained");result.erase("before_cells");result.erase("after_cells")
	return result
func _draw()->void:
	super()
	draw_fusion_fx()
	if fusion_anchor.x<0:fusion_preview_reported=""
	if battle==null or selected.x<0 or tile<=0:return
	var t:=battle.tower_at(selected)
	if not t.is_empty():draw_arc(point(Vector2(selected)),battle.guardian_range(t)*tile,0,TAU,48,Color(.82,.78,1.0,.44),maxf(1.3,tile*.045),true)
	if battle is SiegeRuneFusionBattle and fusion_anchor.x>=0:
		var preview:=fusion_aim_preview()
		if not preview.is_empty() and visible_cell(fusion_anchor):
			var anchor_at:=point(Vector2(fusion_anchor))
			draw_arc(anchor_at,float(preview.range_after)*tile,0,TAU,56,Color(.36,1.0,.84,.8),maxf(1.6,tile*.065),true)
			for entry in preview.get("gained",[]):
				if visible_cell(entry):draw_circle(point(Vector2(entry)),maxf(3.0,tile*.11),Color("#76f4d2"))
			for entry in preview.get("lost",[]):
				if visible_cell(entry):draw_arc(point(Vector2(entry)),maxf(4.0,tile*.15),0,TAU,16,Color("#f39a76"),maxf(1.5,tile*.045),true)
			if OS.is_debug_build() and OS.has_feature("android"):
				var evidence:="%d %d %d %d %d %d %d"%[fusion_anchor.x,fusion_anchor.y,int((battle as SiegeRuneFusionBattle).fused_count),int(preview.tier),int(preview.donor_count),int(preview.get("before_cells",-1)),int(preview.get("after_cells",-1))]
				if evidence!=fusion_preview_reported:
					fusion_preview_reported=evidence
					print("SS_NATIVE_FUSION_PREVIEW_DRAW ",evidence)
		for donor in (battle as SiegeRuneFusionBattle).fusion_neighbors(fusion_anchor):
			if not visible_cell(donor):continue
			var at:=point(Vector2(donor))
			draw_arc(at,tile*.45,0,TAU,28,Color("#ffd88e"),maxf(2.0,tile*.075),true)
			draw_line(point(Vector2(fusion_anchor)),at,Color("#ffd88e"),2.1,true)

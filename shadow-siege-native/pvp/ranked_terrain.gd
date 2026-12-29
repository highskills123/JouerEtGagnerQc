class_name SiegeRankedTerrain
extends Control
## Static draw commands remain cached by CanvasItem until a size/layout
## change; frequent real network snapshots redraw only moving actors.
const BG=preload("res://assets/ranked-crossroads-painted.webp")
const ROAD=preload("res://assets/sakura-road-stone-hd.webp")
const PORTAL=preload("res://assets/sakura-portal-landmark-hd.webp")
const SHRINE=preload("res://assets/sakura-shrine-landmark-hd.webp")
const MOONBRIDGE_BG_PATH="res://assets/ranked-moonbridge-painted.webp"
const THUNDERFORGE_BG_PATH="res://assets/ranked-thunderforge-painted.webp"
var background:Texture2D=BG
var road_art:Texture2D=ROAD
var portal_art:Texture2D=PORTAL
var shrine_art:Texture2D=SHRINE
var routes:Array[Array]=[]
var blocked:Dictionary={}
var road_coverage:Dictionary={}
var draw_count:int=0
var arena_ruleset_id:String=SiegeRankedDuel.RULESET
var art_reported:bool=false
func setup(new_routes:Array[Array],new_blocked:Dictionary,arena_ruleset:String=SiegeRankedDuel.RULESET)->void:
	assert(arena_ruleset in [SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET])
	arena_ruleset_id=arena_ruleset
	if arena_ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET:
		background=load(THUNDERFORGE_BG_PATH)
		road_art=load("res://assets/ember-road-stone-hd.webp")
		portal_art=load("res://assets/ember-portal-landmark-hd.webp")
		shrine_art=load("res://assets/ember-shrine-landmark-hd.webp")
	elif arena_ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET:
		background=load(MOONBRIDGE_BG_PATH)
		road_art=load("res://assets/frost-road-stone-hd.webp")
		portal_art=load("res://assets/frost-portal-landmark-hd.webp")
		shrine_art=load("res://assets/frost-shrine-landmark-hd.webp")
	routes=new_routes.duplicate(true);blocked=new_blocked.duplicate()
	road_coverage.clear()
	for lane in range(routes.size()):
		for raw in routes[lane]:
			var cell:=Vector2i(raw)
			road_coverage[cell]=int(road_coverage.get(cell,0))|(1<<lane)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	show_behind_parent=true
	resized.connect(queue_redraw)
	queue_redraw()
func tile_size()->Vector2:return size/Vector2(10,8)
func point(v:Vector2)->Vector2:return (v+Vector2(.5,.5))*tile_size()
func draw_landmark(art:Texture2D,cell:Vector2,extent:float)->void:
	draw_texture_rect(art,Rect2(point(cell)-Vector2.ONE*extent*.5,Vector2.ONE*extent),false)
func _draw()->void:
	draw_count+=1
	if routes.is_empty() or size.x<5.0 or size.y<5.0:return
	draw_texture_rect(background,Rect2(Vector2.ZERO,size),false)
	if not art_reported and OS.is_debug_build() and OS.has_feature("android"):
		art_reported=true
		print("SS_NATIVE_PVP_ARENA_DRAW ",arena_ruleset_id," ",background.get_width()," ",background.get_height()," ",road_coverage.size())
	var tile:=tile_size()
	var unit:=minf(tile.x,tile.y)
	# Paint ALL connected road foundations first. A later lane must never
	# cover shared stone textures with an opaque solid strip.
	for lane in range(routes.size()):
		var r:Array=routes[lane]
		var border:=Color(.44,.30,.33,.93) if lane==0 else Color(.28,.44,.53,.90)
		for i in range(r.size()-1):
			draw_line(point(r[i]),point(r[i+1]),Color(.07,.05,.10,.88),unit*.98,true)
			draw_line(point(r[i]),point(r[i+1]),border,unit*.90,true)
	# Unique stone tiles are drawn once AFTER both road lanes. Shared stone
	# is distinctly warm, so two approaches visibly converge without gaps.
	for cell in road_coverage:
		var mask:=int(road_coverage[cell])
		var tint:=Color(.92,.81,.78,1.0) if mask==1 else Color(.73,.88,1.0,1.0) if mask==2 else Color(1.0,.92,.75,1.0)
		var trim:=Color(.58,.39,.39,.78) if mask==1 else Color(.45,.65,.72,.78) if mask==2 else Color(.79,.62,.41,.88)
		var target:=Rect2(Vector2(cell)*tile,tile).grow(-unit*.025)
		var tex:=road_art.get_size()
		var region:=Rect2(Vector2(posmod(cell.x*193+cell.y*67,512),posmod(cell.x*83+cell.y*127,512))/512.0*tex*.45,tex*.52)
		draw_texture_rect_region(road_art,target,region,tint)
		draw_rect(target,trim,false,1.2)
	for cell in blocked:
		var at:=point(Vector2(cell))
		var tile_rect:=Rect2(Vector2(cell)*tile,tile).grow(-unit*.14)
		draw_rect(tile_rect,Color(.10,.075,.14,.82))
		draw_rect(tile_rect,Color(.56,.38,.60,.62),false,1.5)
		draw_line(at-Vector2(unit*.17,unit*.17),at+Vector2(unit*.17,unit*.17),Color(.74,.52,.78,.75),2,true)
		draw_line(at+Vector2(-unit*.17,unit*.17),at+Vector2(unit*.17,-unit*.17),Color(.74,.52,.78,.75),2,true)
	var endings:Dictionary={}
	for lane in range(routes.size()):
		var r:Array=routes[lane]
		if r.is_empty():continue
		draw_landmark(portal_art,r[0],unit*.91)
		var at:=point(r[0])+Vector2(0,unit*.32)
		draw_circle(at,unit*.16,Color("#21152f"))
		draw_string(ThemeDB.fallback_font,at-Vector2(unit*.09,-unit*.065),String.chr(65+lane),HORIZONTAL_ALIGNMENT_LEFT,-1,maxi(1,roundi(unit*.20)),Color("#fff0d2"))
		endings[r[-1]]=true
	for cell in endings:draw_landmark(shrine_art,cell,unit*.91)

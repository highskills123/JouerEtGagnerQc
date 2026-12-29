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
const CLOCKWORK_BG_PATH="res://assets/ranked-clockwork-painted.webp"
var background:Texture2D=BG
var road_art:Texture2D=ROAD
var portal_art:Texture2D=PORTAL
var shrine_art:Texture2D=SHRINE
var blocked_art:Texture2D
const ROAD_DIRECTIONS:Array[Vector2i]=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
var routes:Array[Array]=[]
var blocked:Dictionary={}
var road_coverage:Dictionary={}
var road_connections:Dictionary={}
var draw_count:int=0
var arena_ruleset_id:String=SiegeRankedDuel.RULESET
var art_reported:bool=false
var connected_paint_reported:bool=false
func setup(new_routes:Array[Array],new_blocked:Dictionary,arena_ruleset:String=SiegeRankedDuel.RULESET)->void:
	assert(arena_ruleset in [SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET])
	arena_ruleset_id=arena_ruleset
	blocked_art=load("res://assets/obstacle-stump.webp")
	if arena_ruleset==SiegeRankedDuel.CLOCKWORK_RULESET:
		background=load(CLOCKWORK_BG_PATH)
		blocked_art=load("res://assets/obstacle-clockwork.webp")
		road_art=load("res://assets/road-stone-hd.webp")
		portal_art=load("res://assets/clockwork-portal-landmark-hd.webp")
		shrine_art=load("res://assets/clockwork-shrine-landmark-hd.webp")
	elif arena_ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET:
		background=load(THUNDERFORGE_BG_PATH)
		blocked_art=load("res://assets/obstacle-rock.webp")
		road_art=load("res://assets/ember-road-stone-hd.webp")
		portal_art=load("res://assets/ember-portal-landmark-hd.webp")
		shrine_art=load("res://assets/ember-shrine-landmark-hd.webp")
	elif arena_ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET:
		background=load(MOONBRIDGE_BG_PATH)
		blocked_art=load("res://assets/obstacle-cargo.webp")
		road_art=load("res://assets/frost-road-stone-hd.webp")
		portal_art=load("res://assets/frost-portal-landmark-hd.webp")
		shrine_art=load("res://assets/frost-shrine-landmark-hd.webp")
	routes=new_routes.duplicate(true);blocked=new_blocked.duplicate()
	road_coverage.clear();road_connections.clear()
	for lane in range(routes.size()):
		for raw in routes[lane]:
			var cell:=Vector2i(raw)
			road_coverage[cell]=int(road_coverage.get(cell,0))|(1<<lane)
		var route:Array=routes[lane]
		for i in range(route.size()-1):
			var a:=Vector2i(route[i]);var b:=Vector2i(route[i+1])
			var edge:=ROAD_DIRECTIONS.find(b-a)
			assert(edge>=0)
			road_connections[a]=int(road_connections.get(a,0))|(1<<edge)
			road_connections[b]=int(road_connections.get(b,0))|(1<<((edge+2)%4))
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	show_behind_parent=true
	resized.connect(queue_redraw)
	queue_redraw()
func tile_size()->Vector2:return size/Vector2(10,8)
func point(v:Vector2)->Vector2:return (v+Vector2(.5,.5))*tile_size()
func draw_landmark(art:Texture2D,cell:Vector2,extent:float)->void:
	draw_texture_rect(art,Rect2(point(cell)-Vector2.ONE*extent*.5,Vector2.ONE*extent),false)
func connected_road_edge(cell:Vector2i,edge:int)->bool:
	return (int(road_connections.get(cell,0))&(1<<edge))!=0
func draw_road_boundary(cell:Vector2i,target:Rect2,tint:Color,unit:float)->void:
	var corners:Array[Vector2]=[target.position,Vector2(target.end.x,target.position.y),target.end,Vector2(target.position.x,target.end.y)]
	# Adjacent but discontinuous routes retain a real edge; only actual
	# consecutive path edges lose the old heavy tile-grid seams.
	for edge in range(4):
		if connected_road_edge(cell,edge):continue
		draw_line(corners[edge],corners[(edge+1)%4],Color(.07,.05,.10,.70),maxf(1.4,unit*.048),true)
		draw_line(corners[edge],corners[(edge+1)%4],Color(tint,.64),maxf(1.0,unit*.023),true)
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
		var target:=Rect2(Vector2(cell)*tile,tile)
		var tex:=road_art.get_size()
		var region:=Rect2(Vector2(posmod(cell.x*193+cell.y*67,512),posmod(cell.x*83+cell.y*127,512))/512.0*tex*.45,tex*.52)
		draw_texture_rect_region(road_art,target.grow(.4),region,tint)
	# Finish borders after all overlapping stone texture edges.
	for cell in road_coverage:
		var mask:=int(road_coverage[cell])
		var trim:=Color(.58,.39,.39,.78) if mask==1 else Color(.45,.65,.72,.78) if mask==2 else Color(.79,.62,.41,.88)
		draw_road_boundary(Vector2i(cell),Rect2(Vector2(cell)*tile,tile),trim,unit)
	for cell in blocked:
		var at:=point(Vector2(cell))
		draw_circle(at+Vector2(0,unit*.20),unit*.31,Color(.02,.015,.035,.63))
		draw_landmark(blocked_art,Vector2(cell),unit*.82)
		var icon:=at+Vector2(-unit*.31,-unit*.31)
		draw_circle(icon,unit*.135,Color(.12,.07,.17,.96))
		draw_arc(icon,unit*.135,0,TAU,22,Color(.90,.66,.89,.88),1.4,true)
		draw_line(icon-Vector2.ONE*unit*.063,icon+Vector2.ONE*unit*.063,Color("#ffe1df"),1.5,true)
		draw_line(icon+Vector2(-unit*.063,unit*.063),icon+Vector2(unit*.063,-unit*.063),Color("#ffe1df"),1.5,true)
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
	if not connected_paint_reported and OS.is_debug_build() and OS.has_feature("android"):
		connected_paint_reported=true
		print("SS_NATIVE_PVP_CONNECTED_ROADS_DRAW ",arena_ruleset_id," ",road_connections.size()," ",blocked.size()," ",blocked_art.resource_path.get_file())
		print("SS_NATIVE_PVP_LANDMARKS_DRAW ",arena_ruleset_id," ",portal_art.resource_path.get_file()," ",shrine_art.resource_path.get_file())

class_name SiegeSharedTerrain
extends Node2D
## Static background and authentic connected route layer. Redrawn on
## geometry/camera changes only, never on every network snapshot.
const ART="res://assets/convergence-citadel-painted.webp"
const GRAND_ART="res://assets/grand-convergence-painted.webp"
const WARS_ART="res://assets/ember-warforge-painted.webp"
const ECONOMY_ART="res://assets/ember-exchange-painted.webp"
const GRAND_ECONOMY_ART="res://assets/grand-ember-exchange-painted.webp"
const PORTAL="res://assets/jade-portal-landmark-hd.webp"
const SHRINE="res://assets/jade-shrine-landmark-hd.webp"
const ROAD_DEFAULT="res://assets/road-stone-hd.webp"
const ROAD_EMBER="res://assets/ember-road-stone-hd.webp"
const ROAD_FROST="res://assets/frost-road-stone-hd.webp"
const ROAD_TIDE="res://assets/tide-road-stone-hd.webp"
const ROAD_JADE="res://assets/jade-road-stone-hd.webp"
const ROAD_PERIOD_CELLS:float=5.0
const COLORS:Array[Color]=[Color("#72dcfa"),Color("#c8a1ff"),Color("#ffc76f"),Color("#74e5b5")]
var extent:=Vector2i.ZERO
var routes:Array[PackedVector2Array]=[]
var shrine:=Vector2.ZERO
var board_rect:=Rect2()
var tile:float=0.0
var art:Texture2D
var portal:Texture2D
var shrine_art:Texture2D
var lane_portals:Array[Texture2D]=[]
var landmark_style_key:String=""
var shrine_theme:String="jade"
var landmark_draw_key:String=""
var update_count:int=0
var road_material:Texture2D
var road_material_path:String=""
var road_style_key:String=""
var road_material_tint:=Color(1.22,1.18,1.13)
var road_rim:=Color("#aa8b63")
var road_mesh:Dictionary={}
var road_mesh_routes:Array[PackedVector2Array]=[]
var road_mesh_builds:int=0
var road_draw_key:String=""
var guide_draw_key:String=""
func _ready()->void:
	texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
func setup(g:Dictionary)->void:
	extent=Vector2i(int(g.extent[0]),int(g.extent[1]));shrine=Vector2(float(g.shrine[0]),float(g.shrine[1]))
	routes.clear()
	for raw in g.routes:
		var route:=PackedVector2Array()
		for p in raw:route.append(Vector2(float(p[0]),float(p[1])))
		routes.append(route)
	var art_path:=GRAND_ECONOMY_ART if g.get("name")==SiegeGrandEconomyBoard.GRAND_ECONOMY_NAME else (ECONOMY_ART if g.get("name")==SiegeWarEconomyBoard.ECONOMY_NAME else (WARS_ART if g.get("name")=="Ember Warforge" else (GRAND_ART if g.get("name") in [SiegeGrandSharedBoard.GRAND_NAME,SiegeGrandMarathonBoard.MARATHON_NAME] else ART)))
	if art==null or art.resource_path!=art_path:art=load(art_path)
	ensure_landmarks()
	queue_redraw()
func set_view(rect:Rect2,unit:float)->void:
	if rect==board_rect and is_equal_approx(unit,tile):return
	board_rect=rect;tile=unit;update_count+=1;queue_redraw()
func point(cell:Vector2)->Vector2:return board_rect.position+(cell+Vector2(.5,.5))*tile
func map_route(index:int)->PackedVector2Array:
	var result:=PackedVector2Array()
	if index<0 or index>=routes.size():return result
	for p in routes[index]:result.append(point(p))
	return result
func draw_centered(texture:Texture2D,at:Vector2,width:float)->void:
	if texture!=null:draw_texture_rect(texture,Rect2(at-Vector2.ONE*width*.5,Vector2.ONE*width),false)
func draw_sector_lines()->void:
	var center:=point(shrine);var bound:=board_rect.end
	var tint:=Color(.76,.71,.55,.19)
	var inside:=Rect2(center-Vector2.ONE*tile*3.5,Vector2.ONE*tile*7)
	draw_rect(inside,tint,false,maxf(1.2,tile*.04))
	if routes.size()==2:
		var x:=center.x-tile*.5
		draw_line(Vector2(x,board_rect.position.y),Vector2(x,inside.position.y),tint,maxf(1.2,tile*.04),true)
		draw_line(Vector2(x,inside.end.y),Vector2(x,bound.y),tint,maxf(1.2,tile*.04),true)
	else:
		for sign_x in [-1,1]:
			for sign_y in [-1,1]:
				draw_line(center+Vector2(sign_x,sign_y)*tile*3.5,Vector2(board_rect.position.x if sign_x<0 else bound.x,board_rect.position.y if sign_y<0 else bound.y),tint,maxf(1.2,tile*.04),true)
## Decorative letterbox only: live route/cell coordinates stay exactly
## inside board_rect. Full-viewport combat zoom gets no extra texture pass.
func has_letterbox(view:Rect2)->bool:
	return view.has_area() and not board_rect.encloses(view)
func draw_battlefield_surround()->void:
	var parent:=get_parent() as Control
	if parent==null or not has_letterbox(Rect2(Vector2.ZERO,parent.size)):return
	var view:=Rect2(Vector2.ZERO,parent.size)
	draw_rect(view,Color("#0c0d17"))
	if art!=null:
		var scale_value:=maxf(view.size.x/float(art.get_width()),view.size.y/float(art.get_height()))
		var cover_size:=art.get_size()*scale_value
		var cover:=Rect2((view.size-cover_size)*.5,cover_size)
		draw_texture_rect(art,cover,false,Color(.19,.16,.22,.72))
		draw_rect(view,Color(.025,.024,.045,.42))
	# Fine frame separates the accessible battle from atmosphere.
	draw_rect(board_rect.grow(3.0),Color(.45,.32,.21,.84),false,2.0)
## Preserve the original painted arena identity and underlying textures.
## These are original repository road materials, not painted routes.
func road_style_for(art_path:String)->Dictionary:
	match art_path.get_file():
		"grand-ember-exchange-painted.webp","ember-exchange-painted.webp","ember-warforge-painted.webp":
			return {"material":ROAD_EMBER,"tint":Color(1.28,1.16,1.10),"rim":Color("#d6a66c")}
		"convergence-citadel-painted.webp","grand-convergence-painted.webp":
			return {"material":ROAD_FROST,"tint":Color(.85,.90,1.03),"rim":Color("#9aacc4")}
		"runeforge-draft-painted.webp":
			return {"material":ROAD_FROST,"tint":Color(1.02,.86,1.28),"rim":Color("#c1a1e3")}
		"runeforge-fusion-painted.webp":
			return {"material":ROAD_EMBER,"tint":Color(1.20,1.14,1.20),"rim":Color("#ce9b65")}
		"astral-spire-painted.webp":
			return {"material":ROAD_FROST,"tint":Color(1.08,1.08,1.24),"rim":Color("#b6b9e9")}
		"heroic-labyrinth-painted.webp":
			return {"material":ROAD_EMBER,"tint":Color(1.12,1.03,.90),"rim":Color("#b87963")}
		"labyrinth-bastion-painted.webp":
			return {"material":ROAD_DEFAULT,"tint":Color(1.25,1.20,1.07),"rim":Color("#b5a16e")}
		"verdant-catacombs-painted.webp":
			return {"material":ROAD_JADE,"tint":Color(1.32,1.36,1.18),"rim":Color("#ddc18a")}
		"echo-gate-painted.webp":
			return {"material":ROAD_TIDE,"tint":Color(.97,1.12,1.19),"rim":Color("#75c9c9")}
		"abyssal-convergence-painted.webp":
			return {"material":ROAD_TIDE,"tint":Color(.98,.95,1.36),"rim":Color("#83a9e8")}
		"elemental-covenant-painted.webp":
			return {"material":ROAD_JADE,"tint":Color(.82,.92,.87),"rim":Color("#c4bc8d")}
		"crownbreaker-sanctum-painted.webp":
			return {"material":ROAD_DEFAULT,"tint":Color(1.08,.96,.90),"rim":Color("#bc8d68")}
	return {"material":ROAD_DEFAULT,"tint":Color(1.22,1.18,1.13),"rim":Color("#aa8b63")}
func road_material_for(art_path:String)->String:return str(road_style_for(art_path).material)
func ensure_road_surface()->void:
	var art_path:=art.resource_path if art!=null else ""
	if road_material==null or art_path!=road_style_key:
		var style:=road_style_for(art_path);var path:=str(style.material)
		if road_material==null or road_material_path!=path:
			road_material=load(path);road_material_path=path
		road_style_key=art_path;road_material_tint=style.tint;road_rim=style.rim
	if road_mesh.is_empty() or road_mesh_routes!=routes:
		road_mesh=SiegeSharedRoadSurface.mesh(routes)
		road_mesh_routes.assign(routes.duplicate(true));road_mesh_builds+=1
## Map-space UVs are invariant under pan and zoom and repeated every five
## real cells. The stone grain stays attached to the real board.
func road_material_uv(poly:PackedVector2Array)->PackedVector2Array:
	var result:=PackedVector2Array()
	for p in poly:result.append((p-board_rect.position)/maxf(tile*ROAD_PERIOD_CELLS,.001))
	return result
func draw_road_material()->void:
	ensure_road_surface()
	if road_material==null or road_mesh.is_empty() or tile<=0:return
	var half_width:=tile*.325
	var tint:=road_material_tint
	# Same map-space UVs on overlapping edge and joint surfaces. Shared
	# sections get the exact same original stone material, not stacked lanes.
	for e in road_mesh.segments:
		var a:=point(Vector2(e.x,e.y));var z:=point(Vector2(e.z,e.w))
		var n:=(z-a).normalized().orthogonal()*half_width
		var poly:=PackedVector2Array([a-n,z-n,z+n,a+n])
		draw_polygon(poly,PackedColorArray([tint]),road_material_uv(poly),road_material)
	for raw in road_mesh.joints:
		var p:=point(raw);var poly:=PackedVector2Array()
		for j in range(16):poly.append(p+Vector2.from_angle(TAU*float(j)/16.0)*half_width)
		draw_polygon(poly,PackedColorArray([tint]),road_material_uv(poly),road_material)
	if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree():
		var k:="%s:%s:%d"%[road_style_key,road_material_path,road_mesh_builds]
		if k!=road_draw_key:
			road_draw_key=k
			print("SS_NATIVE_SHARED_ROAD_MATERIAL_DRAW ",road_material_path," ",road_material.get_width()," ",road_material.get_height()," ",road_mesh.segments.size()," ",road_mesh.joints.size())
## Theme the actual gate/shrine landmarks with existing originals.
## Grand Convergence's four actual approaches get distinct gate silhouettes.
func landmark_theme_for(art_path:String)->String:
	match art_path.get_file():
		"grand-ember-exchange-painted.webp","ember-exchange-painted.webp","ember-warforge-painted.webp","runeforge-fusion-painted.webp","heroic-labyrinth-painted.webp":return "ember"
		"astral-spire-painted.webp":return "frost"
		"runeforge-draft-painted.webp","abyssal-convergence-painted.webp":return "mirror"
		"echo-gate-painted.webp":return "tide"
		"crownbreaker-sanctum-painted.webp":return "forbidden"
		"grand-convergence-painted.webp":return "clockwork"
	return "jade"
func gate_theme_for(art_path:String,lane:int)->String:
	if art_path.get_file()=="grand-convergence-painted.webp" and lane in range(4):return ["frost","mirror","ember","jade"][lane]
	return landmark_theme_for(art_path)
func ensure_landmarks()->void:
	var art_path:=art.resource_path if art!=null else ""
	var key:="%s:%d"%[art_path,routes.size()]
	if landmark_style_key==key and shrine_art!=null and lane_portals.size()==routes.size():return
	landmark_style_key=key;shrine_theme=landmark_theme_for(art_path)
	shrine_art=load("res://assets/%s-shrine-landmark-hd.webp"%shrine_theme)
	lane_portals.clear()
	for lane in range(routes.size()):
		var path:="res://assets/%s-portal-landmark-hd.webp"%gate_theme_for(art_path,lane)
		lane_portals.append(load(path))
	portal=lane_portals[0] if not lane_portals.is_empty() else load(PORTAL)
func gate_texture(lane:int)->Texture2D:
	return lane_portals[lane] if lane>=0 and lane<lane_portals.size() else portal
func shrine_glow()->Color:
	match shrine_theme:
		"ember":return Color("#ffc08a")
		"frost":return Color("#b8e6ff")
		"mirror","forbidden":return Color("#ddc0ff")
		"tide":return Color("#b4fff1")
		"clockwork":return Color("#ffe0a2")
	return Color("#b1fce7")
func _draw()->void:
	if tile<=0 or routes.is_empty():return
	ensure_landmarks()
	draw_battlefield_surround()
	draw_rect(board_rect,Color("#151322"))
	if art!=null:draw_texture_rect(art,board_rect,false)
	draw_sector_lines()
	ensure_road_surface()
	# All edges come directly from the connected server routes; the
	# artwork is only the floor. No painted fake shortcuts or extra gates.
	for lane in range(routes.size()):
		var pixels:=map_route(lane)
		draw_polyline(pixels,Color("#12101c"),tile*.89,true)
		draw_polyline(pixels,road_rim,tile*.77,true)
		draw_polyline(pixels,Color("#343b4e"),tile*.65,true)
	draw_road_material()
	# Crisp lane-colored arrow inlays, with a dark edge so they remain
	# readable against real stone at both overview and combat zoom.
	for guide in road_mesh.get("guides",[]):
		var p:=point(guide.cell);var direction:Vector2=guide.direction;var normal:=direction.orthogonal()
		var tint:=COLORS[int(guide.lane)]
		draw_colored_polygon(PackedVector2Array([p+direction*tile*.21,p-direction*tile*.14+normal*tile*.125,p-direction*tile*.14-normal*tile*.125]),Color(.045,.035,.065,.88))
		draw_colored_polygon(PackedVector2Array([p+direction*tile*.15,p-direction*tile*.09+normal*tile*.08,p-direction*tile*.09-normal*tile*.08]),Color(tint,.92))
	if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree():
		var key:="%s:%d"%[road_style_key,road_mesh_builds]
		if key!=guide_draw_key:
			guide_draw_key=key
			print("SS_NATIVE_SHARED_ROUTE_GUIDES_DRAW ",road_style_key.get_file()," ",road_mesh.get("guides",[]).size()," ",routes.size())
	for lane in range(routes.size()):
		var gate:=point(routes[lane][0]);draw_circle(gate,tile*.54,Color(COLORS[lane],.36),true,-1.0,true)
		draw_centered(gate_texture(lane),gate,tile*1.45)
		draw_arc(gate,tile*.49,0,TAU,28,COLORS[lane],maxf(1.4,tile*.05),true)
		var font_size:=maxi(12,roundi(tile*.27));var label:=str(lane+1);var font:=ThemeDB.fallback_font
		draw_circle(gate+Vector2(tile*.3,-tile*.3),tile*.25,Color("#161224"),true,-1.0,true)
		draw_string(font,gate+Vector2(tile*.3-font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x*.5,-tile*.3+font_size*.32),label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,COLORS[lane])
	var center:=point(shrine)
	var glow:=shrine_glow()
	draw_circle(center,tile*.82,Color(glow,.23),true,-1.0,true)
	draw_centered(shrine_art,center,tile*2.0)
	draw_arc(center,tile*.76,0,TAU,40,glow,maxf(1.8,tile*.045),true)
	if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree() and landmark_draw_key!=landmark_style_key:
		landmark_draw_key=landmark_style_key
		var names:Array[String]=[]
		for tex in lane_portals:names.append(tex.resource_path.get_file())
		print("SS_NATIVE_SHARED_LANDMARKS_DRAW ",road_style_key.get_file()," ",shrine_art.resource_path.get_file()," ",routes.size()," ",",".join(names))

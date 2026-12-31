class_name SiegeCrossroadsTerrain
extends SiegeSharedTerrain
## The only solid road is the route used by the current enemy queue.
## The second reserved corridor appears as a dashed tactical alternative.
const CROSSROADS_ART="res://assets/switchback-siege-painted.webp"
const BRANCH_TINTS=[Color("#ff9d78"),Color("#91eced")]
var active_side:int=-1
var inactive_edges:Array[Vector4i]=[]
var obstacles:Array[Vector2i]=[]
var rush_cells:Array[Vector2i]=[]
var heroic:bool=false
var obstacle_art:Texture2D
var reported_route:String=""
func setup_crossroads(b:SiegeCrossroadsBattle)->void:
	extent=b.board_extent();shrine=Vector2(b.SHRINE)
	active_side=b.selected_route;heroic=b.heroic;routes.assign([PackedVector2Array(b.path)])
	inactive_edges.clear()
	var active:Dictionary={}
	for i in range(1,b.path.size()):
		var a:=Vector2i(b.path[i-1]);var z:=Vector2i(b.path[i]);active[Vector4i(a.x,a.y,z.x,z.y)]=true
	var inactive:Array=b.corridors[1-active_side]
	for i in range(1,inactive.size()):
		var a:Vector2i=inactive[i-1];var z:Vector2i=inactive[i]
		var key:=Vector4i(a.x,a.y,z.x,z.y)
		if not active.has(key):inactive_edges.append(key)
	obstacles.clear();rush_cells.clear()
	if heroic:rush_cells.assign(SiegeCrossroadsBattle.HEROIC_NORTH_RUSH)
	for p in b.blocked_cells:obstacles.append(p)
	if art==null:art=load(CROSSROADS_ART)
	if obstacle_art==null:obstacle_art=load("res://assets/obstacle-rock.webp")
	road_style_key="";landmark_style_key="";reported_route="";ensure_landmarks();queue_redraw()
func road_style_for(art_path:String)->Dictionary:
	if art_path==CROSSROADS_ART:
		return {"material":ROAD_EMBER,"tint":Color(1.20,1.05,.92),"rim":Color("#ddab83")} if active_side==0 else {"material":ROAD_TIDE,"tint":Color(.96,1.16,1.20),"rim":Color("#9cd8db")}
	return super(art_path)
func landmark_theme_for(art_path:String)->String:
	return "ember" if art_path==CROSSROADS_ART else super(art_path)
func draw_sector_lines()->void:
	for x in range(1,extent.x):
		var at:=board_rect.position.x+x*tile
		draw_line(Vector2(at,board_rect.position.y),Vector2(at,board_rect.end.y),Color(.82,.73,.59,.11),1.0)
	for y in range(1,extent.y):
		var at:=board_rect.position.y+y*tile
		draw_line(Vector2(board_rect.position.x,at),Vector2(board_rect.end.x,at),Color(.82,.73,.59,.11),1.0)
func _draw()->void:
	super()
	if tile<=0 or active_side<0:return
	var ink:Color=BRANCH_TINTS[1-active_side]
	for edge in inactive_edges:
		var a:=point(Vector2(edge.x,edge.y));var z:=point(Vector2(edge.z,edge.w))
		# Dash segments are confined to that actual alternate edge.
		draw_line(a.lerp(z,.12),a.lerp(z,.39),Color(ink,.66),maxf(1.6,tile*.067),true)
		draw_line(a.lerp(z,.60),a.lerp(z,.87),Color(ink,.66),maxf(1.6,tile*.067),true)
	for cell in obstacles:draw_centered(obstacle_art,point(Vector2(cell)),tile*1.14)
	if heroic:
		for cell in rush_cells:
			var at:=point(Vector2(cell));var tint:=Color("#ffb471")
			draw_polyline(PackedVector2Array([at+Vector2(-.20,-.14)*tile,at+Vector2(.15,0)*tile,at+Vector2(-.20,.14)*tile]),Color(tint,.89 if active_side==0 else .32),maxf(1.4,tile*.06),true)
	var ink_active:Color=BRANCH_TINTS[active_side]
	var switch_point:=point(Vector2(3,6))
	draw_arc(switch_point,tile*.43,0,TAU,36,ink_active,maxf(1.5,tile*.07),true)
	if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree():
		var key:="%d %d %d %s"%[active_side,routes[0].size(),inactive_edges.size(),road_material_path]
		if reported_route!=key:reported_route=key;print("SS_NATIVE_CROSSROADS_ROUTE_DRAW ",key)

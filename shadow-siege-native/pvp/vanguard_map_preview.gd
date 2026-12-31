class_name SiegeVanguardMapPreview
extends Control
## Read-only map selection preview: exact board route cells and shrine,
## never simulated enemies, relative rival data or spendable actions.
var party_size:int=1
var variant:String="classic"
var extent:=Vector2i(21,13)
var routes:Array=[]
var art:Texture2D
var preview_rect:=Rect2()
var unit:float=0
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE;resized.connect(queue_redraw)
func set_map(n:int,arena_variant:String)->void:
	party_size=n;variant=arena_variant;routes.clear()
	if n==1:
		extent=SiegeVanguardBoard.map_extent(n,variant)
		routes.append(SiegeVanguardBoard.solo_route(variant))
	else:
		extent=Vector2i(27,27)
		var full:=SiegeGrandEconomyBoard.grand_routes()
		for index in ([0,2] if n==2 else [0,1,2,3]):routes.append(full[index])
	art=load(SiegeVanguardTerrain.art_for(n,variant));queue_redraw()
func preview_cell(p:Vector2)->Vector2:return preview_rect.position+(p+Vector2.ONE*.5)*unit
func _draw()->void:
	if art==null or routes.is_empty():return
	unit=minf((size.x-10.0)/float(extent.x),(size.y-10.0)/float(extent.y))
	if unit<=0:return
	var area:=Vector2(extent)*unit;preview_rect=Rect2((size-area)*.5,area)
	draw_texture_rect(art,preview_rect,false);draw_rect(preview_rect,Color("#e2ba80"),false,1.5)
	for i in range(routes.size()):
		var pts:=PackedVector2Array();var color:Color=SiegeSharedTerrain.COLORS[i]
		for p in routes[i]:pts.append(preview_cell(Vector2(p)))
		draw_polyline(pts,Color("#10151c"),maxf(2,unit*.53),true)
		draw_polyline(pts,Color(color,.94),maxf(1.7,unit*.28),true)
		draw_circle(pts[0],maxf(4,unit*.30),color,true,-1,true)
		var halfway:=pts.size()/2
		var dir:=pts[halfway-1].direction_to(pts[halfway]);var tip:=pts[halfway]
		draw_colored_polygon(PackedVector2Array([tip+dir*unit*.32,tip-dir*unit*.18+dir.orthogonal()*unit*.15,tip-dir*unit*.18-dir.orthogonal()*unit*.15]),Color("#fff2cd"))
	if variant==SiegeVanguardBoard.FOUNDRY_DUEL:
		for cell in SiegeVanguardBoard.FOUNDRY_RUSH_CELLS:draw_circle(preview_cell(Vector2(cell)),maxf(2,unit*.28),Color("#ff9c48"),true,-1,true)
	var shrine:=preview_cell(Vector2(routes[0][-1]));draw_circle(shrine,maxf(5,unit*.36),Color("#ffdc8b"),true,-1,true)
	draw_arc(shrine,maxf(7,unit*.53),0,TAU,30,Color("#fff3b8"),2,true)
func route_cells()->int:
	var total:=0
	for route in routes:total+=route.size()
	return total

class_name SiegeGrandRoomPreview
extends TextureRect
## Four actual allied approaches on a single shared arena. Read-only.
var routes:Array[Array]=SiegeGrandEconomyBoard.grand_routes()
var extent:=SiegeGrandEconomyBoard.GRAND_ECONOMY_EXTENT
var shrine:=SiegeGrandEconomyBoard.GRAND_ECONOMY_SHRINE
var overlay:Node2D
var reported:bool=false
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay=Node2D.new();add_child(overlay);overlay.draw.connect(draw_preview)
	resized.connect(overlay.queue_redraw);overlay.queue_redraw()
func content_rect()->Rect2:
	var side:=maxf(0,minf(size.y-16,size.x-16))
	return Rect2(Vector2(size.x-side-8,8),Vector2.ONE*side)
func cell_point(cell:Vector2)->Vector2:
	var rect:=content_rect()
	return rect.position+(cell+Vector2(.5,.5))*rect.size/Vector2(extent)
func draw_preview()->void:
	var rect:=content_rect()
	if not is_instance_valid(overlay) or rect.size.x<50:return
	overlay.draw_rect(rect.grow(3),Color("#332439"))
	overlay.draw_rect(rect,Color(.035,.027,.06,.92))
	overlay.draw_rect(rect,Color("#d7b78c"),false,1.5)
	var tile:=rect.size.x/extent.x
	for lane in range(routes.size()):
		var points:=PackedVector2Array()
		for cell in routes[lane]:points.append(cell_point(cell))
		var tint:=SiegeSharedTerrain.COLORS[lane]
		overlay.draw_polyline(points,Color("#080812"),maxf(3.0,tile*.72),true)
		overlay.draw_polyline(points,tint,maxf(1.6,tile*.43),true)
		overlay.draw_circle(points[0],tile*.46,tint,true,-1,true)
		for i in range(2,points.size()-2,5):
			var direction:=(points[i+1]-points[i]).normalized()
			var pos:=points[i].lerp(points[i+1],.5)
			var n:=direction.orthogonal()*tile*.24
			overlay.draw_colored_polygon(PackedVector2Array([pos+direction*tile*.32,pos-direction*tile*.24+n,pos-direction*tile*.24-n]),tint)
	var center:=cell_point(Vector2(shrine))
	overlay.draw_circle(center,tile*.80,Color("#201a2b"),true,-1,true)
	overlay.draw_circle(center,tile*.53,Color("#ffe0a6"),true,-1,true)
	# Text placed beside, never on top of the actual scheme or room controls.
	var free_width:=rect.position.x-24
	if free_width>=190:
		var font:=ThemeDB.fallback_font
		var title:="GRAND EMBER"
		var subtitle:="4 GATES • 1 SHRINE"
		var detail:="729 TILES • 8 WAVES"
		var y:=size.y*.5
		var points_size:=mini(26,floori(free_width/8.0))
		overlay.draw_rect(Rect2(Vector2(8,y-48),Vector2(free_width,96)),Color(.03,.02,.06,.80))
		overlay.draw_string(font,Vector2(16,y-18),title,HORIZONTAL_ALIGNMENT_LEFT,-1,points_size,Color("#ffe2a5"))
		overlay.draw_string(font,Vector2(16,y+10),subtitle,HORIZONTAL_ALIGNMENT_LEFT,-1,points_size-5,Color("#a4efdc"))
		overlay.draw_string(font,Vector2(16,y+34),detail,HORIZONTAL_ALIGNMENT_LEFT,-1,points_size-5,Color("#ebe1f7"))
	if OS.is_debug_build() and OS.has_feature("android") and not reported and is_visible_in_tree() and rect.size.x>=100:
		reported=true
		print("SS_NATIVE_GRAND_ROOM_PREVIEW_DRAW ",extent.x," ",extent.y," ",routes.size()," ",routes[0].size()," ",roundi(rect.size.x))

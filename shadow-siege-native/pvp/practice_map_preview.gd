extends TextureRect
## Original arena art, with an exact schematic of the two real routes.
## The lightweight thumbnail is not the in-battle texture.
var routes:Array[Array]=[]
var blocked:Dictionary={}
var route_overlay:Node2D
func setup(art:Texture2D,geometry:Dictionary)->void:
	texture=art;expand_mode=TextureRect.EXPAND_IGNORE_SIZE;stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	routes.assign(geometry.routes);blocked=geometry.blocked.duplicate()
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	route_overlay=Node2D.new();add_child(route_overlay)
	route_overlay.draw.connect(draw_routes)
	resized.connect(route_overlay.queue_redraw);route_overlay.queue_redraw()
func content_rect()->Rect2:
	if not texture or size.x<=0 or size.y<=0:return Rect2()
	var scale_factor:=minf(size.x/float(texture.get_width()),size.y/float(texture.get_height()))
	var extent:=texture.get_size()*scale_factor
	return Rect2((size-extent)*.5,extent)
func route_point(cell:Vector2)->Vector2:
	var rect:=content_rect()
	return rect.position+(cell+Vector2(.5,.5))*rect.size/Vector2(10,8)
func draw_routes()->void:
	if not is_instance_valid(route_overlay) or not content_rect().has_area():return
	for i in range(routes.size()):
		var points:=PackedVector2Array()
		for cell in routes[i]:points.append(route_point(Vector2(cell)))
		if points.size()<2:continue
		var tint:=Color("#ffdf98") if i==0 else Color("#81d8fa")
		route_overlay.draw_polyline(points,Color(0.03,0.02,0.06,.90),8.0,true)
		route_overlay.draw_polyline(points,Color(tint,.88),4.0,true)
		route_overlay.draw_circle(points[0],5.0,tint)
		route_overlay.draw_circle(points[-1],5.0,tint)
	for cell in blocked:
		var at:=route_point(Vector2(cell))
		route_overlay.draw_rect(Rect2(at-Vector2(3,3),Vector2(6,6)),Color("#eab0bf"),false,1.5)

class_name SiegeRuneMapPreview
extends TextureRect
## Tactical overview of the actual selected ruleset, not a painted road.
## Uses the same connected cells and pad constants as the battle model.
var extent:=Vector2i.ZERO
var cells:Array[Vector2i]=[]
var pads:Dictionary={}
var overlay:Node2D
var drawn_key:String=""
const TRACK:=Color("#ffdc95")
const ENTRY:=Color("#80dfff")
const SHRINE:=Color("#b8f8df")
const REACH:=Color("#74f1e5")
const SWIFT:=Color("#e2b6ff")
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay=Node2D.new();add_child(overlay)
	overlay.draw.connect(draw_map)
	resized.connect(overlay.queue_redraw)
	overlay.queue_redraw()
func select_map(fusion:bool,spire:bool)->void:
	var portrait:=fusion and spire
	extent=Vector2i(10,16) if portrait else SiegeRuneDraftBattle.EXTENT
	cells=SiegeRuneFusionBattle.spire_route() if portrait else (SiegeRuneFusionBattle.fusion_route() if fusion else SiegeRuneDraftBattle.draft_route())
	pads.clear()
	if portrait:
		for cell in SiegeRuneFusionBattle.SPIRE_RANGE_PADS:pads[cell]="range"
		for cell in SiegeRuneFusionBattle.SPIRE_SWIFT_PADS:pads[cell]="swift"
	var path:=SiegeRuneDraftTerrain.SPIRE_ART if portrait else (SiegeRuneDraftTerrain.FUSION_ART if fusion else SiegeRuneDraftTerrain.DRAFT_ART)
	if texture==null or texture.resource_path!=path:texture=load(path)
	expand_mode=TextureRect.EXPAND_IGNORE_SIZE;stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if is_instance_valid(overlay):overlay.queue_redraw()
func content_rect()->Rect2:
	if texture==null or size.x<=0 or size.y<=0:return Rect2()
	var scale_factor:=minf(size.x/float(texture.get_width()),size.y/float(texture.get_height()))
	var art_size:=texture.get_size()*scale_factor
	return Rect2((size-art_size)*.5,art_size)
func cell_point(cell:Vector2i)->Vector2:
	if extent.x<=0 or extent.y<=0:return Vector2.ZERO
	var rect:=content_rect()
	return rect.position+(Vector2(cell)+Vector2(.5,.5))*rect.size/Vector2(extent)
func route_points()->PackedVector2Array:
	var points:=PackedVector2Array()
	for cell in cells:points.append(cell_point(cell))
	return points
func draw_map()->void:
	var rect:=content_rect()
	if not is_instance_valid(overlay) or not rect.has_area() or cells.size()<2:return
	var tile:=minf(rect.size.x/float(extent.x),rect.size.y/float(extent.y))
	var points:=route_points()
	var line_width:=maxf(2.0,tile*.19)
	overlay.draw_rect(rect,Color(.02,.015,.04,.13))
	overlay.draw_rect(rect,Color("#a68a6a"),false,1.0)
	overlay.draw_polyline(points,Color("#16121f"),line_width*2.4,true)
	overlay.draw_polyline(points,Color(TRACK,.84),line_width,true)
	for i in range(2,points.size()-2,4):
		var p:=points[i].lerp(points[i+1],.42)
		var direction:=(points[i+1]-points[i]).normalized()
		var normal:=direction.orthogonal()
		var radius:=tile*.20
		overlay.draw_colored_polygon(PackedVector2Array([p+direction*radius,p-direction*radius+normal*radius,p-direction*radius-normal*radius]),TRACK)
	var radius:=tile*.37
	var start:=points[0];var goal:=points[-1]
	for endpoint in [start,goal]:overlay.draw_circle(endpoint,radius+2,Color("#171426"),true,-1.0,true)
	overlay.draw_arc(start,radius,0,TAU,24,ENTRY,maxf(1.5,tile*.06),true)
	overlay.draw_circle(start,radius*.38,ENTRY,true,-1.0,true)
	overlay.draw_colored_polygon(PackedVector2Array([goal+Vector2(0,-radius),goal+Vector2(radius,0),goal+Vector2(0,radius),goal+Vector2(-radius,0)]),SHRINE)
	for cell in pads:
		var p:=cell_point(cell);var is_range:bool=pads[cell]=="range"
		var tint:=REACH if is_range else SWIFT
		overlay.draw_circle(p,radius+1,Color("#191327"),true,-1.0,true)
		overlay.draw_arc(p,radius,0,TAU,24,tint,maxf(1.3,tile*.06),true)
		if is_range:
			overlay.draw_line(p-Vector2(radius*.62,0),p+Vector2(radius*.62,0),tint,maxf(1.5,tile*.06),true)
			overlay.draw_line(p-Vector2(0,radius*.62),p+Vector2(0,radius*.62),tint,maxf(1.5,tile*.06),true)
		else:
			var w:=radius*.48;var h:=radius*.62
			overlay.draw_polyline(PackedVector2Array([p+Vector2(-w,-h),p+Vector2(w,-h),p+Vector2(-w,h),p+Vector2(w,h),p+Vector2(-w,-h)]),tint,maxf(1.3,tile*.05),true)
	# Debug-only verification follows actual rendered geometry, not map-selection intent.
	if OS.is_debug_build() and OS.has_feature("android") and is_visible_in_tree():
		var key:=texture.resource_path
		if key!=drawn_key and rect.size.x>=100 and rect.size.y>=100 and Rect2(Vector2.ZERO,size).grow(.1).encloses(rect):
			drawn_key=key
			var ranges:=0;var swifts:=0
			for cell in pads:
				if pads[cell]=="range":ranges+=1
				else:swifts+=1
			print("SS_NATIVE_RUNE_PREVIEW_DRAW ",extent.x," ",extent.y," ",cells.size()," ",ranges," ",swifts," ",roundi(rect.size.x)," ",roundi(rect.size.y))

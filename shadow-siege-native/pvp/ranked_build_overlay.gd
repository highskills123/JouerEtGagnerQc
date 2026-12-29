class_name SiegeRankedBuildOverlay
extends Control
## Static placement sockets. Combat snapshots don't repaint unchanged hints.
var cells:Array[Vector2i]=[]
var draw_count:int=0
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	show_behind_parent=true
	resized.connect(queue_redraw)
func update_cells(next:Array[Vector2i])->void:
	if cells==next:return
	cells.assign(next)
	queue_redraw()
func _draw()->void:
	draw_count+=1
	if cells.is_empty():return
	var tile:=size/Vector2(10,8)
	var unit:=minf(tile.x,tile.y)
	for cell in cells:
		var at:=(Vector2(cell)+Vector2(.5,.5))*tile+Vector2(0,unit*.16)
		var d:=unit*.11
		draw_colored_polygon(PackedVector2Array([at+Vector2(0,-d),at+Vector2(d,0),at+Vector2(0,d),at+Vector2(-d,0)]),Color(.96,.78,.43,.075))
		draw_polyline(PackedVector2Array([at+Vector2(-d,0),at+Vector2(0,-d),at+Vector2(d,0),at+Vector2(0,d),at+Vector2(-d,0)]),Color(.94,.79,.51,.53),1.3,true)

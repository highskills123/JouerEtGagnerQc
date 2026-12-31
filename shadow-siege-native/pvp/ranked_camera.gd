class_name SiegeRankedCamera
extends Control
## Native clipped battlefield view. Zoom changes the draw geometry, not
## the logical 10×8 server grid or the resolution of the original art.
const CLOSE_ZOOM:float=1.35
const MINIMAP=preload("res://pvp/ranked_minimap.gd")
signal map_navigated
signal auto_zoomed
var overview_swipe_enabled:bool=false
var minimap:Control
var arena:SiegeRankedArena
var zoom:float=1.0
var last_view_size:=Vector2.ZERO
func setup(board:SiegeRankedArena,allow_overview_swipe:bool=false)->void:
	arena=board;overview_swipe_enabled=allow_overview_swipe
	custom_minimum_size=Vector2(0,410)
	clip_contents=true;mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(arena)
	arena.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	arena.pan_requested.connect(pan_by)
	if overview_swipe_enabled:arena.set_camera_touch(true)
	minimap=MINIMAP.new();minimap.setup(arena);add_child(minimap);minimap.hide()
	minimap.focus_requested.connect(focus_from_minimap)
	resized.connect(resize_board)
	resize_board()
func clamp_offset(value:Vector2)->Vector2:
	if not is_instance_valid(arena):return Vector2.ZERO
	return Vector2(clampf(value.x,minf(0.0,size.x-arena.size.x),0.0),clampf(value.y,minf(0.0,size.y-arena.size.y),0.0))
func normalized_focus()->Vector2:
	if not is_instance_valid(arena) or arena.size.x<1 or arena.size.y<1:return Vector2(.5,.5)
	var prior:=last_view_size if last_view_size.x>0 and last_view_size.y>0 else size
	return ((prior*.5-arena.position)/arena.size).clamp(Vector2.ZERO,Vector2.ONE)
func apply_geometry(focus:Vector2)->void:
	if not is_instance_valid(arena) or size.x<1 or size.y<1:return
	arena.size=size*zoom
	arena.position=clamp_offset(size*.5-arena.size*focus)
	last_view_size=size
	update_minimap()
	arena.queue_redraw()
func resize_board()->void:
	apply_geometry(normalized_focus() if zoom>1.0 else Vector2(.5,.5))
func set_zoom(value:bool,focus:Vector2=Vector2(.5,.5))->void:
	zoom=CLOSE_ZOOM if value else 1.0
	if is_instance_valid(arena):arena.set_camera_touch(value or overview_swipe_enabled)
	apply_geometry(focus.clamp(Vector2.ZERO,Vector2.ONE) if value else Vector2(.5,.5))
func pan_by(delta:Vector2)->void:
	if not is_instance_valid(arena):return
	if zoom<=1.0:
		if not overview_swipe_enabled or size.x<1 or size.y<1:return
		# Deliberate drag starts zoom at the touched world point, with the
		# same ongoing gesture. Do not reset the pointer mid-drag.
		var at:=arena.camera_press_point
		zoom=CLOSE_ZOOM;arena.size=size*zoom;arena.position=clamp_offset(at-at*zoom+delta)
		update_minimap();arena.queue_redraw();auto_zoomed.emit();return
	arena.position=clamp_offset(arena.position+delta)
	update_minimap()
func update_minimap()->void:
	if not is_instance_valid(minimap):return
	minimap.visible=zoom>1.0
	if not minimap.visible:return
	minimap.size=Vector2(136,111)
	minimap.position=Vector2(maxf(0.0,size.x-minimap.size.x-8.0),8.0)
	minimap.update_view(size,arena.size,arena.position)
func focus_from_minimap(focus:Vector2)->void:
	if zoom<=1.0 or not is_instance_valid(arena):return
	arena.cancel_camera_gesture()
	apply_geometry(focus)
	map_navigated.emit()
func visible_cell(cell:Vector2i)->bool:
	if not is_instance_valid(arena):return false
	var point:=arena.position+arena.point(Vector2(cell))
	return Rect2(Vector2.ZERO,size).has_point(point) and (not is_instance_valid(minimap) or not minimap.visible or not Rect2(minimap.position,minimap.size).has_point(point))

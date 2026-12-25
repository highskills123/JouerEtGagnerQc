extends Control
# Small, interactive tactical map shown only in the enlarged battle view.
# Everything derives from the live Battle instance and the actual clipped field.
var field:Control
var last_key:Array=[]
const MARGIN:=Vector2(8,8)
func map_size()->Vector2:return size-MARGIN*2
func map_point(cell:Vector2)->Vector2:return MARGIN+(cell+Vector2(0.5,0.5))/Vector2(10,8)*map_size()
func camera_window()->Rect2:
	if not is_instance_valid(field) or field.size.x<=0.0 or field.size.y<=0.0:return Rect2()
	return Rect2(MARGIN-field.position/field.size*map_size(),field.camera_bounds()/field.size*map_size())
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_STOP
	tooltip_text="Tap the tactical map to move the zoomed view."
	field.item_rect_changed.connect(queue_redraw)
func recenter_at(local:Vector2)->void:
	var focus:=((local-MARGIN)/map_size()).clamp(Vector2.ZERO,Vector2.ONE)
	field.position=field.clamp_camera(field.camera_bounds()*0.5-field.size*focus)
	if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_OVERVIEW_RECENTER ",field.position)
	queue_redraw()
func _gui_input(event:InputEvent)->void:
	if event is InputEventScreenTouch:
		if event.pressed:recenter_at(event.position)
	elif event is InputEventScreenDrag:
		recenter_at(event.position)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:recenter_at(event.position)
	elif event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT:
		recenter_at(event.position)
	else:return
	accept_event()
func _process(_delta:float)->void:
	if not visible or not is_instance_valid(field):return
	var b=field.battle
	var key:Array=[b.elapsed,b.phase,b.towers.size(),b.enemies.size(),b.hero_cell,field.position,field.size]
	if last_key!=key:
		last_key=key
		queue_redraw()
func draw_route(route:Array,color:Color)->void:
	if route.size()<2:return
	var points:=PackedVector2Array()
	for cell in route:points.append(map_point(Vector2(cell)))
	draw_polyline(points,Color(0.06,0.035,0.10),6,true)
	draw_polyline(points,color,3,true)
	draw_circle(points[0],3.6,color)
func _draw()->void:
	if not is_instance_valid(field) or not field.battle:return
	var b=field.battle
	var panel:=Rect2(Vector2.ZERO,size)
	draw_rect(panel,Color(0.038,0.023,0.075,0.94))
	draw_rect(panel,Color("#caa370"),false,2.0)
	draw_route(b.path,Color("#c997ef"))
	draw_route(b.alternate_path,Color("#70d5f5"))
	for t in b.towers:draw_circle(map_point(Vector2(t.cell)),2.7,Color("#f5d693"))
	for e in b.enemies:draw_circle(map_point(b.point(e)),3.2 if e.type in b.BOSS_TYPES else 1.8,Color("#ff786e"))
	draw_circle(map_point(b.hero_cell),4.0,Color("#81f2c5"))
	draw_circle(map_point(b.path[-1]),4.1,Color("#e9d4ff"))
	var view:=camera_window()
	draw_rect(view,Color(0.99,0.84,0.47,0.12))
	draw_rect(view,Color("#ffe3a8"),false,2.2)

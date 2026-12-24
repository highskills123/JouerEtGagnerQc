extends Control
signal tile_chosen(cell: Vector2i)
var battle: SiegeBattle
var atlas_enemy: Texture2D = preload("res://assets/td-enemy-atlas.svg")
var atlas_guardian: Texture2D = preload("res://assets/td-guardian-atlas.svg")
var atlas_hero: Texture2D = preload("res://assets/td-hero-atlas.svg")
var backdrop: Texture2D = preload("res://assets/td-realm-0.svg")
var selected_cell := Vector2i(-1,-1)
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_STOP
	custom_minimum_size=Vector2(0,500)
func _process(_dt:float) -> void:
	queue_redraw()
func _gui_input(event:InputEvent) -> void:
	if not battle:
		return
	var pos:Vector2
	if event is InputEventScreenTouch and event.pressed:
		pos=event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		pos=event.position
	else:
		return
	var cell:=Vector2i(floori(pos.x/(size.x/10)),floori(pos.y/(size.y/8)))
	tile_chosen.emit(cell)
	accept_event()
func center(cell:Vector2)->Vector2:
	return Vector2((cell.x+0.5)*size.x/10,(cell.y+0.5)*size.y/8)
func sprite(atlas:Texture2D,row:int,frame:int,pos:Vector2,extent:float,tint:Color=Color.WHITE) -> void:
	if row<0:return
	draw_texture_rect_region(atlas,Rect2(pos-Vector2(extent,extent)/2,Vector2(extent,extent)),Rect2(frame*64,row*64,64,64),tint)
func _draw()->void:
	if not battle:return
	var dx:=size.x/10
	var dy:=size.y/8
	draw_texture_rect(backdrop,Rect2(Vector2.ZERO,size),false,Color(0.48,0.43,0.55,1))
	for y in range(8):
		for x in range(10):
			var cell:=Vector2i(x,y)
			var color:=Color("#a89abc") if battle.path_cells.has(cell) else Color(0.3,0.24,0.39,0.65)
			var rect:=Rect2(Vector2(x*dx,y*dy),Vector2(dx,dy))
			draw_rect(rect.grow(-1),color)
			draw_rect(rect,Color(0.21,0.18,0.29,0.6),false,1)
	for i in range(battle.path.size()-1):
		draw_line(center(battle.path[i]),center(battle.path[i+1]),Color("#71657d"),2,true)
	var r:=minf(dx,dy)*0.9
	for t in battle.towers:
		var row:int=battle.data.guardianRows.find(t.type)
		var frame:=1 if float(t.cooldown)>0.0 and float(t.cooldown)<0.20 else 0
		sprite(atlas_guardian,row,frame,center(Vector2(t.cell)),r)
		draw_circle(center(Vector2(t.cell))+Vector2(0,r*0.38),3.0+float(t.level),Color("#ffe4af"))
	sprite(atlas_hero,battle.data.heroRows.find(battle.hero_id),int(battle.elapsed*3)%2,center(battle.hero_cell),r)
	for e in battle.enemies:
		var pos:=center(battle.point(e))
		var row:int=battle.data.enemyRows.find(e.type)
		sprite(atlas_enemy,row,int(battle.elapsed*7)%6,pos,r,Color(1,0.6,0.6) if e.flash>0 else Color.WHITE)
		draw_rect(Rect2(pos+Vector2(-r*0.38,-r*0.5),Vector2(r*0.76,4)),Color("#271e35"))
		draw_rect(Rect2(pos+Vector2(-r*0.38,-r*0.5),Vector2(r*0.76*clampf(float(e.hp)/float(e.max_hp),0,1),4)),Color("#79ebb0"))
	if selected_cell.x>=0:
		draw_rect(Rect2(Vector2(selected_cell.x*dx,selected_cell.y*dy),Vector2(dx,dy)).grow(-2),Color("#ffdda4"),false,3)

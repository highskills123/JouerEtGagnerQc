class_name SiegeRankedArena
extends Control
## Presentation of authoritative WebSocket snapshots. Never runs a battle
## clock, attacks, kills, scoring, or resource changes on the client.
signal tile_pressed(cell:Vector2i)
const BG=preload("res://assets/sakura-gate-painted.webp")
const GUARDIAN_ATLAS=preload("res://assets/td-guardian-atlas.svg")
const ENEMY_ATLAS=preload("res://assets/td-enemy-atlas.svg")
const PAINTED={"blade":"blade-guardian-painted","spirit":"spirit-archer-painted","frost":"frost-mage-painted","flame":"ember-witch-painted","prism":"prism-scribe-painted","thunder":"thunder-hd-0","tide":"tide-hd-0","glacier":"glacier-swing-0"}
const POSES={"blade":"blade-swing","spirit":"spirit-draw","frost":"frost-cast","flame":"ember-cast","prism":"prism-cast","thunder":"thunder-hd","tide":"tide-hd","glacier":"glacier-swing"}
var catalog:Dictionary={}
var routes:Array[Array]=[]
var blocked:Dictionary={}
var state:Dictionary={}
var selected:Vector2i=Vector2i(-1,-1)
var cached:Dictionary={}
func setup(data:Dictionary)->void:
	catalog=data
	var layout:=SiegeBattle.new(catalog,0,"normal","akira")
	layout.configure_crossroads_trial()
	routes=[layout.path,layout.alternate_path]
	blocked=layout.blocked_cells.duplicate()
	custom_minimum_size=Vector2(0,410)
	mouse_filter=Control.MOUSE_FILTER_STOP
func apply_snapshot(value:Dictionary)->void:state=value;queue_redraw()
func tile_size()->Vector2:return size/Vector2(10,8)
func point(v:Vector2)->Vector2:return (v+Vector2(.5,.5))*tile_size()
func texture(name:String)->Texture2D:
	if not cached.has(name):cached[name]=load("res://assets/"+name+".webp")
	return cached[name]
func unit_art(kind:String,pose:int)->Texture2D:
	if kind=="hero":
		return texture("akira-swing-%d"%pose) if pose>=0 else texture("akira-painted")
	if PAINTED.has(kind):
		if pose>=0 and POSES.has(kind) and not (kind=="prism" and pose==0):
			return texture(str(POSES[kind])+"-%d"%pose)
		return texture(PAINTED[kind])
	var row:int=catalog.guardianRows.find(kind)
	if row<0:return null
	var key:="guardian_"+kind
	if not cached.has(key):
		var a:=AtlasTexture.new();a.atlas=GUARDIAN_ATLAS;a.region=Rect2(0,row*64,64,64);cached[key]=a
	return cached[key]
func enemy_art(kind:String,progress:float)->Texture2D:
	if kind=="scout":return texture("shadow-walk-%d"%posmod(int(progress*8),4))
	var row:int=catalog.enemyRows.find(kind)
	if row<0:return null
	var key:="enemy_"+kind
	if not cached.has(key):
		var a:=AtlasTexture.new();a.atlas=ENEMY_ATLAS;a.region=Rect2(0,row*64,64,64);cached[key]=a
	return cached[key]
func draw_actor(art:Texture2D,at:Vector2,extent:float)->void:
	if art:draw_texture_rect(art,Rect2(at-Vector2.ONE*extent*.5,Vector2.ONE*extent),false)
func _draw()->void:
	if catalog.is_empty():return
	draw_texture_rect(BG,Rect2(Vector2.ZERO,size),false)
	var tile:=tile_size()
	var unit:=minf(tile.x,tile.y)
	for r in routes:
		for i in range(r.size()-1):
			draw_line(point(r[i]),point(r[i+1]),Color(.19,.13,.17,.85),unit*.82,true)
			draw_line(point(r[i]),point(r[i+1]),Color(.72,.54,.43,.52),unit*.68,true)
		if not r.is_empty():
			draw_circle(point(r[0]),unit*.25,Color("#e9b3ff"),false,3,true)
			draw_circle(point(r[-1]),unit*.25,Color("#a0f5d0"),false,3,true)
	for cell in blocked:
		draw_rect(Rect2(Vector2(cell)*tile,tile).grow(-3),Color(.16,.08,.16,.65))
	for t in state.get("towers",[]):
		var at:=point(Vector2(t.x,t.y))
		draw_circle(at+Vector2(0,unit*.26),unit*.30,Color(0,0,0,.58))
		draw_actor(unit_art(t.kind,int(t.pose)),at,unit*.99)
		for i in range(int(t.level)):
			draw_circle(at+Vector2((i-1)*5,unit*.36),2.3,Color("#ffe0a0"))
	for e in state.get("enemies",[]):
		var at:=point(Vector2(e.x,e.y))
		draw_actor(enemy_art(e.kind,float(e.progress)),at,unit*.76)
		var bar:=Rect2(at-Vector2(unit*.27,unit*.38),Vector2(unit*.54,4))
		draw_rect(bar,Color("#391b2c"))
		bar.size.x*=clampf(float(e.hp)/maxf(1.0,float(e.max_hp)),0.0,1.0);draw_rect(bar,Color("#f2999f"))
	var hero=state.get("hero",{})
	if not hero.is_empty():draw_actor(unit_art("hero",int(hero.get("pose",-1))),point(Vector2(hero.x,hero.y)),unit*1.24)
	for p in state.get("projectiles",[]):
		draw_line(point(Vector2(p.px,p.py)),point(Vector2(p.x,p.y)),Color("#ffdea9") if p.kind=="spirit" else Color("#9de9ff") if p.kind=="frost" else Color("#ffa15c"),4,true)
		draw_circle(point(Vector2(p.x,p.y)),3,Color("#fff3dd"))
	for fx in state.get("effects",[]):
		var ink:=Color.from_string(str(fx.color),Color.WHITE)
		ink.a=clampf(float(fx.time)/maxf(.01,float(fx.duration)),0.0,1.0)*.8
		if fx.kind=="skill":draw_arc(point(Vector2(fx.tx,fx.ty)),unit*float(fx.radius),0,TAU,48,ink,3,true)
		elif Vector2(fx.x,fx.y).distance_to(Vector2(fx.tx,fx.ty))>.05:draw_line(point(Vector2(fx.x,fx.y)),point(Vector2(fx.tx,fx.ty)),ink,3,true)
		else:draw_arc(point(Vector2(fx.tx,fx.ty)),unit*.25,0,TAU,24,ink,2,true)
	if selected.x>=0:draw_rect(Rect2(Vector2(selected)*tile,tile).grow(-2),Color("#ffdda4"),false,3)
func _gui_input(event:InputEvent)->void:
	if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT):
		var pos:Vector2=event.position
		var cell:=Vector2i(floori(pos.x/tile_size().x),floori(pos.y/tile_size().y))
		if cell.x>=0 and cell.x<10 and cell.y>=0 and cell.y<8:
			tile_pressed.emit(cell);accept_event()

class_name SiegeLegionArena
extends SiegeSharedArena
## Real two-camp map. Camp 0 left, mirrored camp 1 right. Clickable pads
## exclusively belong to the selected local player. Existing touch
## camera supplies one-finger pan, pinch and overview.
var camp_geometry:Dictionary={}
var legion_frame:Dictionary={}
var camp_terrains:Array[SiegeLegionTerrain]=[]
var camp_background:ColorRect
var camp_actors:Array[SiegeLegionActors]=[]
var chosen_pad:int=-1
var builder_art:Texture2D
var builder_at:Vector2=Vector2.ZERO
var builder_goal:Vector2=Vector2.ZERO
var builder_time:float=0.0
var builder_hammer:float=0.0
var builder_pending:int=-1
var known:Dictionary={}
var last_phase:String=""
const KING_ART:String="res://assets/legion-king-atlas.webp"
var king_art:Texture2D
var king_diagnostic:Dictionary={}
var king_threats:Array[Dictionary]=[]
func zoom_scale(index:int)->float:
	return ([1.0,1.45,2.55] if int(camp_geometry.get("team_size",4))==1 else [1.0,2.7,5.0])[clampi(index,0,2)]
func overview_cell(side:int,cell:Vector2)->Vector2:return cell if side==0 else Vector2(float(extent.x-1)-cell.x,cell.y)
func right_coord(raw:Array)->Array:return [float(camp_geometry.extent[0])-1.0-float(raw[0]),float(raw[1])]
func setup_legion(g:Dictionary)->bool:
	if not SiegeLegionWire.geometry(g):return false
	camp_geometry=g.duplicate(true);geometry=g.duplicate(true);auto_zoom_on_drag=true
	extent=Vector2i(int(g.combined[0]),int(g.combined[1]));shrine=Vector2i(extent/2);focus=Vector2(extent-Vector2i.ONE)*.5;zoom_index=0;cancel_gesture()
	builder_art=load(SiegeVanguardArena.BUILDER_ART);king_art=load(KING_ART)
	# One backing rectangle, drawn before both terrain/actor pairs.
	camp_background=ColorRect.new();camp_background.color=Color("#111625");camp_background.mouse_filter=Control.MOUSE_FILTER_IGNORE;camp_background.show_behind_parent=true
	add_child(camp_background);camp_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in range(2):
		var raw:=g.duplicate(true);raw.name="Legion Camps" if int(g.team_size)==4 else "Legion Duel";raw.team_size=int(g.team_size)
		if side==1:
			raw.shrine=right_coord(raw.shrine)
			for i in range(raw.routes.size()):
				for j in range(raw.routes[i].size()):raw.routes[i][j]=right_coord(raw.routes[i][j])
		var terr:=SiegeLegionTerrain.new();terr.show_behind_parent=true;add_child(terr);terr.setup(raw);camp_terrains.append(terr)
		var actors_node:=SiegeLegionActors.new();actors_node.show_behind_parent=true;add_child(actors_node);actors_node.setup(raw);camp_actors.append(actors_node)
	update_camera();return true
func update_camera()->void:
	super()
	if camp_terrains.size()!=2:return
	for side in range(2):
		var start:=board_rect.position+Vector2(0 if side==0 else (int(camp_geometry.extent[0])+SiegeLegionGeometry.CAMP_GAP)*tile,0)
		var rect:=Rect2(start,Vector2(float(camp_geometry.extent[0]),float(camp_geometry.extent[1]))*tile)
		camp_terrains[side].set_view(rect,tile);camp_actors[side].set_view(rect,tile,size)
func mirror_public(camp:Dictionary)->Dictionary:
	var right:=camp.duplicate(true)
	for key in ["fighters","enemies","defeats","arrivals"]:
		for row in right.get(key,[]):
			row.at=right_coord(row.at)
			if row.has("face"):row.face=-int(row.face)
	for key in ["projectiles","effects"]:
		for row in right.get(key,[]):
			for k in ["at","previous","origin","target"]:
				if row.has(k):row[k]=right_coord(row[k])
	return right
func apply_legion(f:Dictionary)->bool:
	if f.get("protocol")!=SiegeLegionProjection.PROTOCOL or f.camps.size()!=2 or (not legion_frame.is_empty() and int(f.tick)<int(legion_frame.tick)):return false
	legion_frame=f;king_threats=SiegeLegionKingThreat.rows(f,camp_geometry)
	var phase:=str(f.phase);var fresh:Dictionary={}
	for row in f.own_fighters:
		fresh[int(row.id)]=int(row.level)
		if last_phase=="build" and phase=="build" and (not known.has(int(row.id)) or int(row.level)>int(known[int(row.id)])):
			builder_pending=int(row.pad);builder_goal=world_pad(int(row.pad))
	known=fresh
	if phase=="build" and last_phase!="build":
		builder_at=world_pad(0);builder_goal=builder_at;builder_pending=-1;builder_hammer=0
	if phase!="build":builder_pending=-1;builder_hammer=0
	last_phase=phase
	camp_actors[0].set_frame(f.camps[0]);camp_actors[1].set_frame(mirror_public(f.camps[1]));queue_redraw();return true
func world_pad(slot:int)->Vector2:
	if legion_frame.is_empty() or slot<0:return Vector2(-1,-1)
	var own:Array=camp_geometry.pads[int(legion_frame.seat)]
	if slot>=own.size():return Vector2(-1,-1)
	return overview_cell(int(legion_frame.team),Vector2(float(own[slot][0]),float(own[slot][1])))
func owned_pad_at(cell:Vector2i)->int:
	if legion_frame.is_empty():return -1
	var local_cell:=cell
	if int(legion_frame.team)==1:local_cell.x=extent.x-1-cell.x
	if not Rect2i(Vector2i.ZERO,Vector2i(int(camp_geometry.extent[0]),int(camp_geometry.extent[1]))).has_point(local_cell):return -1
	if SiegeLegionGeometry.owner_at(local_cell)!=int(legion_frame.seat):return -1
	var own:Array=camp_geometry.pads[int(legion_frame.seat)]
	for i in range(own.size()):
		if SiegeVanguardWire.exact_cell(own[i],local_cell):return i
	return -1
func set_pad(slot:int)->void:
	chosen_pad=slot
	if slot>=0 and legion_frame.get("phase")=="build":
		builder_goal=world_pad(slot)
		if builder_pending!=slot:builder_pending=-1;builder_hammer=0
	queue_redraw()
## A scout camera target is read-only. No pad selection or gameplay action.
func focus_camp_square(side:int,seat:int)->bool:
	if legion_frame.is_empty() or side not in [0,1] or seat not in range(int(camp_geometry.team_size)):return false
	var center:=Vector2(SiegeLegionGeometry.sector(seat).get_center())
	set_zoom(2,overview_cell(side,center));return true
func focus_king(side:int)->bool:
	if legion_frame.is_empty() or side not in [0,1]:return false
	var throne:=Vector2(float(camp_geometry.shrine[0]),float(camp_geometry.shrine[1]))
	set_zoom(2,overview_cell(side,throne));return true
func focus_my_square()->void:
	if legion_frame.is_empty():return
	focus_camp_square(int(legion_frame.team),int(legion_frame.seat))
func builder_visible()->bool:return not legion_frame.is_empty() and legion_frame.phase=="build" and not legion_frame.ready
func _process(delta:float)->void:
	if not builder_visible():return
	var prior:=builder_at;var old_hammer:=builder_hammer
	builder_at=builder_at.move_toward(builder_goal,12.0*delta)
	if prior!=builder_at:builder_time+=delta
	if builder_pending>=0 and builder_at.is_equal_approx(builder_goal):builder_hammer=.65;builder_pending=-1
	else:builder_hammer=maxf(0,builder_hammer-delta)
	if prior!=builder_at or old_hammer>0 or builder_hammer>0:queue_redraw()
func _draw()->void:
	if legion_frame.is_empty() or camp_terrains.size()!=2 or tile<=0:return
	var viewer:=int(legion_frame.team);var seat:=int(legion_frame.seat);var font:=ThemeDB.fallback_font
	for side in range(2):
		var camp:Dictionary=legion_frame.camps[side]
		var ink:=Color("#78d9ff") if side==0 else Color("#ff9b82")
		for lane in range(int(camp_geometry.team_size)):
			var square:=SiegeLegionGeometry.sector(lane);var p:=square.position
			if side==1:p.x=extent.x-square.end.x
			var rect:=Rect2(board_rect.position+Vector2(p)*tile,Vector2(square.size)*tile)
			var own:=viewer==side and seat==lane
			draw_rect(rect,Color(ink,.055 if own else .018));draw_rect(rect,Color("#ffe4a3") if own else Color(ink,.75),false,maxf(2,tile*.075 if own else tile*.04))
			var name:="YOU • BUILD AREA" if own else "%s %d"%["ALLY" if viewer==side else "RIVAL",lane+1]
			var points:=maxi(12,roundi(tile*.42));var width:=font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x
			draw_rect(Rect2(rect.position+Vector2(3,3),Vector2(width+10,points+6)),Color(.035,.045,.08,.88))
			draw_string(font,rect.position+Vector2(8,points+3),name,HORIZONTAL_ALIGNMENT_LEFT,-1,points,Color("#ffe4a3") if own else ink)
		var king_cell:=overview_cell(side,Vector2(float(camp_geometry.shrine[0]),float(camp_geometry.shrine[1])));var pos:=point(king_cell)
		draw_circle(pos,tile*.85,Color(ink,.4))
		if king_threats.size()==2:
			var alert:Dictionary=king_threats[side]
			if int(alert.attackers)>0:
				var pulse:=.64+.23*sin(float(legion_frame.tick)*.2)
				draw_arc(pos,tile*1.35,0,TAU,32,Color(1,.26,.23,pulse),maxf(2.5,tile*.11),true)
				draw_arc(pos,tile*1.62,0,TAU,40,Color(1,.52,.3,pulse*.55),maxf(1.2,tile*.045),true)
			elif int(alert.approaching)>0:
				draw_arc(pos,tile*1.30,0,TAU,32,Color(1,.68,.24,.78),maxf(2.0,tile*.07),true)
		if king_art!=null:
			var pose:=clampi(int(camp.get("king_pose",0)),0,3)
			var source:=Rect2(Vector2(pose%2,pose/2)*768,Vector2.ONE*768)
			var rect:=Rect2(pos-Vector2(tile*1.25,tile*2.0),Vector2.ONE*tile*2.5)
			# Mirrored right camp. The King faces the corridor on both sides.
			if side==1:rect.position.x+=rect.size.x;rect.size.x=-rect.size.x
			draw_texture_rect_region(king_art,rect,source,Color.WHITE if camp.lives>0 else Color(.45,.45,.52,.75))
			if OS.is_debug_build() and OS.has_feature("android"):
				var key:=Vector2i(side,pose)
				if not king_diagnostic.has(key):king_diagnostic[key]=true;print("SS_NATIVE_LEGION_KING_DRAW ",side," ",pose," ",KING_ART," ",int(camp.king_attacks))
		var hpbar:=Rect2(pos-Vector2(tile*1.8,tile*1.95),Vector2(tile*3.6,maxf(4,tile*.17)))
		draw_rect(hpbar,Color("#1b1522"));draw_rect(Rect2(hpbar.position,Vector2(hpbar.size.x*float(camp.lives)/maxi(1,int(camp.max_lives)),hpbar.size.y)),ink)
	if builder_visible():
		for i in range(camp_geometry.pads[seat].size()):
			var pos:=point(world_pad(i))
			if not Rect2(Vector2.ZERO,size).has_point(pos):continue
			draw_arc(pos,tile*.19,0,TAU,12,Color("#e7d597",.55),maxf(1.0,tile*.025),true)
		if chosen_pad>=0:draw_rect(Rect2(point(world_pad(chosen_pad))-Vector2.ONE*tile*.44,Vector2.ONE*tile*.88),Color("#ffe4a3"),false,maxf(2,tile*.07))
		var pos:=point(builder_at);var unit:=tile*1.65
		var pose:=3 if builder_hammer>0 else (1+posmod(floori(builder_time*9),2) if not builder_at.is_equal_approx(builder_goal) else 0)
		if builder_art!=null:draw_texture_rect_region(builder_art,Rect2(pos-Vector2(unit*.5,unit*.75),Vector2.ONE*unit),Rect2(Vector2(pose%2,floori(float(pose)/2.0))*512,Vector2.ONE*512))
		draw_arc(pos,tile*.29,0,TAU,20,Color("#a9ffe8"),maxf(1.5,tile*.05),true)

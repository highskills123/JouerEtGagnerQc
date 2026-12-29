extends SceneTree
const Camera=preload("res://pvp/ranked_camera.gd")
func _initialize()->void:call_deferred("run")
func touch(board:SiegeRankedArena,cell:Vector2i,pressed:bool)->void:
	var e:=InputEventScreenTouch.new();e.index=0;e.pressed=pressed;e.position=board.point(Vector2(cell));board._gui_input(e)
func mouse(board:Control,cell:Vector2,pressed:bool,emulated:bool=true)->void:
	var e:=InputEventMouseButton.new();e.pressed=pressed;e.button_index=MOUSE_BUTTON_LEFT;e.position=cell
	e.device=InputEvent.DEVICE_ID_EMULATION if emulated else 0
	board._gui_input(e)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var duel:=SiegeRankedDuel.new(data)
	var camera:=Camera.new();root.add_child(camera);camera.size=Vector2(690,552)
	var board:=SiegeRankedArena.new();board.setup(data);camera.setup(board)
	await process_frame;await process_frame
	board.apply_snapshot(duel.state_for(0))
	var selected:Array[Vector2i]=[]
	board.tile_pressed.connect(func(cell:Vector2i):
		selected.append(cell)
		assert(duel.submit(0,{"op":"place","seq":duel.next_seq[0],"kind":"spirit","x":cell.x,"y":cell.y}).ok))
	assert(board.size==camera.size and board.position==Vector2.ZERO and camera.clip_contents)
	touch(board,Vector2i(1,3),true)
	mouse(board,board.point(Vector2(1,3)),true);mouse(board,board.point(Vector2(1,3)),false)
	assert(selected==[Vector2i(1,3)] and duel.boards[0].towers.size()==1)
	camera.set_zoom(true,Vector2(.5,.5));await process_frame
	assert(is_equal_approx(board.size.x,camera.size.x*1.35) and board.camera_touch and board.tile_size().x>69.0)
	var start:=board.position
	touch(board,Vector2i(4,2),true)
	mouse(board,board.point(Vector2(4,2)),true)
	assert(selected.size()==1)
	var drag:=InputEventScreenDrag.new();drag.index=0;drag.relative=Vector2(-70,-45);board._gui_input(drag)
	assert(board.position!=start and selected.size()==1)
	touch(board,Vector2i(4,2),false)
	mouse(board,board.point(Vector2(4,2)),false)
	assert(selected.size()==1 and duel.boards[0].towers.size()==1 and duel.boards[0].gold==595)
	assert(camera.visible_cell(Vector2i(4,4)))
	mouse(board,board.point(Vector2(4,4)),true) # emulation can arrive first
	touch(board,Vector2i(4,4),true);assert(selected.size()==1)
	mouse(board,board.point(Vector2(4,4)),false)
	touch(board,Vector2i(4,4),false)
	assert(selected==[Vector2i(1,3),Vector2i(4,4)] and duel.boards[0].towers.size()==2 and duel.boards[0].gold==470)
	touch(board,Vector2i(5,4),true)
	var cancelled:=InputEventScreenTouch.new();cancelled.index=0;cancelled.pressed=false;cancelled.canceled=true;cancelled.position=board.point(Vector2(5,4));board._gui_input(cancelled)
	assert(selected.size()==2)
	touch(board,Vector2i(5,4),true)
	var second:=InputEventScreenTouch.new();second.index=1;second.pressed=true;second.position=board.point(Vector2(5,3));board._gui_input(second)
	touch(board,Vector2i(5,4),false)
	assert(selected.size()==2 and board.camera_pointer==-2 and duel.boards[0].gold==470)
	var nav_events:Array[int]=[]
	camera.map_navigated.connect(func():nav_events.append(1))
	var map_touch:=InputEventScreenTouch.new();map_touch.index=0;map_touch.pressed=true;map_touch.position=camera.minimap.size*.5
	mouse(camera.minimap,map_touch.position,true);camera.minimap._gui_input(map_touch);mouse(camera.minimap,map_touch.position,false)
	assert(nav_events.size()==1)
	# Real desktop mouse still deploys on release, never on press.
	mouse(board,board.point(Vector2(5,4)),true,false);assert(selected.size()==2)
	mouse(board,board.point(Vector2(5,4)),false,false)
	assert(selected.size()==3 and duel.boards[0].gold==345)
	camera.pan_by(Vector2(-9999,-9999));assert(board.position.is_equal_approx(camera.size-board.size))
	camera.pan_by(Vector2(9999,9999));assert(board.position==Vector2.ZERO)
	camera.size=Vector2(660,540);await process_frame
	assert(is_equal_approx(board.size.x,660.0*1.35))
	camera.set_zoom(false);assert(board.size==camera.size and board.position==Vector2.ZERO and not board.camera_touch)
	camera.queue_free();await process_frame
	print("NATIVE_RANKED_CAMERA PASS actual native enlarged geometry, clipped camera pan and resize, real legal tap placements, paired touch/emulated mouse never double-dispatches, drag never deploys or spends")
	quit()

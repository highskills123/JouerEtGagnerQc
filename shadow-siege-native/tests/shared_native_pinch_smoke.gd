extends SceneTree
func _initialize()->void:call_deferred("run")
func finger(a:SiegeSharedArena,index:int,p:Vector2,pressed:bool)->void:
	var event:=InputEventScreenTouch.new();event.index=index;event.position=p;event.pressed=pressed;a._gui_input(event)
func move(a:SiegeSharedArena,index:int,p:Vector2,delta:Vector2)->void:
	var event:=InputEventScreenDrag.new();event.index=index;event.position=p;event.relative=delta;a._gui_input(event)
func play(data:Dictionary,n:int,grand:bool=false)->void:
	var m:=SiegeSharedMatch.new(data,n,grand);var board:=m.boards[0]
	for seat in range(n):
		var chosen:=Vector2i(-1,-1)
		for x in range(board.extent.x):
			for y in range(board.extent.y):
				var p:=Vector2i(x,y)
				if board.can_build_for(seat,p) and board.tower_at(p).is_empty():chosen=p;break
			if chosen.x>=0:break
		assert(board.place_for(seat,chosen,"blade"))
	var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(680,680);await process_frame
	assert(a.setup(SiegeSharedProjection.geometry(board)) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
	var taps:Array[Vector2i]=[];a.cell_pressed.connect(func(p):taps.append(p))
	var gold:=board.seat_gold.duplicate();var count:=board.towers.size();var original:=a.tile
	assert(a.terrain.has_letterbox(Rect2(Vector2.ZERO,Vector2(680,860))) and not a.terrain.has_letterbox(Rect2(a.board_rect.position,a.board_rect.size)))
	var center:=a.point(Vector2(board.shrine));var p:=center+Vector2(-65,0);var q:=center+Vector2(65,0)
	finger(a,0,p,true);finger(a,1,q,true)
	move(a,1,q+Vector2(75,0),Vector2(75,0))
	assert(a.zoom_index==1 and a.tile>original and taps.is_empty())
	if grand:assert(is_equal_approx(a.tile,680.0/21.0*SiegeSharedArena.ZOOM_LEVELS[1]))
	move(a,0,p-Vector2(90,0),Vector2(-90,0))
	assert(a.zoom_index==2 and a.tile>original*2 and taps.is_empty())
	if grand:assert(is_equal_approx(a.tile,680.0/21.0*SiegeSharedArena.ZOOM_LEVELS[2]))
	# Single remaining finger never turns the two-finger camera gesture
	# into a purchase or ordinary tap.
	finger(a,1,q+Vector2(75,0),false)
	move(a,0,p-Vector2(87,0),Vector2(3,0));finger(a,0,p-Vector2(87,0),false)
	assert(taps.is_empty() and a.touch_points.is_empty() and not a.pinching)
	var at:=a.point(Vector2(board.shrine))
	finger(a,2,at,true);finger(a,2,at,false)
	assert(taps==[board.shrine] and board.seat_gold==gold and board.towers.size()==count)
	# Pinch inward to the overview and cancel a new gesture safely.
	center=a.point(Vector2(board.shrine));p=center+Vector2(-130,0);q=center+Vector2(130,0)
	finger(a,3,p,true);finger(a,4,q,true)
	move(a,4,q-Vector2(105,0),Vector2(-105,0));assert(a.zoom_index==1)
	move(a,3,p+Vector2(90,0),Vector2(90,0));assert(a.zoom_index==0)
	a.cancel_gesture();finger(a,3,p+Vector2(90,0),false);finger(a,4,q-Vector2(105,0),false)
	assert(taps.size()==1 and a.tile==original and board.seat_gold==gold and board.towers.size()==count)
	a.queue_free();await process_frame
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	await play(data,2);await play(data,4);await play(data,4,true)
	print("NATIVE_SHARED_PINCH PASS actual 2v2/4v4 and Grand common board, two-finger zoom in/out, no accidental paid command, normal touch restored")
	quit()

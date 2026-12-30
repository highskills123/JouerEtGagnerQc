extends SceneTree
var taps:Array[Vector2i]=[]
func _initialize()->void:call_deferred("run")
func touch(a:SiegeSharedArena,index:int,pressed:bool,at:Vector2)->void:
	var event:=InputEventScreenTouch.new();event.index=index;event.pressed=pressed;event.position=at;a._gui_input(event)
func swipe(a:SiegeSharedArena,index:int,at:Vector2,delta:Vector2)->void:
	var event:=InputEventScreenDrag.new();event.index=index;event.position=at;event.relative=delta;a._gui_input(event)
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for size in [2,4]:
		var m:=SiegeSharedMatch.new(catalog,size);var b:=m.boards[0]
		var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(680,640);await process_frame
		var g:=SiegeSharedProjection.geometry(b);assert(a.setup(g) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		assert(a.terrain.art.get_size()==Vector2(1536,1536) and a.terrain.routes.size()==size)
		var center:=a.point(Vector2(b.shrine));var gates:Dictionary={}
		for lane in range(size):
			var route:=a.terrain.map_route(lane)
			assert(route[-1].is_equal_approx(center) and route.size()==b.routes[lane].size())
			gates[route[0]]=true
			assert(a.visible_cell(Vector2i(b.routes[lane][0])))
		assert(gates.size()==size)
		a.cell_pressed.connect(func(cell):taps.append(cell));taps.clear()
		var cell:=b.shrine+Vector2i(-1,-1)
		assert(a.build_hint(cell) and a.cell_at(a.point(Vector2(cell)))==cell)
		touch(a,0,true,a.point(Vector2(cell)));touch(a,0,false,a.point(Vector2(cell)))
		assert(taps==[cell] and a.selected==cell)
		var emulated:=InputEventMouseButton.new();emulated.device=InputEvent.DEVICE_ID_EMULATION;emulated.pressed=true;emulated.button_index=MOUSE_BUTTON_LEFT;emulated.position=a.point(Vector2(cell));a._gui_input(emulated);emulated.pressed=false;a._gui_input(emulated)
		assert(taps.size()==1)
		var start_count:=a.terrain.update_count
		assert(b.place_for(0,cell,"spirit"));assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		assert(a.terrain.update_count==start_count and not a.build_hint(cell) and a.owner_at(cell)==0)
		assert(not a.build_hint(Vector2i(b.routes[0][1])))
		assert(not a.build_hint(Vector2i(b.extent.x-2,b.shrine.y+2)))
		a.set_zoom(2,Vector2(b.shrine))
		assert(a.tile>50 and a.visible_cell(b.shrine))
		var origin:=a.board_rect.position;var at:=a.point(Vector2(cell))
		touch(a,1,true,at);swipe(a,1,at+Vector2(125,70),Vector2(125,70));touch(a,1,false,at+Vector2(125,70))
		assert(taps.size()==1 and a.board_rect.position!=origin)
		for lane in range(size):
			assert(a.focus_gate(lane) and a.visible_cell(Vector2i(b.routes[lane][0])))
			var gate:=Vector2i(b.routes[lane][0]);assert(a.cell_at(a.point(Vector2(gate)))==gate)
		a.focus_shrine();assert(a.visible_cell(b.shrine))
		a.pan_by(Vector2(99999,99999));assert(a.board_rect.position.x<=0 and a.board_rect.position.y<=0)
		a.pan_by(Vector2(-99999,-99999));assert(a.board_rect.end.x>=a.size.x and a.board_rect.end.y>=a.size.y)
		a.size=Vector2(600,800);await process_frame;a.set_zoom(0)
		assert(a.board_rect.size.x<=a.size.x+.001 and a.board_rect.size.y<=a.size.y+.001)
		assert(not a.apply_frame(SiegeSharedProjection.snapshot(m,size)))
		for i in range(size*2):m.ready[i]=true
		m.advance_tick();var count:=a.terrain.update_count
		for i in range(30):
			m.advance_tick();assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		assert(a.terrain.update_count==count)
		a.queue_free();await process_frame
		print("SHARED_ARENA_REAL ",size," continuous geometry, actual touch mapping, static terrain on snapshots")
	print("NATIVE_SHARED_ARENA PASS real shared map geometry, original terrain, touch/zoom/pan/camera bounds and own zone hint")
	quit()

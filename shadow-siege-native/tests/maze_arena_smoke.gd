extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeMazeBattle.new(data)
	var arena:=SiegeMazeArena.new();root.add_child(arena);arena.size=Vector2(690,630);await process_frame
	arena.setup_battle(b);await process_frame
	assert(arena.terrain.art.get_size()==Vector2(1536,1056) and (arena.terrain as SiegeMazeTerrain).pillars.size()==4)
	assert(arena.terrain.routes[0]==PackedVector2Array(b.path) and arena.actors.routes[0]==PackedVector2Array(b.path))
	arena.cell_pressed.connect(func(cell):arena.preview(cell))
	var old:=b.path.duplicate();var gold:=b.gold;var cell:=Vector2i(7,5);var point:=arena.point(Vector2(cell))
	var touch:=InputEventScreenTouch.new();touch.index=0;touch.position=point;touch.pressed=true;arena._gui_input(touch);touch.pressed=false;arena._gui_input(touch)
	assert(arena.selected==cell and arena.proposed.size()>old.size() and arena.build_hint(cell) and b.path==old and b.gold==gold)
	var proposed:=arena.proposed.duplicate()
	assert(arena.apply_purchase("blade") and b.path==proposed and b.gold==gold-70)
	assert(arena.proposed.is_empty() and arena.terrain.routes[0]==PackedVector2Array(b.path) and arena.actors.routes[0]==PackedVector2Array(b.path))
	for y in range(11):
		if y in [4,5]:continue
		assert(b.place(Vector2i(7,y),"blade"))
	arena.refresh_battle()
	var blocked_path:=b.path.duplicate();gold=b.gold
	assert(arena.preview(Vector2i(7,4)).is_empty() and not arena.apply_purchase("blade") and b.gold==gold and b.path==blocked_path)
	assert(b.sell(cell));arena.refresh_battle();assert(b.path.size()==16)
	arena.set_zoom(2,Vector2(7,5));assert(arena.visible_cell(Vector2i(7,5)) and arena.cell_at(arena.point(Vector2(7,5)))==Vector2i(7,5))
	arena.set_zoom(0)
	assert(b.place(Vector2i(5,5),"spirit"));arena.refresh_battle();assert(b.begin_wave())
	var saw_enemy:=false;var saw_arrow:=false;var count:=arena.terrain.update_count
	for i in range(2500):
		b.step(1.0/30.0);arena.refresh_battle()
		for e in arena.actors.visible_enemy_rows():
			assert(arena.actors.enemy_texture(e)!=null);saw_enemy=true
		if not arena.state.projectiles.is_empty():saw_arrow=true
		if saw_enemy and saw_arrow:break
	assert(saw_enemy and saw_arrow and arena.terrain.update_count==count)
	arena.queue_free();await process_frame
	print("NATIVE_MAZE_ARENA PASS original terrain, actual proposed/rejected/paid routes, static camera and real projected enemy/arrow")
	quit()

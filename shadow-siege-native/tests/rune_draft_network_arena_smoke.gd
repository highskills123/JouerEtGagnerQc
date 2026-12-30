extends SceneTree
func _initialize()->void:call_deferred("run")
func frame(m:SiegeRuneDraftMatch,seat:int)->Dictionary:
	var f:Dictionary=JSON.parse_string(JSON.stringify(m.frame(seat)));f.rival_offline_ticks=0;return f
func legal(m:SiegeRuneDraftMatch,seat:int,op:String,fields:Dictionary={})->void:
	var msg:=fields.duplicate();msg.op=op;msg.seq=m.next_seq[seat];assert(m.submit(seat,msg).ok)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeRuneDraftMatch.new(data,738)
	var a:=SiegeRuneDraftNetworkArena.new();root.add_child(a);a.size=Vector2(690,650);await process_frame;a.setup_seeded();await process_frame
	assert(a.battle==null and a.terrain.art.resource_path==SiegeRuneDraftTerrain.DRAFT_ART)
	assert(a.terrain.routes[0]==PackedVector2Array(m.boards[0].path))
	assert(a.apply_draft(frame(m,0)) and a.build_hint(Vector2i(2,3)))
	var old:=frame(m,0);var picked:Array[Vector2i]=[];a.cell_pressed.connect(func(p):picked.append(p))
	var touch:=InputEventScreenTouch.new();touch.index=0;touch.position=a.point(Vector2(2,3));touch.pressed=true;a._gui_input(touch);touch.pressed=false;a._gui_input(touch)
	assert(picked==[Vector2i(2,3)])
	legal(m,0,"draft",{"kind":m.boards[0].offers[0]});legal(m,1,"draft",{"kind":m.boards[1].offers[1]})
	var g:=m.boards[0].gold;legal(m,0,"build",{"kind":"spirit","x":picked[0].x,"y":picked[0].y})
	assert(m.boards[0].gold==g-int(data.towers.spirit.cost) and m.boards[1].towers.is_empty())
	assert(a.apply_draft(frame(m,0)) and a.state.towers.size()==1 and a.actors.guardian_texture(a.state.towers[0])!=null)
	assert(not a.build_hint(picked[0]) and float(a.state.towers[0].range)==m.boards[0].guardian_range(m.boards[0].towers[0]))
	legal(m,0,"ready");legal(m,1,"ready");m.advance_tick();assert(a.apply_draft(frame(m,0)))
	var arrow:=false
	for i in range(800):
		m.advance_tick();assert(a.apply_draft(frame(m,0)))
		if not a.state.projectiles.is_empty():arrow=true;break
	assert(arrow and a.actors.diagnostic_prefix=="DRAFT_DUEL" and not a.apply_draft(old))
	var bad:=frame(m,0);bad.rival_gold=123456;assert(not a.apply_draft(bad))
	bad=frame(m,0);bad.towers[0].cell=[0,4];assert(not a.apply_draft(bad))
	a.queue_free();await process_frame
	print("NATIVE_RUNE_DRAFT_NETWORK_ARENA PASS validated authoritative snapshot only, true legal purchase and archer projectile, original geometry, stale/forged render frames refused")
	quit()

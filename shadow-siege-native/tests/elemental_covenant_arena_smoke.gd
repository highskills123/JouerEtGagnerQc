extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeElementalCovenantBattle.new(data,"yuki");assert(b.choose_school("ember"));b.wave=4;assert(b.choose_school("frost"))
	var a:=SiegeElementalCovenantArena.new();root.add_child(a);a.size=Vector2(680,650);await process_frame;a.setup_battle(b);await process_frame
	assert(a.terrain.art.get_width()==1536 and a.terrain.art.get_height()==994 and a.terrain.art.resource_path==SiegeElementalCovenantTerrain.COVENANT_ART)
	assert(a.terrain.routes==[PackedVector2Array(b.path),PackedVector2Array(b.alternate_path)] and a.actors.routes==a.terrain.routes)
	for lane in range(2):
		assert(a.focus_gate(lane));var route:=b.path if lane==0 else b.alternate_path
		assert(a.visible_cell(Vector2i(route[0])))
		for i in range(1,route.size()):assert(route[i].distance_to(route[i-1])==1.0)
	a.set_zoom(0)
	assert(not a.build_hint(Vector2i(2,0)) and not a.build_hint(Vector2i(b.path[0])))
	var picked:Array[Vector2i]=[];a.cell_pressed.connect(func(p):picked.append(p))
	var cell:=Vector2i(11,4);var finger:=InputEventScreenTouch.new();finger.index=0;finger.position=a.point(Vector2(cell));finger.pressed=true;a._gui_input(finger);finger.pressed=false;a._gui_input(finger)
	assert(picked==[cell] and b.place(cell,"flame") and b.place(Vector2i(11,6),"frost") and b.place(Vector2i(12,4),"spirit"))
	assert(b.begin_wave());b.queue.clear();b.spawn("prismoracle",0);var e:Dictionary=b.enemies[0];e.progress=13.0
	b.tower_hit(b.towers[0],e,6.0);b.tower_hit(b.towers[1],e,6.0);a.refresh_battle();await process_frame
	var fx:Array=a.state.effects.filter(func(f):return f.kind=="covenant_link")
	assert(fx.size()==1 and fx[0].school_from=="ember" and fx[0].school_to=="frost" and b.resonance_count==1)
	assert(Vector2(fx[0].target[0],fx[0].target[1]).distance_to(b.point(e))<.001)
	b.hit(e,e.max_hp*.31,1.0,true);b.update_boss(e,.01);a.refresh_battle();await process_frame
	var row:Dictionary=a.state.enemies[0];assert(row.action_pose==1 and a.actors.enemy_texture(row).resource_path.ends_with("crown-prism-oracle-hd-1.webp"))
	b.update_boss(e,2.9);a.refresh_battle();assert(a.state.enemies[0].action_pose==2 and b.oracle_seals_released==1)
	a.queue_free();await process_frame
	print("NATIVE_ELEMENTAL_COVENANT_ARENA PASS original floor, two real connected routes, legal touch, actual two-school link projection, actual original Oracle released pose")
	quit()

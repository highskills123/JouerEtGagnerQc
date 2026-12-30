extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeCrownbreakerBattle.new(data,"yuki")
	var a:=SiegeCrownbreakerArena.new();root.add_child(a);a.size=Vector2(680,650);await process_frame;a.setup_battle(b);await process_frame
	assert(a.terrain.art.resource_path==SiegeCrownbreakerTerrain.CROWN_ART and a.terrain.art.get_width()==1536)
	assert(a.terrain.routes==[PackedVector2Array(b.path)] and a.actors.routes==a.terrain.routes)
	assert(not a.build_hint(Vector2i(4,1)) and not a.build_hint(Vector2i(b.path[0])) and a.build_hint(Vector2i(2,3)))
	var picked:Array[Vector2i]=[];a.cell_pressed.connect(func(p):picked.append(p))
	var pad:=Vector2i(2,3);var finger:=InputEventScreenTouch.new();finger.index=0;finger.position=a.point(Vector2(pad));finger.pressed=true;a._gui_input(finger);finger.pressed=false;a._gui_input(finger)
	assert(picked==[pad] and b.place(pad,"spirit"));a.refresh_battle()
	assert(a.state.towers.size()==1 and a.actors.guardian_texture(a.state.towers[0])!=null)
	assert(a.focus_gate(0) and a.visible_cell(Vector2i(b.path[0])))
	a.set_zoom(0);assert(b.begin_wave())
	var arrow:=false
	for i in range(600):
		b.step(1.0/30.0);a.refresh_battle()
		if not a.state.projectiles.is_empty():arrow=true;break
	assert(arrow)
	# Independent real boss resolver fixtures, not a second full clear.
	var prefixes:=["tempest-king-action-","jade-sovereign-ritual-","archivist-hd-","mirror-manifest-","chronarch-ritual-","crown-prism-oracle-hd-"]
	for i in range(b.BOSSES.size()):
		var fixture:=SiegeCrownbreakerBattle.new(data,"akira")
		fixture.begin_wave();fixture.queue.clear();fixture.spawn(b.BOSSES[i]);var e:Dictionary=fixture.enemies[0]
		fixture.hit(e,e.max_hp*.45,1.0,true);fixture.update_boss(e,.01)
		var row:Dictionary=SiegeLocalCombatProjection.snapshot(fixture).enemies[0]
		assert(row.crown_boss and e.hp>0 and e.boss_phase==1)
		var tex:Texture2D=a.actors.enemy_texture(row)
		assert(tex!=null and tex.resource_path.contains(prefixes[i]))
		if e.type=="empress":
			assert(row.ward_guards==2 and row.action_pose==0)
			fixture.update_boss(e,2.0);row=SiegeLocalCombatProjection.snapshot(fixture).enemies[0]
			assert(row.ward_guards==2 and row.action_pose==-1)
		else:assert(row.charge_left>0)
	a.queue_free();await process_frame
	print("NATIVE_CROWN_ARENA PASS exact painted board, legal touch and live arrow, six actual boss charge projections, manifestation and ward separate")
	quit()

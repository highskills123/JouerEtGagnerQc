extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeCrossroadsBattle.new(data);var a:=SiegeCrossroadsArena.new();root.add_child(a);a.size=Vector2(720,720);a.setup_battle(b);await process_frame;await process_frame
	var t:=a.terrain as SiegeCrossroadsTerrain
	assert(t.art.resource_path==SiegeCrossroadsTerrain.CROSSROADS_ART and a.extent==Vector2i(17,13) and a.tile>0 and a.displayed_route==0)
	assert(t.routes.size()==1 and t.routes[0]==PackedVector2Array(b.path) and t.inactive_edges.size()==17 and a.road==b.path_cells)
	var old_edges:=t.inactive_edges.duplicate();var p:=Vector2i(3,3);var inactive:=Vector2i(3,9)
	assert(not a.build_hint(p) and not a.build_hint(inactive) and a.build_hint(Vector2i(4,4)))
	var preview:=a.coverage_preview(Vector2i(4,4),"spirit");assert(not preview.is_empty() and preview.active==0 and preview.north>preview.south)
	assert(a.coverage_preview(Vector2i(3,3),"spirit").is_empty())
	assert(b.place(Vector2i(4,4),"spirit"));a.refresh_battle();var paid:=b.towers.duplicate(true)
	var gold:=b.gold;var center:=a.point(Vector2(4,4));assert(a.cell_at(center)==Vector2i(4,4))
	var i:=InputEventScreenTouch.new();i.position=center;i.index=0;i.pressed=true;a._gui_input(i);i.pressed=false;a._gui_input(i)
	assert(a.cell_at(center)==Vector2i(4,4) and a.selected==Vector2i(4,4))
	a.set_zoom(1,Vector2(4,4));var camera:=a.focus
	assert(b.switch_route());a.refresh_battle();await process_frame
	assert(a.displayed_route==1 and t.routes[0]==PackedVector2Array(b.path) and t.inactive_edges!=old_edges and a.road==b.path_cells and a.focus==camera and a.zoom_index==1)
	assert(b.towers==paid and b.gold==gold and not a.build_hint(p) and not a.build_hint(inactive))
	var event:=a.current_switch_fx();assert(event.paid and event.side==1 and event.prior==0 and event.serial==1)
	a.switch_fx_seen=false;a.advance_switch_fx(.5);assert(a.current_switch_fx().age==event.age)
	for pulse in range(7):a.switch_fx_seen=true;a.advance_switch_fx(.17)
	assert(a.current_switch_fx().is_empty() and b.gold==gold and b.towers==paid)
	t.ensure_road_surface();assert(t.road_material_for(t.art.resource_path)==SiegeSharedTerrain.ROAD_TIDE and t.road_mesh_routes[0]==PackedVector2Array(b.path) and t.inactive_edges.size()==17)
	assert(b.begin_wave())
	for ticks in range(50):b.step(1.0/30.0)
	a.refresh_battle();assert(a.state.enemies.size()>0 and a.actors.routes[0]==PackedVector2Array(b.path))
	assert(not b.switch_route())
	a.queue_free();await process_frame
	print("NATIVE_CROSSROADS_ARENA PASS actual active road, alternate reserved dashed edges, real paid guardian and zoom preserved on route switch, real spawned foes")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeLegionMatch.new(data,"free",254,6)
	var a:=SiegeLegionArena.new();root.add_child(a);a.size=Vector2(720,900)
	assert(a.setup_legion(SiegeLegionProjection.geometry(m)))
	a.apply_legion(SiegeLegionProjection.snapshot(m,0));await process_frame
	assert(a.camp_background!=null and a.camp_background.get_index()<a.camp_terrains[0].get_index())
	assert(a.camp_terrains[0].get_index()<a.camp_actors[0].get_index() and a.camp_actors[0].get_index()<a.camp_terrains[1].get_index())
	assert(a.camp_terrains[1].get_index()<a.camp_actors[1].get_index())
	assert(a.camp_background.size==a.size)
	for t in a.camp_terrains:
		assert(t.get_script().get_script_method_list().any(func(method):return method.name=="draw_battlefield_surround"))
		assert(t.art!=null and t.board_rect.has_area())
	assert(a.camp_terrains[0].board_rect.end.x<a.camp_terrains[1].board_rect.position.x)
	a.focus_my_square();await process_frame
	assert(a.camp_terrains[0].board_rect.intersects(Rect2(Vector2.ZERO,a.size)))
	assert(not a.camp_terrains[1].board_rect.intersects(Rect2(Vector2.ZERO,a.size)))
	print("LEGION_RENDER_LAYERS PASS one viewport backdrop, two local ground layers and actors; own square view excludes opposing camp; pixel gate on installed emulator remains mandatory")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var found:=find_button(child,caption)
		if found!=null:return found
	return null
func verify_map(l:SiegeRuneDraftLobby,b:SiegeRuneDraftBattle,path:String)->void:
	var p:=l.selection_art
	assert(l.battle==null and p.mouse_filter==Control.MOUSE_FILTER_IGNORE and p.texture.resource_path==path)
	assert(p.extent==b.board_extent() and p.cells.size()==b.path.size())
	assert(l.selection_summary.text=="%d×%d • %d route cells • Eight waves"%[p.extent.x,p.extent.y,p.cells.size()])
	var rect:=p.content_rect();assert(rect.has_area() and Rect2(Vector2.ZERO,p.size).grow(.1).encloses(rect))
	var points:=p.route_points()
	for i in range(points.size()):
		assert(p.cells[i]==Vector2i(b.path[i]) and rect.has_point(points[i]))
		var center:=(points[i]-rect.position)*Vector2(p.extent)/rect.size-Vector2(.5,.5)
		assert(center.distance_to(b.path[i])<.001)
		if i>0:assert(absi(p.cells[i].x-p.cells[i-1].x)+absi(p.cells[i].y-p.cells[i-1].y)==1)
	for i in p.pads:
		assert(rect.has_point(p.cell_point(i)) and not b.path_cells.has(i) and not b.blocked_cells.has(i))
		assert(p.pads[i]==b.spire_pad_kind(i))
	var view:Rect2=l.get_viewport_rect()
	for control in [l.play_button,l.classic_button,l.fusion_button,l.selection_art]:
		assert(view.grow(.1).encloses(control.get_global_rect()))
	assert(b.wave==0 and b.towers.is_empty())
	var target:=l.selection_play_target()
	assert(target.cells==p.cells.size() and target.difficulty==("heroic" if b.heroic else "story") and target.mode==("spire" if b.board_extent().y==16 else ("fusion" if b is SiegeRuneFusionBattle else "draft")) and l.play_button.get_global_rect().has_point(target.center))
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var stable:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	find_button(scene,"RUNE DRAFT").pressed.emit();await process_frame;await process_frame
	var l:SiegeRuneDraftLobby=scene.rune_draft_lobby
	verify_map(l,SiegeRuneDraftBattle.new(l.catalog,738,false),SiegeRuneDraftTerrain.DRAFT_ART)
	assert(l.selection_art.pads.is_empty() and l.private_button.visible)
	l.fusion_button.pressed.emit();await process_frame;await process_frame
	verify_map(l,SiegeRuneFusionBattle.new(l.catalog,738,false,false),SiegeRuneDraftTerrain.FUSION_ART)
	assert(l.selection_art.pads.is_empty() and not l.private_button.visible)
	l.spire_button.pressed.emit();await process_frame;await process_frame
	var b:=SiegeRuneFusionBattle.new(l.catalog,738,false,true)
	verify_map(l,b,SiegeRuneDraftTerrain.SPIRE_ART)
	assert(l.selection_art.pads.size()==4 and l.selection_art.cells.size()==41 and l.selection_art.content_rect().size.y>l.selection_art.content_rect().size.x)
	for cell in SiegeRuneFusionBattle.SPIRE_RANGE_PADS:assert(l.selection_art.pads[cell]=="range")
	for cell in SiegeRuneFusionBattle.SPIRE_SWIFT_PADS:assert(l.selection_art.pads[cell]=="swift")
	l.heroic_button.pressed.emit();await process_frame;await process_frame
	verify_map(l,SiegeRuneFusionBattle.new(l.catalog,738,true,true),SiegeRuneDraftTerrain.SPIRE_ART)
	l.classic_button.pressed.emit();await process_frame;await process_frame
	verify_map(l,SiegeRuneDraftBattle.new(l.catalog,738,true),SiegeRuneDraftTerrain.DRAFT_ART)
	assert(l.selection_art.pads.is_empty() and l.private_button.visible and l.battle==null)
	assert(scene.campaign.export_backup()==stable)
	# Dispatch a real root input to the freshly laid-out selected action.
	var target:=l.selection_play_target()
	var e:=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.global_position=target.center;e.position=target.center;e.pressed=true
	root.push_input(e,true);e.pressed=false;root.push_input(e,true)
	await process_frame;await process_frame
	assert(l.battle!=null and not l.battle is SiegeRuneFusionBattle and l.battle.heroic and l.battle.path.size()==27 and l.selection_play_target().is_empty())
	assert(scene.campaign.export_backup()==stable)
	print("NATIVE_RUNE_MAP_PREVIEW PASS actual %d/%d/%d connected cells, four real spire pads, centered art, real controls and unchanged campaign"%[SiegeRuneDraftBattle.draft_route().size(),SiegeRuneFusionBattle.fusion_route().size(),SiegeRuneFusionBattle.spire_route().size()])
	scene.queue_free();await process_frame;quit()

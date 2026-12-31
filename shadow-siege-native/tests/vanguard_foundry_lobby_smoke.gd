extends SceneTree
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in range(5):await process_frame
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await settle()
	var variant:=SiegeVanguardBoard.FOUNDRY_DUEL
	l.variant_buttons[variant].pressed.emit();await settle()
	assert(l.map_preview.extent==Vector2i(15,19) and l.map_preview.route_cells()==47 and l.map_caption.text.contains("OBSIDIAN FOUNDRY") and l.private_button.disabled and l.map_preview.art.resource_path==SiegeVanguardTerrain.FOUNDRY_DUEL_ART)
	var emitted:Array=[];l.private_requested.connect(func(n,v):emitted.append([n,v]))
	l.private_button.pressed.emit();assert(emitted.is_empty())
	var view:=Rect2(Vector2.ZERO,l.size)
	assert(l.variant_buttons.values().all(func(b):return view.encloses(b.get_global_rect())) and view.encloses(l.play_button.get_global_rect()))
	l.size=Vector2(480,800);await settle()
	var compact:=Rect2(Vector2.ZERO,l.size)
	assert(l.variant_buttons.values().all(func(b):return compact.encloses(b.get_global_rect())) and compact.encloses(l.play_button.get_global_rect()))
	l.size=Vector2(720,1280);await settle()
	l.size_buttons[4].pressed.emit();await settle()
	assert(l.arena_variant=="classic" and l.map_preview.extent==Vector2i(27,27) and not l.variant_row.visible and not l.private_button.disabled)
	l.size_buttons[1].pressed.emit();l.variant_buttons[variant].pressed.emit();l.play_button.pressed.emit();l.set_process(false);await settle()
	assert(l.arena.extent==Vector2i(15,19) and l.arena.terrain.art.resource_path==SiegeVanguardTerrain.FOUNDRY_DUEL_ART and l.arena.terrain.art.get_size()==Vector2(1215,1539))
	assert(l.arena.terrain.shrine_theme=="ember" and l.arena.terrain.road_style_for(SiegeVanguardTerrain.FOUNDRY_DUEL_ART).material==SiegeSharedTerrain.ROAD_EMBER and view.encloses(l.arena.get_global_rect()) and view.encloses(l.ready_button.get_global_rect()))
	var c:Array=l.arena.geometry.routes[0][8]
	l.roster_buttons.ranger.pressed.emit();l.arena.cell_pressed.emit(Vector2i(int(c[0]),int(c[1])))
	assert(l.arena.formation_preview.kind=="ranger" and l.arena.formation_preview.range==2.25 and not l.recruit_button.disabled)
	l.recruit_button.pressed.emit();assert(l.current_frame().gold==475 and l.arena.fighter_at_slot(8).kind=="ranger")
	l.zoom_button.pressed.emit();await settle()
	l.toggle_minimap();await settle()
	assert(l.arena.zoom_index==1 and l.minimap.visible)
	l.request_back();assert(l.arena.zoom_index==0 and not l.minimap.visible and l.current_frame().gold==475)
	l.queue_free();await settle()
	print("NATIVE_FOUNDRY_LOBBY PASS playable new original volcanic portrait map 47 cells, real recruitment, exact route preview, compact native map selector, minimap, zoom, safe private disable")
	quit()

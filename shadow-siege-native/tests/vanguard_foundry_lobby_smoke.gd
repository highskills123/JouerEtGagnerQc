extends SceneTree
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in range(5):await process_frame
func finger(a:SiegeSharedArena,index:int,p:Vector2,pressed:bool)->void:
	var event:=InputEventScreenTouch.new();event.index=index;event.position=p;event.pressed=pressed;a._gui_input(event)
func move(a:SiegeSharedArena,index:int,p:Vector2,delta:Vector2)->void:
	var event:=InputEventScreenDrag.new();event.index=index;event.position=p;event.relative=delta;a._gui_input(event)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await settle()
	var variant:=SiegeVanguardBoard.FOUNDRY_DUEL
	l.variant_buttons[variant].pressed.emit();await settle()
	assert(l.map_preview.extent==Vector2i(15,19) and l.map_preview.route_cells()==47 and l.map_caption.text.contains("OBSIDIAN FOUNDRY") and l.map_caption.text.contains("FOES +30% SPEED") and not l.private_button.disabled and l.map_preview.art.resource_path==SiegeVanguardTerrain.FOUNDRY_DUEL_ART)
	var emitted:Array=[];l.private_requested.connect(func(n,v):emitted.append([n,v]))
	l.private_button.pressed.emit();assert(emitted==[[1,variant]])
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
	assert(l.threat_label.text.contains("HEAT VENTS"))
	var hot:=SiegeVanguardBoard.FOUNDRY_RUSH_CELLS[0];l.arena.cell_pressed.emit(hot)
	assert(l.message_label.text.contains("Foes +30% speed") and l.current_frame().gold==475)
	var a:=l.arena
	var before:=l.current_frame().duplicate(true);var initial:=a.tile;var chosen:=l.selected_slot
	var center:=a.size*.5;var left:=center-Vector2(65,0);var right:=center+Vector2(65,0)
	finger(a,0,left,true);finger(a,1,right,true);move(a,1,right+Vector2(75,0),Vector2(75,0))
	assert(a.zoom_index==1 and a.tile>initial)
	move(a,0,left-Vector2(90,0),Vector2(-90,0));assert(a.zoom_index==2 and a.tile>initial*2)
	finger(a,1,right+Vector2(75,0),false);finger(a,0,left-Vector2(90,0),false)
	assert(l.current_frame()==before and l.selected_slot==chosen)
	var old_focus:=a.focus
	finger(a,2,center,true);move(a,2,center+Vector2(60,50),Vector2(60,50));finger(a,2,center+Vector2(60,50),false)
	assert(a.focus!=old_focus and l.current_frame()==before and l.selected_slot==chosen)
	l.request_back();assert(a.zoom_index==0)
	l.zoom_button.pressed.emit();await settle()
	l.toggle_minimap();await settle()
	assert(l.arena.zoom_index==1 and l.minimap.visible)
	l.request_back();assert(l.arena.zoom_index==0 and not l.minimap.visible and l.current_frame().gold==475)
	l.queue_free();await settle()
	print("NATIVE_FOUNDRY_LOBBY PASS playable new original volcanic portrait map 47 cells, real recruitment, exact route preview, compact native map selector, minimap, zoom, real private route signal and no-spend touch camera")
	quit()

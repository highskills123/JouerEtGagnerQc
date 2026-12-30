extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var found:=find_button(child,caption)
		if found!=null:return found
	return null
func tap(l:SiegeMazeLobby,cell:Vector2i)->void:
	var e:=InputEventScreenTouch.new();e.index=0;e.position=l.arena.point(Vector2(cell));e.pressed=true;l.arena._gui_input(e);e.pressed=false;l.arena._gui_input(e)
func keys(points:Array[Vector2])->Dictionary:
	var out:Dictionary={}
	for i in range(points.size()-1):
		out[SiegeMazeRouteDelta.key(SiegeMazeRouteDelta.edge(points[i],points[i+1]))]=true
	return out
func validate_coverage(l:SiegeMazeLobby,kind:String,at:Vector2i,candidate:Array[Vector2])->void:
	var coverage:=l.arena.route_coverage()
	assert(coverage.kind==kind)
	var range_value:=l.battle.guardian_range({"type":kind,"level":1,"weave":0.0,"cell":at})
	assert(is_equal_approx(coverage.range,range_value))
	var expected:Array[Vector2i]=[]
	for p in candidate:
		if Vector2(at).distance_to(p)<=range_value:expected.append(Vector2i(p))
	assert(coverage.covered==expected and not expected.is_empty())
	assert(l.message_label.text.contains("%d cells in range"%expected.size()))
func verify(l:SiegeMazeLobby,hard:bool)->void:
	if hard:l.difficulty_button.pressed.emit();await process_frame;await process_frame
	assert(l.battle.maze_heroic==hard and l.battle.phase=="build" and l.battle.wave==0)
	var b:=l.battle;var initial_gold:=b.gold;var before:=b.path.duplicate();var old_revision:=b.route_revision
	var view:Rect2=l.get_viewport_rect()
	var initial_center:=l.build_button.get_global_rect().get_center()
	var at:=Vector2i(1,5);var candidate:=b.candidate_route(at)
	assert(candidate.size()>before.size() and l.arena.visible_cell(at))
	tap(l,at);await process_frame;await process_frame
	var d:=l.arena.route_delta()
	assert(d.old_cells==before.size() and d.new_cells==candidate.size() and d.delta==candidate.size()-before.size())
	assert(not d.added.is_empty() and not d.removed.is_empty() and d.retained.size()+d.added.size()==candidate.size()-1 and d.retained.size()+d.removed.size()==before.size()-1)
	var prior_edges:=keys(before);var after_edges:=keys(candidate)
	for e in d.added:assert(after_edges.has(SiegeMazeRouteDelta.key(e)) and not prior_edges.has(SiegeMazeRouteDelta.key(e)))
	for e in d.removed:assert(prior_edges.has(SiegeMazeRouteDelta.key(e)) and not after_edges.has(SiegeMazeRouteDelta.key(e)))
	for e in d.retained:assert(prior_edges.has(SiegeMazeRouteDelta.key(e)) and after_edges.has(SiegeMazeRouteDelta.key(e)))
	assert(b.gold==initial_gold and b.path==before and b.towers.is_empty() and b.route_revision==old_revision)
	assert(l.route_label.text.contains("PREVIEW %d (+%d)"%[candidate.size(),d.delta]) and l.message_label.text.contains("TEAL +%d / RED −%d"%[d.added.size(),d.removed.size()]))
	validate_coverage(l,"blade",at,candidate)
	l.roster_buttons.spirit.pressed.emit();await process_frame;await process_frame
	validate_coverage(l,"spirit",at,candidate)
	assert(l.arena.route_delta()==d and b.gold==initial_gold and b.path==before and not l.build_button.disabled)
	# A route preview never jumps the real Build target out from under
	# the player, even as the two-line caption changes with selected kind.
	assert(view.encloses(l.build_button.get_global_rect()) and l.build_button.get_global_rect().has_point(initial_center))
	var target:=l.build_touch_target()
	assert(target.kind=="spirit" and target.cell==at and target.revision==old_revision and target.count==0 and target.gold==initial_gold and l.build_button.get_global_rect().has_point(target.center))
	var e:=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.global_position=target.center;e.position=target.center;e.pressed=true
	root.push_input(e,true);e.pressed=false;root.push_input(e,true)
	await process_frame;await process_frame
	assert(b.gold==initial_gold-int(l.catalog.towers.spirit.cost) and b.path==candidate and b.route_revision==old_revision+1 and not b.tower_at(at).is_empty())
	assert(l.arena.route_delta().is_empty() and l.arena.route_coverage().is_empty() and not l.message_label.text.contains("TEAL"))
	tap(l,SiegeMazeBattle.GATE);await process_frame
	assert(l.arena.route_delta().is_empty() and l.arena.route_coverage().is_empty() and l.build_button.disabled and b.path==candidate and l.build_touch_target().is_empty())
	assert(l.message_label.text.contains("fixed gate"))
	# Simulated capacity boundary on this isolated test instance only.
	# The production guardian limit remains unchanged in both modes.
	var real_cap:=b.guardian_capacity;b.guardian_capacity=b.towers.size()
	var next_cell:=Vector2i(2,5)
	assert(not b.candidate_route(next_cell).is_empty())
	tap(l,next_cell);await process_frame;await process_frame
	assert(l.arena.purchase_state("spirit")=="capacity" and l.build_button.disabled and l.build_touch_target().is_empty() and l.message_label.text.contains("Guardian limit"))
	assert(not l.arena.route_delta().is_empty() and not l.arena.route_coverage().is_empty())
	b.guardian_capacity=real_cap;l.refresh()
	assert(l.arena.purchase_state("spirit")=="ready" and not l.build_button.disabled)
	# Spend real actually available gold on legal guardians until the
	# next Spirit purchase is unaffordable. No injected currency.
	while b.gold>=int(l.catalog.towers.spirit.cost):
		var legal:=Vector2i(-1,-1)
		for x in range(b.board_extent().x):
			for y in range(b.board_extent().y):
				var c:=Vector2i(x,y)
				if not b.candidate_route(c).is_empty():legal=c;break
			if legal.x>=0:break
		assert(legal.x>=0)
		tap(l,legal);assert(l.arena.purchase_state("spirit")=="ready")
		var prior_gold:=b.gold
		l.build_button.pressed.emit()
		assert(b.gold==prior_gold-int(l.catalog.towers.spirit.cost))
	var gold_left:=b.gold
	var unpaid:=Vector2i(-1,-1)
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var c:=Vector2i(x,y)
			if not b.candidate_route(c).is_empty():unpaid=c;break
		if unpaid.x>=0:break
	assert(unpaid.x>=0)
	tap(l,unpaid);await process_frame;await process_frame
	assert(l.arena.purchase_state("spirit")=="gold" and l.build_button.disabled and l.build_touch_target().is_empty() and b.gold==gold_left and l.message_label.text.contains("Need %d more G"%[int(l.catalog.towers.spirit.cost)-gold_left]))
	assert(not l.arena.route_coverage().is_empty() and not l.arena.route_delta().is_empty())
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var backup:String=scene.campaign.export_backup()
	for hard in [false,true]:
		if not scene.custom_games_open:
			scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
		find_button(scene,"MAZE TD").pressed.emit();await process_frame;await process_frame
		await verify(scene.maze_lobby,hard)
		assert(scene.campaign.export_backup()==backup)
		scene.maze_lobby.request_back();await process_frame;await process_frame
		assert(scene.custom_games_open)
	print("NATIVE_MAZE_ROUTE_DELTA PASS actual changed edges, initial blade/spirit range coverage, stable paid native touch, both difficulties, actual insufficient gold, isolated capacity boundary and unchanged campaign")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;quit()

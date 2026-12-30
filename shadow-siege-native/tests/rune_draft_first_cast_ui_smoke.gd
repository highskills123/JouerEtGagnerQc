extends SceneTree
const SEEDS:Dictionary={"warder":1,"gale":1,"moon":2,"bell":2,"nova":5,"sun":7,"dial":7,"weaver":10}
func _initialize()->void:call_deferred("run")
func tap(l:SiegeRuneDraftLobby,p:Vector2i)->void:
	var touch:=InputEventScreenTouch.new();touch.index=0;touch.position=l.arena.point(Vector2(p));touch.pressed=true;l.arena._gui_input(touch);touch.pressed=false;l.arena._gui_input(touch)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for kind in SEEDS:
		var l:=SiegeRuneDraftLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
		l.seed_entry.text=str(SEEDS[kind]);l.story_button.pressed.emit();l.play_button.pressed.emit();await process_frame;await process_frame
		assert(l.draft_buttons.has(kind));var b:=l.battle;var a:=l.arena.actors as SiegeRuneDraftActors
		l.draft_buttons[kind].pressed.emit();await process_frame
		var p:=l.recommended_cell();assert(p.x>=0)
		var prefix:String="draft-"+str(kind)+"-cast-"
		for pose in range(4):assert(not a.textures.has(prefix+str(pose)))
		var old_gold:=b.gold;tap(l,p);assert(not l.build_button.disabled);l.build_button.pressed.emit()
		assert(b.towers.size()==1 and b.gold==old_gold-int(data.towers[kind].cost))
		for family in a.CAST_FAMILIES:
			for pose in range(4):
				var key:="draft-%s-cast-%d"%[family,pose]
				assert(a.textures.has(key)==(family==kind))
		l.wave_button.pressed.emit();assert(b.phase=="wave")
		var seen:Dictionary={};var actual:=false
		for tick in range(1800):
			l.advance(1.0/30.0)
			var row:Dictionary=l.arena.state.towers[0];seen[int(row.pose)]=true
			for fx in l.arena.state.effects:
				if fx.kind=="draft_"+kind+"_impact":actual=true
			if seen.size()==4 and actual:break
		assert(seen.size()==4 and actual)
		print("DRAFT FIRST WAVE ",kind," seed ",SEEDS[kind]," paid guardian, actual first contact, four genuine phases already cached")
		l.queue_free();await process_frame
	print("NATIVE_RUNE_DRAFT_FIRST_CAST_UI PASS 8 independent legal UI purchases, only selected family warmed during build and all actual first-wave states and effects")
	quit()

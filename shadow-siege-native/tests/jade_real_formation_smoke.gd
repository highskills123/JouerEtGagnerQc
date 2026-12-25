extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var before:String=scene.campaign.export_backup()
	for full in [false,true]:
		scene.start(8,true);await process_frame;scene.field.set_process(false)
		var b=scene.battle;var f=scene.field
		scene.roster_buttons.spirit.pressed.emit()
		var pads:Array=[Vector2i(2,4),Vector2i(2,5),Vector2i(3,5),Vector2i(3,4),Vector2i(3,3),Vector2i(5,3)] if full else [Vector2i(2,4)]
		for cell in pads:
			scene._tile(cell);assert(b.tower_at(cell).type=="spirit")
		if full:
			scene.roster_buttons.frost.pressed.emit()
			scene._tile(Vector2i(0,4));assert(b.tower_at(Vector2i(0,4)).type=="frost")
		assert(b.begin_wave())
		var poses:Dictionary={}
		var healed:=false;var broken:=false
		for i in range(4500):
			for e in b.enemies:
				if e.type=="sovereign" and e.jade_charge>0:poses[f.jade_ritual_pose(e)]=true
			for fx in b.attack_fx:
				if fx.kind=="jade_ritual_heal":healed=true
				if fx.kind=="jade_ritual_break":broken=true
			b.step(1.0/30.0)
			if b.phase!="wave":break
		assert(b.phase=="won")
		if not full:assert(poses.size()==4 and healed and not broken and b.lives==10 and b.jade_rituals_broken==0)
		else:assert(b.lives==15 and b.jade_rituals_broken==2 and broken and not healed)
		assert(scene.campaign.export_backup()==before)
		scene.show_menu();await process_frame
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_JADE_REAL_FORMATION PASS actual UI-selected light vs full formations, four real animation frames plus heal, separate 15/15 two interruptions")
	quit()

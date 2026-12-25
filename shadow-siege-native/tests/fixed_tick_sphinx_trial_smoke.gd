extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	# Use the actual fixed 1/30-second game clock, not a smaller
	# convenient test step. A weak kit previously leaked the Sphinx
	# on the signed emulator even though a 0.025s source test won.
	assert(is_equal_approx(scene.COMBAT_TICK,1.0/30.0))
	var stable:String=scene.campaign.export_backup()
	scene.start(29,true);await process_frame
	var b=scene.battle;var f=scene.field
	assert(b.sell(Vector2i(2,2)))
	for cell in [Vector2i(2,4),Vector2i(2,2),Vector2i(4,4),Vector2i(7,6),Vector2i(8,5),Vector2i(9,3)]:
		assert(b.place(cell,"spirit"))
	assert(b.begin_wave())
	var poses:Dictionary={}
	var actual_defeat:=false
	for i in range(12000):
		b.step(scene.COMBAT_TICK)
		for e in b.enemies:
			if e.type=="sphinx" and e.sphinx_charge>0:
				var pose:int=f.sphinx_charge_pose(e)
				poses[pose]=true
		for ghost in b.defeat_fx:
			if ghost.boss and ghost.type=="sphinx":
				actual_defeat=true
				assert(f.BOSS_DEFEAT_SHOCKWAVE.get_width()==768)
		if b.phase!="wave":break
	assert(b.phase=="won" and b.lives==15 and b.sphinx_wards_raised==2 and actual_defeat and poses.size()==4)
	assert(scene.campaign.export_backup()==stable)
	print("NATIVE_FIXED_TICK_SPHINX PASS same actual game clock and lawful Android-proven formation, two real wards, genuine boss death, 15/15")
	quit()

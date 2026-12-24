extends SceneTree
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var raw=FileAccess.get_file_as_string("res://tests/fixtures/v650-prism-prep.json")
	var cp=CP.new("user://prism-prior.json")
	assert(cp.import_checkpoint(raw,scene.catalog,1).is_empty())
	var b=cp.restore_checkpoint(scene.catalog,1)
	assert(b.gold==145 and b.towers.size()==1 and b.towers[0].type=="prism" and b.hero_cell==Vector2(9,1))
	var t:Dictionary=b.towers[0]
	var frames:Dictionary={0:true}
	var beams=0
	assert(b.begin_wave())
	for i in range(240):
		b.step(.05)
		frames[b.prism_pose(t)]=true
		if not b.prism_pulse(t).is_empty():beams+=1
		if b.phase!="wave":break
	assert(frames.size()==4 and beams>0 and b.kills>0)
	assert(cp.discard())
	print("NATIVE_PRISM_PRIOR_PREP PASS all four genuine attack poses and actual beam kills from exact previous preparation")
	quit()

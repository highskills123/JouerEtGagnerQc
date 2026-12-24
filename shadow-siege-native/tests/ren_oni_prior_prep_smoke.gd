extends SceneTree
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var raw=FileAccess.get_file_as_string("res://tests/fixtures/v660-ren-oni-prep.json")
	var cp=CP.new("user://ren-oni-prior.json")
	assert(cp.import_checkpoint(raw,scene.catalog,1).is_empty())
	var b=cp.restore_checkpoint(scene.catalog,1)
	assert(b.wave==2 and b.kills==16 and b.lives==15 and b.gold==302 and b.hero_id=="ren")
	scene.start(0,false,false,b);await process_frame
	var ren_frames:Dictionary={0:true}
	var oni_frames:Dictionary={}
	assert(b.begin_wave())
	for i in range(400):
		b.step(.05)
		ren_frames[b.ren_pose()]=true
		for e in b.enemies:
			if e.type=="armor":oni_frames[scene.field.enemy_walk_frame(e)]=true
		if b.phase!="wave":break
	assert(ren_frames.size()==4 and oni_frames.size()==4)
	assert(b.kills>16)
	assert(cp.discard())
	print("NATIVE_REN_ONI_PRIOR_PREP PASS exact earned two-wave old preparation, all four Ren strikes and Oni gait frames in actual third wave")
	quit()

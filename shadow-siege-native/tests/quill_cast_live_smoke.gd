extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(data,14,"normal","ren");b.configure_forbidden_archive_trial()
	var cell:=Vector2i(2,0)
	var tower:Dictionary=b.tower_at(cell)
	assert(tower.type=="quill" and b.quill_pose(tower)==0 and b.begin_wave())
	var poses:Dictionary={};var real_mark:=false;var marked_enemy:=false
	for i in range(3000):
		b.step(1.0/30.0)
		poses[b.quill_pose(tower)]=true
		var pulse:=b.quill_pulse(tower)
		if not pulse.is_empty():
			assert(int(pulse.guardian_id)==int(tower.id) and pulse.origin==Vector2(cell) and pulse.kind=="quill_cast")
			if pulse.radius>0:real_mark=true
		for e in b.enemies:
			if e.quill_time>0:marked_enemy=true
		if poses.size()==4 and real_mark and marked_enemy and not pulse.is_empty():break
	assert(poses.size()==4 and real_mark and marked_enemy and not b.quill_pulse(tower).is_empty())
	# A real sale/redeployment cannot inherit the previous guardian's cast.
	var old_id:int=tower.id
	assert(b.sell(cell) and b.place(cell,"quill"))
	var new_t:Dictionary=b.tower_at(cell)
	assert(new_t.id!=old_id and b.quill_pulse(new_t).is_empty())
	print("NATIVE_QUILL_CAST_LIVE PASS real Forbidden Archive marks, four true cast phases and no stale cast on replacement")
	quit()

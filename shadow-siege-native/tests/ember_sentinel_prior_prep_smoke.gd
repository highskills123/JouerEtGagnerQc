extends SceneTree
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var progress=FileAccess.get_file_as_string("res://tests/fixtures/v670-ember-sentinel-campaign.json")
	scene.show_backup();scene.backup_text.text=progress;scene.restore_backup()
	var raw=FileAccess.get_file_as_string("res://tests/fixtures/v670-ember-sentinel-prep.json")
	var cp=CP.new("user://ember-sentinel-prior.json")
	assert(cp.import_checkpoint(raw,scene.catalog,scene.campaign.unlocked).is_empty())
	var b=cp.restore_checkpoint(scene.catalog,scene.campaign.unlocked)
	assert(b.wave==4 and b.kills==40 and b.lives==15 and b.gold==553 and b.hero_id=="akira")
	scene.start(0,false,false,b);await process_frame
	assert(b.hero_skin_id=="ember")
	var sword_frames:Dictionary={}
	var shield_frames:Dictionary={}
	var shatter:=false
	assert(b.begin_wave())
	for i in range(700):
		b.step(.05)
		var frame:int=b.swing_frame()
		if frame>=0:
			sword_frames[frame]=true
			assert(scene.field.hero_attack_texture().resource_path.ends_with("akira-ember-swing-%d.webp" % frame))
		for e in b.enemies:
			if e.type=="shield":shield_frames[scene.field.enemy_walk_frame(e)]=true
		if b.attack_fx.any(func(f):return f.kind=="shield_break"):shatter=true
		if b.phase!="wave":break
	assert(sword_frames.size()==4 and shield_frames.size()==4 and shatter)
	assert(b.kills>40 and cp.discard())
	print("NATIVE_EMBER_SENTINEL_PRIOR_PREP PASS four real costume attack poses, four live Sentinel walk frames and true shield break on actual earned fifth wave")
	quit()

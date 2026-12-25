extends SceneTree
func _initialize()->void:call_deferred("run")
func touch(f:Control,p:Vector2,pressed:bool)->void:
	var event:=InputEventScreenTouch.new()
	event.index=0;event.pressed=pressed;event.position=p
	f._gui_input(event)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://v810-transfer-%d.json" % Time.get_ticks_usec()
	scene.campaign=load("res://scripts/campaign.gd").new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	var progress:=FileAccess.get_file_as_string("res://tests/fixtures/v810-moon-campaign.json")
	var prep:=FileAccess.get_file_as_string("res://tests/fixtures/v810-moon-prep.json")
	scene.show_backup();scene.backup_text.text=progress;scene.restore_backup()
	assert(scene.campaign.total_stars()==75 and scene.campaign.unlocked==25)
	var stable:String=scene.campaign.export_backup()
	scene.battle_backup_button.pressed.emit();await process_frame
	scene.battle_backup_text.text=prep;scene.restore_battle_backup()
	assert(scene.battle_backup_notice.text=="Battle preparation restored and saved.")
	var snapshot:String=scene.checkpoint.export_checkpoint(scene.catalog,25)
	assert(JSON.parse_string(snapshot)==JSON.parse_string(prep))
	scene.battle_backup_text.text="{}";scene.restore_battle_backup()
	assert("preserved" in scene.battle_backup_notice.text and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	scene.show_menu();scene.home_play.pressed.emit();await process_frame;await process_frame
	var b=scene.battle;var f=scene.field
	assert(b.hero_id=="akira" and b.hero_skin_id=="moon" and b.guardian_skin_id=="moon" and b.gold==120 and b.towers.size()==1)
	assert(b.towers[0].type=="spirit" and f.guardian_texture("spirit")==f.PAINTED_SPIRIT_MOON)
	var before:Vector2=scene.field_view.size
	scene.zoom_button.pressed.emit();await process_frame;await process_frame
	assert(scene.field_view.size.y>before.y+30 and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	scene.set_process(false)
	scene.launch.pressed.emit()
	var seen:Dictionary={}
	var projectile:bool=false
	var impact:bool=false
	var t:Dictionary=b.towers[0]
	for i in range(800):
		b.step(.025)
		var frame:int=b.archer_frame(t.id)
		if frame>=0:
			seen[frame]=true
			assert(f.guardian_attack_texture(t).resource_path.ends_with("spirit-moon-draw-"+str(frame)+".webp"))
		for arrow in b.arrows:
			if f.arrow_projectile_texture(arrow.source)==f.MOON_ARROW_ART:projectile=true
		if b.attack_fx.any(func(fx):return fx.kind=="arrow_impact" and fx.color==Color("#b6dfff")):impact=true
		if seen.size()==4 and projectile and impact and not b.skill_target_counts().is_empty():break
		if b.phase!="wave":break
	assert(seen.size()==4 and projectile and impact)
	assert(b.phase=="wave" and not b.skill_target_counts().is_empty())
	scene.skill_button.pressed.emit()
	var counts:Dictionary=b.skill_target_counts()
	var best:=Vector2i(-1,-1)
	for c in counts:
		var center:Vector2=f.center(Vector2(c))
		if f.combat_visible_region().has_point(center):
			if best.x<0 or int(counts[c])>int(counts[best]):best=c
	assert(best.x>=0)
	var p:Vector2=f.center(Vector2(best))
	touch(f,p,true)
	assert(f.skill_preview_count()==int(counts[best]) and b.skill_cd==0.0)
	touch(f,p,false)
	assert(b.skill_cd>0 and b.attack_fx.any(func(fx):return fx.get("hero_spell","")=="akira" and int(fx.hit_total)==int(counts[best])))
	assert(scene.campaign.export_backup()==stable and scene.checkpoint.export_checkpoint(scene.catalog,25)==snapshot)
	assert(scene.checkpoint.discard())
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_V810_TRANSFER PASS exact old earned Moon gear, real Moon archer poses/arrow/impact, larger camera and actual release-only skill contact count")
	quit()

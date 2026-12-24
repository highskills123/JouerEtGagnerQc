extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var base:="user://v540-transfer-%d.json" % Time.get_ticks_usec()
	var campaign_script=load("res://scripts/campaign.gd")
	var exact:=FileAccess.get_file_as_string("res://tests/fixtures/v540-campaign.json")
	scene.campaign=campaign_script.new(25,base)
	var checkpoint_base:=base+"-battle"
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(checkpoint_base)
	assert(not scene.checkpoint.exists())
	var survival_before:int=scene.survival_record.best
	var training_before:int=scene.mirror_journal.clears
	var astral_before:int=scene.astral_journal.clears
	var moonwatch_before:int=scene.moonwatch_journal.clears
	var clockwork_before:int=scene.clockwork_journal.clears
	scene.show_backup();await process_frame
	scene.backup_text.text=exact;scene.restore_backup()
	assert(scene.backup_notice.text=="Campaign restored and saved.")
	assert(scene.campaign.total_stars()==63 and scene.campaign.unlocked==25)
	assert(scene.campaign.hero_skin=="moon" and scene.campaign.guardian_skin=="ember")
	assert(scene.campaign.skin_available("frostspire") and scene.campaign.skin_available("solar"))
	var stable:String=scene.campaign.export_backup()
	scene.backup_text.text='{"schema":1,"records":{"0":1}}'
	scene.restore_backup()
	assert("Existing campaign preserved" in scene.backup_notice.text and scene.campaign.export_backup()==stable)
	scene.show_menu();scene.home_play.pressed.emit();await process_frame
	assert(scene.realm_index==24 and scene.battle.hero_tint==scene.campaign.skin_color("moon") and scene.battle.guardian_tint==scene.campaign.skin_color("ember"))
	assert(scene.battle.hero_skin_id=="moon" and scene.battle.guardian_skin_id=="ember")
	assert(scene.checkpoint.exists() and scene.checkpoint.restore_checkpoint(scene.catalog,25).wave==0)
	assert(scene.field.hero_texture()==scene.hero_portrait("akira","moon"))
	assert(scene.field.guardian_texture("blade")==scene.guardian_portrait("blade","ember") and scene.roster_buttons.blade.icon==scene.guardian_portrait("blade","ember"))
	assert(campaign_script.new(25,base).export_backup()==stable)
	assert(scene.survival_record.best==survival_before and scene.mirror_journal.clears==training_before and scene.astral_journal.clears==astral_before and scene.moonwatch_journal.clears==moonwatch_before and scene.clockwork_journal.clears==clockwork_before and scene.test_store.token_balance==0)
	assert(scene.checkpoint.discard())
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(base+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(base+suffix))
	print("NATIVE_V540_TRANSFER PASS exact V540 fixture, 63 stars, 2 equipped skins, live realm 25, refuse overwrite")
	quit()

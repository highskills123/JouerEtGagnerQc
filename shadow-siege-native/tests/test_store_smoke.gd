extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var before:String=scene.campaign.export_backup()
	scene.show_collection();scene.test_store_button.pressed.emit()
	assert(scene.demo_buy.disabled and scene.demo_complete.disabled and scene.demo_try.disabled)
	scene.demo_start.pressed.emit()
	var ticket:int=scene.demo_ticket
	assert(ticket>0 and scene.demo_start.disabled)
	scene.demo_cancel.pressed.emit()
	assert(scene.test_store.token_balance==0 and not scene.test_store.finish_demo_ad(ticket,true))
	for i in range(2):
		scene.demo_start.pressed.emit()
		ticket=scene.demo_ticket
		scene.demo_complete.pressed.emit()
		assert(not scene.test_store.finish_demo_ad(ticket,true))
	assert(scene.test_store.token_balance==40 and not scene.demo_buy.disabled)
	scene.demo_buy.pressed.emit();assert(scene.test_store.owned and scene.test_store.token_balance==0)
	assert(scene.demo_buy.disabled and not scene.test_store.purchase_preview())
	assert(scene.campaign.export_backup()==before)
	assert(not scene.demo_try.disabled)
	scene.demo_try.pressed.emit();await process_frame
	assert(scene.sandbox_preview and scene.battle.hero_id=="akira" and scene.battle.hero_skin_id=="solar")
	assert(scene.field.hero_texture()==scene.hero_portrait("akira","solar") and scene.campaign.export_backup()==before and not scene.checkpoint.exists())
	assert(scene.battle.begin_wave())
	for i in range(6000):
		scene.battle.step(0.05)
		if scene.battle.phase!="wave":break
	assert(scene.battle.phase=="won" and "SANDBOX" in scene.title_label.text and scene.campaign.export_backup()==before and not scene.checkpoint.exists())
	print("NATIVE_TEST_STORE PASS explicit sandbox simulation, cancellation, idempotent reward, test purchase, campaign unchanged")
	quit()

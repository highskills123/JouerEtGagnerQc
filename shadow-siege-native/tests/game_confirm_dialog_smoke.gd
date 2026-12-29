extends SceneTree
func _initialize()->void:call_deferred("run")
func settled()->void:
	await process_frame
	await process_frame
	await process_frame
func dialog_in(scene:Control)->SiegeConfirmDialog:
	for child in scene.get_children():
		if child is SiegeConfirmDialog and child.visible:return child
	return null
func check_bounds(scene:Control,dialog:SiegeConfirmDialog)->void:
	var bounds:=Rect2(Vector2.ZERO,scene.get_viewport_rect().size)
	assert(dialog!=null and bounds.encloses(dialog.card.get_global_rect()))
	assert(bounds.encloses(dialog.get_ok_button().get_global_rect()))
	assert(bounds.encloses(dialog.get_cancel_button().get_global_rect()))
	assert(dialog.get_cancel_button().has_focus())
	assert(dialog.get_ok_button().get_global_rect().position.x>dialog.get_cancel_button().get_global_rect().position.x)
	assert(dialog.get_ok_button().size.y>=64 and dialog.get_cancel_button().size.y>=64)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await settled()
	scene.start(0);scene.field.set_process(false);await settled()
	var b=scene.battle
	scene._tile(Vector2i(1,1))
	var gold:int=b.gold
	scene.confirm_sale();await settled()
	var sale:=dialog_in(scene)
	check_bounds(scene,sale)
	assert(sale.get_cancel_button().text=="KEEP" and sale.get_ok_button().text=="SELL" and scene.paused)
	sale.get_cancel_button().pressed.emit();await settled()
	assert(b.gold==gold and b.towers.size()==1 and not scene.paused)
	scene.confirm_leave();await settled()
	var leave:=dialog_in(scene);check_bounds(scene,leave)
	assert(leave.get_cancel_button().text=="STAY" and leave.get_ok_button().text=="LEAVE" and scene.paused)
	scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await settled()
	assert(scene.battle==b and not scene.paused and dialog_in(scene)==null)
	scene.request_campaign_start(0);await settled()
	var replace:=dialog_in(scene);check_bounds(scene,replace)
	assert(replace.get_cancel_button().text=="KEEP SAVE" and replace.get_ok_button().text=="REPLACE")
	replace.get_cancel_button().pressed.emit();await settled()
	assert(scene.battle==b and scene.checkpoint.exists())
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_GAME_CONFIRM_DIALOG PASS three game-native confirmations, bounds, safe focus, real button cancellation, Android Back and preserved formation")
	quit()

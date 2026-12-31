extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeLegionLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280)
	for i in range(5):await process_frame
	var view:=Rect2(Vector2.ZERO,l.size)
	assert(view.encloses(l.guide_button.get_global_rect()) and view.encloses(l.play_button.get_global_rect()) and view.encloses(l.private_button.get_global_rect()))
	l.guide_button.pressed.emit();await process_frame
	assert(l.guide_dialog.visible and l.guide_dialog.dialog_text.contains("Four build squares per camp") and l.guide_dialog.dialog_text.contains("Random 5") and l.guide_dialog.dialog_text.contains("SEND ENEMIES") and l.guide_dialog.dialog_text.contains("FULL MAP"))
	assert(l.practice==null);assert(l.guide_dialog.cancel_key(true) and l.guide_dialog.visible);l.request_back();assert(not l.guide_dialog.visible and l.practice==null)
	assert(not l.guide_dialog.cancel_key(true))
	l.size_buttons[1].pressed.emit();l.mode_buttons.free.pressed.emit()
	l.guide_button.pressed.emit();await process_frame
	assert(l.guide_dialog.dialog_text.contains("One build square") and l.guide_dialog.dialog_text.contains("all 12 original fighters"))
	assert(l.guide_dialog.cancel_key(true) and l.guide_dialog.visible);l.request_back();assert(not l.guide_dialog.visible and l.practice==null)
	l.guide_button.pressed.emit();await process_frame
	l.guide_dialog.get_ok_button().pressed.emit();assert(not l.guide_dialog.visible)
	l.guide_button.pressed.emit();await process_frame
	assert(l.guide_dialog.cancel_key(false) and not l.guide_dialog.visible)
	l.length_buttons[6].pressed.emit();l.start(19);l.set_process(false)
	for i in range(4):await process_frame
	assert(l.hud.text.begins_with("PREP 1/6") and l.frame.gold==600)
	l.ready_button.pressed.emit()
	for i in range(250):
		l.practice.advance(1.0/30.0)
		if l.practice.game.phase=="wave":break
	l.refresh();assert(l.hud.text.begins_with("FIGHT 1/6"))
	l.queue_free();await process_frame
	print("LEGION_BEGINNER_GUIDE PASS actual optional native guide for both sizes and drafts, no match/expense, visible phase/countdown in true combat")
	quit()

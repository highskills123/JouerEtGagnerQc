extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeVanguardLobby.new()
	l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
	l.variant_buttons[SiegeVanguardBoard.PORTRAIT_DUEL].pressed.emit()
	l.play_button.pressed.emit();await process_frame;await process_frame
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(l.arena.geometry.support_roster and l.roster_page_button.visible and view.encloses(l.roster_page_button.get_global_rect()))
	assert(not l.roster_buttons.dawnkeeper.visible and l.roster_buttons.bulwark.visible)
	var original:Rect2=l.roster_buttons.bulwark.get_global_rect()
	l.roster_page_button.pressed.emit();await process_frame;await process_frame
	assert(l.roster_page==1 and l.roster_buttons.dawnkeeper.visible and not l.roster_buttons.bulwark.visible and view.encloses(l.roster_buttons.dawnkeeper.get_global_rect()))
	assert(l.role_detail_label.text.contains("HEAL 45") and l.role_detail_label.text.contains("190 HP"))
	var cell:Array=l.arena.geometry.routes[0][7]
	l.arena.cell_pressed.emit(Vector2i(int(cell[0]),int(cell[1])))
	assert(l.arena.formation_preview.kind=="dawnkeeper" and is_equal_approx(l.arena.formation_preview.range,2.05))
	assert(l.current_frame().gold==600 and not l.recruit_button.disabled)
	l.recruit_button.pressed.emit()
	assert(l.current_frame().gold==440 and l.current_frame().vanguard.owned==1 and l.arena.fighter_at_slot(7).kind=="dawnkeeper")
	var actors:=l.arena.actors as SiegeVanguardActors
	var art:=actors.role_frame("dawnkeeper","idle",-1) as AtlasTexture
	assert(art.atlas.resource_path=="res://assets/vanguard-dawnkeeper-atlas.webp" and art.atlas.get_width()==1536 and art.atlas.get_height()==1536)
	var image:=art.atlas.get_image()
	var hashes:Dictionary={}
	for index in range(9):
		var region:=Rect2i((index%3)*512,floori(float(index)/3.0)*512,512,512)
		var pose:=image.get_region(region)
		var lo:=Vector2i(512,512);var hi:=Vector2i.ZERO
		for y in range(512):
			for x in range(512):
				if pose.get_pixel(x,y).a<=64.0/255.0:continue
				lo=Vector2i(mini(lo.x,x),mini(lo.y,y));hi=Vector2i(maxi(hi.x,x),maxi(hi.y,y))
		assert(hi.x-lo.x>150 and hi.y-lo.y>350 and hi.y>=445 and hi.y<=452)
		hashes[pose.get_data().hex_encode().sha256_text()]=true
	assert(hashes.size()==9)
	l.roster_page_button.pressed.emit();await process_frame;await process_frame
	assert(l.roster_buttons.bulwark.visible and l.roster_buttons.bulwark.get_global_rect()==original and not l.roster_buttons.dawnkeeper.visible)
	assert(view.encloses(l.ready_button.get_global_rect()) and view.encloses(l.arena.get_global_rect()))
	l.queue_free();await process_frame
	print("DAWNKEEPER LOBBY PASS actual accessible support page, original 9 distinct foot-aligned poses, exact paid native recruitment, range and original frontline restored")
	quit()

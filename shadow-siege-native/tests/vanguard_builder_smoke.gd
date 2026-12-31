extends SceneTree
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in range(5):await process_frame
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await settle();l.size_buttons[4].pressed.emit();l.play_button.pressed.emit();l.set_process(false);await settle()
	var a:=l.arena;a.set_process(false)
	assert(a.builder_available() and a.builder_pose()==0 and a.builder_progress==4.0 and a.builder_art.resource_path==SiegeVanguardArena.BUILDER_ART)
	var before:=l.current_frame().duplicate(true);var slot:int=8
	var c:Array=a.geometry.routes[0][slot];l.roster_buttons.ranger.pressed.emit();a.cell_pressed.emit(Vector2i(int(c[0]),int(c[1])))
	assert(a.builder_target==slot and a.builder_pose() in [1,2] and l.current_frame()==before)
	a.advance_builder(.20);assert(a.builder_progress>4.0 and a.builder_progress<float(slot) and l.current_frame()==before)
	a.advance_builder(.25);assert(is_equal_approx(a.builder_progress,float(slot)) and a.builder_pose()==0 and l.current_frame()==before)
	assert(l.recruit_button.text=="BUILD 125 G")
	l.recruit_button.pressed.emit();assert(l.current_frame().gold==475 and l.arena.fighter_at_slot(slot).kind=="ranger" and a.builder_pending_slot==slot)
	a.advance_builder(.04);assert(a.builder_pose()==3 and a.builder_pending_slot==-1)
	a.advance_builder(.7);assert(a.builder_pose()==0 and l.current_frame().gold==475)
	# Selecting a legal second slot, or an allied gate, is not a purchase.
	var slot2:int=10;var c2:Array=a.geometry.routes[0][slot2];a.cell_pressed.emit(Vector2i(int(c2[0]),int(c2[1])))
	assert(a.builder_target==slot2 and l.current_frame().gold==475)
	var enemy_cell:Array=a.geometry.routes[1][4];a.cell_pressed.emit(Vector2i(int(enemy_cell[0]),int(enemy_cell[1])))
	assert(l.selected_slot==-1 and a.builder_target==slot2 and l.current_frame().gold==475)
	l.ready_button.pressed.emit();assert(not a.builder_available())
	for i in range(200):
		l.advance(1.0/30.0)
		if l.current_frame().phase=="wave":break
	assert(l.current_frame().phase=="wave" and not a.builder_available())
	var im:=a.builder_art.get_image();assert(im.get_width()==1024 and im.get_height()==1024)
	var hashes:Dictionary={}
	for i in range(4):
		var pose:=im.get_region(Rect2i((i%2)*512,floori(float(i)/2.0)*512,512,512))
		var lo:=Vector2i(512,512);var hi:=Vector2i.ZERO
		for y in range(512):
			for x in range(512):
				if pose.get_pixel(x,y).a<.25:continue
				lo=Vector2i(mini(lo.x,x),mini(lo.y,y));hi=Vector2i(maxi(hi.x,x),maxi(hi.y,y))
		assert(hi.y>=455 and hi.y<=462 and hi.y-lo.y>=335 and hi.x-lo.x>200)
		hashes[pose.get_data().hex_encode().sha256_text()]=true
	assert(hashes.size()==4)
	var prefix:="res://art_masters/vanguard-builder-atlas-"
	var meta:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(prefix+"source.json"))
	assert(meta.master_is_upscaled and FileAccess.get_sha256(prefix+"source.png")==meta.source_sha256 and FileAccess.get_sha256(SiegeVanguardArena.BUILDER_ART)==meta.runtime_sha256 and FileAccess.get_sha256(prefix+"master-4k.webp")==meta.master_sha256)
	assert(Image.load_from_file(prefix+"master-4k.webp").get_size()==Vector2i(4096,4096))
	l.queue_free();await settle()
	print("NATIVE_VANGUARD_BUILDER PASS actual four transparent builder poses; legal own placement tap moves local builder without spend; hammer after actual accepted paid recruit; no fight or teammate selection")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func visible(l:Control)->Dictionary:
	var out:Dictionary={}
	for id in l.roster_buttons:
		if l.roster.get_global_rect().encloses(l.roster_buttons[id].get_global_rect()):out[id]=true
	return out
func check(l:Control)->void:
	var roster:ScrollContainer=l.roster
	var seen:Dictionary={};var reverse:Dictionary={}
	for i in range(30):
		await process_frame
		seen.merge(visible(l),true)
		var old:=roster.scroll_horizontal;l.roster_next.pressed.emit();await process_frame
		if old==roster.scroll_horizontal:break
	var forward:=visible(l);seen.merge(forward,true)
	assert(seen.size()==l.roster_buttons.size(),str(seen.keys()))
	for i in range(30):
		await process_frame
		reverse.merge(visible(l),true)
		var old:=roster.scroll_horizontal;l.roster_prev.pressed.emit();await process_frame
		if old==roster.scroll_horizontal:break
	reverse.merge(visible(l),true)
	assert(reverse.size()==l.roster_buttons.size() and roster.scroll_horizontal==0,str(reverse.keys()))
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for type in [SiegeAbyssalLobby,SiegeCrownbreakerLobby]:
		var l:Control=type.new();l.setup(data);root.add_child(l);l.size=Vector2(680,1200);await process_frame;l.start_battle();await process_frame;await process_frame
		await check(l)
		assert(l.roster_buttons.has("flame"));l.queue_free();await process_frame
	print("NATIVE_CUSTOM_ROSTER_PAGE PASS every actual Abyssal and Crown guardian fully revealed forward and backward, no skipped fourth card")
	quit()

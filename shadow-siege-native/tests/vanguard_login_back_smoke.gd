extends SceneTree
var backs:=0
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeVanguardNetworkLobby.new();l.setup_network(data,1,9084,"user://vanguard-login-back.json");root.add_child(l);l.size=Vector2(720,1280);await process_frame
	l.back_requested.connect(func():backs+=1)
	l.profile_field.grab_focus();await process_frame;assert(l.profile_field.has_focus())
	l.profile_field.text="AndroidVanguard";l.request_back();await process_frame
	assert(backs==0 and l.profile_field.text=="AndroidVanguard" and not l.profile_field.has_focus() and not l.active)
	l.profile_field.grab_focus();await process_frame;l.profile_field.text_submitted.emit(l.profile_field.text);await process_frame
	assert(backs==0 and not l.profile_field.has_focus() and l.profile_field.text.length()==15)
	l.room_field.grab_focus();await process_frame;assert(l.room_field.has_focus())
	l.room_field.text="VANGUARD";l.request_back();assert(backs==0 and not l.room_field.has_focus())
	l.request_back();assert(backs==1)
	l.queue_free();await process_frame
	print("NATIVE_VANGUARD_LOGIN_BACK PASS focused name or room Back closes text entry before leaving, Enter preserves exact text and releases focus")
	quit()

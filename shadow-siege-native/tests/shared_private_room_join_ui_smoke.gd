extends SceneTree
var server:SiegeSharedLabServer
var hosts:Array[SiegeSharedLobby]=[]
func _initialize()->void:call_deferred("run")
func pump()->void:
	server.poll_network()
	for l in hosts:l.client.poll()
	server.advance_tick();OS.delay_msec(1);await process_frame
func until(check:Callable,limit:int=2200)->void:
	for i in range(limit):
		await pump()
		if check.call():return
	assert(false,"native invite join state missing")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeSharedLabServer.new(data,SiegeRankedLadder.new("user://room-join-ladder.json"));assert(server.start(0)==OK)
	for i in range(2):
		var l:=SiegeSharedLobby.new();l.setup(data,server.port(),"user://join-ui-%d.json"%i);hosts.append(l);root.add_child(l);l.size=Vector2(720,1280);await process_frame;l.connect_button.pressed.emit()
	await until(func():return hosts.all(func(l):return l.client.connected))
	for i in range(2):
		hosts[i].name_field.text="Join UI %d"%i;hosts[i].register_button.pressed.emit()
	await until(func():return hosts.all(func(l):return l.client.shared_enabled))
	for l in hosts:l.room_button.pressed.emit()
	await process_frame;await process_frame
	var host:=hosts[0];var joiner:=hosts[1]
	host.room_create_buttons["2"].pressed.emit();await until(func():return not host.client.private_room.is_empty())
	var code:String=host.client.private_room.code
	var viewport:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(viewport.encloses(joiner.room_code_entry.get_global_rect()) and viewport.encloses(joiner.room_join_button.get_global_rect()))
	joiner.room_code_entry.text="invalid";joiner.room_join_button.pressed.emit()
	assert(joiner.status_label.text.contains("valid eight-character") and joiner.client.private_room.is_empty())
	joiner.room_code_entry.text=code.to_lower();joiner.room_join_button.pressed.emit()
	await until(func():return not joiner.client.private_room.is_empty() and host.client.private_room.members.any(func(m):return m.name=="Join UI 1"))
	assert(joiner.client.private_room.code==code and joiner.room_start_button.disabled and joiner.room_member_labels.any(func(l):return l.text.contains("Join UI 0") and l.text.contains("HOST")))
	joiner.room_team_buttons[0].pressed.emit();await until(func():return joiner.client.private_room.members.any(func(m):return m.you and int(m.team)==0))
	joiner.room_leave_button.pressed.emit();await until(func():return joiner.client.private_room.is_empty() and host.client.private_room.members.filter(func(m):return not str(m.name).is_empty()).size()==1)
	assert(joiner.private_view and is_instance_valid(joiner.room_code_entry))
	host.request_back();await until(func():return host.client.private_room.is_empty() and not host.private_view and server.private_rooms.is_empty())
	for l in hosts:l.client.close();l.queue_free()
	await process_frame;server.stop()
	print("NATIVE_SHARED_PRIVATE_ROOM_JOIN_UI PASS actual two native authenticated lobbies, invalid code, case-normalized join, team move, leave and host back")
	quit()

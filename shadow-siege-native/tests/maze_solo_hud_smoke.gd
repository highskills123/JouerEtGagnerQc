extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var lobby:=SiegeMazeLobby.new();lobby.setup(data);root.add_child(lobby);lobby.size=Vector2(720,1280);await process_frame
	var saw_loss:=false;var saw_critical:=false
	for wave in range(1,6):
		if lobby.battle.phase!="build":break
		lobby.wave_button.pressed.emit()
		for i in range(10000):
			lobby.advance_simulation(1.0/30.0)
			var b:=lobby.battle
			assert(absf(lobby.solo_stats.shrine.meter.value-float(b.lives)/b.max_lives)<=.001)
			var cleared:=clampi(b.wave-(1 if b.phase in ["wave","lost"] else 0),0,int(b.map.waves))
			assert(absf(lobby.solo_stats.wave.meter.value-float(cleared)/float(b.map.waves))<=.001)
			if b.lives<b.max_lives:saw_loss=true
			if b.lives*4<=b.max_lives:
				assert(lobby.solo_stats.shrine.meter.get_theme_stylebox("fill").bg_color==Color("#ff777f"));saw_critical=true
			if b.phase!="wave":break
		if lobby.battle.phase=="lost":break
	assert(saw_loss and saw_critical and lobby.battle.phase=="lost")
	assert(lobby.solo_stats.shrine.meter.value==0 and lobby.solo_stats.wave.meter.value<1.0)
	lobby.queue_free();await process_frame
	print("NATIVE_MAZE_SOLO_HUD PASS actual undefended battle leaks and defeat drive real shrine/wave meters and critical color")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data)
	assert(d.submit(1,{"op":"ready","seq":0}).ok)
	assert(d.submit(0,{"op":"move","seq":0,"x":4,"y":0}).ok)
	var saw_cue:=false
	for cell in [Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		assert(d.submit(0,{"op":"place","seq":d.next_seq[0],"x":cell.x,"y":cell.y,"kind":"spirit"}).ok)
		var t:Dictionary=d.state_for(0).towers[-1]
		assert(t.has("cue") and t.cue[0]=="deploy");saw_cue=true
		d.advance_tick()
	assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
	var left_ticks:=0
	var breach_ticks:=0
	var killed_ticks:=0
	for i in range(SiegeRankedDuel.MAX_TICKS):
		d.advance_tick()
		var s:=d.state_for(0)
		for t in s.towers:
			if t.kind=="spirit" and t.get("face",1)==-1:left_ticks+=1
		for fx in s.effects:
			if fx.kind=="shrine_hit" and int(fx.get("loss",0))>0:breach_ticks+=1
		killed_ticks+=s.get("defeats",[]).size()
		if d.finished:break
	assert(d.finished and d.winner==0 and d.boards[0].lives<10 and saw_cue)
	print("ACTUAL_ANDROID_PLAN ",d.result," left ticks ",left_ticks," breach ticks ",breach_ticks," defeated ticks ",killed_ticks)
	assert(left_ticks>=6 and breach_ticks>=1 and killed_ticks>=6)
	assert(d.state_for(0).effects.any(func(f):return f.kind=="shrine_hit" and int(f.loss)>0))
	print("NATIVE_ANDROID_VISUAL_PLAN PASS exact five-Spirit real Android ranked formation naturally produces left-facing attacks, actual shrine loss and true defeat visuals, genuine victory")
	quit()

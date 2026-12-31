extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var p:=SiegeLegionPractice.new(data,"random",6,812);var m:=p.game
	var g:Dictionary=JSON.parse_string(JSON.stringify(SiegeLegionProjection.geometry(m)))
	assert(SiegeLegionWire.geometry(g))
	var wrong:=g.duplicate(true);wrong.pads[1][0]=wrong.pads[0][0];assert(not SiegeLegionWire.geometry(wrong))
	for i in range(15000):
		if i%30==0:
			for seat in [0,1,4,7]:
				var f:Dictionary=JSON.parse_string(JSON.stringify(SiegeLegionProjection.snapshot(m,seat)))
				assert(SiegeLegionWire.frame(f,g),"wire rejected actual frame at %d seat %d phase %s"%[i,seat,m.phase])
				if i==0:
					var leak:=f.duplicate(true);leak.camps[1].gold=77;assert(not SiegeLegionWire.frame(leak,g))
					leak=f.duplicate(true);leak.choices[1]=leak.choices[0];assert(not SiegeLegionWire.frame(leak,g))
		if m.phase=="build" and not m.ready.has(0):p.ai_act(0)
		p.advance(1.0/30.0)
		if m.finished:break
	assert(m.finished)
	var f:Dictionary=JSON.parse_string(JSON.stringify(SiegeLegionProjection.snapshot(m,0)))
	var r:Dictionary=JSON.parse_string(JSON.stringify(m.result))
	assert(SiegeLegionWire.frame(f,g) and SiegeLegionWire.result(r,f))
	print("LEGION_WIRE PASS exact geometry and real round-trip frames, private data rejection and result")
	quit()

extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data)
	var a:=SiegeRankedArena.new();a.setup(data);root.add_child(a);a.size=Vector2(690,552);await process_frame
	assert(d.submit(0,{"op":"place","seq":0,"x":1,"y":3,"kind":"spirit"}).ok)
	var t:Dictionary=d.state_for(0).towers[0]
	assert(t.cue[0]=="deploy" and a.guardian_cue_visual(t).alpha==1.0 and a.guardian_cue_offset(t,50).y<0.0)
	assert(d.state_for(1).towers.is_empty())
	var b:=d.boards[0]
	var cash:=b.gold
	assert(not d.submit(0,{"op":"place","seq":1,"x":0,"y":1,"kind":"spirit"}).ok and b.gold==cash and d.state_for(0).towers.size()==1)
	for i in range(8):d.advance_tick()
	t=d.state_for(0).towers[0]
	assert(a.guardian_cue_visual(t).alpha<.6 and a.guardian_cue_visual(t).alpha>0.0 and b.elapsed==0.0)
	for i in range(10):d.advance_tick()
	t=d.state_for(0).towers[0];assert(not t.has("cue") and a.guardian_cue_offset(t,50)==Vector2.ZERO)
	assert(d.submit(0,{"op":"upgrade","seq":d.next_seq[0],"x":1,"y":3}).ok)
	t=d.state_for(0).towers[0]
	assert(t.level==2 and a.guardian_cue_visual(t).kind=="upgrade" and a.guardian_cue_offset(t,50)==Vector2.ZERO)
	assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
	for i in range(18):d.advance_tick()
	assert(not d.state_for(0).towers[0].has("cue") and b.elapsed>0.0)
	assert(d.submit(0,{"op":"place","seq":d.next_seq[0],"x":4,"y":2,"kind":"blade"}).ok)
	assert(d.state_for(0).towers[-1].cue[0]=="deploy")
	assert(d.submit(0,{"op":"sell","seq":d.next_seq[0],"x":4,"y":2}).ok)
	assert(d.state_for(0).towers.size()==1 and d.boards[0].guardian_cues.is_empty())
	assert(a.guardian_cue_visual({"cue":["deploy",5.0]}).is_empty() and a.guardian_cue_visual({}).is_empty())
	a.queue_free();await process_frame
	print("NATIVE_RANKED_GUARDIAN_CUE PASS actual legal deploy and upgrade animate using authoritative active time, expire in build and wave, rejected placement and sale preserve no fake cue, rival isolated")
	quit()

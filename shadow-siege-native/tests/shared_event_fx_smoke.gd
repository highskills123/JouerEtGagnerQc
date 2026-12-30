extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	assert(SiegeSharedEventFX.phase(0.0,.46).is_empty() and SiegeSharedEventFX.phase(-1.0,.46).is_empty() and SiegeSharedEventFX.phase(1,0).is_empty())
	assert(SiegeSharedEventFX.phase(.46,.46)=={"alpha":1.0,"progress":0.0,"phase":0})
	assert(SiegeSharedEventFX.phase(.23,.46).phase==1 and SiegeSharedEventFX.phase(.02,.46).phase==2)
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeSharedMatch.new(catalog,4);var b:=m.boards[0]
	var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(680,710);await process_frame
	var geometry:=SiegeSharedProjection.geometry(b);assert(a.setup(geometry))
	assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
	assert(a.actors.gate_fx_markers().is_empty() and a.actors.arrival_fx_markers().is_empty())
	# Weak formation deliberately leaves the shared shrine exposed.
	# All seats actually ready; actual queued enemy movement creates leaks.
	for seat in range(8):assert(m.submit(seat,{"seq":0,"op":"ready"}).ok)
	var old_lives:=b.lives;var saw_loss:=false;var phases:Dictionary={}
	for i in range(4000):
		m.advance_tick()
		var s:=SiegeSharedProjection.snapshot(m,0);assert(a.apply_frame(s))
		var loss_now:=old_lives-int(s.lives)
		if loss_now>0:
			saw_loss=true
			assert(s.effects.any(func(f):return f.kind=="shrine_hit" and int(f.get("loss",0))>=loss_now))
		for f in s.effects:
			var marker:=a.actors.shrine_impact_marker(f)
			if f.kind!="shrine_hit" or int(f.get("loss",0))<=0:assert(marker.is_empty());continue
			assert(marker.loss==int(f.loss) and marker.point.is_equal_approx(a.point(Vector2(b.shrine))) and is_equal_approx(marker.alpha,clampf(float(f.time)/float(f.duration),0,1)))
			phases[int(marker.phase)]=true
		old_lives=int(s.lives)
		if saw_loss and phases.size()==3:break
		if m.finished:break
	assert(saw_loss and old_lives<b.max_lives and phases.size()==3)
	var fake:Dictionary={"kind":"shrine_hit","loss":0,"timer":.64,"duration":.64,"target":[b.shrine.x,b.shrine.y]}
	assert(a.actors.shrine_impact_marker(fake).is_empty())
	a.queue_free();await process_frame
	print("NATIVE_SHARED_EVENT_FX PASS actual accepted shared leaks, exact loss/shrine coordinates, three real fade phases and no false zero-loss event")
	quit()
